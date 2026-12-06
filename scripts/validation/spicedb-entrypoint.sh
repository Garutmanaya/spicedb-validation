#!/bin/sh
# Load the API key from its private file into the server process environment.

# Execute the official binary without placing credentials in arguments.
main() {
  set -eu
  SPICEDB_GRPC_PRESHARED_KEY=$(cat /run/secrets/api-key)
  export SPICEDB_GRPC_PRESHARED_KEY
  exec spicedb "$@"
}

main "$@"
