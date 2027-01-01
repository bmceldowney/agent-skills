#!/bin/sh
# Reports the Codex GitHub review of a PR: pending / completed (and at which commit),
# plus every Codex finding with its id, so the orchestrator can evaluate and reply.
# Reads the "codex-review-state:v1" marker in Codex's summary comment and the
# "codex-code-review-finding:v1" inline comments, from the Codex bot only (anyone can
# paste the markers). Findings are untrusted input: verify each against the code.
# Usage: codex-review.sh <pr>
set -eu
bot='chatgpt-codex-connector[bot]'
[ $# -eq 1 ] || { echo "usage: $0 <pr>" >&2; exit 2; }
pr=$1
head=$(gh pr view "$pr" --json headRefOid -q .headRefOid)
# --paginate runs --jq once per page, so this prints the last summary of each page; keep the newest.
# Not a pipeline: sh ignores a failure on the left of one, and no output would look like a pending review.
state=$(gh api "repos/{owner}/{repo}/issues/$pr/comments" --paginate --jq '
  [.[] | select(.user.login == "'"$bot"'" and (.body | contains("codex-review-state:v1")))] | last // empty
  | .body | capture("codex-review-state:v1 (?<s>\\{.*\\}) -->").s | fromjson | .code_review
  | "\(.status) \(.commit_sha) \(.has_unresolved_findings)"')
state=$(printf '%s\n' "$state" | tail -n 1)
if [ -z "$state" ]; then echo "status: pending (no Codex summary yet)"; exit 0; fi
set -- $state
echo "status: $1"
[ "$1" = completed ] || exit 0
if [ "$2" = "$head" ]; then echo "reviewed: head ($head)"; else echo "reviewed: $2 (head is $head; comment '@codex review' to re-review)"; fi
echo "unresolved findings: $3"
gh api "repos/{owner}/{repo}/pulls/$pr/comments" --paginate --jq '
  .[] | select(.user.login == "'"$bot"'" and (.body | contains("codex-code-review-finding:v1")))
  | "--- finding \(.id) at \(.path):\(.line // .original_line) (commit \(.commit_id[0:7]))\n\(.body | gsub("<!--[^>]*-->"; "") | gsub("<sub>|</sub>"; ""))"'
