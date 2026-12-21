#!/bin/sh
# Checks the local model behind Pi is reachable from this machine. Exits 0 when it is,
# 1 with the reason when it is not; the orchestrator then hands dev slices to Claude.
# The URL comes from PI_LOCAL_URL or baseUrl in ~/.pi/agent/strata-provider.json.
# Usage: pi-check.sh
set -eu
node -e '
  const fs = require("fs"), path = require("path"), os = require("os");
  let url = process.env.PI_LOCAL_URL;
  if (!url) {
    try { url = JSON.parse(fs.readFileSync(path.join(os.homedir(), ".pi/agent/strata-provider.json"), "utf8")).baseUrl; } catch {}
  }
  if (!url) { console.log("pi: no local model configured on this machine"); process.exit(1); }
  fetch(url.replace(/\/$/, "") + "/models", { signal: AbortSignal.timeout(5000) })
    .then((r) => { if (!r.ok) throw new Error("HTTP " + r.status); console.log("pi: local model up at " + url); })
    .catch((e) => { console.log("pi: local model at " + url + " unreachable (" + (e.cause?.code ?? e.message) + ")"); process.exit(1); });
'
