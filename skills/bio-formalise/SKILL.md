---
name: bio-formalise
description: Formalise exploratory analysis (scripts, notebooks, lab log) into reliable, tested code (a module, CLI, or Nextflow step) with small test input files, an independent check, and recorded decisions. Use when an exploratory result will be published, reused, or run again.
disable-model-invocation: true
---

# bio-formalise

**You type this:** `/bio-formalise`. The agent never starts it by itself.

## Steps

1. **Inventory.** Read the relevant LOG.md entries, scripts, and notebooks. List the computation steps and every implicit decision (filters, thresholds, parameter values, reference versions). Each implicit decision without a decision records (in `docs/decisions/`) gets one, or a `bio:needs-human` question.
2. **Choose the destination** with the human: a function in a package (`bio-python-package` or `bio-r-package`, matching the analysis language), a step in a pipeline (`bio-nextflow` or `bio-snakemake`), the equivalent for another language or engine (`bio-setup/references/stack-contract.md`), or a reproducible script with pinned environment (`bio-repro`). Recommend the lightest that meets the reuse need.
3. **Characterise first.** Before changing anything, capture the current outputs on a small test input file as a characterisation test (one that freezes current output) so formalisation does not silently change results. Under `restricted` policy, build the test file with `bio-test-files`; the human runs any check against real data and reports aggregates.
4. **Find an independent check** (`bio-tdd`). Characterisation only proves "unchanged", not "right". Add at least one hand-verified or simulated truth test.
5. **Restructure** with `bio-module-design`: separate I/O and convention handling from computation; pure functions for the science.
6. **Implement** with `bio-tdd`, one thin end-to-end piece at a time, keeping the characterisation test passing unless a deliberate fix is made (then log it and update with a stated reason).
7. **Review** with `bio-review` (three axes).
8. Update LOG.md: the result is now produced by `<path or command>`, with status set per the status vocabulary in `bio-explore`.

## Rules

- Never delete the exploratory code; move it to `analysis/explore/archive/` with a pointer to its replacement.
- Any difference between exploratory and formalised outputs must be explained before merging.
