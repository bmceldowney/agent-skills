# agent-skills

Personal agent skills.

| Skill | What it does |
| --- | --- |
| [orchestrate-slices-cloudroom](skills/orchestrate-slices-cloudroom/SKILL.md) | Pick the next GitHub ticket, split it into dev/ui slices, delegate them to Cloudroom Pi/Codex child threads (Claude Sonnet/Haiku when the local Pi model is down) with watchdogs, review, ship one PR, and act on the Codex PR review. |

## Install

```sh
npx skills add bmceldowney/agent-skills
```

Check the `skills-lock.json` diff afterwards: the `skills` CLI may rewrite the whole lockfile (new format, other skills' hashes blanked). If it does, restore the file and add only the new entry. Add `-a qwen-code` (or other agents) to install mirrors beyond the last-selected agents.

Then, in a new repo, run `sh .agents/skills/orchestrate-slices-cloudroom/scripts/setup-repo.sh` and add the Workflow section the skill describes to `AGENTS.md`.

Requires: `gh` 2.94+ (native issue dependencies), `room-cli` (Cloudroom), Node, and a POSIX shell (Git Bash on Windows).
