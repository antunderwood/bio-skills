# Setup details

- **Language per step:** from `.bio-skills.yaml` `languages`; with no yaml (the light path) take it from the request or the scoping note. If both languages are listed and the step could go either way, ask, recommending whichever has the established method (R for DESeq2, edgeR or limma; Python for scanpy).
- **Substituted tools:** if the recommended language's toolchain is not installed, say so, offer the equivalent in the other language (for example pydeseq2 for DESeq2), log the substitution as a choice, and mark any numeric difference from the reference tool as a risk.
- **Environment:** Python via a uv project (`uv init --bare`, `uv add` the dependencies, commit `uv.lock`, record `python -V`); R via `renv` (`bio-repro`).
- **Downloads:** record each downloaded dataset in `references.yaml` with its checksum. Raw downloads and large derived tables (over 1 MB) are gitignored and regenerated; commit only the checksums.
- **Code style:** prefer scripts or Quarto documents (`.qmd`) run top to bottom over notebooks executed out of order. Mixed projects exchange data through files (Parquet, CSV, h5ad, RDS with a stated schema), never through in-memory bridges in final code.
