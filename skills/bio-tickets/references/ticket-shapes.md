# Typical ticket lists by project type

Adapt, do not copy blindly.

- python-package or r-package: first version (CLI reads test input file, writes output) → core algorithm on a hand-written test input file → tests of rules that must always hold → edge formats (gz, CRAM, empty input) → performance on realistic size → packaging. For R, add Bioconductor class round-trips (import, `seqinfo` set, export) as an early ticket and a vignette ticket last.
- rust-tool (port): characterisation script against the reference tool → first version → one ticket per behaviour for parity → deliberate divergences (each with a decision record) → benchmarks.
- nextflow-pipeline or snakemake-pipeline: test profile (Snakemake: `.test` config + schemas) + sample sheet + one step end to end → one ticket per added stage, each extending the test profile → resume and failure handling or execution profiles → full-size run on real infrastructure (human).
- maintenance (existing code, any stack): characterisation script and `bio-module-design` survey (recorded in the scoping note; CI wiring may be deferred to the PR) → one ticket per behaviour change, each with a test pinning the new behaviour and a decision record if numeric output changes by a deliberate change of method, default or threshold (a bug fix needs only a changelog entry) → changelog and `bio-repro` check.
- analysis and reproduction: not ticketed by default; use `/bio-explore`. Ticket only the formalisation work.
- figures: one ticket per figure, plus one for shared style.
- other language or engine: first version → core logic on a hand-written test input file → rules that must always hold → edge inputs → performance on realistic size → distribution, following `bio-setup/references/stack-contract.md`.
