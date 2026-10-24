---
name: bio-setup
description: One-time setup of Bio Skills in a repository. Records project type, data policy, GitHub labels and reference defaults, and seeds CONTEXT.md and docs/adr/. Run once per repo before any other bio-* skill.
disable-model-invocation: true
---

# bio-setup

Configure this repository so every other `bio-*` skill knows what kind of project this is, what data it may touch, and where planning artefacts live.

## Steps

1. **Look before asking.** Inspect the repo first and pre-fill answers:
   - `pyproject.toml` / `uv.lock` → python-package
   - `Cargo.toml` → rust-tool
   - `DESCRIPTION` / `renv.lock` → r-package
   - `main.nf`, `nextflow.config`, `modules/` → nextflow-pipeline
   - `workflow/Snakefile`, `Snakefile` → snakemake-pipeline
   - notebooks, `.qmd`/`.Rmd`, `analysis/`, `notebooks/` → analysis (note the language)
   - `figures/` with plotting scripts only → figures
   - `git remote -v` → GitHub owner/repo
   - existing `CONTEXT.md`, `docs/adr/`, `.bio-skills.yaml`
2. **Interview** using the `bio-grilling` discipline, one question at a time, each with your recommended answer:
   1. Project type (one of: `python-package`, `r-package`, `rust-tool`, `nextflow-pipeline`, `snakemake-pipeline`, `analysis`, `figures`). A repo may list more than one. For `analysis` and `figures`, also the language: `python`, `r`, or both.
   2. Data policy: `restricted` or `open`. Explain both (see `bio-data-policy`). **Recommend `restricted` unless the user confirms all data in scope is public or non-human.** If unsure, choose `restricted`.
   3. Default organism and genome build, if any (e.g. `GRCh38`, `GRCm39`). Record the exact assembly name and source (GENCODE, Ensembl, RefSeq, UCSC) and release.
   4. Contig naming style expected in this project (`chr1` or `1`).
   5. Who reviews scientific decisions in this repo (a GitHub handle or team), and a **backup reviewer** for when they are away. Both are set per repo and have no default: keep asking until a reviewer is named or the user explicitly says none, in which case record `science_reviewer: none` and warn that `bio:science-review` items will have no owner. Record them; do not mention or notify anyone.
   6. For `r-package` or R analysis: pin the **current Bioconductor release** (and its matching R version) at setup time, and record it in `docs/adr/0002-bioconductor-release.md`. Upgrades are deliberate tickets, never silent.
3. **Write `.bio-skills.yaml`** at repo root from `references/bio-skills.template.yaml`.
4. **Seed `CONTEXT.md`** from `references/CONTEXT.seed.md` if none exists. If one exists, append only the missing glossary terms, never overwrite.
5. **Create `docs/adr/`** with `0000-template.md` from `references/adr-template.md` and `0001-data-policy.md` recording the data-policy decision and why.
6. **Create GitHub labels** with `gh label create` (skip existing): `bio:spec`, `bio:ticket`, `bio:decision`, `bio:needs-human`, `bio:ready-for-agent`, `bio:science-review`. Ask before running, since this changes the remote repository.
7. **Gitignore guard.** Add patterns for raw data (`*.bam`, `*.cram`, `*.fastq.gz`, `*.vcf.gz` outside `tests/`, `data/raw/`) unless the user objects.
8. Summarise what was written. Setup is repo-level and does not choose a workflow: suggest `/bio-grill` for the first piece of work, which classifies the task into a workflow and scopes it.

## Rules

- Never weaken an existing `restricted` policy without an explicit instruction from the user in chat, and record the change as an ADR.
- If `.bio-skills.yaml` is missing, every other skill must behave as if `data_policy: restricted`.
