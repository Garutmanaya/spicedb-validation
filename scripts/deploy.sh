#!/usr/bin/env bash
# Step 4 deployment entry point: initialize runtime, PKI and PostgreSQL only.

# Load libraries, validate configuration and start the database.
main() {
  set -euo pipefail
  local repo env_file lib
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
  for lib in common environment logging prerequisites certificates postgres; do
    source "$repo/scripts/lib/$lib.sh"
  done
  env_file=$(parse_env_argument "$@")
  load_environment "$env_file" "$repo"
  check_prerequisites
  initialize_runtime
  record_host_prerequisites
  initialize_security
  prepare_postgres "$repo"
  start_postgres
  log_message INFO 'PostgreSQL verified TLS readiness passed (Step 4 only)'
}

main "$@"
