#!/bin/sh
# One-line status for a slice child: state, context, idle time, worktree, branch, PR, stray dev servers.
# Usage: slice-status.sh <child-thread-id> [--alert]
#   --alert prints only when the orchestrator must act (archived, idle 10+ min, context over 75%),
#   and nothing otherwise; the watchdog loop uses it so quiet runs never wake the orchestrator.
set -eu
[ $# -ge 1 ] || { echo "usage: $0 <child-thread-id> [--alert]" >&2; exit 2; }
child=$1 alert=${2:-}

json=$(room-cli thread show "$child" --json)
ctx=$(room-cli thread context "$child" 2>/dev/null | sed -n 's/.*context: *\([0-9,]*\) *\/ *\([0-9,]*\).*/\1 \2/p' | tr -d , | head -n 1)

line=$(printf '%s' "$json" | node -e '
  let s = ""; process.stdin.on("data", (d) => (s += d)).on("end", () => {
    const j = JSON.parse(s), t = j.thread, e = j.environment ?? {};
    const [used, max] = (process.argv[1] || "0 0").split(" ").map(Number);
    const pct = max ? Math.round((100 * used) / max) : -1;
    const idle = Math.round((Date.now() - (t.lastActivityAt ?? t.updatedAt)) / 60000);
    const state = t.archivedAt ? "archived" : t.status;
    const reasons = [];
    if (t.archivedAt) reasons.push("archived");
    else if (state !== "active" && idle >= 10) reasons.push("idle " + idle + "m");
    if (pct > 75) reasons.push("context " + pct + "%");
    console.log([reasons.join(",") || "-", state, "ctx=" + pct + "%", "idle=" + idle + "m",
      "branch=" + (e.branchName ?? "?"), "path=" + (e.path ?? "?").replace(/\\/g, "/")].join("\t"));
  });' "${ctx:-}")

reasons=${line%%	*}
rest=${line#*	}
branch=$(printf '%s' "$rest" | sed -n 's/.*branch=\([^	]*\).*/\1/p')
path=$(printf '%s' "$rest" | sed -n 's/.*path=\(.*\)$/\1/p')

if [ "$alert" = --alert ]; then
  # Idle with a stale purpose is ambiguous; let the orchestrator judge. Quiet otherwise.
  [ "$reasons" = - ] && exit 0
  echo "Slice child $child needs attention: $reasons. $rest"
  exit 0
fi

pr=$(gh pr list --head "$branch" --state all --json number,state -q '.[0] // empty | "#\(.number) \(.state)"' 2>/dev/null || true)
# Dev servers the child left running in its worktree (vite, wrangler, playwright webServer).
servers=""
if command -v powershell.exe >/dev/null 2>&1; then
  servers=$(powershell.exe -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='node.exe'\" | Where-Object { (\$_.CommandLine -replace '\\\\','/') -like '*$path*' } | ForEach-Object { \$_.ProcessId }" 2>/dev/null | tr -d '\r' | tr '\n' ' ')
else
  servers=$(ps -eo pid=,args= | grep -F "$path" | grep -E 'node|vite|wrangler' | grep -v grep | awk '{print $1}' | tr '\n' ' ')
fi
echo "$child	$rest	pr=${pr:-none}	node-pids=${servers:-none}"
[ "$reasons" = - ] || echo "attention: $reasons"
