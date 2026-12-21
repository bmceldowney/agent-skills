#!/bin/sh
# Lists node processes (dev servers, vite, wrangler, Playwright webServer) still running
# from a checkout, so a slice child's leftovers don't hold ports for the next run.
# Usage: stray-servers.sh [path]   (default: the current repo root)
set -eu
path=${1:-$(git rev-parse --show-toplevel)}
path=$(printf '%s' "$path" | sed 's#\\#/#g')
if command -v powershell.exe >/dev/null 2>&1; then
  # Git Bash paths (/c/...) to Windows form (C:/...) to match command lines.
  case $path in /[a-zA-Z]/*) path=$(printf '%s' "$path" | sed 's#^/\(.\)/#\1:/#') ;; esac
  pids=$(powershell.exe -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='node.exe'\" | Where-Object { (\$_.CommandLine -replace '\\\\','/') -like '*$path*' } | ForEach-Object { \"\$(\$_.ProcessId) \$(\$_.CommandLine)\" }" 2>/dev/null | tr -d '\r')
else
  pids=$(ps -eo pid=,args= | grep -F "$path" | grep -E 'node|vite|wrangler' | grep -v grep || true)
fi
if [ -n "$pids" ]; then printf '%s\n' "$pids"; else echo "none"; fi
