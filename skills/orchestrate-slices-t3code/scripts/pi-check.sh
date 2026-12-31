#!/bin/sh
# Checks the local model behind Pi is reachable from this machine, and prints which model is
# loaded. Exits 0 when it is reachable,
# 1 with the reason when it is not; the orchestrator then hands dev slices to Claude.
# The URL comes from, in order: PI_LOCAL_URL; baseUrl in ~/.pi/agent/strata-provider.json;
# the first model baseUrl in ~/.pi/agent/models-store.json (the "strata" provider first).
# Usage: pi-check.sh
set -eu
node -e '
  const fs = require("fs"), path = require("path"), os = require("os");
  const agentDir = path.join(os.homedir(), ".pi/agent");
  const readJson = (name) => { try { return JSON.parse(fs.readFileSync(path.join(agentDir, name), "utf8")); } catch { return null; } };
  let url = process.env.PI_LOCAL_URL;
  if (!url) url = readJson("strata-provider.json")?.baseUrl;
  if (!url) {
    const store = readJson("models-store.json") ?? {};
    const providers = [store.strata, ...Object.entries(store).filter(([k]) => k !== "strata").map(([, v]) => v)];
    for (const p of providers) {
      url = (p?.models ?? []).map((m) => m?.baseUrl).find((u) => typeof u === "string" && u);
      if (url) break;
    }
  }
  if (!url) { console.log("pi: no local model configured on this machine"); process.exit(1); }
  fetch(url.replace(/\/$/, "") + "/models", { signal: AbortSignal.timeout(5000) })
    .then(async (r) => {
      if (!r.ok) throw new Error("HTTP " + r.status);
      // llama-server lists every model it knows; `status` says which one is loaded.
      const models = (await r.json().catch(() => null))?.data ?? [];
      const loaded = models.filter((m) => !m?.status || m.status.value === "loaded").map((m) => m?.id).filter(Boolean);
      console.log("pi: local model up at " + url + ", loaded: " + (loaded.join(", ") || "unknown"));
    })
    .catch((e) => { console.log("pi: local model at " + url + " unreachable (" + (e.cause?.code ?? e.message) + ")"); process.exit(1); });
'
