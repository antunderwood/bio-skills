---
name: bio-setup
description: One-time setup of Bio Skills in a repository. Records project type, data policy, GitHub labels and reference defaults, and seeds GLOSSARY.md and docs/adr/. Run once per repo before any other bio-* skill.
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
   - `package.json` with a Vite or static-site build and no server code → webapp
   - `git remote -v` → GitHub owner/repo
   - existing `GLOSSARY.md`, `docs/adr/`, `.bio-skills.yaml`
2. **Interview** using the `bio-grilling` skill, in rounds, each question with your recommended answer (for analysis-only or figures-only repos ask just the data policy and the reference, and default the rest):
   1. Project type (one of: `python-package`, `r-package`, `rust-tool`, `nextflow-pipeline`, `snakemake-pipeline`, `analysis`, `figures`, `webapp`). A repo may list more than one. For `analysis` and `figures`, also the language: `python`, `r`, or both.
   2. Data policy: `restricted` or `open`. Explain both (see `bio-data-policy`). **Recommend `restricted` unless the user confirms all data in scope is public or non-human.** If the request already says the data are public, or they are a small public dataset (for example a GEO series of under 20 samples), recommend `open` and record the ADR. For a Pipeline or Package repo that will later run real data, recommend `restricted` with `data_policy_overrides: tests/: open` instead. If unsure, choose `restricted`.
   3. Default organism and genome build, if any (e.g. `GRCh38`, `GRCm39`). Record the exact assembly name and source (GENCODE, Ensembl, RefSeq, UCSC) and release. For an organism-agnostic tool or a gene-ID-only analysis, write `reference: none`. For a Reproduction, record both the paper's reference and the input's (`role: paper` and `role: input`).
   4. Contig naming style expected in this project (`chr1` or `1`); skip when `reference: none`.
   5. Who reviews scientific decisions in this repo (a GitHub handle or team), and a **backup reviewer** for when they are away. Both are set per repo and have no default. Recommend `none` for solo or scratch repos, with the warning; otherwise ask until a reviewer is named. If the answer is `none`, record `science_reviewer: none` and warn that `bio:science-review` items will have no owner. Record them; do not mention or notify anyone.
   6. For `r-package` or R analysis: pin the **current Bioconductor release** (and its matching R version) at setup time, and record it in `docs/adr/0002-bioconductor-release.md`. Upgrades are deliberate tickets, never silent.
3. **Write `.bio-skills.yaml`** at repo root from `references/bio-skills.template.yaml`.
4. **Seed `GLOSSARY.md`** from `references/GLOSSARY.seed.md` if none exists, keeping only the term groups relevant to the declared project types. If one exists, append only the missing glossary terms, never overwrite.
5. **Create `docs/adr/`** with `0000-template.md` from `references/adr-template.md` and `0001-data-policy.md` recording the data-policy decision and why.
6. **Create GitHub labels** with `gh label create` (skip existing): `bio:spec`, `bio:ticket`, `bio:decision`, `bio:needs-human`, `bio:ready-for-agent`, `bio:science-review`. Ask before running, since this changes the remote repository. If there is no git remote, skip this step and record `github: none` (the bare value, in the yaml and in the other skills).
7. **Gitignore guard.** Add patterns for raw data (`*.bam`, `*.cram`, `*.fastq.gz`, `*.vcf.gz`, `data/raw/`), each followed by a negation for fixtures (for example `!tests/**/*.bam`) unless the user objects.
8. Summarise what was written. Setup is repo-level and does not choose a workflow: suggest `/bio-grill` for the first piece of work, which classifies the task into a workflow and scopes it.

## Rules

- Never weaken an existing `restricted` policy without an explicit instruction from the user in chat, and record the change as an ADR.
- If `.bio-skills.yaml` is missing, every other skill must behave as if `data_policy: restricted`.
