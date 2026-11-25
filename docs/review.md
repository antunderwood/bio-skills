# Pre-release review

Reviewed 26 Oct 2026. Web claims were gathered by research agents; anything marked UNVERIFIED was not confirmed against a primary source. Re-check dataset sizes and accessions when the smoke test is run.

## Verdict

Bio Skills is a process layer for authoring and verifying code and analyses. It is not a library of bioinformatics tasks, and should not be described as covering them.

## Coverage

| Area | Fit |
| --- | --- |
| Bulk RNA-seq, ChIP/ATAC, methylation, variant pipelines, tools, packages, figures, reproduction | Clean |
| Single-cell, metagenomics, assembly, long-read and SV, GWAS, phylogenetics, multi-omics | Partial: method-specific pitfalls not covered (ancestry confounding, database versions, build-specific truth sets) |
| ML for biology, services and dashboards, HPC and cloud, Quarto reports | Fits badly: out of scope |
| Container building, data submission (SRA, GEO), benchmarking against truth sets | Missing |
| Clinical or regulated pipelines | Declared out of scope |

The kinds reviewed here (all but Web app, added later) mix artefacts (package, pipeline, figure) with activities (analysis, maintenance, reproduction). `/bio-formalise` carries the Analysis to Package handoff.

## Gaps against published guidance

- Licence, CITATION.cff, semver, DOI deposit (Wilson 2017, FAIR4RS, nf-core guidelines). CITATION.cff is the standard file telling others how to cite software; semver is major.minor.patch version numbering.
- Benchmark methodology: confident regions, haplotype-aware comparison, stratified metrics (Krusche 2019).
- Power and replicate planning for differential expression (Schurch 2016).
- Raw data read-only and backup, keeping intermediates (Sandve 2013, Wilson 2017).
- Not adopted on purpose: RO-Crate, WorkflowHub, Dockstore, DVC, GA4GH APIs.

## Suggested improvements, by value over cost

1. A `bio-release` skill (licence, CITATION.cff, version numbers tied to changes in numeric output, changelog, tag, optional DOI).
2. A benchmarking mode in `bio-tdd` or `bio-test-files`.
3. One-line additions: replicates and power plus train/test leakage in the Analysis checklist; container build and digest in `bio-repro`; a difference log and stop rule for Reproduction; finding the breaking change before fixing it for Maintenance; data-submission checks in `bio-handoff` (verify requirements first).
4. Technical enforcement of `restricted` (Claude Code deny rules or hooks installed by `bio-setup`), and a deliberately `restricted` pilot repo, because open data cannot test the restriction.
5. Tests of whether the skills work: seeded-bug tasks the independent check should catch (`claude plugin eval`).

## Prior art and positioning

K-Dense (177 skills), GPTomics bioSkills (hundreds of skills, shown as archived), and SciAgent-Skills are domain-knowledge libraries. Anthropic's bio-research plugin runs existing pipelines. No process-discipline set was found (absence of evidence only). Claim: a process layer, not a knowledge library. Distinctive: ranked independent checks, restricted-by-default data policy, lab log with comparison counting, characterise before change. Do not claim breadth, measured benefit or "first".

## Smoke-test datasets

| Kind | Dataset | Size | Notes |
| --- | --- | --- | --- |
| Package | GIAB HG002 v4.2.1 GRCh38 benchmark VCF and BED, chr20 slice by tabix | tens of MB by region | Community truth set; licence UNVERIFIED |
| Rust tool | samtools `test/` as differential data (port `flagstat`) | about 17 MB | Pin a release tag |
| Pipeline | Snakemake tutorial data (yeast chromosome I, commit `b21b0248ab28d3fc1973789ef8c8e68f29c11d61`) or nf-core `modules` sarscov2 | about 18 MB / 70 KB | nf-core test-datasets is about 35 GB: never clone whole; pin branch plus SHA |
| Analysis, Figures | Bioconductor `pasilla` (GEO GSM461176 to GSM461181, Drosophila) | about 3.3 MB | Check in `colData` whether library type is confounded with condition (UNVERIFIED) |
| Maintenance | pyfaidx #250 (wrong record when contigs are named "1", "2"); gffutils #214 | about 12 to 27 MB | Re-check that issues are still open |
| Reproduction | Himes et al. 2014, PLoS ONE (PMID 24926665), via Bioconductor `airway` counts | about 25 MB | Method divergence expected; see below |

**Reproduction target.** Himes et al. 2014, "RNA-Seq transcriptome profiling identifies CRISPLD2 as a glucocorticoid responsive gene..." (PMID 24926665, DOI 10.1371/journal.pone.0099625, PMC4057123). Data: GEO GSE52778, SRA PRJNA229998 (16 paired-end runs, verified in ENA). The raw FASTQ totals 50.4 GB, so start from the processed gene counts in the Bioconductor `airway` package (about 25 MB). INDUCE-seq and other gene-editing studies are excluded by decision.

Read from the paper (PMC4057123, characters 0 to 100000 of the page only):
- It reports 316 differentially expressed genes after dexamethasone at "adjusted p-value < 0.05"; the up/down split is not stated.
- Table 1 lists 17 genes with mean FPKM and fold changes (for example DUSP1, KLF15, TSC22D3, PER1, CRISPLD2). Its fold-change column is headed "Ln" but the values are consistent with log2, and the caption cutoff (Q < 1E-10) is violated by two listed genes. Treat those numbers with care.
- The full list is Table S3, a supplementary file not yet read.
- The paper used TopHat 2.0.4, Cufflinks and Cuffdiff 2.0.2 on hg19 RefSeq, reporting FPKM. Whether donor was a blocking factor is not stated.

This is therefore a **method-divergent reproduction**, not an exact one: a count-based re-analysis (for example DESeq2 with cell line as a blocking factor) will not give the same 316 genes. The pass criteria should be set before running, for example: all 17 Table 1 genes recovered with the same direction, and overlap with Table S3 reported with the divergence causes logged (counts vs FPKM, annotation, donor term). That makes it a good test of the lab log and difference log, and a poor test of exact numeric agreement.

Other UNVERIFIED items: GIAB licence, 10x PBMC licence, whether `airway` counts were generated in a way comparable to the paper, Table S3 contents. No single-cell reproduction target was found (the PBMC 3k Seurat tutorial has no published results table).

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
- Himes 2014: https://pmc.ncbi.nlm.nih.gov/articles/PMC4057123/
- airway data package: https://bioconductor.org/packages/release/data/experiment/html/airway.html
