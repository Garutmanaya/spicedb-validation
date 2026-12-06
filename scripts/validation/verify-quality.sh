#!/usr/bin/env bash
# Check all tracked shell sources with configured tool versions.

# Load configuration, check tool versions and run non-mutating quality gates.
main() {
  set -euo pipefail
  local repo env_file file rc=0
  local -a files=()
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
  source "$repo/scripts/lib/common.sh"
  source "$repo/scripts/lib/environment.sh"
  env_file=$(parse_env_argument "$@")
  load_environment "$env_file" "$repo"
  cd "$repo"
  mapfile -d '' -t files < <(find scripts -type f -name '*.sh' -print0)
  for file in "${files[@]}"; do bash -n "$file" || rc=1; done
  if command -v shellcheck >/dev/null && [[ $(shellcheck --version) == *"version: $SHELLCHECK_VERSION"* ]]; then
    shellcheck -x "${files[@]}" || rc=1
  else
    printf 'BLOCKED: ShellCheck %s required\n' "$SHELLCHECK_VERSION" >&2; rc=1
  fi
  if command -v shfmt >/dev/null && [[ $(shfmt --version) == "v$SHFMT_VERSION" ]]; then
    shfmt -d -i 2 "${files[@]}" || rc=1
  else
    printf 'BLOCKED: shfmt %s required\n' "$SHFMT_VERSION" >&2; rc=1
  fi
  return "$rc"
}

main "$@"
