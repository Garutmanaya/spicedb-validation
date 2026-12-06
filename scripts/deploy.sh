#!/usr/bin/env bash
# Deployment entry point: initialize runtime, PKI, PostgreSQL and SpiceDB.

# Load libraries, validate configuration and start the database.
main() {
  set -euo pipefail
  local repo env_file lib
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
  for lib in common environment logging prerequisites certificates postgres spicedb; do
    source "$repo/scripts/lib/$lib.sh"
  done
  env_file=$(parse_env_argument "$@")
  load_environment "$env_file" "$repo"
  check_prerequisites
  initialize_runtime
  record_host_prerequisites
  initialize_security
  spicedb_identity
  prepare_spicedb "$repo"
  prepare_postgres "$repo"
  start_postgres
  start_spicedb
  log_message INFO 'PostgreSQL and SpiceDB readiness passed'
}

main "$@"
