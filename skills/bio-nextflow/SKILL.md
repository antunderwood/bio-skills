---
name: bio-nextflow
description: Conventions for Nextflow DSL2 pipelines in nf-core style without strict compliance: modules and subworkflows, meta maps, sample sheet schema, test profile, nf-test, containers and resume. Use when creating or changing a Nextflow pipeline.
---

# bio-nextflow

nf-core style, not strict compliance: borrow the structure, modules, test profile and nf-test; skip template sync and full lint unless the project opts in (record as ADR).

## Layout

```
main.nf
nextflow.config            # manifest (nextflowVersion pinned), profiles, params defaults
nextflow_schema.json       # params schema (nf-schema plugin)
assets/schema_input.json   # sample sheet schema
conf/
    base.config            # resource labels
    test.config            # tiny data, runs in under 60 s to a few minutes
    modules.config         # ext.args, publishDir per process
workflows/<name>.nf
subworkflows/local/
modules/nf-core/           # installed with `nf-core modules install`, not edited by hand
modules/local/
tests/                     # nf-test: pipeline-level tests
```

## Rules

- **Tracer bullet first:** sample sheet with two samples, one module, test profile, nf-test snapshot, wired into CI. Each new stage extends the test profile in the same ticket.
- **Reuse nf-core modules** where they exist; patch with `nf-core modules patch` rather than copying. Local modules follow the same shape: one tool per process, `tuple val(meta), path(...)` inputs, `versions.yml` output.
- **meta map** carries sample ID and attributes (single_end, strandedness); never parse sample IDs from filenames downstream.
- **Containers pinned** by tag (digest preferred) for every process; Docker and Singularity both supported unless an ADR says otherwise.
- **Reference handling:** genome files and indexes are params with checksums (`bio-repro`); assembly checked in the first process that reads them (`bio-conventions`).
- **Executors:** local with Docker is the supported default (`-profile test,docker`). Slurm, cloud batch or other executors are added only through an ADR and a matching profile, and the human runs them.
- **Resources** by labels in `base.config`; retry with escalating memory for known memory-hungry steps.
- **Determinism:** same inputs give the same outputs; nf-test snapshots catch drift. Strip timestamps or non-deterministic headers before snapshotting, and note it.
- **Resume:** avoid changing process inputs in ways that bust the cache unnecessarily; test `-resume` after a forced failure.
- **Data policy:** test profile uses public or synthetic data only (nf-core test-datasets pinned by commit, or `bio-fixtures`). Real data runs are done by the human on their infrastructure; the agent reads only `pipeline_info/` and aggregate reports under `restricted`.

## Feedback loop

`nextflow run . -profile test,docker --outdir results_test` and `nf-test test` (target under a few minutes; the module-level tests under 60 s). CI runs both on PRs.

## Testing levels

1. Module: nf-test on each local module with fixture inputs and asserted outputs (not only snapshots for science-bearing steps: assert values).
2. Subworkflow: nf-test with channel assertions.
3. Pipeline: test profile end to end; snapshot of output file checksums and key metrics.
4. Full size: human-run on real infrastructure, summarised in the PR as aggregate metrics.
