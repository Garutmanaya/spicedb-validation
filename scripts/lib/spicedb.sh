#!/usr/bin/env bash
# Prepare and start SpiceDB with file-backed database credentials.

# Set nonsecret container identity for access to host-owned private files.
spicedb_identity() {
  export SPICEDB_RUN_UID SPICEDB_RUN_GID
  SPICEDB_RUN_UID=$(id -u)
  SPICEDB_RUN_GID=$(id -g)
  [[ $SPICEDB_RUN_UID != 0 ]] || fail 'Run deployment as a non-root user'
}

# Stage private password file and startup wrapper without exposing secret values.
prepare_spicedb() (
  set -euo pipefail
  umask 077
  local repo=$1 password target temp
  target="$SPICEDB_CONFIG/spicedb"
  [[ ! -L $target && ! -L $target/entrypoint.sh && ! -L $SPICEDB_SECRETS/postgres.pgpass ]] || return 1
  mkdir -p "$target"
  install -m 600 "$repo/scripts/validation/spicedb-entrypoint.sh" "$target/entrypoint.sh"
  password=$(cat "$POSTGRES_PASSWORD_FILE")
  [[ $password =~ ^[0-9a-f]{64}$ ]] || return 1
  temp=$(mktemp "$SPICEDB_SECRETS/.pgpass.XXXXXXXX")
  trap 'rm -f -- "$temp"' EXIT
  printf '%s:%s:%s:%s:%s\n' "$POSTGRES_HOST" "$POSTGRES_PORT" "$POSTGRES_DB" "$POSTGRES_USER" "$password" > "$temp"
  mv -f -- "$temp" "$SPICEDB_SECRETS/postgres.pgpass"
)

# Verify the pinned debug image has the required shell and executable.
check_spicedb_image() {
  docker run --rm --network none --entrypoint /bin/sh "authzed/spicedb:v${SPICEDB_VERSION}-debug" -c 'command -v spicedb >/dev/null && command -v cat >/dev/null'
}

# Make an HTTPS schema request using a header supplied through stdin.
spicedb_http() {
  local key=$1 host=$2
  printf 'Authorization: Bearer %s\n' "$key" | curl --silent --show-error --max-time 5 --noproxy '*' --cacert "$CA_CERT_FILE" --resolve "$host:$SPICEDB_HTTP_PORT:$SPICEDB_BIND_ADDRESS" --header @- --header 'Content-Type: application/json' --data '{}' --output /dev/null --write-out '%{http_code}' "https://$host:$SPICEDB_HTTP_PORT/v1/schema/read"
}

# Wait for an authenticated API response; empty schema may return HTTP 404.
wait_spicedb() {
  local deadline=$((SECONDS + READINESS_TIMEOUT_SECONDS)) code key
  key=$(cat "$SPICEDB_API_KEY_FILE")
  while (( SECONDS < deadline )); do
    code=$(spicedb_http "$key" "$SPICEDB_HOST" 2>/dev/null) || code=000
    if [[ $code == 200 || $code == 404 ]]; then return 0; fi
    sleep "$RETRY_INTERVAL_SECONDS"
  done
  fail 'SpiceDB HTTPS readiness timed out'
}

# Run migration to completion before starting the server.
start_spicedb() {
  check_spicedb_image && postgres_compose run --rm --no-deps spicedb-migrate && postgres_compose up -d --no-deps spicedb && wait_spicedb
}

# Check authenticated HTTPS and reject an invalid credential and hostname.
verify_spicedb() {
  local key code
  key=$(cat "$SPICEDB_API_KEY_FILE")
  wait_spicedb || return 1
  code=$(spicedb_http invalid-key "$SPICEDB_HOST") || return 1

  [[ $code == 403 ]] || {
    fail "Invalid API key test failed: HTTP $code (expected 403)"
    return 1
  }
  printf 'PASS: Invalid API key rejected (HTTP 403)\n'

  if spicedb_http "$key" invalid.example >/dev/null 2>&1; then
    fail 'Unexpected successful TLS connection with wrong hostname'; return 1
  fi
  printf 'PASS: SpiceDB HTTPS authentication and hostname rejection\n'
}
