# Pre-release review

Reviewed 26 Oct 2026. Web claims were gathered by research agents; anything marked UNVERIFIED was not confirmed against a primary source. Dataset sizes and accessions should be re-checked when the smoke test is run.

## Verdict

Bio Skills is a process layer for authoring and verifying code and analyses. It is not a library of bioinformatics tasks, and should not be described as covering them.

## Coverage

| Area | Fit |
| --- | --- |
| Bulk RNA-seq, ChIP/ATAC, methylation, variant pipelines, tools, packages, figures, reproduction | Clean |
| Single-cell, metagenomics, assembly, long-read and SV, GWAS, phylogenetics, multi-omics | Partial: method-specific pitfalls not covered (ancestry confounding, database versions, build-specific truth sets) |
| ML for biology, services and dashboards, HPC and cloud, Quarto reports | Fits badly: declared out of scope |
| Container building, data submission (SRA, GEO), benchmarking against truth sets | Missing |
| Clinical or regulated pipelines | Declared out of scope |

The seven kinds mix artefacts (package, pipeline, figure) with activities (analysis, maintenance, reproduction). `/bio-formalise` carries the Analysis to Package handoff.

## Gaps against published guidance

- Licence, CITATION.cff, semver, DOI deposit (Wilson 2017, FAIR4RS, nf-core guidelines).
- Benchmark methodology: confident regions, haplotype-aware comparison, stratified metrics (Krusche 2019).
- Power and replicate planning for differential expression (Schurch 2016).
- Raw data read-only and backup, keeping intermediates (Sandve 2013, Wilson 2017).
- Not adopted on purpose: RO-Crate, WorkflowHub, Dockstore, DVC, GA4GH APIs.

## Suggested improvements, by value over cost

1. A `bio-release` skill (licence, CITATION.cff, semver tied to numeric-output changes, changelog, tag, optional DOI).
2. A benchmarking mode in `bio-tdd` or `bio-fixtures`.
3. One-line additions: replicates and power plus split leakage in the Analysis checklist; container build and digest in `bio-repro`; a difference ledger and stop rule for Reproduction; bisect before fix for Maintenance; data-submission checks in `bio-handoff` (verify requirements first).
4. Technical enforcement of `restricted` (Claude Code deny rules or hooks installed by `bio-setup`), and a deliberately `restricted` pilot repo, because open data cannot test the restriction.
5. Outcome evals: seeded-bug tasks the oracle should catch (`claude plugin eval`).

## Prior art and positioning

K-Dense (177 skills), GPTomics bioSkills (hundreds of skills, shown as archived), and SciAgent-Skills are domain-knowledge libraries. Anthropic's bio-research plugin runs existing pipelines. No process-discipline set was found (absence of evidence only). Claim: a process layer, not a knowledge library. Distinctive: oracle hierarchy, restricted-by-default data policy, lab log with comparison counting, characterise before change. Do not claim breadth, measured benefit or "first".

## Smoke-test datasets

| Kind | Dataset | Size | Notes |
| --- | --- | --- | --- |
| Package | GIAB HG002 v4.2.1 GRCh38 benchmark VCF and BED, chr20 slice by tabix | tens of MB by region | Community truth set; licence UNVERIFIED |
| Rust tool | samtools `test/` as differential data (port `flagstat`) | about 17 MB | Pin a release tag |
| Pipeline | Snakemake tutorial data (yeast chromosome I, commit `b21b0248ab28d3fc1973789ef8c8e68f29c11d61`) or nf-core `modules` sarscov2 | about 18 MB / 70 KB | nf-core test-datasets is about 35 GB: never clone whole; pin branch plus SHA |
| Analysis, Figures | Bioconductor `airway` (GSE52778); `pasilla` as backup | about 25 MB / 3 MB | Check annotation release in the vignette |
| Maintenance | pyfaidx #250 (wrong record when contigs are named "1", "2"); gffutils #214 | about 12 to 27 MB | Re-check that issues are still open |
| Reproduction | To be chosen; see below | n/a | |

**Reproduction target.** INDUCE-seq is excluded by decision, so that the work is independent of BSB. CHANGE-seq (Lazzarotto 2020; SRA PRJNA625995; code `tsailabSJ/changeseq`, AGPL-3.0, ships test data) is the leading candidate, but it is cell-free, the accession-to-paper link is from GEO summaries only, and no target results table has been identified. Confirm the table, licences and a small run subset before use.

Other UNVERIFIED items: GUIDE-seq raw accession, DISCOVER-seq data and code, 10x PBMC licence, hg19 reference chromosome for any single-chromosome run.

## Sources

- Sandve 2013: https://journals.plos.org/ploscompbiol/article?id=10.1371/journal.pcbi.1003285
- Wilson 2017: https://journals.plos.org/ploscompbiol/article?id=10.1371/journal.pcbi.1005510
- FAIR4RS: https://pmc.ncbi.nlm.nih.gov/articles/PMC9562067/
- nf-core guidelines: https://nf-co.re/docs/guidelines/pipelines/overview
- Snakemake workflow catalog: https://snakemake.github.io/snakemake-workflow-catalog/docs/catalog.html
- Bioconda guidelines: https://bioconda.github.io/contributor/guidelines.html
- Krusche 2019: https://pmc.ncbi.nlm.nih.gov/articles/PMC6699627
- Schurch 2016: https://pmc.ncbi.nlm.nih.gov/articles/PMC5029462
- K-Dense: https://github.com/K-Dense-AI/claude-scientific-skills
- GPTomics bioSkills: https://github.com/GPTomics/bioSkills
- SciAgent-Skills: https://github.com/jaechang-hits/SciAgent-Skills
- Anthropic bio-research plugin: https://github.com/anthropics/knowledge-work-plugins/tree/main/bio-research
- nf-core test-datasets: https://github.com/nf-core/test-datasets
- Snakemake tutorial data: https://github.com/snakemake/snakemake-tutorial-data
- CHANGE-seq code: https://github.com/tsailabSJ/changeseq
