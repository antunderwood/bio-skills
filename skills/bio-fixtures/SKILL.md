---
name: bio-fixtures
description: Build small, checkable test fixtures for bioinformatics code: hand-written minimal files, simulated data with known truth, or subsampled public data. Respects data policy (never real restricted data). Use when a test, tracer bullet or pipeline test profile needs input data.
---

# bio-fixtures

## Kinds of fixture

| Kind | Use for | How | Policy |
| --- | --- | --- | --- |
| Hand-written minimal | Logic, edge cases, level-1 oracle | Write SAM/VCF/BED/GTF text by hand, 3 to 20 records, convert with samtools/bcftools/bgzip | any |
| Synthetic reference | Anything needing a genome | Random or toy contigs of 1 to 50 kb with chosen features | any |
| Simulated reads with truth | Aligners, callers, quantifiers | Simulate reads from the synthetic reference with known variants or expression (a simulator for your platform, for example wgsim, ART or mason for short reads, badread or pbsim3 for long reads, Splatter or scDesign for single-cell counts, in-silico digestion for peptides) and keep the truth file | any |
| Public subsample | Realism, format quirks | Region or read subset of a public dataset (e.g. a GIAB sample on a 100 kb region, an nf-core test-datasets file) | open data only; record accession and licence |
| Real restricted data | never in the repo | the human runs checks locally and reports aggregates | n/a |

## Rules

1. **Size:** each fixture under 1 MB, whole fixture directory under 20 MB unless the user approves. Tracer-bullet runs finish within `feedback_loop.max_seconds`.
2. **Generated, not hand-edited binaries.** Store the text source and a small generator script in any language (for example `make_fixtures.py` or `.sh`) that rebuilds BAM/CRAM/BCF/indexes (or FASTQ from text with deterministic compression such as `gzip -n`) with a fixed seed.
3. **Truth beside data.** Every simulated fixture ships its truth (`truth.vcf`, `truth_counts.tsv`) and a README of how it was made.
4. **Provenance:** `tests/fixtures/README.md` lists each fixture: kind, source/accession, licence, generator command, what it is meant to exercise. Fixtures under about 200 bytes may live inline in the test with provenance in the docstring; in Maintenance follow the repo's existing test layout.
5. **Edge cases on purpose:** include minus-strand features, a contig with `chr` and one without if naming is under test, a zero-length interval, a multi-allelic site, an unmapped read, a duplicate, a read spanning an exon junction, as relevant.
6. **Match the declared convention** in `.bio-skills.yaml` (assembly naming, contig style) unless the test is about mismatches.
7. nf-core test-datasets are a good source for pipeline test profiles (Nextflow or Snakemake `.test`); pin them by commit.
8. In R projects, put fixtures under `tests/testthat/fixtures/` with a `make_fixtures.R`; Bioconductor data packages (e.g. `pasilla`, `airway`) are public and fine as realistic fixtures under any policy.
