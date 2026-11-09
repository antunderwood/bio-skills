---
name: bio-tickets
description: Break a bio:spec issue into tracer-bullet tickets (thin end-to-end vertical slices) published to the tracker with explicit blocking edges. Adapted from Pocock's to-tickets.
disable-model-invocation: true
---

# bio-tickets

Run this skill only when the user asks for it by name.

## Principles

- **Ticket 1 is the tracer bullet** (for a port, ticket 1 is the characterisation harness and the tracer is ticket 2): the thinnest path from real input format to real output format, on the tiny fixture, with the feedback-loop command wired into CI. Everything else deepens it. For the Maintenance workflow the tracer is the characterisation harness: current outputs frozen on fixtures, with tool and data versions recorded, before any change.
- **Vertical, not horizontal.** "Count reads per gene on the fixture, end to end" is a slice. "Write the BAM parser" is a layer and is not a ticket.
- **Each ticket names its oracle** and the test that will go red first.
- **Each ticket fits one agent session**: a reviewer can read the diff in 15 minutes.
- **Scientific decisions are tickets of their own** when unresolved (`bio:needs-human`), and block the slices that depend on them.

- **Define the final output schema in ticket 1**, or mark transitional columns, so later tickets do not rewrite earlier tests.
- **Files tracker:** write tickets as `docs/issues/NN-slug.md` with header lines `Part of:`, `Blocked by:` and `Labels:`, and treat "closed" as merged to main. Work pulled forward from a later ticket is recorded in the ticket, not only in the commit.

## Steps

1. Read the spec issue (tracker verb `read an issue`, `bio-setup/references/trackers.md`), linked ADRs, and GLOSSARY.md.
2. Draft the ticket list in chat as a table: number, title, slice description, oracle, blocked by.
3. Typical shapes by project type (adapt, do not copy blindly):
   - python-package: tracer (CLI reads fixture, writes output) → core algorithm on hand fixture → property tests for invariants → edge formats (gz, CRAM, empty input) → performance on realistic size → packaging.
   - rust-tool (port): characterisation harness against reference tool → tracer → feature parity slices, one per behaviour → deliberate divergences (each with an ADR) → benchmarks.
   - nextflow-pipeline: test profile + sample sheet + one module end to end → one ticket per added stage, each extending the test profile → resume and failure handling → full-size run on real infrastructure (human).
   - r-package: as python-package, with Bioconductor class round-trips (import, `seqinfo` set, export) as an early slice and a vignette ticket last.
   - snakemake-pipeline: `.test` config + schemas + one rule end to end → one ticket per added rule, each extending `.test` → execution profiles → full-size run (human).
   - maintenance (existing code, any stack): characterisation harness and `bio-module-design` survey → one ticket per behaviour change, each with a test pinning the new behaviour and an ADR if numeric output changes → changelog and `bio-repro` check. A small fix (one file, no output-format change, under about 30 changed lines) skips the spec: `/bio-grill` goes straight to `/bio-tickets` with one ticket. The `bio-module-design` survey is recorded in the scoping note, and CI wiring for the harness may be deferred to the PR.
   - analysis and reproduction: not ticketed by default; use `/bio-explore`. Ticket only the formalisation work.
   - figures: one ticket per figure, plus one for shared style.
   - other language or engine: tracer (the entry point reads a fixture and writes output) → core logic on a hand fixture → invariants or property tests → edge inputs → performance on realistic size → distribution, following `bio-setup/references/stack-contract.md`.
4. Ask for approval, then create the tickets in dependency order (tracker verbs `create an issue` and `link parent and blockers`) with the `bio:ticket` label and `Part of:` and `Blocked by:` references (use the tracker's own issue numbers, which are not the ticket numbers in your table: the spec is usually #1). Label tickets without open blockers `bio:ready-for-agent`.
5. Post a checklist comment on the spec issue linking all tickets.
