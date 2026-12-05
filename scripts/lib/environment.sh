#!/usr/bin/env bash
# Restricted environment parser and runtime initialization. Source after common.sh.

# Parse assignments into a caller-owned associative array. Inputs: file, array name.
# Returns nonzero on unsupported syntax; no filesystem changes or shell evaluation.
read_assignments() {
  local file=$1 line key value ref prefix
  local -n result=$2
  local assignment='^([A-Z][A-Z0-9_]*)=(.*)$'
  local reference='^([^$]*)\$\{([A-Z][A-Z0-9_]*)\}(.*)$'
  local literal='^[a-zA-Z0-9_./:@+ ,=-]+$'
  result=()
  while IFS= read -r line || [[ -n $line ]]; do
    [[ $line =~ ^[[:space:]]*(#.*)?$ ]] && continue
    if [[ ! $line =~ $assignment ]]; then
      fail 'Invalid assignment syntax'
      return 1
    fi
    key=${BASH_REMATCH[1]}
    value=${BASH_REMATCH[2]}
    if [[ $key == HOME || -v 'result[$key]' ]]; then
      fail "Reserved or duplicate key: $key"
      return 1
    fi
    if [[ $value == \"*\" ]]; then
      value=${value:1:${#value}-2}
    fi
    prefix=''
    while [[ $value =~ $reference ]]; do
      prefix+=${BASH_REMATCH[1]}
      ref=${BASH_REMATCH[2]}
      value=${BASH_REMATCH[3]}
      if [[ $ref == HOME ]]; then
        prefix+=$HOME
      elif [[ -v 'result[$ref]' ]]; then
        prefix+=${result[$ref]}
      else
        fail "Unknown or forward reference: $ref"
        return 1
      fi
    done
    value=$prefix$value
    if [[ ! $value =~ $literal ]]; then
      fail "Invalid value syntax: $key"
      return 1
    fi
    result[$key]=$value
  done < "$file"
}

# Validate complete configuration against the tracked template. Inputs: file, repo.
# Exports validated values only on success; does not modify the filesystem.
load_environment() {
  local file=$1 repo key root home resolved parent other
  local -A values=() contract=() paths=()
  repo=$(realpath -e -- "$2") || return 1
  file=$(realpath -e -- "$file") || return 1
  read_assignments "$repo/.env.example" contract || return 1
  read_assignments "$file" values || return 1
  for key in "${!values[@]}"; do
    [[ -v 'contract[$key]' ]] || { fail "Unknown key: $key"; return 1; }
  done
  for key in "${!contract[@]}"; do
    [[ -n ${values[$key]:-} ]] || { fail "Missing key: $key"; return 1; }
  done
  root=$(realpath -m -- "${values[SPICEDB_HOME]}") || return 1
  home=$(realpath -e -- "$HOME") || return 1
  if ! path_below "$root" "$home" || path_below "$root" "$repo" || path_below "$repo" "$root" || [[ $root == "$repo" ]]; then
    fail 'Unsafe runtime root (must be a dedicated directory below HOME outside repository)'
    return 1
  fi
  [[ ${values[SPICEDB_HOME]} == "$root" ]] || { fail 'Runtime root must be canonical'; return 1; }
  path_below "$file" "$root" || { fail 'Environment file must reside under runtime home'; return 1; }
  for key in SPICEDB_CONFIG SPICEDB_CERTS SPICEDB_DATA SPICEDB_SECRETS SPICEDB_LOGS SPICEDB_REPORTS SPICEDB_STATE SPICEDB_TMP; do
    resolved=$(realpath -m -- "${values[$key]}") || return 1
    if ! path_below "$resolved" "$root" || [[ $resolved != "${values[$key]}" ]]; then
      fail "Unsafe runtime directory: $key"
      return 1
    fi
    for other in "${paths[@]}"; do
      if [[ $resolved == "$other" ]] || path_below "$resolved" "$other" || path_below "$other" "$resolved"; then
        fail "Overlapping runtime directories: $key"
        return 1
      fi
    done
    paths[$key]=$resolved
  done
  for key in "${!values[@]}"; do
    case $key in
      *_FILE)
        parent=${values[SPICEDB_CERTS]}
        case $key in *PASSWORD_FILE|*API_KEY_FILE) parent=${values[SPICEDB_SECRETS]} ;; esac
        resolved=$(realpath -m -- "${values[$key]}") || return 1
        if ! path_below "$resolved" "$parent" || [[ $resolved != "${values[$key]}" ]]; then
          fail "Unsafe file reference: $key"
          return 1
        fi
        ;;
      *_PORT)
        if [[ ! ${values[$key]} =~ ^[1-9][0-9]{0,4}$ ]] || (( values[$key] > 65535 )); then
          fail "Invalid port: $key"
          return 1
        fi
        ;;
      *_VERSION)
        [[ ${values[$key]} =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?$ ]] || { fail "Invalid version: $key"; return 1; }
        ;;
      *_SECONDS|*_DAYS|*_BITS)
        [[ ${values[$key]} =~ ^[1-9][0-9]{0,8}$ ]] || { fail "Invalid positive integer: $key"; return 1; }
        ;;
    esac
  done
  [[ ${values[SPICEDB_BIND_ADDRESS]} == 127.0.0.1 ]] || { fail 'Only IPv4 loopback supported'; return 1; }
  [[ ${values[SPICEDB_GRPC_PORT]} != "${values[SPICEDB_HTTP_PORT]}" ]] || { fail 'API ports must differ'; return 1; }
  for key in "${!values[@]}"; do
    export "$key=${values[$key]}" || return 1
  done
}

# Initialize runtime directories after successful load. No service operations.
# Existing directories are preserved; returns nonzero on creation failure.
initialize_runtime() {
  local dir
  for dir in "$SPICEDB_CONFIG" "$SPICEDB_CERTS" "$SPICEDB_DATA" "$SPICEDB_SECRETS" "$SPICEDB_LOGS" "$SPICEDB_REPORTS" "$SPICEDB_STATE" "$SPICEDB_TMP"; do
    (umask 077; mkdir -p -- "$dir") || return 1
  done
}
