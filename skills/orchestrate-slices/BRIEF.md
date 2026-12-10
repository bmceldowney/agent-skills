# Slice brief template

Post as a comment on the ticket. Fill every section; the child reads only this comment, the ticket, and what it links.

```md
### Slice brief: <dev|ui>

Work on your worktree's current branch; commit there. Do not push or open a PR — the orchestrator does.
<For a later slice:> The <dev> slice is done on this branch (commit <sha>); build on it.
<Off-limits:> Do not touch <paths owned by the other slice>.

**Goal:** <one sentence>. Read this issue, <PRD/ADRs/glossary>, and `CODING_STANDARDS.md`.

**Decisions (already made):**
- <every choice the child would otherwise guess: names, ordering, validation, edge cases>

**Build, test-first, at each seam:**
1. <seam>: <what changes> — tests in <file>.
2. ...

**Data / contracts:** <for ui slices: the exact shapes, field names, query params, form fields from the dev slice>

**Setup:** install dependencies if the worktree has none (e.g. `npm ci`).

**Done when:** <exact check commands> all green.
- Commit as `<message> (#<n>)`.
- Report: files changed, <for dev: shapes the ui slice needs>, <for ui: a screenshot path outside the repo>, anything unsure.
```

## Rules that earned their place

- Name the leading decisions in the brief; a child that guesses picks differently each run.
- A dev brief asks for the contract the ui slice needs; a ui brief pastes it.
- Browser journeys wait for each navigation to settle (drawer hidden, focus moved, URL changed) before the next action or assertion.
- Every changed seam gets a test at that seam.
