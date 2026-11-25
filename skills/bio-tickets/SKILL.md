---
name: bio-tickets
description: Break a bio:spec issue into tickets, each a thin end-to-end piece of work, published to the tracker with explicit blocking links. The first ticket is a thin end-to-end first version. Adapted from Pocock's to-tickets.
disable-model-invocation: true
---

# bio-tickets

**You type this:** `/bio-tickets`. The agent never starts it by itself.

## Principles

- **Ticket 1 is the thin end-to-end first version**: the thinnest path from real input format to real output format, on the tiny test input file, with the feedback-loop command wired into CI (automated test runs). Everything else deepens it. For a port or Maintenance of existing code, ticket 1 is instead the characterisation script (a test that freezes current outputs on test input files, with tool and data versions recorded, before any change), and the first version is ticket 2.
- **Thin end-to-end pieces, not layers.** "Count reads per gene on the test input file, end to end" is a ticket. "Write the BAM parser" is a layer and is not.
- **Each ticket names its independent check** (how expected values are established) and the test that will fail first.
- **Each ticket fits one agent session**: a reviewer can read the diff in 15 minutes.
- **Scientific decisions are tickets of their own** when unresolved (`bio:needs-human`), and block the pieces that depend on them.
- **Define the final output schema in ticket 1**, or mark transitional columns, so later tickets do not rewrite earlier tests.
- **Small fix** (one file, no output-format change, under about 30 changed lines): skip the spec; `/bio-scope` goes straight to `/bio-tickets` with one ticket.
- **Files tracker:** write tickets as `docs/issues/NN-slug.md` with header lines `Part of:`, `Blocked by:` and `Labels:`, and treat "closed" as merged to main. Work pulled forward from a later ticket is recorded in the ticket, not only in the commit.

## Steps

1. Read the spec issue (tracker command `read an issue`, `bio-setup/references/trackers.md`), linked decision records, and GLOSSARY.md.
2. Draft the ticket list in chat as a table: number, title, description, independent check, blocked by.
3. Typical shapes by project type (adapt, do not copy blindly):
   - python-package or r-package: first version (CLI reads test input file, writes output) → core algorithm on a hand-written test input file → tests of rules that must always hold → edge formats (gz, CRAM, empty input) → performance on realistic size → packaging. For R, add Bioconductor class round-trips (import, `seqinfo` set, export) as an early ticket and a vignette ticket last.
   - rust-tool (port): characterisation script against the reference tool → first version → one ticket per behaviour for parity → deliberate divergences (each with a decision record) → benchmarks.
   - nextflow-pipeline or snakemake-pipeline: test profile (Snakemake: `.test` config + schemas) + sample sheet + one step end to end → one ticket per added stage, each extending the test profile → resume and failure handling or execution profiles → full-size run on real infrastructure (human).
   - maintenance (existing code, any stack): characterisation script and `bio-module-design` survey (recorded in the scoping note; CI wiring may be deferred to the PR) → one ticket per behaviour change, each with a test pinning the new behaviour and a decision record if numeric output changes → changelog and `bio-repro` check.
   - analysis and reproduction: not ticketed by default; use `/bio-explore`. Ticket only the formalisation work.
   - figures: one ticket per figure, plus one for shared style.
   - other language or engine: first version → core logic on a hand-written test input file → rules that must always hold → edge inputs → performance on realistic size → distribution, following `bio-setup/references/stack-contract.md`.
4. Ask for approval, then create the tickets in dependency order (tracker commands `create an issue` and `link parent and blockers`) with the `bio:ticket` label and `Part of:` and `Blocked by:` references (use the tracker's own issue numbers, which are not the ticket numbers in your table: the spec is usually #1). Label tickets without open blockers `bio:ready-for-agent`.
5. Post a checklist comment on the spec issue linking all tickets.
