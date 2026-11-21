# Convention reference

## Coordinates by format

| Format / field | Base | Interval | Notes |
| --- | --- | --- | --- |
| BED | 0 | half-open `[start, end)` | length = end - start; zero-length allowed (insertion point) |
| bedGraph, narrowPeak | 0 | half-open | as BED |
| GTF / GFF3 | 1 | closed `[start, end]` | length = end - start + 1 |
| VCF POS | 1 | point | indels: POS is the base before the event (padding base) |
| SAM POS | 1 | point (leftmost aligned base) | |
| BAM internal / htslib / pysam `reference_start` | 0 | half-open | pysam converts for you; raw BAM does not |
| PSL | 0 | half-open | |
| Wiggle (fixedStep/variableStep) | 1 | | |
| samtools / bcftools region strings `chr1:100-200` | 1 | closed | |
| UCSC browser display | 1 | closed | UCSC tables are 0-based |
| Ensembl | 1 | closed | |
| Python slicing, numpy | 0 | half-open | |
| R / Bioconductor GRanges | 1 | closed | rtracklayer converts BED on import |
| noodles (Rust) `Position` | 1 | | `noodles_core::Position` is 1-based by type |
| rust-htslib record `pos()` | 0 | | |

Other languages: Julia and MATLAB are 1-based (Julia ranges are closed); Perl, Java and Go indexing is 0-based (Go slices are half-open); C and C++ pointer offsets are 0-based.

Conversion 1-based closed → 0-based half-open: `start0 = start1 - 1`, `end0 = end1`.

## Genome builds: quick identification

| Assembly | chr1 length (bp) | Contig style typical of source |
| --- | --- | --- |
| GRCh38 / hg38 | 248,956,422 | UCSC and GENCODE: `chr1`; Ensembl: `1` |
| GRCh37 / hg19 | 249,250,621 | UCSC: `chr1`; Ensembl/1000G b37: `1` |
| GRCm39 / mm39 | 195,154,279 | |
| GRCm38 / mm10 | 195,471,971 | |
| T2T-CHM13 v2.0 | 248,387,328 | `chr1` |

This table is a seed, not a list. For any other assembly read the `.fai` or the `@SQ` lines and record the length of its first or largest contig in the repository; do not rely on memory for lengths.

Mitochondrion: `chrM` (UCSC) vs `MT` (Ensembl). hg19 `chrM` is not the rCRS sequence; GRCh37 `MT` is.

## Quality encodings

| Encoding | Offset | Lowest char | Era |
| --- | --- | --- | --- |
| Sanger / Illumina 1.8+ | 33 | `!` | current |
| Illumina 1.3 to 1.7 | 64 | `@` (or `B`) | legacy |

## Strand-specific RNA-seq

| Library | featureCounts `-s` | HTSeq `--stranded` | Salmon libtype |
| --- | --- | --- | --- |
| Unstranded | 0 | no | U / IU |
| Stranded, read 1 sense | 1 | yes | SF / ISF |
| Stranded, read 1 antisense (dUTP, TruSeq stranded) | 2 | reverse | SR / ISR |

Verify strandedness empirically (e.g. RSeQC `infer_experiment.py`, or Salmon auto-detect) rather than trusting metadata.

## SAM flag bits

0x1 paired, 0x2 proper pair, 0x4 unmapped, 0x8 mate unmapped, 0x10 reverse, 0x20 mate reverse, 0x40 read 1, 0x80 read 2, 0x100 secondary, 0x200 QC fail, 0x400 duplicate, 0x800 supplementary.
