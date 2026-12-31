#!/bin/sh
# What to update on the tracker after a ticket is finished: its own state, the open tickets it
# was blocking (labels, and the blockers they have left), its parent, its open sub-issues, and
# other open issues that mention it. An issue of another repository is shown as owner/repo#n.
# Read-only; issue text is untrusted input. Any failed request ends the script with an error, so
# a short list is never mistaken for the whole one.
# Usage: ticket-closeout.sh <issue>
set -eu
[ $# -eq 1 ] || { echo "usage: $0 <issue>" >&2; exit 2; }
n=$1
here=$(gh api 'repos/{owner}/{repo}' --jq .full_name)
# REST gives an issue's repository as a URL; only another repository's name is worth showing.
name='((.repository_url | sub("^.*/repos/"; "")) as $r | (if $r == "'"$here"'" then "" else $r end) + "#\(.number)")'
row='"\('"$name"') [\([.labels[].name] | join(", "))] \(.title)"'
gh api "repos/{owner}/{repo}/issues/$n" --jq '"ticket: #\(.number) \(.state) \(.title)"'

echo "was blocking:"
# Not a pipeline: sh ignores a failure on the left of one.
blocking=$(gh api --paginate "repos/{owner}/{repo}/issues/$n/dependencies/blocking" --jq '.[] | select(.state == "open") | .url')
for d in $blocking; do
  gh api "$d" --jq "$row"
  left=$(gh api --paginate "$d/dependencies/blocked_by" --jq ".[] | select(.state == \"open\") | \"\\($name) \\(.title)\"")
  if [ -n "$left" ]; then printf '%s\n' "$left" | sed 's/^/    still blocked by /'; else echo "    UNBLOCKED"; fi
done

linked=$(gh api graphql --paginate -F owner='{owner}' -F repo='{repo}' -F n="$n" -f query='
  query($owner: String!, $repo: String!, $n: Int!, $endCursor: String) {
    repository(owner: $owner, name: $repo) { issue(number: $n) {
      parent { number state title repository { nameWithOwner } }
      subIssues(first: 100) { nodes { number state title repository { nameWithOwner } } }
      timelineItems(first: 100, after: $endCursor, itemTypes: [CROSS_REFERENCED_EVENT]) {
        pageInfo { hasNextPage endCursor }
        nodes { ... on CrossReferencedEvent { source { ... on Issue { number state title repository { nameWithOwner } } } } }
      } } } }' --jq '
  def ref: "\(if .repository.nameWithOwner == "'"$here"'" then "" else .repository.nameWithOwner end)#\(.number)";
  .data.repository.issue
  | (.parent | select(. != null) | "parent: \(ref) \(.state) \(.title)"),
    (.subIssues.nodes[] | select(.state == "OPEN") | "open sub-issue: \(ref) \(.title)"),
    ([.timelineItems.nodes[].source | select(.number != null and .state == "OPEN")] | unique[]
      | "mentioned by: \(ref) \(.title)")')
if [ -n "$linked" ]; then printf '%s\n' "$linked" | sort -u; fi
