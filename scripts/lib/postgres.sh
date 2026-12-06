#!/usr/bin/env bash
# PostgreSQL configuration and lifecycle helpers. Source after environment.sh.

# Run Compose using only the validated environment and explicit project file.
postgres_compose() {
  docker compose --env-file /dev/null --project-name "$COMPOSE_PROJECT_NAME" \
    --project-directory "$POSTGRES_REPO" -f "$POSTGRES_REPO/compose.yaml" "$@"
}

# Stage static configuration and container scripts outside the repository.
prepare_postgres() {
  local repo=$1 target="$SPICEDB_CONFIG/postgres" file
  export POSTGRES_REPO="$repo"
  [[ $POSTGRES_USER =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ && $POSTGRES_DB =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || return 1
  [[ $POSTGRES_HOST =~ ^[a-zA-Z0-9][a-zA-Z0-9.-]*$ ]] || return 1
  [[ ! -L $target && ! -L $SPICEDB_DATA/postgres ]] || return 1
  (umask 077; mkdir -p -- "$target" "$SPICEDB_DATA/postgres") || return 1
  for file in postgresql.conf pg_hba.conf; do
    [[ ! -L $target/$file ]] || return 1
    install -m 644 "$repo/config/postgres/$file" "$target/$file" || return 1
  done
  for file in postgres-entrypoint.sh verify-postgres-container.sh; do
    [[ ! -L $target/$file ]] || return 1
    install -m 644 "$repo/scripts/validation/$file" "$target/$file" || return 1
  done
}

# Wait for a verified TLS SQL connection, bounded by configured timeout.
wait_postgres() {
  local deadline=$((SECONDS + READINESS_TIMEOUT_SECONDS))
  while (( SECONDS < deadline )); do
    if postgres_compose exec -T postgres bash /run/project/verify-postgres-container.sh ready >/dev/null 2>&1; then
      return 0
    fi
    sleep "$RETRY_INTERVAL_SECONDS"
  done
  fail 'PostgreSQL verified TLS readiness timed out'
}

# Start PostgreSQL only; no migration or SpiceDB startup.
start_postgres() {
  postgres_compose config --quiet && postgres_compose up -d postgres && wait_postgres
}
