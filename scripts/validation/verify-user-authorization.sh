#!/usr/bin/env bash
# Standalone user and contextual authorization integration test.

# Upgrade only the known Step 6 schema; reject unrelated schemas.
user_schema() {
  local current normalized previous desired payload
  current=$(agent_api schema/read '{}') || return 1
  normalized=$(jq -er '.schemaText' <<< "$current" | canonical_schema) || return 1
  previous=$(canonical_schema < "$repo/schemas/agent-authorization-step6.zed") || return 1
  desired=$(canonical_schema < "$repo/schemas/agent-authorization.zed") || return 1
  if [[ $normalized == "$desired" ]]; then return 0; fi
  [[ $normalized == "$previous" ]] || { fail 'Unexpected schema; refusing upgrade'; return 1; }
  payload=$(jq -cn --rawfile schema "$repo/schemas/agent-authorization.zed" '{schema:$schema}')
  agent_api schema/write "$payload" >/dev/null
}

# Evaluate at an exact shared revision; errors never grant permission.
user_check() {
  local type=$1 subject=$2 destination=$3 permission=$4 context=$5 payload response
  payload=$(jq -cn --arg type "$type" --arg s "$subject" --arg d "$destination" --arg p "$permission" --arg t "$token" --argjson c "$context" '{consistency:{atExactSnapshot:{token:$t}},resource:{objectType:"agent",objectId:$d},permission:$p,subject:{object:{objectType:$type,objectId:$s}},context:$c}') || return 1
  response=$(agent_api permissions/check "$payload") || return 1
  jq -er '.permissionship' <<< "$response"
}

# Accept only positive integral USD cents and the two approved input fields.
valid_transaction() {
  jq -e 'type=="object" and (keys==["amount","currency"]) and .currency=="USD" and (.amount|type=="number" and .>0 and .==floor and .<=9007199254740991)' <<< "$1" >/dev/null 2>&1
}

# Require both independent checks at the same snapshot.
combined() {
  local actor=$1 user=$2 destination=$3 transaction=$4 a b context
  if ! valid_transaction "$transaction"; then printf DENY; return; fi
  context=$(jq -c '{amount}' <<< "$transaction")
  a=$(user_check agent "$actor" "$destination" invoke '{}') || a=ERROR
  b=$(user_check user "$user" "$destination" purchase "$context") || b=ERROR
  if [[ $a == PERMISSIONSHIP_HAS_PERMISSION && $b == PERMISSIONSHIP_HAS_PERMISSION ]]; then printf ALLOW; else printf DENY; fi
}

# Record expected and actual decisions without credentials.
record() {
  local label=$1 expected=$2 actual=$3 status=FAIL
  [[ $expected == "$actual" ]] && status=PASS
  printf '%s\t%s\t%s\t%s\t%s\n' "$(date -u +%FT%TZ)" "$label" "$expected" "$actual" "$status" >> "$report"
  printf '%s: %s (%s)\n' "$status" "$label" "$actual"
  [[ $status == PASS ]]
}

# Check a combined purchase using a trusted synthetic amount.
purchase() {
  local label=$1 actor=$2 user=$3 amount=$4 expected=$5
  record "$label" "$expected" "$(combined "$actor" "$user" airline-agent "{\"amount\":$amount,\"currency\":\"USD\"}")"
}

# Remove only fixtures created by this run, including updated caveat tuples.
user_cleanup() {
  local rc=$?
  trap - EXIT
  if [[ $created == yes ]]; then agent_write OPERATION_DELETE "$fixtures" >/dev/null || rc=1; fi
  exit "$rc"
}

# Execute the user and contextual authorization matrix.
user_main() {
  set -euo pipefail
  umask 077
  local repo env_file token report u amount expected limited updated unrestricted
  created=no
  local allow=PERMISSIONSHIP_HAS_PERMISSION deny=PERMISSIONSHIP_NO_PERMISSION
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
  source "$repo/scripts/lib/common.sh"
  source "$repo/scripts/lib/environment.sh"
  source "$repo/scripts/validation/verify-agent-authorization.sh"
  env_file=$(parse_env_argument "$@")
  load_environment "$env_file" "$repo"
  fixtures=$(jq -cs 'add' "$repo/relationships/agent-authorization.json" "$repo/relationships/user-authorization.json")
  report=$(mktemp "$SPICEDB_REPORTS/user-authorization.XXXXXXXX.tsv")
  printf 'timestamp\ttest\texpected\tactual\tstatus\n' > "$report"
  printf 'Evidence: %s\n' "$report"
  user_schema
  # EXIT trap needs variables in scope after main returns; cleanup occurs explicitly on success.
  trap user_cleanup EXIT
  token=$(agent_write OPERATION_CREATE "$fixtures")
  created=yes
  for u in user-a user-b user-c; do
    record "UA-002 search $u" "$allow" "$(user_check user "$u" airline-agent search '{}')"
  done
  record 'UA-001 agent identity' "$deny" "$(user_check agent travel-orchestrator airline-agent purchase '{"amount":1}')"
  record 'UA-001 unknown user' "$deny" "$(user_check user unknown-user airline-agent purchase '{"amount":1}')"
  record 'UA-004 unrelated service' "$deny" "$(user_check user user-a supplier-agent purchase '{"amount":1}')"
  for amount in 499999 500000 500001 600000; do
    purchase "CT-003 user-a $amount" travel-orchestrator user-a "$amount" ALLOW
    expected=DENY; if (( amount <= 500000 )); then expected=ALLOW; fi
    purchase "CT-002 user-b $amount" travel-orchestrator user-b "$amount" "$expected"
    purchase "CT-003 user-c $amount" travel-orchestrator user-c "$amount" DENY
  done
  purchase 'UA-005 agent denied' inventory-orchestrator user-a 100 DENY
  purchase 'UA-005 user denied' travel-orchestrator unknown-user 100 DENY
  for u in '{}' '{"amount":0,"currency":"USD"}' '{"amount":-1,"currency":"USD"}' '{"amount":1.5,"currency":"USD"}' '{"amount":1,"currency":"EUR"}' '{"amount":"1","currency":"USD"}'; do
    record "CT-001 $u" DENY "$(combined travel-orchestrator user-a airline-agent "$u")"
  done
  record 'CT-004 limit override' DENY "$(combined travel-orchestrator user-b airline-agent '{"amount":600000,"currency":"USD","limit":900000}')"
  record 'CT-005 missing context' PERMISSIONSHIP_CONDITIONAL_PERMISSION "$(user_check user user-b airline-agent purchase '{}')"
  record 'CT-005 missing amount denied' DENY "$(combined travel-orchestrator user-b airline-agent '{"currency":"USD"}')"
  limited=$(jq -c '[.[]|select(.relation=="purchaser" and .subject.object.objectId=="user-b")]' <<< "$fixtures")
  updated=$(jq -c '.[0].optionalCaveat.context.limit=400000' <<< "$limited")
  token=$(agent_write OPERATION_TOUCH "$updated")
  purchase 'CT-006 changed limit' travel-orchestrator user-b 450000 DENY
  purchase 'CT-006 new boundary' travel-orchestrator user-b 400000 ALLOW
  unrestricted=$(jq -c '[.[]|select(.relation=="purchaser" and .subject.object.objectId=="user-a")]' <<< "$fixtures")
  token=$(agent_write OPERATION_DELETE "$unrestricted")
  purchase 'UA-006 revoked entitlement' travel-orchestrator user-a 100 DENY
  agent_write OPERATION_DELETE "$fixtures" >/dev/null
  created=no
  trap - EXIT
  printf 'PASS: user and contextual authorization; synthetic relationships removed\n'
}

# Subshell preserves local variables for EXIT cleanup on failures.
if [[ ${BASH_SOURCE[0]} == "$0" ]]; then ( user_main "$@" ); fi
