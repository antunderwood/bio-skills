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
| analysis / figures | uv project (`uv.lock`) for Python; `renv.lock` for R (record `sessionInfo()` with each result); external CLI tools via a pinned container or pixi/conda lockfile, named in LOG.md |

## References and external data

- Record every reference file in `references.yaml` (or the pipeline params): assembly, source, release, URL, MD5/SHA256. Verify checksums on use.
- Never download "latest". Name the release.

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
