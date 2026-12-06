#!/usr/bin/env bash
# Verify PostgreSQL TLS and authentication using a temporary private libpq password file.

# Execute a SQL probe with explicit TLS settings; credentials never enter arguments.
probe() {
  PGSSLMODE="$1" PGSSLROOTCERT="$2" PGHOST="$3" PGHOSTADDR=127.0.0.1 \
    psql -X -w -At -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "$4"
}

# Reject a connection expected to fail; check diagnostic to distinguish failure causes.
reject_probe() {
  local output
  if output=$(probe "$1" "$2" "$3" 'SELECT 1' 2>&1); then
    printf 'Unexpected successful connection: %s\n' "$4" >&2; return 1
  fi
  [[ $output == *"$5"* ]] || { printf 'Unexpected rejection reason: %s\n' "$4" >&2; return 1; }
  printf 'PASS: %s\n' "$4"
}

# Create ephemeral password file and run readiness or full transport tests.
main() (
  set -euo pipefail
  export LC_ALL=C PGCONNECT_TIMEOUT=3
  umask 077
  local work password result
  work=$(mktemp -d /run/postgres-private/check.XXXXXXXX)
  trap 'rm -rf -- "$work"' EXIT
  export PGPASSFILE="$work/pgpass"
  password=$(cat "$POSTGRES_PASSWORD_FILE")
  [[ $password =~ ^[0-9a-f]{64}$ ]] || return 1
  printf '*:*:*:%s:%s\n' "$POSTGRES_USER" "$password" > "$PGPASSFILE"
  unset password
  result=$(probe verify-full /run/input/ca.pem "$PGHOST" 'SELECT ssl FROM pg_stat_ssl WHERE pid=pg_backend_pid()')
  [[ $result == t ]] || return 1
  [[ ${1:-} == ready ]] && return 0
  printf 'PASS: verified TLS SQL connection\n'
  reject_probe disable /run/input/ca.pem "$PGHOST" plaintext 'pg_hba.conf rejects connection'
  reject_probe verify-full /run/input/ca.pem invalid.example hostname 'does not match host name'
  reject_probe verify-full "$work/nonexistent-ca.pem" "$PGHOST" missing-CA 'root certificate file'
  printf '*:*:*:%s:invalid-password\n' "$POSTGRES_USER" > "$PGPASSFILE"
  reject_probe verify-full /run/input/ca.pem "$PGHOST" invalid-password 'password authentication failed'
)

main "$@"
