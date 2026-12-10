# agent-skills

Personal agent skills.

| Skill | What it does |
| --- | --- |
| [orchestrate-slices](skills/orchestrate-slices/SKILL.md) | Pick the next GitHub ticket, split it into dev/ui slices, delegate them to Cloudroom Pi/Codex child threads with watchdogs, review, ship one PR, and act on the Codex PR review. |

## Install

```sh
npx skills add bmceldowney/agent-skills
```

Then, in a new repo, run `sh .agents/skills/orchestrate-slices/scripts/setup-repo.sh` and add the Workflow section the skill describes to `AGENTS.md`.

Requires: `gh` 2.94+ (native issue dependencies), `room-cli` (Cloudroom), Node, and a POSIX shell (Git Bash on Windows).
