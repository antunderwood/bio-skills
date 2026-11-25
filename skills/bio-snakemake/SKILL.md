---
name: bio-snakemake
description: Conventions for Snakemake pipelines in Snakemake workflow catalog style: standard layout, config and sample sheet schemas, wrappers, per-rule conda envs or containers, test config, linting and reproducible reports. Use when creating or changing a Snakemake pipeline.
---

# bio-snakemake

**The agent applies this when relevant. You do not type it.**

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

- **Thin end-to-end first version:** `.test` config with two samples, one rule end to end, automatic checks (CI) running `snakemake --directory .test --use-conda --cores 2` plus `snakemake --lint`. Each new stage extends `.test` in the same ticket.
- **Schemas validate config and sample sheet** with `snakemake.utils.validate` at startup. Sample IDs come from the sample sheet only; never parse them from filenames downstream.
- **Wrappers** from the Snakemake wrapper repository where they exist, pinned by version tag (`wrapper: "v<version>/bio/samtools/sort"`). Otherwise a rule with `conda:` pointing to a pinned env in `workflow/envs/`.
- **Every rule has** explicit `input`, `output`, `log`, `threads`, `resources` (`mem_mb`, `runtime`), and either `conda:`, `container:`, or `wrapper:`. Logs go to `logs/<rule>/{sample}.log`.
- **Containers:** optionally `containerize` the conda envs for HPC with Apptainer; record the choice as a decision record (see bio-setup).
- **References:** paths and checksums in `config.yaml` (`bio-repro`); assembly checked in the first rule that reads them (`bio-conventions`).
- **Determinism:** same inputs give the same outputs; strip timestamps before comparing. Use `--rerun-triggers mtime` deliberately and document it if the default content-based reruns are too aggressive.
- **Executors:** the executor and software deployment (conda, Apptainer or Singularity, container, none) are declared in `.bio-skills.yaml` `execution`, with local as the default. A declared executor (Slurm, cloud) needs a profile in `profiles/<name>/config.yaml` but no decision record; changing it later needs one (see bio-setup). Never hard-code cluster options in rules.
- **Data policy:** `.test` uses public or synthetic data only (`bio-test-files`). Real runs are done by the human; under `restricted` the agent reads only the run's stats, benchmarks and aggregate QC.

## Feedback loop

`snakemake --directory .test --use-conda --cores 2` and `snakemake --lint` (target a few minutes). Per-script logic is unit-tested in Python (pytest) or R (testthat) outside Snakemake, which keeps the science testable under 60 s.

Test at four levels: scripts (hand test files, assert values; `bio-tdd`), rules (`snakemake --generate-unit-tests` scaffolds them from a `.test` run; review the expected outputs before committing, since they only record current behaviour), the whole workflow (`.test` in CI, checksums of key outputs), and full size (human-run, summarised in the pull request with the `--report` HTML).
