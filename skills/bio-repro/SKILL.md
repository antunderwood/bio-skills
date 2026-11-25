---
name: bio-repro
description: Reproducibility discipline for bioinformatics: pinned environments, recorded tool and reference versions, checksums, seeds and provenance of outputs. Use when adding dependencies, references or containers, and before any result is shared.
---

# bio-repro

**The agent applies this when relevant. You do not type it.**

## Environments

| Project type | Pin with (the language's native lockfile; these are the supported stacks) |
| --- | --- |
| python-package | `uv.lock` committed, CI runs `uv sync --locked` (default); or `pixi.lock` committed, CI runs `pixi install --locked` (when non-Python tools are needed); `requires-python` set |
| r-package | `renv.lock` committed (records R, CRAN and Bioconductor versions); CI restores with `renv::restore()` |
| rust-tool | `Cargo.lock` committed for binaries; `rust-toolchain.toml` with the channel/version |
| nextflow-pipeline | `nextflow.config` `manifest.nextflowVersion`; every process has a pinned container (tag plus digest preferred) or a conda env with exact versions |
| snakemake-pipeline | Snakemake version pinned in the deployment env; one pinned env per rule in `workflow/envs/` (exact versions), or wrappers pinned by tag; optional containerised envs |
| webapp | `package-lock.json` committed; CI runs `npm ci`, never `npm install`; Node pinned by a committed `.nvmrc`; browser binaries for Playwright pinned through the locked `@playwright/test` version |
| other language or engine | that ecosystem's native lockfile or version manager (for example `Manifest.toml`, `go.sum`, a pinned build file, `conda-lock` or `pixi.lock`), or a container pinned by digest; see `bio-setup/references/stack-contract.md` |
| analysis / figures | uv project (`uv.lock`) for Python (or `pixi.lock` or `conda-lock` where non-Python system libraries matter, as on a shared cluster); `renv.lock` for R (record `sessionInfo()` with each result); external CLI tools via a pinned container or pixi/conda lockfile, named in LOG.md |

If `.bio-skills.yaml` sets `environment` to a manager the repo already uses (for example `conda` or `renv`), keep it and pin it with its own lock file; do not migrate to the table's default.

## References and external data

- Record every reference file in `references.yaml` (or the pipeline params): assembly, source, release, URL, MD5/SHA256. Verify checksums on use.
- Never download "latest". Name the release.

## Shipped data provenance

Any data file shipped inside an app or package (a gene list, an annotation subset, precomputed scores) sits beside a record of tool, tool version, reference build, date and SHA-256 checksum (for a hand-written file, the tool is "hand-written"). A test fails if the checksum differs from the file. Web apps also show these values to the user: see `bio-webapp`. Never ship a file derived from restricted records (`bio-data-policy`).

## Runs and outputs

- Set and record seeds for anything stochastic (subsampling, UMAP/t-SNE, permutation tests, simulations).
- Every output directory gets a `provenance.json` (or Nextflow's `pipeline_info/`): git commit, dirty flag, command, environment lock hash, reference checksums, date. A tool that only prints to standard output has no output directory: it reports its version and key dependency versions on request (`--version`) instead.
- A tool with no dependencies beyond the interpreter has an empty lock: pin the interpreter by version (or container digest) and record why the lock is empty. For an Apptainer image record the `.sif` checksum and the pinned base image.
- Results must be regenerable from a clean clone with one documented command.
- A reference tool used as the independent check in tests is pinned by image digest, with its platform (an emulated platform is slower and worth a note), and the test file sources are recorded with their upstream hashes.

## Check before sharing a result

- [ ] Clean clone + documented command reproduces the output (checksum or within stated tolerance)
- [ ] All tool versions and references recorded
- [ ] No absolute paths to personal directories in code or configs
- [ ] Seeds fixed and recorded
