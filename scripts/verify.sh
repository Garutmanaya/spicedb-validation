#!/usr/bin/env bash
# Verification entry point: PostgreSQL and SpiceDB transport and authentication.

# Load configuration and execute database probes without changing deployment.
main() {
  set -euo pipefail
  local repo env_file lib
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
  for lib in common environment postgres spicedb; do
    source "$repo/scripts/lib/$lib.sh"
  done
  env_file=$(parse_env_argument "$@")
  load_environment "$env_file" "$repo"
  spicedb_identity
  export POSTGRES_REPO="$repo"
  postgres_compose exec -T postgres bash /run/project/verify-postgres-container.sh
  verify_spicedb
}

main "$@"
