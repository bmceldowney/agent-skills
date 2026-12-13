#!/bin/sh
# One-time setup for the orchestrate-slices-cloudroom workflow in the current GitHub repo:
# creates the labels the frontier and tracker use, and a starter CODING_STANDARDS.md.
# Safe to re-run. Usage: setup-repo.sh
set -eu
label() { gh label create "$1" --color "$2" --description "$3" 2>/dev/null && echo "label: $1" || true; }
label ready-for-agent 0e8a16 "Fully specified; an agent can pick it up"
label ready-for-human fbca04 "Needs a human decision or action first"
label wayfinder:map 5319e7 "The project map: destination, decisions, fog"
for t in research prototype grilling task; do label "wayfinder:$t" c5def5 "Wayfinder ticket: $t"; done

if [ ! -f CODING_STANDARDS.md ]; then
  cat > CODING_STANDARDS.md <<'MD'
# Coding standards

Judgement calls only. Mechanical rules (formatting, comment syntax, unused code) belong in lint and format checks, not here.

- **Keep what users see.** Preserve existing visible behaviour unless the ticket changes it.
- **One source of truth per shape.** Reuse an existing type, constant or helper before defining a new one.
- **Test at the seam you change.** A changed route, store or builder gets a test at that seam, not only at the layer below.
MD
  echo "wrote CODING_STANDARDS.md"
fi
echo "Next: add the Workflow section to AGENTS.md (see the skill's 'Setting up a new repo')."
