---
name: bio-grill
description: Start any change of real size here. Interviews the human about a bioinformatics task until scientific and engineering decisions are explicit, updating CONTEXT.md and ADRs inline. Adapted from Pocock's grill-with-docs.
disable-model-invocation: true
---

# bio-grill

Reach shared understanding before anything is built. Uses `bio-grilling` (method), `bio-inspect-data` (facts from data), `bio-conventions` (what to check), and `bio-data-policy`.

## Steps

1. Read `.bio-skills.yaml`, `CONTEXT.md`, and ADRs in `docs/adr/`. Restate the request in one sentence using CONTEXT.md terms.
2. Run `bio-inspect-data` on any input the request mentions. Report findings as facts, not questions.
3. Grill through the checklist for the project type below. Skip anything already settled by an ADR or found in step 2.
4. For every scientific choice, draft an ADR (`Kind: scientific`). For every new or clarified term, update CONTEXT.md.
5. Decide the **oracle** for this work (see `bio-tdd`): how will we know the output is right, independently of the code? This question is never skipped.
6. Summarise and get confirmation. Suggest `bio-spec` next (or `bio-explore` for open-ended analysis).

## Checklist: all project types

- Inputs: formats, where they come from, expected size (records, GB), and which data policy applies.
- Reference: assembly, annotation source and release, contig naming. Mismatches between inputs?
- Coordinates: convention at each boundary (input, internal, output).
- Outputs: format, who or what consumes them, and the exact columns or fields.
- Oracle: hand-computed fixture, simulation, truth set, or established tool.
- Scale target: runtime and memory on realistic input (minutes, GB).
- Out of scope: what we will explicitly not do.

## Extra checklist by type

**python-package:** public API (functions and types users import); CLI or library or both; supported Python versions; heavy dependencies to avoid; distribution (PyPI, bioconda).

**r-package:** exported functions and the Bioconductor classes they take and return; R and Bioconductor release; target (GitHub only, CRAN, or Bioconductor); heavy dependencies to avoid.

**rust-tool:** new or adapted; if adapted, the reference tool and version whose behaviour we must match, and where we intend to differ; I/O crates (noodles, rust-htslib); threading model; target platforms.

**nextflow-pipeline:** stages and the tools for each; which nf-core modules to reuse; sample sheet schema; executors (local, Slurm, cloud); containers (Docker, Singularity, Wave); resume behaviour; the test profile's data.

**snakemake-pipeline:** rules and the tool for each; which Snakemake wrappers to reuse; config and sample sheet schemas; execution profiles (local, Slurm, cloud); conda envs vs containers; the `.test` data.

**analysis:** language (Python, R, or both, and which steps in which); the question as a falsifiable statement; experimental design (conditions, replicates, batches, confounders); statistical model and multiple-testing correction; what result would change our conclusion; how much is exploratory vs confirmatory.

**figures:** language (matplotlib or ggplot2); the single claim each figure supports; the journal and its size limits (mm) and font rules; colour-blind-safe palette; which statistics are shown and how; source data requirements.

## Rules

- One question at a time, each with a recommended answer.
- Do not start coding. The output of this skill is understanding, CONTEXT.md and ADRs.
