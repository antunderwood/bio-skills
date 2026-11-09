---
name: bio-data-policy
description: Rules for what an agent may read, copy, print or commit from biological data, based on data_policy in .bio-skills.yaml (restricted or open). Use before reading any data file, writing fixtures, filing issues, or producing figures from real data.
---

# bio-data-policy

Anything you read enters the model's context and may be copied into tests, issues, commits or chat. This skill decides what is allowed.

Restricted data is anything that is not public or not cleared for the agent by its owner or custodian: personal, clinical or controlled-access data, and also commercially confidential or unpublished data, whatever the species. A custodian may forbid any hosted model: then the human runs everything and reports aggregates, which is `restricted` taken to its limit.

## Determine the policy

1. Read `.bio-skills.yaml` → `data_policy`.
2. Missing file, missing key, or any value other than `open` → **restricted**.
3. A per-directory override is allowed only through `data_policy_overrides:` in the same file (e.g. `public/: open`). Never infer openness from a filename, README or comment. A statement by the user, or a public registry listing (Bioconductor, GEO, SRA), counts as provenance for a public dataset.

## restricted

Allowed into context:

- File headers and metadata: SAM/BAM/CRAM `@SQ`, `@RG` (without SM values), `@PG`; VCF `##` meta lines and column names (without sample names); GTF/GFF source and feature-type tallies; schema of tables; and the equivalent metadata-only view of any other format (column names of an h5ad `.obs`, an mzML header, OME-TIFF metadata).
- Aggregate numbers: record counts, contig lists, length distributions, quality-encoding detection, summary statistics over at least 20 samples.
- Outputs of tools run locally, if reduced to aggregates before printing.

Not allowed into context, issues, commits, fixtures, or chat:

- Individual records (reads, variant rows, per-sample values).
- Sample, subject, or donor identifiers. Replace with stable hashes or `S01, S02` mappings kept outside the repo.
- Per-individual genotypes, phenotypes, or clinical fields.
- Subsets of real data as test fixtures. Use `bio-fixtures` to make synthetic or public ones.

How to work:

- Wrap inspection commands so they print only aggregates, e.g. `samtools view -H x.bam | grep -v '^@RG'`, `bcftools view -h x.vcf.gz | grep '^##'`, `bcftools query -l x.vcf.gz | wc -l`.
- When a bug only reproduces on real data, ask the human to run the minimisation steps locally and report aggregate results, or reproduce the failure synthetically.
- Figures from restricted data are produced by code the human runs; the agent sees the rendered figure only if it shows no individual-level data, otherwise only a description.

## open

- Records may be read, subsampled into fixtures (keep each fixture under 1 MB), and quoted in issues.
- Record provenance for every fixture: accession, URL, licence, command used to subsample.
- Still never commit files over 1 MB without the user's approval.

## Runtime (client-side web apps)

The policy above governs the agent. A shipped web app has its own runtime rule, and the two do not trade off.

- A client-side app may never transmit user data: no upload, no analytics, no third-party request carrying anything derived from a loaded file. Processing stays in the browser (`bio-webapp` egress test).
- The agent still never reads real restricted records, even to test the app. A user's file is handled by the app in the user's browser, not by the agent.
- Fixtures for the app are hand-written, simulated or public with provenance recorded (`bio-fixtures`), whatever the policy.
- Shipped reference or precomputed data files are public or derived from public data, carry provenance (`bio-repro`), and are never subsets of restricted records.

## Always

- No personal data about people in any output, whatever the policy.
- Fixtures from public benchmark suites and published datasets count as open data even in a `restricted` repo, if provenance and licence are recorded. A small public dataset (cell lines, a GEO series) may be set `open` for the whole repo; record the ADR (in light mode, one line in the scoping note instead). Reading such data is then allowed as under `open`.
- If you are unsure whether something is allowed, treat it as restricted and ask.
- If you notice restricted data already in the repo or an issue, stop and tell the human; do not copy it further.
