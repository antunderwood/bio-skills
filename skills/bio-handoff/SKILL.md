---
name: bio-handoff
description: Compact the current session into a handoff note so a fresh agent session or a colleague can continue. Use when the context is filling up or work pauses.
disable-model-invocation: true
---

# bio-handoff

Run this skill only when the user asks for it by name.

Write `docs/handoff/YYYY-MM-DD-<slug>.md` (or a comment on the relevant tracker issue if the user prefers) with:

1. **Goal** in one sentence and links to spec, tickets, ADRs.
2. **State:** what is done (commits, PRs), what is in progress (branch, failing test name), what is next.
3. **Decisions made this session** and whether they are in ADRs yet.
4. **Facts discovered** about data or tools (versions, conventions, quirks), already respecting `bio-data-policy`.
5. **Traps:** things that looked right but were not; commands that are slow; flaky tests.
6. **Exact command** to run the feedback loop and see the current state.

Keep it under 60 lines. Write for a reader with no access to this conversation. Do not include data records or identifiers.
