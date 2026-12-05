#!/usr/bin/env bash
# Diagnostic logging. Callers must supply nonsecret messages only.

# Emit a UTC timestamp and diagnostic. Inputs: level, nonsecret message.
# Output: stderr; no persistent writes.
log_message() {
  local level=$1
  shift
  printf '%s [%s] %s\n' "$(date -u +%FT%TZ)" "$level" "$*" >&2
}
