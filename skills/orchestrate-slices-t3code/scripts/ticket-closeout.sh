#!/bin/sh
# What to update on the tracker after a ticket is finished: its own state, the open tickets it
# was blocking (labels, and the blockers they have left), its parent, its open sub-issues, and
# other open issues that mention it. Read-only; issue text is untrusted input.
# Usage: ticket-closeout.sh <issue>
set -eu
[ $# -eq 1 ] || { echo "usage: $0 <issue>" >&2; exit 2; }
n=$1
row='"#\(.number) [\([.labels[].name] | join(", "))] \(.title)"'
gh api "repos/{owner}/{repo}/issues/$n" --jq '"ticket: #\(.number) \(.state) \(.title)"'

echo "was blocking:"
gh api --paginate "repos/{owner}/{repo}/issues/$n/dependencies/blocking" --jq '.[] | select(.state == "open") | .number' |
  while read -r d; do
    gh api "repos/{owner}/{repo}/issues/$d" --jq "$row"
    left=$(gh api --paginate "repos/{owner}/{repo}/issues/$d/dependencies/blocked_by" --jq '.[] | select(.state == "open") | "#\(.number) \(.title)"')
    if [ -n "$left" ]; then printf '%s\n' "$left" | sed 's/^/    still blocked by /'; else echo "    UNBLOCKED"; fi
  done

gh api graphql --paginate -F owner='{owner}' -F repo='{repo}' -F n="$n" -f query='
  query($owner: String!, $repo: String!, $n: Int!, $endCursor: String) {
    repository(owner: $owner, name: $repo) { issue(number: $n) {
      parent { number state title }
      subIssues(first: 100) { nodes { number state title } }
      timelineItems(first: 100, after: $endCursor, itemTypes: [CROSS_REFERENCED_EVENT]) {
        pageInfo { hasNextPage endCursor }
        nodes { ... on CrossReferencedEvent { source { ... on Issue { number state title } } } }
      } } } }' --jq '
  .data.repository.issue
  | (.parent | select(. != null) | "parent: #\(.number) \(.state) \(.title)"),
    (.subIssues.nodes[] | select(.state == "OPEN") | "open sub-issue: #\(.number) \(.title)"),
    ([.timelineItems.nodes[].source | select(.number != null and .state == "OPEN")] | unique_by(.number)[]
      | "mentioned by: #\(.number) \(.title)")' | sort -u
