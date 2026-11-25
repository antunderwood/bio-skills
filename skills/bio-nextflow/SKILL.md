---
name: bio-nextflow
description: Conventions for Nextflow DSL2 pipelines in nf-core style without strict compliance: modules and subworkflows, meta maps, sample sheet schema, test profile, nf-test (Nextflow's test tool), containers and resume. Use when creating or changing a Nextflow pipeline.
---

# bio-nextflow

**The agent applies this when relevant. You do not type it.**

nf-core style, not strict compliance: borrow the structure, modules, test profile and nf-test; skip template sync and full lint unless the project opts in (record as a decision record; see bio-setup).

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
- **Sort collected channels** (`toSortedList`) before they feed a process, or `-resume` re-runs it. Run `-resume` twice and require every task cached; also test `-resume` after a forced failure.
- **Thin end-to-end first version:** sample sheet with two samples, one module, test profile, nf-test snapshot (saved expected output), wired into automatic checks (CI). Each new stage extends the test profile in the same ticket.
- **Reuse nf-core modules** where they exist; patch with `nf-core modules patch` rather than copying. If the `nf-core` CLI is not installed, fetch the module files by raw URL at a pinned commit of nf-core/modules (it has no release tags) and write `modules.json` to match. Local modules follow the same shape: one tool per process, `tuple val(meta), path(...)` inputs, and versions emitted the way the pinned module version does it (the `topic: versions` channel in current nf-core modules, or `versions.yml`).
- **meta map** (a small table of sample information passed alongside the files) carries sample ID and attributes (single_end, strandedness); never parse sample IDs from filenames downstream.
- **Containers pinned** by tag (digest preferred) for every process; the container engine declared in `execution.containers` (Docker, Apptainer or Singularity, Podman, or conda) is the supported one. nf-core module containers are tag-only and baked into the module, so a digest pin goes in a config override for the Docker profile. `manifest.nextflowVersion = '!>=x'` is a floor, not a pin.
- **Reference handling:** genome files and indexes are params with checksums (`bio-repro`); assembly checked in the first process that reads them (`bio-conventions`).
- **Executors:** the executor and container engine are declared in `.bio-skills.yaml` `execution` (local with Docker by default). The test profile uses the declared engine (`-profile test,<engine>`, for example `test,apptainer` on a cluster with no Docker daemon). A declared executor needs a matching profile but no decision record; changing it later needs one (see bio-setup). The human runs full-size runs.
- **Resources** by labels in `base.config`; retry with escalating memory for known memory-hungry steps. Module resource heuristics can be absurd at test scale (for example memory proportional to a tiny FASTA); check whether the test profile needs an override before adding one.
- **Sample sheets:** nf-schema resolves relative paths against the launch directory and nf-test changes it, so test sample sheets use URLs or generated absolute paths, and the test must exercise the real test-profile sheet.
- **Parameters:** pin the nf-schema plugin version, and call `validateParameters()` or the schema is dead. Reference guards (FASTA, index) may run on the head node or in a tiny process; say which.
- **nf-test:** current Nextflow sends error messages to stdout, so assert on stdout and stderr combined (`workflow.stdout + workflow.stderr`), since plugin validation detail can land on stderr while the generic error line lands on stdout; add `.nf-test/` and `.nf-test.log` to `.gitignore`.
- **Outputs:** choose `publishDir` (older) or workflow `output {}` blocks and record which in a decision record (see bio-setup).
- **Provenance:** `pipeline_info/` holds only a timeline and trace by default; also record the git commit, command, pinned-versions hash and tool versions (`workflow.commitId`, `workflow.commandLine`, `workflow.revision`; handle remote `outdir`s and a dirty tree explicitly).
- **Determinism:** same inputs give the same outputs; nf-test snapshots catch drift. Strip timestamps or non-deterministic headers before snapshotting, and note it.
- **Data policy:** test profile uses public or synthetic data only (nf-core test-datasets pinned by commit, or `bio-test-files`). Real data runs are done by the human on their infrastructure; the agent reads only `pipeline_info/` and aggregate reports under `restricted`.

## Feedback loop

`nextflow run . -profile test,<container engine> --outdir results_test` (`docker` by default) and `nf-test test` (target under a few minutes; the module-level tests under 60 s). Automatic checks (CI) run both on pull requests.

Test at four levels: module (assert values, not only snapshots, for science steps), subworkflow (channel assertions), pipeline (test profile end to end, checksums and key metrics), and full size (human-run, summarised in the pull request as aggregate metrics).
