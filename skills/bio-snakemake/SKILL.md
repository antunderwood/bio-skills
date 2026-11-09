---
name: bio-snakemake
description: Conventions for Snakemake pipelines in Snakemake workflow catalog style: standard layout, config and sample sheet schemas, wrappers, per-rule conda envs or containers, test config, linting and reproducible reports. Use when creating or changing a Snakemake pipeline.
---

# bio-snakemake

Follow the standardized layout used by the Snakemake workflow catalog so workflows can be deployed with `snakedeploy` and read by anyone familiar with the convention.

## Layout

```
workflow/
    Snakefile              # includes rules, defines `rule all`
    rules/                 # one .smk file per stage
    envs/                  # one pinned conda env per tool
    scripts/               # Python, R or Julia scripts called by rules (script: directive; other languages follow bio-setup/references/stack-contract.md)
    schemas/
        config.schema.yaml
        samples.schema.yaml
    report/                # captions for snakemake --report
config/
    config.yaml
    samples.tsv
    README.md              # how to configure
.test/
    config/config.yaml     # tiny data, runs in under a few minutes
    config/samples.tsv
    data/                  # or pinned remote test data
results/                   # gitignored
```

## Rules

- **Tracer bullet first:** `.test` config with two samples, one rule end to end, CI running `snakemake --directory .test --use-conda --cores 2` plus `snakemake --lint`. Each new stage extends `.test` in the same ticket.
- **Schemas validate config and sample sheet** with `snakemake.utils.validate` at startup. Sample IDs come from the sample sheet only; never parse them from filenames downstream.
- **Wrappers** from the Snakemake wrapper repository where they exist, pinned by version tag (`wrapper: "v<version>/bio/samtools/sort"`). Otherwise a rule with `conda:` pointing to a pinned env in `workflow/envs/`.
- **Every rule has** explicit `input`, `output`, `log`, `threads`, `resources` (`mem_mb`, `runtime`), and either `conda:`, `container:`, or `wrapper:`. Logs go to `logs/<rule>/{sample}.log`.
- **Containers:** optionally `containerize` the conda envs for HPC with Apptainer; record the choice as an ADR.
- **References:** paths and checksums in `config.yaml` (`bio-repro`); assembly checked in the first rule that reads them (`bio-conventions`).
- **Determinism:** same inputs give the same outputs; strip timestamps before comparing. Use `--rerun-triggers mtime` deliberately and document it if the default content-based reruns are too aggressive.
- **Executors:** the executor and software deployment (conda, Apptainer or Singularity, container, none) are declared in `.bio-skills.yaml` `execution`, with local as the default. A declared executor (Slurm, cloud) needs a profile in `profiles/<name>/config.yaml` but no ADR; changing it later is a recorded decision. Never hard-code cluster options in rules.
- **Data policy:** `.test` uses public or synthetic data only (`bio-fixtures`). Real runs are done by the human; under `restricted` the agent reads only the run's stats, benchmarks and aggregate QC.

## Feedback loop

`snakemake --directory .test --use-conda --cores 2` and `snakemake --lint` (target a few minutes). Per-script logic is unit-tested in Python (pytest) or R (testthat) outside Snakemake, which keeps the science testable under 60 s.

## Testing levels

1. Scripts: unit tests with hand fixtures and assertions on values (`bio-tdd`).
2. Rules: `snakemake --generate-unit-tests` scaffolds per-rule tests from a `.test` run; review the expected outputs before committing (they are characterisation tests).
3. Workflow: `.test` end to end in CI; checksums of key outputs.
4. Full size: human-run, summarised in the PR as aggregate metrics and the `--report` HTML.
