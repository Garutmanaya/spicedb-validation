#!/usr/bin/env bash
# Step 4 verification entry point: PostgreSQL transport and authentication only.

# Load configuration and execute database probes without changing deployment.
main() {
  set -euo pipefail
  local repo env_file lib
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
  for lib in common environment postgres; do
    source "$repo/scripts/lib/$lib.sh"
  done
  env_file=$(parse_env_argument "$@")
  load_environment "$env_file" "$repo"
  export POSTGRES_REPO="$repo"
  postgres_compose exec -T postgres bash /run/project/verify-postgres-container.sh
}

main "$@"
