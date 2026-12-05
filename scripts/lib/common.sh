#!/usr/bin/env bash
# Shared argument and diagnostic functions. Source from Bash entry points.

# Report a diagnostic. Input: message arguments. Output: stderr; returns 1.
fail() {
  printf 'ERROR: %s\n' "$*" >&2
  return 1
}

# Parse the sole configuration argument. Input: CLI arguments. Output: path.
parse_env_argument() {
  if [[ $# != 2 || $1 != --env-file || ! -f $2 || ! -r $2 ]]; then
    fail 'Usage: --env-file /absolute/path/to/.env'
    return 1
  fi
  realpath -e -- "$2"
}

# Test strict path containment. Inputs: child and parent canonical paths.
# Returns zero only for a descendant; no filesystem changes.
path_below() {
  [[ $1 == "$2/"* ]]
}
