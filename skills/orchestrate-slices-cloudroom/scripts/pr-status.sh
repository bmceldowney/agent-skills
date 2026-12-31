#!/bin/sh
# One lookup for a PR: state, full head commit, every check, and the Codex review with its
# findings (codex-review.sh). Exits 0 whatever the checks say; running or failed checks are
# part of the answer, not an error of the lookup.
# Usage: pr-status.sh <pr>
set -eu
[ $# -eq 1 ] || { echo "usage: $0 <pr>" >&2; exit 2; }
gh pr view "$1" --json state,mergeStateStatus,headRefOid,statusCheckRollup --jq '
  "pr: \(.state) \(.mergeStateStatus)", "head: \(.headRefOid)",
  ([.statusCheckRollup[] | select(.conclusion != "SKIPPED")] | if length == 0 then "checks: none yet" else .[]
    | "check: \(.name // .context): \(if (.conclusion // "") != "" then .conclusion else (.status // .state) end)" end)'
sh "$(dirname "$0")/codex-review.sh" "$1"
