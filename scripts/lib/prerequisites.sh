#!/usr/bin/env bash
# Host prerequisite checks and dependency inventory. Source after common.sh.

# Compare numeric versions. Inputs: actual and minimum; returns comparison status.
version_at_least() {
  local first
  first=$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -n 1) || return 1
  [[ $first == "$2" ]]
}

# Check host tools and minimum versions. No installation or service startup.
# Returns nonzero for missing tools, incompatible versions or inaccessible Docker.
check_prerequisites() {
  local tool actual minimum output
  for tool in docker node npm bash openssl curl jq realpath sort head date mkdir; do
    command -v "$tool" >/dev/null || { fail "Missing prerequisite: $tool"; return 1; }
  done
  for tool in docker compose node bash; do
    case $tool in
      docker) output=$(docker --version) || return 1; minimum=$DOCKER_MIN_VERSION ;;
      compose) output=$(docker compose version) || return 1; minimum=$COMPOSE_MIN_VERSION ;;
      node) output=$(node --version) || return 1; minimum=$NODE_MIN_VERSION ;;
      bash) output=$BASH_VERSION; minimum=$BASH_MIN_VERSION ;;
    esac
    [[ $output =~ ([0-9]+\.[0-9]+\.[0-9]+) ]] || { fail "Unknown version: $tool"; return 1; }
    actual=${BASH_REMATCH[1]}
    version_at_least "$actual" "$minimum" || { fail "Incompatible version: $tool ($actual)"; return 1; }
  done
  docker info >/dev/null || { fail 'Docker daemon unavailable'; return 1; }
}

# Record observed host tools as pre-existing. Input: initialized runtime state.
# Writes a private inventory once; does not install or remove dependencies.
record_host_prerequisites() {
  local tool path inventory="$SPICEDB_STATE/host-prerequisites.tsv"
  [[ ! -e $inventory && ! -L $inventory ]] || return 0
  (
    umask 077
    set -o noclobber
    for tool in docker node npm bash openssl curl jq shellcheck shfmt openspec zed; do
      if path=$(command -v "$tool"); then
        printf '%s\tpre-existing\t%s\n' "$tool" "$path"
      else
        printf '%s\tmissing\t-\n' "$tool"
      fi
    done > "$inventory"
  )
}
