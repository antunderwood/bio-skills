---
name: bio-formalise
description: Formalise exploratory analysis (scripts, notebooks, lab log) into reliable, tested code (a module, CLI, or Nextflow step) with fixtures, an oracle, and recorded decisions. Use when an exploratory result will be published, reused, or run again.
disable-model-invocation: true
---

# bio-formalise

Run this skill only when the user asks for it by name.

## Steps

1. **Inventory.** Read the relevant LOG.md entries, scripts, and notebooks. List the computation steps and every implicit decision (filters, thresholds, parameter values, reference versions). Each implicit decision without an ADR gets one, or a `bio:needs-human` question.
2. **Choose the destination** with the human: a function in a package (`bio-python-package` or `bio-r-package`, matching the analysis language), a step in a pipeline (`bio-nextflow` or `bio-snakemake`), or the equivalent for another language or engine (the stack contract in `bio-setup/references/stack-contract.md`), or a reproducible script with pinned environment (`bio-repro`). Recommend the lightest that meets the reuse need.
3. **Characterise first.** Before changing anything, capture the current outputs on a fixture as a characterisation test so formalisation does not silently change results. Under `restricted` policy, build the fixture with `bio-fixtures`; the human runs any check against real data and reports aggregates.
4. **Find an independent oracle** (`bio-tdd`). Characterisation only proves "unchanged", not "right". Add at least one hand-verified or simulated truth test.
5. **Restructure** with `bio-module-design`: separate I/O and convention handling from computation; pure functions for the science.
6. **Implement** with `bio-tdd`, one slice at a time, keeping the characterisation test green unless a deliberate fix is made (then log it and update with a stated reason).
7. **Review** with `bio-review` (three axes).
8. Update LOG.md: the result is now produced by `<path or command>`, status `pre-specified` if the plan was logged before any outcome result was viewed, and `confirmed` only if the result was also tested on data not used to form the hypothesis.

## Rules

- Never delete the exploratory code; move it to `analysis/explore/archive/` with a pointer to its replacement.
- Any difference between exploratory and formalised outputs must be explained before merging.
