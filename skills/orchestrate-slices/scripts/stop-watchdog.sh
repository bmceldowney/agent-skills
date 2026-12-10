#!/bin/sh
# Deletes the pending watchdog wake(s) for a slice child, e.g. once it reports done.
# Usage: stop-watchdog.sh <child-thread-id>
set -eu
[ $# -eq 1 ] || { echo "usage: $0 <child-thread-id>" >&2; exit 2; }
: "${ROOM_PROJECT_ID:?run this from a Cloudroom thread}"
ids=$(room-cli loop list --project "$ROOM_PROJECT_ID" --active --json | node -e '
  let s = ""; process.stdin.on("data", (d) => (s += d)).on("end", () => {
    for (const l of JSON.parse(s)) {
      if ((l.execution?.prompt ?? "").includes("Watchdog for slice child " + process.argv[1] + " ")) console.log(l.id);
    }
  });' "$1")
[ -n "$ids" ] || { echo "no pending watchdog for $1"; exit 0; }
for id in $ids; do room-cli loop delete "$id" --project "$ROOM_PROJECT_ID" --yes; done
