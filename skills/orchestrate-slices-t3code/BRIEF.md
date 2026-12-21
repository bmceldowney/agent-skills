# Slice brief template

Post as a comment on the ticket. Fill every section; the child reads only this comment, the ticket, and what it links.

```md
### Slice brief: <dev|ui>

Work in the current checkout on its current branch; commit there. Do not push, open a PR, or switch branches — the orchestrator does.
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
- Stop any dev or preview server you started (by PID) before reporting.
- Commit as `<message> (#<n>)`.
- If your context runs low, commit what you have and report where you stopped.
- Report: files changed, <for dev: shapes the ui slice needs>, <for ui: a screenshot path outside the repo>, anything unsure.
```

## Rules that earned their place

- Name the leading decisions in the brief; a child that guesses picks differently each run.
- A dev brief asks for the contract the ui slice needs; a ui brief pastes it.
- For a browser or device API (speech, camera, clipboard, geolocation…), the brief lists each platform's known quirks with a source, and the test fake reproduces them. A fake that only models the happy path agrees with a wrong spec. Example: mobile speech recognition often leaves words interim until the session ends, so a fake that always finalises hid a "stop erases the text" bug.
- Browser journeys wait for each navigation to settle (drawer hidden, focus moved, URL changed) before the next action or assertion.
- Every changed seam gets a test at that seam.
