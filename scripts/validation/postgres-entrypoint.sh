#!/usr/bin/env bash
# Stage private TLS material in container tmpfs before official PostgreSQL entrypoint.

# Copy only service TLS material; postgres owns its private key.
main() {
  set -euo pipefail
  install -d -m 700 -o postgres -g postgres /run/postgres-private
  install -m 600 -o postgres -g postgres /run/input/server-key.pem /run/postgres-private/server-key.pem
  install -m 644 -o postgres -g postgres /run/input/server.pem /run/postgres-private/server.pem
  install -m 600 -o postgres -g postgres /run/input/password /run/postgres-private/password
  install -m 600 -o postgres -g postgres /run/project/postgresql.conf /run/postgres-private/postgresql.conf
  install -m 600 -o postgres -g postgres /run/project/pg_hba.conf /run/postgres-private/pg_hba.conf
  export POSTGRES_PASSWORD_FILE=/run/postgres-private/password
  exec /usr/local/bin/docker-entrypoint.sh "$@" -p "$PGPORT"
}

main "$@"
