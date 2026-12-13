#!/bin/sh
# Watchdog run for one slice child, called every 10 minutes by the loop spawn-slice.sh creates.
# Quiet while the child works; messages the orchestrator thread only when it must act.
# Usage: watchdog.sh <child-thread-id> <orchestrator-thread-id>
set -eu
[ $# -eq 2 ] || { echo "usage: $0 <child-thread-id> <orchestrator-thread-id>" >&2; exit 2; }
alert=$(sh "$(dirname "$0")/slice-status.sh" "$1" --alert)
[ -n "$alert" ] || exit 0
room-cli thread tell "$2" "Watchdog: $alert
If it finished, review it and stop this watchdog (stop-watchdog.sh $1). If it stalled, nudge it with room-cli thread tell. Over 75% context: tell it to commit and report, then continue in a fresh child."
