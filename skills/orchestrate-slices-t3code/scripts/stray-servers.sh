#!/bin/sh
# Lists node processes (dev servers, vite, wrangler, Playwright webServer) still running
# from a checkout, so a slice child's leftovers don't hold ports for the next run.
# Matches the command line, and on Linux/macOS the working directory too. Windows exposes no
# other process's cwd, so there a server started as `node server.js` (relative entry) is missed.
# Usage: stray-servers.sh [path]   (default: the current repo root)
set -eu
path=${1:-$(git rev-parse --show-toplevel)}
path=$(printf '%s' "$path" | sed 's#\\#/#g')
# Decide by OS, not by powershell.exe on PATH: WSL can run it but its servers are Linux processes.
case $(uname -s) in MINGW*|MSYS*|CYGWIN*) windows=1 ;; *) windows= ;; esac
if [ -n "$windows" ]; then
  # Git Bash paths (/c/...) to Windows form (C:/...) to match command lines.
  case $path in /[a-zA-Z]/*) path=$(printf '%s' "$path" | sed 's#^/\(.\)/#\1:/#') ;; esac
  pids=$(powershell.exe -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='node.exe'\" | Where-Object { (\$_.CommandLine -replace '\\\\','/') -like '*$path*' } | ForEach-Object { \"\$(\$_.ProcessId) \$(\$_.CommandLine)\" }" 2>/dev/null | tr -d '\r')
else
  # Match on the command line or the working directory: `node server.js` started in the
  # checkout has a relative entry point, so only its cwd ties it to the checkout.
  path=${path%/}
  pids=$(ps -eo pid=,args= 2>/dev/null | grep -E 'node|vite|wrangler' | grep -v grep | while read -r pid args; do
    cwd=$(readlink "/proc/$pid/cwd" 2>/dev/null || lsof -a -p "$pid" -d cwd -Fn 2>/dev/null | sed -n 's/^n//p' || true)
    case "$args" in *"$path"*) echo "$pid $args"; continue ;; esac
    case "$cwd" in "$path"|"$path"/*) echo "$pid $args (cwd $cwd)" ;; esac
  done || true)
fi
if [ -n "$pids" ]; then printf '%s\n' "$pids"; else echo "none"; fi
