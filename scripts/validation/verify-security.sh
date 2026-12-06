#!/usr/bin/env bash
# Non-disruptive Step 8 security checks against the existing lab.

# Load the validated environment and run the transport and role probes.
main() {
  set -euo pipefail
  umask 077
  local repo env_file lib report role
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
  for lib in common environment postgres spicedb; do
    source "$repo/scripts/lib/$lib.sh"
  done
  env_file=$(parse_env_argument "$@")
  load_environment "$env_file" "$repo"
  spicedb_identity
  export POSTGRES_REPO="$repo"
  report=$(mktemp "$SPICEDB_REPORTS/security.XXXXXXXX.tsv")
  printf '# SpiceDB=%s PostgreSQL=%s\n' "$SPICEDB_VERSION" "$POSTGRES_VERSION" > "$report"
  printf 'Evidence: %s\n' "$report"
  local probe_rc=0
  python3 "$repo/scripts/validation/security-probes.py" "$report" || probe_rc=1
  role=$(postgres_compose exec -T postgres psql -X -w -At -U "$POSTGRES_USER" -d "$POSTGRES_DB" -h /var/run/postgresql -v ON_ERROR_STOP=1 -c "SELECT rolsuper OR rolcreaterole OR rolcreatedb OR rolreplication OR rolbypassrls FROM pg_roles WHERE rolname=current_user")
  if [[ $role != f ]]; then
    printf '%s\tDS-003\trestricted role\tf\t%s\tFAIL\n' "$(date -u +%FT%TZ)" "$role" >> "$report"
    fail 'Datastore role has elevated privileges or could not be verified'
    return 1
  fi
  printf '%s\tDS-003\trestricted role flags\tf\tf\tPASS\n' "$(date -u +%FT%TZ)" >> "$report"
  return "$probe_rc"
}

main "$@"
