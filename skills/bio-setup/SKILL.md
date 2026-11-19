---
name: bio-setup
description: One-time setup of Bio Skills in a repository. Records project type, data policy, tracker and labels, and reference defaults, and seeds GLOSSARY.md and docs/adr/. Run once per repo before any other bio-* skill.
disable-model-invocation: true
---

# bio-setup

Run this skill only when the user asks for it by name.

Configure this repository so every other `bio-*` skill knows what kind of project this is, what data it may touch, and where planning artefacts live.

## Steps

1. **Look before asking.** Inspect the repo first and pre-fill answers:
   - `pyproject.toml` / `uv.lock` / `pixi.lock` → python-package (note which manager)
   - `Cargo.toml` → rust-tool
   - `DESCRIPTION` / `renv.lock` → r-package
   - `main.nf`, `nextflow.config`, `modules/` → nextflow-pipeline
   - `workflow/Snakefile`, `Snakefile` → snakemake-pipeline
   - notebooks, `.qmd`/`.Rmd`, `analysis/`, `notebooks/` → analysis (note the language)
   - `figures/` with plotting scripts only → figures
   - anything else (`Project.toml`, `go.mod`, `pom.xml`, `cpanfile`, `Makefile.PL`, `CMakeLists.txt`, `Makefile`, `*.wdl`, `*.cwl`, `*.sh`, a Galaxy tool XML) → `other`, noting the language or engine
   - `package.json` with a Vite or static-site build and no server code → webapp
   - `git remote -v` → tracker kind (`github.com` is `github`, a GitLab host is `gitlab`) and owner/repo; with no remote yet, keep the kind the user chooses and record the project path, and use `files` only if they choose it
   - existing `GLOSSARY.md`, `docs/adr/`, `.bio-skills.yaml`
2. **Interview** using the `bio-grilling` skill, in rounds, each question with your recommended answer (for analysis-only or figures-only repos ask just the data policy and the reference, and default the rest):
   1. Project type (one of: `python-package`, `r-package`, `rust-tool`, `nextflow-pipeline`, `snakemake-pipeline`, `analysis`, `figures`, `webapp`, or `other`). A repo may list more than one. For `analysis`, `figures` and `other`, also the language or engine: any value (`python`, `r`, `julia`, `bash`, `wdl` and so on). Python and R have stack skills; any other value loads none and the agent follows `references/stack-contract.md`.
   2. Data policy: `restricted` or `open`. Explain both (see `bio-data-policy`). **Recommend `restricted` unless the user confirms all data in scope is public or has been cleared for the agent by its owner or custodian (confidential non-human data is not cleared by default).** If the request already says the data are public, or they are a small public dataset (for example a GEO series of under 20 samples), recommend `open` and record the ADR. For a Pipeline or Package repo that will later run real data, recommend `restricted` with `data_policy_overrides: tests/: open` instead; this rule wins over the previous sentence when both apply, unless the user confirms that all future data is also public, in which case recommend `open`. Record the overrides as a map from path to policy under `data_policy_overrides` in the yaml. If unsure, choose `restricted`.
   3. The versioned reference the data is read against, if any: a genome (assembly name, source and release, for example `GRCh38` from GENCODE), a database (name and release, for example a taxonomy or protein database or a spectral library), or none. For an organism-agnostic tool or a gene-ID-only analysis, write `reference: none`. For a Reproduction, record both the paper's reference and the input's (`role: paper` and `role: input`).
   4. Contig naming style expected in this project (`chr1` or `1`); skip when `reference: none`.
   5. Who reviews scientific decisions in this repo (a tracker handle, name or team), and a **backup reviewer** for when they are away. Both are set per repo and have no default. Recommend `none` for solo or scratch repos, with the warning; otherwise ask until a reviewer is named. If the answer is `none`, record `science_reviewer: none` and warn that `bio:science-review` items will have no owner. Record them; do not mention or notify anyone.
   6. For pipelines, heavy analyses, and any tool that runs jobs or builds container images (skip for a plain library or CLI that does neither): where they run (`local`, a scheduler such as `slurm`, or cloud) and the container engine (`docker`, `apptainer`, `podman`, `conda` or `none`), recorded under `execution` in the yaml. Prefer the engine and scheduler the user states for the cluster over what this machine happens to have (look for `docker`, `apptainer`, `sbatch` only to fill gaps); list several targets if the work runs in more than one place.
   7. For `r-package` or R analysis that uses any Bioconductor package: pin the **current Bioconductor release** (and its matching R version) at setup time, and record it in `docs/adr/0002-bioconductor-release.md`. For R with CRAN packages only, record a package snapshot date instead (for example a Posit Package Manager snapshot) in `docs/adr/0002-r-package-snapshot.md`. Upgrades are deliberate tickets, never silent.
3. **Write `.bio-skills.yaml`** at repo root from `references/bio-skills.template.yaml`.
4. **Seed `GLOSSARY.md`** from `references/GLOSSARY.seed.md` if none exists, keeping only the term groups relevant to the declared project types. If one exists, append only the missing glossary terms, never overwrite.
5. **Create `docs/adr/`** with `0000-template.md` from `references/adr-template.md` and `0001-data-policy.md` recording the data-policy decision and why.
6. **Create the labels** (the `create labels` verb in `references/trackers.md`, skipping existing ones): `bio:spec`, `bio:ticket`, `bio:decision`, `bio:needs-human`, `bio:ready-for-agent`, `bio:science-review`. Ask before running, since this changes the remote tracker. With `kind: files`, skip this step and record `tracker: {kind: files}`. With no remote yet but a `github` or `gitlab` kind and a project path, the verbs work with the project path (`trackers.md`): the verbs need the project to exist on the host, so offer to create the labels once it does (create the project first, then run the verbs with the project path).
7. **Gitignore guard.** Add patterns for raw data (`*.bam`, `*.cram`, `*.fastq.gz`, `*.vcf.gz`, `data/raw/`, and the raw formats this project's data use, for example `*.h5ad`, `*.mzML` or large `*.tsv.gz`), each followed by a negation for fixtures (for example `!tests/**/*.bam`) unless the user objects.
8. Summarise what was written. Setup is repo-level and does not choose a workflow: suggest `/bio-grill` for the first piece of work, which classifies the task into a workflow and scopes it.

## Rules

- Never weaken an existing `restricted` policy without an explicit instruction from the user in chat, and record the change as an ADR.
- If `.bio-skills.yaml` is missing, every other skill must behave as if `data_policy: restricted`.
