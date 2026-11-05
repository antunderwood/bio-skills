---
name: bio-repro
description: Reproducibility discipline for bioinformatics: pinned environments, recorded tool and reference versions, checksums, seeds and provenance of outputs. Use when adding dependencies, references or containers, and before any result is shared.
---

# bio-repro

## Environments

| Project type | Pin with |
| --- | --- |
| python-package | `uv.lock` committed; `requires-python` set; CI runs `uv sync --locked` |
| r-package | `renv.lock` committed (records R, CRAN and Bioconductor versions); CI restores with `renv::restore()` |
| rust-tool | `Cargo.lock` committed for binaries; `rust-toolchain.toml` with the channel/version |
| nextflow-pipeline | `nextflow.config` `manifest.nextflowVersion`; every process has a pinned container (tag plus digest preferred) or a conda env with exact versions |
| snakemake-pipeline | Snakemake version pinned in the deployment env; one pinned env per rule in `workflow/envs/` (exact versions), or wrappers pinned by tag; optional containerised envs |
| webapp | `package-lock.json` (or `pnpm-lock.yaml`) committed, one package manager only; CI runs `npm ci`, never `npm install`; Node pinned by `engines` or `.nvmrc`; browser binaries for Playwright pinned through the locked `@playwright/test` version |
| analysis / figures | uv project (`uv.lock`) for Python; `renv.lock` for R (record `sessionInfo()` with each result); external CLI tools via a pinned container or pixi/conda lockfile, named in LOG.md |

## References and external data

- Record every reference file in `references.yaml` (or the pipeline params): assembly, source, release, URL, MD5/SHA256. Verify checksums on use.
- Never download "latest". Name the release.

## Shipped data provenance

Any data file shipped inside an app or package (a gene list, an annotation subset, precomputed scores) sits beside a provenance record, and the record is checked, not just written.

- The record carries tool, tool version, reference build, date and a SHA-256 checksum of the file. For a hand-written file, the tool is "hand-written" and the version is the file's own revision.
- Show the same values where the user sees the data (in a web app, next to the results; `bio-webapp`), so a result can be traced to a file and build.
- One test fails if the recorded checksum differs from the file on disk. A second test asserts the displayed values, with the expected checksum computed from the file in the test, not read back from the record. Editing the file without updating the record must turn both red. If a build copies the file, check the built copy too before release (`bio-webapp`).
- Never ship a file derived from restricted records (`bio-data-policy`).

## Runs and outputs

- Set and record seeds for anything stochastic (subsampling, UMAP/t-SNE, permutation tests, simulations).
- Every output directory gets a `provenance.json` (or Nextflow's `pipeline_info/`): git commit, dirty flag, command, environment lock hash, reference checksums, date.
- Results must be regenerable from a clean clone with one documented command.
- A reference tool used as an oracle is pinned by image digest, with its platform (an emulated platform is slower and worth a note), and the fixture sources are recorded with their upstream hashes.

## Check before sharing a result

- [ ] Clean clone + documented command reproduces the output (checksum or within stated tolerance)
- [ ] All tool versions and references recorded
- [ ] No absolute paths to personal directories in code or configs
- [ ] Seeds fixed and recorded
