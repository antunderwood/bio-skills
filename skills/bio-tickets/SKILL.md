---
name: bio-tickets
description: Break a bio:spec issue into tickets, each a thin end-to-end piece of work, published to the tracker with explicit blocking links. The first ticket is a thin end-to-end first version. Adapted from Pocock's to-tickets.
disable-model-invocation: true
---

# bio-tickets

**You type this:** `/bio-tickets`. The agent never starts it by itself.

## Principles

- **Ticket 1 is the thin end-to-end first version**: real input format in, real output format out, on the tiny test input file. Add its fast check to the automatic checks. Every later ticket deepens it.
- **Port or Maintenance:** ticket 1 instead records current outputs on test input files (a characterisation test, with tool and data versions), before any change. The first version is then ticket 2.
- **Thin end-to-end pieces, not layers.** "Count reads per gene on the test input file, end to end" is a ticket. "Write the BAM parser" is a layer and is not.
- **Each ticket names its independent check** (how expected values are established) and the test that will fail first.
- **Independent tickets touch different files**, so `/bio-implement all ready` can run them in parallel. Name the files each ticket changes; when two must share a file, make one block the other.
- **Each ticket fits one agent session**: a reviewer can read the changed lines in 15 minutes.
- **Scientific decisions are tickets of their own** when unresolved (`bio:needs-human`), and block the pieces that depend on them.
- **Define the final output schema in ticket 1**, or mark transitional columns, so later tickets do not rewrite earlier tests.
- **Small fix** (one file, no output-format change, under about 30 changed lines): skip the spec; `/bio-scope` goes straight to `/bio-tickets` with exactly one ticket, which first records current output and then makes the fix.
- **Stop at the smallest version.** Ticket only what the spec's outcome needs. Hardening, packaging, documentation, extra formats and real-data runs are not tickets unless the spec asks for them; list them in one comment on the spec issue as "Later, not ticketed". Fewer tickets is better.
- **Stay in scope.** When the request says "change nothing else", other defects found on the way go in the scoping note or the pull request as suggested follow-ups, not into tickets, unless the human asks.
- **Files tracker:** write tickets as `docs/issues/NN-slug.md` with header lines `Part of:`, `Blocked by:` and `Labels:`, and treat "closed" as merged to main. Work pulled forward from a later ticket is recorded in the ticket, not only in the commit.

## Steps

1. Ask now, through the question tool, any spec open question still blocking ticket 1 (never leave it as a typed note); then read the spec issue (tracker command `read an issue`, `bio-setup/references/trackers.md`), linked decision records, and GLOSSARY.md.
2. Draft the ticket list in chat as a table: number, title, description, independent check, files touched, blocked by.
3. Shape the list for the project type from `references/ticket-shapes.md` (read only your type's line). Analysis and reproduction are not ticketed by default: use `/bio-explore` and ticket only formalisation work.
4. Ask for approval once (it covers creating and, with the `files` tracker, committing them), then create the tickets in dependency order (tracker commands `create an issue` and `link parent and blockers`) with the `bio:ticket` label and `Part of:` and `Blocked by:` references (use the tracker's own issue numbers, which are not the ticket numbers in your table: the spec is usually #1). Label tickets without open blockers `bio:ready-for-agent`.
5. Post a checklist comment on the spec issue linking all tickets.
6. **Finish with the next action.** If the first ticket is `bio:needs-human`, ask its decision(s) now as chips; if a tool the tickets need is not installed, ask whether to install it, skip it or park the ticket. Then end with one line, "Next: ..." (usually `/bio-implement`, or `/bio-implement all ready` when several tickets are ready). Say that tickets whose blockers are still open are labelled `bio:ready-for-agent` automatically when `/bio-implement` finishes their blockers; do not leave it as the user's job.
