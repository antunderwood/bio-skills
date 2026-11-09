---
name: bio-conventions
description: Guard against silent scientific errors from convention mismatches. Checks coordinates, genome builds, contig names, strand, quality encodings, IDs and units at every boundary. Use when writing or reviewing code that reads, converts or writes genomic data.
---

# bio-conventions

Most wrong-but-plausible bioinformatics results come from a convention crossing a boundary unconverted. For every boundary in the change (file in, file out, library call, join between tables), state the convention on each side and how it is converted. See `references/conventions.md` for the reference table.

## Rules

1. **One internal convention, converted at the edges.** Internally use a typed representation (e.g. an `Interval` with an explicit `convention` field, or 0-based half-open everywhere internally) and convert only in readers and writers. Never pass raw `(chrom, start, end)` tuples across module boundaries.
2. **Build is data, not an assumption.** Carry assembly name through the program; refuse to join or compare inputs whose builds differ. Check contig lengths, not only names.
3. **Contig names are normalised in one place** with an explicit mapping, never by ad hoc string stripping of `chr` (it breaks `chrM` vs `MT`, and alt/decoy contigs). If two inputs share no contig, fail loudly: a silent zero is a wrong result.
4. **Strand is an enum** (`+`, `-`, `.` / unknown), never a boolean. Reverse complement applies only where strand says so.
5. **IDs:** join on stable IDs, not symbols. When the only key is a symbol (a published table, for example), record the symbol source and date, fall back to coordinates with a stated overlap rule, report unmapped and one-to-many genes, and exclude the unmapped from denominators. Decide whether versions (`.12`) are kept or stripped and do it in one place.
6. **Quantities carry units** in names or types: `depth`, `fraction`, `phred`, `log2fc`, `tpm`, `bp`.
7. **Every conversion has a round-trip test** and a hand-checked example at the edges (position 1, last base of a contig, zero-length interval, minus strand).
8. **Tables are conventions too.** State the orientation (features by samples or the reverse), the header and ID columns, any summary rows (for example `__no_feature` rows in count tables), and the units, and test the reader on each.

If a tool has no coordinates (for example read-level QC metrics), say "no coordinate boundary here" and check the remaining conventions: units, fractions against percentages, and what is in each denominator.

## SAM flags

- Bits: 0x1 paired, 0x2 proper pair, 0x4 unmapped, 0x8 mate unmapped, 0x10 reverse, 0x20 mate reverse, 0x40 read 1, 0x80 read 2, 0x100 secondary, 0x200 QC fail, 0x400 duplicate, 0x800 supplementary.
- Primary means neither 0x100 nor 0x800. QC-fail is usually a separate column, not a filter. Duplicate counts may include secondary and supplementary records.
- Established tools define behaviour for flag combinations the spec forbids, so for a port "well-formed" means what the reference accepts. Counters are 64-bit; percentages may be computed in single precision (htslib flagstat does), so match the reference's arithmetic and compare bytes.

## Browser boundary examples

In a client-side app (`bio-webapp`) the same rules apply, with one boundary module (`coords.ts`) between files and the UI.

- **Typed internal interval:** a record with contig, `start0`, `end` (half-open) and a strand enum. The parser builds it from BED (0-based) or VCF/GFF (1-based) text; the view and scoring accept only this type.
- **Declared build and contigs:** a constant lists the accepted build and contig names with lengths. A file whose header or contigs disagree fails with one line, for example "expected GRCh38 contigs named chr1 to chrM, found contig 1 on line 3". A UI that quietly strips `chr` is a bug.
- **Hand-checked edges:** BED `chr1 0 10` is bases 1 to 10 when shown 1-based; the last base of a contig of length L is internal `L - 1` and shown as `L`; a zero-length BED interval shows as an insertion point, not a base; a minus-strand feature keeps its coordinates but flips its drawing direction and its sequence.
- **Pixels are not coordinates:** one position-to-pixel function takes internal positions only. Convention conversion never happens in drawing code.
- **Display text** is produced at the boundary, so the string on screen can be compared with the fixture README.

## Checklist for review

- [ ] BED read as 0-based half-open; GTF/GFF/VCF/SAM POS as 1-based
- [ ] Conversion `start0 = start1 - 1`, `end` unchanged, tested at edges
- [ ] Assembly checked on every input against config
- [ ] Contig naming normalised once, alt/MT handled
- [ ] Strand handled explicitly; minus-strand features tested
- [ ] Quality encoding detected, not assumed
- [ ] IDs joined on stable, consistently versioned keys
- [ ] Units explicit in names or types
