#!/usr/bin/env bash
# Explicit standalone lab authorization test; installs schema only if absent.

# Send JSON to the authenticated TLS API; credentials travel through stdin.
agent_api() {
  local endpoint=$1 payload=$2 key
  key=$(cat "$SPICEDB_API_KEY_FILE") || return 1
  printf 'Authorization: Bearer %s\n' "$key" | curl --silent --show-error --fail-with-body --max-time 10 --noproxy '*' --cacert "$CA_CERT_FILE" --resolve "$SPICEDB_HOST:$SPICEDB_HTTP_PORT:$SPICEDB_BIND_ADDRESS" --header @- --header 'Content-Type: application/json' --data "$payload" "https://$SPICEDB_HOST:$SPICEDB_HTTP_PORT/v1/$endpoint"
}

# Write exact relationships with CREATE or DELETE; return the revision token.
agent_write() {
  local operation=$1 relationships=$2 payload response
  payload=$(jq -cn --arg op "$operation" --argjson rs "$relationships" '{updates:[$rs[]|{operation:$op,relationship:.}]}') || return 1
  response=$(agent_api relationships/write "$payload") || return 1
  jq -er '.writtenAt.token | select(type=="string" and length>0)' <<< "$response"
}

# Check a decision at least as fresh as the supplied revision and record evidence.
agent_check() {
  local requirement=$1 source=$2 destination=$3 expected=$4 token=$5 payload response actual status=FAIL
  payload=$(jq -cn --arg s "$source" --arg d "$destination" --arg t "$token" '{consistency:{atLeastAsFresh:{token:$t}},resource:{objectType:"agent",objectId:$d},permission:"invoke",subject:{object:{objectType:"agent",objectId:$s}}}') || return 1
  actual=ERROR
  if response=$(agent_api permissions/check "$payload"); then
    actual=$(jq -er '.permissionship' <<< "$response") || actual=ERROR
  fi
  [[ $actual == "$expected" ]] && status=PASS
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$(date -u +%FT%TZ)" "$requirement" "$source" "$destination" "$expected" "$actual" "$status" >> "$report"
  printf '%s: %s %s -> %s (%s)\n' "$status" "$requirement" "$source" "$destination" "$actual"
  [[ $status == PASS ]]
}

# Remove only relationships successfully created by this run.
agent_cleanup() {
  local rc=$?
  trap - EXIT
  if [[ $grant_created == yes ]]; then agent_write OPERATION_DELETE "$grant" >/dev/null || rc=1; fi
  if [[ $fixtures_created == yes ]]; then agent_write OPERATION_DELETE "$fixtures" >/dev/null || rc=1; fi
  exit "$rc"
}

# Canonicalize the restricted lab schema syntax, preserving token boundaries.
# Sort complete top-level blocks only; reject unsupported syntax or malformed blocks.
canonical_schema() (
  set -o pipefail
  LC_ALL=C awk '
    { line = $0
      while (length(line)) {
        if (match(line, /^[[:space:]]+/)) { line = substr(line, RLENGTH+1); continue }
        if (!match(line, /^([a-zA-Z_][a-zA-Z_0-9]*|[0-9]+|->|<=|>=|==|!=|&&|[|][|]|[{}(),:=+*|&<>!-])/)) { bad=1; exit 1 }
        t=substr(line,1,RLENGTH); line=substr(line,RLENGTH+1)
        if (block=="" && t!="definition" && t!="caveat") { bad=1; exit 1 }
        block=block (block=="" ? "" : " ") t
        if (t=="{") depth++
        if (t=="}") {
          if (depth<=0) { bad=1; exit 1 }
          if (--depth==0) { print block; block=""; count++ }
        }
      }
    }
    END { if (bad || depth || block!="" || !count) exit 1 }
  ' | LC_ALL=C sort
)

# Install the lab schema if absent; refuse to overwrite any different schema.
agent_schema() {
  local schema=$1 existing payload normalized expected previous
  if existing=$(agent_api schema/read '{}'); then
    normalized=$(jq -er '.schemaText' <<< "$existing" | canonical_schema) || return 1
    expected=$(canonical_schema <<< "$schema") || return 1
    previous=$(canonical_schema < "$repo/schemas/agent-authorization-step6.zed") || return 1
    [[ $normalized == "$expected" || $normalized == "$previous" ]] || { fail 'Existing schema differs; refusing overwrite'; return 1; }
  else
    # Only a specific missing-schema response permits initial installation.
    jq -e '.code == 5 and (.message | ascii_downcase | contains("schema"))' <<< "$existing" >/dev/null || { fail 'Cannot establish schema absence'; return 1; }
    payload=$(jq -cn --arg schema "$schema" '{schema:$schema}') || return 1
    agent_api schema/write "$payload" >/dev/null || return 1
  fi
}

# Execute the isolated synthetic matrix and revoke the explicit grant.
main() {
  set -euo pipefail
  umask 077
  local repo env_file schema token
  fixtures_created=no
  grant_created=no
  local allow=PERMISSIONSHIP_HAS_PERMISSION deny=PERMISSIONSHIP_NO_PERMISSION
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
  source "$repo/scripts/lib/common.sh"
  source "$repo/scripts/lib/environment.sh"
  env_file=$(parse_env_argument "$@")
  load_environment "$env_file" "$repo"
  schema=$(cat "$repo/schemas/agent-authorization.zed")
  fixtures=$(jq -ce 'select(type=="array" and length>0)' "$repo/relationships/agent-authorization.json")
  grant='[{"resource":{"objectType":"agent","objectId":"supplier-agent"},"relation":"external_caller","subject":{"object":{"objectType":"agent","objectId":"travel-orchestrator"}}}]'
  report=$(mktemp "$SPICEDB_REPORTS/agent-authorization.XXXXXXXX.tsv")
  printf '# SpiceDB=%s PostgreSQL=%s consistency=at_least_as_fresh\n' "$SPICEDB_VERSION" "$POSTGRES_VERSION" > "$report"
  printf 'timestamp\trequirement\tsource\tdestination\texpected\tactual\tstatus\n' >> "$report"
  printf 'Evidence: %s\n' "$report"
  trap agent_cleanup EXIT
  agent_schema "$schema"
  token=$(agent_write OPERATION_CREATE "$fixtures")
  fixtures_created=yes
  agent_check AG-002 travel-orchestrator airline-agent "$allow" "$token"
  agent_check AG-002 travel-orchestrator hotel-agent "$allow" "$token"
  agent_check AG-002 inventory-orchestrator supplier-agent "$allow" "$token"
  agent_check AG-003 travel-orchestrator supplier-agent "$deny" "$token"
  agent_check AG-003 unregistered-agent airline-agent "$deny" "$token"
  agent_check AG-006 inventory-orchestrator hotel-agent "$deny" "$token"
  token=$(agent_write OPERATION_CREATE "$grant")
  grant_created=yes
  agent_check AG-004 travel-orchestrator supplier-agent "$allow" "$token"
  agent_check AG-004 airline-agent supplier-agent "$deny" "$token"
  agent_check AG-004 supplier-agent travel-orchestrator "$deny" "$token"
  agent_check AG-004 travel-orchestrator inventory-orchestrator "$deny" "$token"
  token=$(agent_write OPERATION_DELETE "$grant")
  grant_created=no
  agent_check AG-005 travel-orchestrator supplier-agent "$deny" "$token"
  agent_write OPERATION_DELETE "$fixtures" >/dev/null
  fixtures_created=no
  trap - EXIT
  printf 'PASS: agent authorization matrix; synthetic relationships removed\n'
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then main "$@"; fi
