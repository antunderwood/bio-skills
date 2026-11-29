---
name: bio-handoff
description: Compact the current session into a handoff note so a fresh agent session or a colleague can continue. Use when the context is filling up or work pauses.
disable-model-invocation: true
---

# bio-handoff

**You type this:** `/bio-handoff`. The agent never starts it by itself.

Write `docs/handoff/YYYY-MM-DD-<slug>.md` (or a comment on the relevant tracker issue if the user prefers) with:

1. **Goal** in one sentence and links to spec, tickets, decision records.
2. **State:** what is done (commits, PRs), what is in progress (branch, failing test name), what is next.
3. **Decisions made this session** and whether they are in decision records yet.
4. **Facts discovered** about data or tools (versions, conventions, quirks), already respecting `bio-data-policy`.
5. **Traps:** things that looked right but were not; commands that are slow; flaky tests.
6. **Exact command** to run the fast end-to-end check and see the current state.

Keep it under 60 lines. Write for a reader with no access to this conversation. Do not include data records or identifiers.
- Write for a bioinformatician, not a software engineer: plain words, no jargon such as "oracle" or "fixture" (word list in `bio-tdd`).
