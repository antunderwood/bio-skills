# Per-workflow checklists

Phase 3 of `bio-scope`: read only the section for the chosen workflow. Ask in rounds as `bio-interview` describes.

## Checklists

**Package, Python:** public API (functions and types users import); CLI or library or both; supported Python versions; heavy dependencies to avoid; distribution (PyPI, bioconda).

**Package, other language:** public API; CLI or library or both; supported runtime versions, test framework, formatter and linter, lockfile and environment, distribution channel and CI (the stack contract in `bio-setup/references/stack-contract.md`).

**Package, R:** exported functions and the Bioconductor classes they take and return; R and Bioconductor release; target (GitHub only, CRAN, or Bioconductor); heavy dependencies to avoid.

**Rust tool:** new tool or port; if a port, the reference tool and version whose behaviour we must match, and where we intend to differ; per behaviour, whether output must match exactly, within a tolerance, or may differ; what counts as well-formed input (what the reference accepts, not only what the spec allows) and the malformed-input policy; where a benchmark input will come from; I/O crates (noodles, rust-htslib); threading model; target platforms. Changing an existing Rust codebase is the Maintenance workflow.

**Pipeline, Nextflow:** (see `references/pipeline-contract.md` for the rules shared with every engine) stages and the tools for each; which nf-core modules to reuse; sample sheet schema; where it will run and the container engine (the `execution` block: local, Slurm or cloud; Docker, Apptainer, Podman, conda or none); resume behaviour; the test profile's data.

**Pipeline, other engine (WDL, CWL, Galaxy, Make):** the engine and its runner; stages and the tool for each; sample sheet and parameter schema; where it will run and the container engine; the test data. Follow `references/pipeline-contract.md`.

**Pipeline, Snakemake:** rules and the tool for each; which Snakemake wrappers to reuse; config and sample sheet schemas; where it will run and how software is deployed (the `execution` block: local, Slurm or cloud; conda, Apptainer, container or none); conda envs vs containers; the `.test` data. If the engine is not yet chosen, that is the first question and a decision record.

**Analysis:** language (Python, R, another, or several, and which steps in which); the question as a statement that could be shown wrong; experimental design (conditions, replicates, batches, confounders); statistical model and multiple-testing correction; what result would change the conclusion; how much is exploratory vs confirmatory; replicates per group and whether the design can detect the expected effect; for machine-learning questions, how train and test are split (so test data does not leak into training via homology, chromosome or patient). Keep this short: `/bio-explore` continues it.

**Figures:** language and library (matplotlib and ggplot2 have craft skills; any other follows the `bio-figure` rules by hand); the single claim each figure supports; the journal and its size limits (mm) and font rules; colour-blind-safe palette; which statistics are shown and how; source data requirements. Keep this short: `/bio-figure` continues it.

**Web app:** read `bio-webapp` first; its rules shape the questions. First settle the data-flow policy (see `bio-webapp`): nothing leaves the browser (recommended, and the default when users load their own files) or requests to named public services carrying no user data; anything that sends user data to a server needs re-scoping. Record it as a decision record (`Kind: engineering`, status `proposed`; with no `docs/decisions` yet, create it from `skills/bio-setup/references/decision-template.md`). A later change of policy or a backend proposal supersedes it. Ask which kind (results explorer or public calculator), inputs and size limit, what is shipped versus user-supplied, genome build and coordinate conventions, the data contract for each view, prior art, genome view, theming, hosting (GitHub Pages by default), and how the browser test will enforce the policy. Keep this short: `/bio-spec` continues it.

**Maintenance:** the change wanted (fix, refactor or extension) and the behaviour that must not change (the regression test for the fix is always added and is not a question); the stack and its existing tests; whether outputs may change numerically (a fix that brings output in line with its documented or expected behaviour needs a changelog entry; a deliberate change of method, default or threshold needs a changelog entry and a decision record); which test boundaries exist today (survey with `bio-module-design` before any edit); the test that freezes current output, written first. Follow the existing repo's layout and tools; do not plan a migration to this set's stack.

**Reproduction:** the paper (PMID or DOI) and the exact tables, figures and numbers to reproduce; the tolerance that counts as reproduced; public data accessions and tool versions the paper states, and what it leaves unstated; the tolerance stated both ways (recall and precision), since a one-sided overlap criterion is trivially met by a permissive method; where your method or data will differ from the paper's (a divergence table in the scoping note); anything controlled-access, which the human runs under `bio-data-policy`. Keep this short: `/bio-explore` continues it.
