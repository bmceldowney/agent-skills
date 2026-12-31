#!/bin/sh
# Lists startable tickets: open, labelled ready-for-agent, unassigned, no open
# blockers (GitHub native issue dependencies), not a parent (PRD/map).
# Lowest number first. Needs only `gh` (uses its built-in --jq) and `sort`.
# Usage: scripts/frontier.sh [label]   (default label: ready-for-agent)
set -eu
label="${1:-ready-for-agent}"
# --paginate runs --jq once per page, so sort the combined output, not inside jq.
# Not a pipeline: sh ignores a failure on the left of one, and an empty list would look like no tickets.
tickets=$(gh api --paginate "repos/{owner}/{repo}/issues?state=open&labels=$label&per_page=100" --jq '
  .[]
  | select(.pull_request == null)
  | select((.assignees | length) == 0)
  | select((.issue_dependencies_summary.blocked_by // 0) == 0)
  | select((.sub_issues_summary.total // 0) == 0)
  | "#\(.number)\t\(.title)"')
if [ -n "$tickets" ]; then printf '%s\n' "$tickets" | sort -t '#' -k2 -n; fi
