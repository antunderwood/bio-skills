---
name: bio-inspect-data
description: Inspect biological data files before writing code or asking questions, within the data policy. Detects assembly, contig naming, coordinate conventions, quality encoding, sort order, strandedness hints and sample sheet consistency. Use whenever an input file is mentioned.
---

# bio-inspect-data

**The agent applies this when relevant. You do not type it.**

Facts come from the files, not from the human's memory or your assumptions. Apply `bio-data-policy` first: under `restricted`, read headers and aggregates only.

## Per format

The table covers common genomic formats. For any other format (single-cell objects such as h5ad, loom or 10x matrices, mass-spectrometry files, images, long-read raw signal or unaligned BAM, protein or structure files, tree files), inspect the same four things from its header or schema: what it claims to be, its version or release, its conventions, and its size and encoding. Note that unaligned BAM has no `@SQ` lines, so the assembly check does not apply.

| Format | Check | Safe command (aggregate or header only) |
| --- | --- | --- |
| SAM/BAM/CRAM | Assembly via `@SQ` lengths (chr1 lengths: `bio-conventions/references/conventions.md`), contig style, sort order (`@HD SO`), aligner and version (`@PG`), read groups count | `samtools view -H f.bam \| grep -v '^@RG'`; `samtools idxstats f.bam \| head`; `samtools flagstat f.bam` |
| CRAM | Reference required and its MD5s (`@SQ M5`) | header as above |
| FASTQ | Quality encoding (min char `!` → Phred+33), read length distribution, paired file count match if paired (report files that are two mates of one library as such, then ask whether they are to be treated as one sample or two), UMI or barcode in header | `seqkit stats`, length histogram; under restricted never print records |
| VCF/BCF | `##reference`, `##contig` lengths, `INFO`/`FORMAT` definitions, caller and version, sample count (not names), normalisation state | `bcftools view -h f.vcf.gz \| grep '^##'`; `bcftools query -l f.vcf.gz \| wc -l`; `bcftools stats` |
| BED | 0-based half-open; column count; contig style; sorted; zero-length intervals; header/track lines | `cut -f1 \| sort -u`; `awk '$3<=$2'` count |
| GTF/GFF3 | 1-based closed; source (GENCODE, Ensembl, RefSeq) and release from header (read it cheaply with `head`, even for a large file; if only the file name gives the release, record the source as "file name"); feature types tally; gene ID versioning (`ENSG...\.N`) | `grep '^#!'`; feature-type tally |
| FASTA | Contig names and lengths match other inputs; `.fai` present; soft-masking | `samtools faidx`; `cut -f1,2 f.fa.fai` |
| Count matrix / tables | Dimensions, ID type (stable ID vs symbol, versioned or not), integer vs float (raw vs normalised), duplicate IDs, all-zero rows, totals reconcile with any other count file or annotation column | pandas/polars `.shape`, `.dtypes`, aggregate checks (or `awk` and `wc` in any language) |
| Table that came from a spreadsheet | Gene symbols turned into dates (`SEPT1`, `MARCH1`), lost leading zeros, IDs in scientific notation (`bio-conventions` rule 9) | count matches of a date pattern in the ID column |
| Sample sheet | Every sample has data and vice versa; conditions × batches cross-tab; replicate counts. With no batch column, cross-tabulate each candidate technical covariate (library type, lanes, depth, date) | join counts only |
| Public dataset or paper table | Stated accession range and n against the repository record; for a supplementary table, sign convention, log base, ID type and row count against the paper's text | read the record or table; compare counts; recompute one fold change from the printed values |

## Always report

- The reference actually found (assembly and annotation, or a database release), versus every entry of `reference` in `.bio-skills.yaml` (a repo may list several by role: a spike-in or host genome, a transcriptome). Compare the genome and its annotation separately, since their source and release can differ. **Any mismatch is a stop-and-tell.**
- If `controlled_access: true` in `.bio-skills.yaml`, treat the data as `restricted` whatever `data_policy` says.
- Contig naming across all inputs; mismatches between files.
- Coordinate convention per file.
- Anything surprising (unsorted, mixed encodings, missing index, duplicated IDs).

Present findings as a short table of facts. Do not ask the human to confirm facts you read; ask only about decisions the facts raise.
