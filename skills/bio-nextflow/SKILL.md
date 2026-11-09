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

- **Local-process images must contain `ps`** (procps) or trace metrics must be disabled; slim images usually lack it.
- **Sort collected channels** (`toSortedList`) before they feed a process, or `-resume` re-runs it. Run `-resume` twice and require every task cached.
- **Tracer bullet first:** sample sheet with two samples, one module, test profile, nf-test snapshot, wired into CI. Each new stage extends the test profile in the same ticket.
- **Reuse nf-core modules** where they exist; patch with `nf-core modules patch` rather than copying. If the `nf-core` CLI is not installed, fetch the module files by raw URL at a pinned commit of nf-core/modules (it has no release tags) and write `modules.json` to match. Local modules follow the same shape: one tool per process, `tuple val(meta), path(...)` inputs, and versions emitted the way the pinned module version does it (the `topic: versions` channel in current nf-core modules, or `versions.yml`).
- **meta map** carries sample ID and attributes (single_end, strandedness); never parse sample IDs from filenames downstream.
- **Containers pinned** by tag (digest preferred) for every process; the container engine declared in `execution.containers` (Docker, Apptainer or Singularity, Podman, or conda) is the supported one. nf-core module containers are tag-only and baked into the module, so a digest pin goes in a config override for the Docker profile. `manifest.nextflowVersion = '!>=x'` is a floor, not a pin.
- **Reference handling:** genome files and indexes are params with checksums (`bio-repro`); assembly checked in the first process that reads them (`bio-conventions`).
- **Executors:** the executor and container engine are declared in `.bio-skills.yaml` `execution` (local with Docker by default). The test profile uses the declared engine (`-profile test,<engine>`, for example `test,apptainer` on a cluster with no Docker daemon). A declared executor needs a matching profile but no ADR; changing it later is a recorded decision. The human runs full-size runs.
- **Resources** by labels in `base.config`; retry with escalating memory for known memory-hungry steps. Module resource heuristics can be absurd at test scale (for example memory proportional to a tiny FASTA); check whether the test profile needs an override before adding one.
- **Sample sheets:** nf-schema resolves relative paths against the launch directory and nf-test changes it, so fixture sheets use URLs or generated absolute paths, and the test must exercise the real test-profile sheet.
- **Parameters:** pin the nf-schema plugin version, and call `validateParameters()` or the schema is dead. Reference guards (FASTA, index) may run on the head node or in a tiny process; say which.
- **nf-test:** current Nextflow sends error messages to stdout, so assert on stdout and stderr combined (`workflow.stdout + workflow.stderr`), since plugin validation detail can land on stderr while the generic error line lands on stdout; add `.nf-test/` and `.nf-test.log` to `.gitignore`.
- **Sample sheet and test sheet snippets:** a `meta`-keyed `assets/schema_input.json`, `include { samplesheetToList } from 'plugin/nf-schema'` in the workflow file (its rows are lists unless the schema has a `meta` key), and in nf-test a generated absolute sheet written in the `when { params { ... } }` block.
- **Outputs:** choose `publishDir` or workflow `output {}` blocks and say which in an ADR; `publishDir` is the older style.
- **Reference guard:** the checksum and assembly check is part of the tracer ticket or ticket 2 at the latest.
- **Provenance:** `pipeline_info/` holds only a timeline and trace by default; use `workflow.commitId`, `workflow.commandLine` and `workflow.revision` (and handle remote `outdir`s and a dirty tree explicitly); also record the git commit, command, lock hash and tool versions (the versions topic, aggregated).
- **Determinism:** same inputs give the same outputs; nf-test snapshots catch drift. Strip timestamps or non-deterministic headers before snapshotting, and note it.
- **Resume:** avoid changing process inputs in ways that bust the cache unnecessarily; test `-resume` after a forced failure.
- **Data policy:** test profile uses public or synthetic data only (nf-core test-datasets pinned by commit, or `bio-fixtures`). Real data runs are done by the human on their infrastructure; the agent reads only `pipeline_info/` and aggregate reports under `restricted`.

## Feedback loop

`nextflow run . -profile test,<container engine> --outdir results_test` (`docker` by default) and `nf-test test` (target under a few minutes; the module-level tests under 60 s). CI runs both on PRs.

## Testing levels

1. Module: nf-test on each local module with fixture inputs and asserted outputs (not only snapshots for science-bearing steps: assert values).
2. Subworkflow: nf-test with channel assertions.
3. Pipeline: test profile end to end; snapshot of output file checksums and key metrics.
4. Full size: human-run on real infrastructure, summarised in the PR as aggregate metrics.
