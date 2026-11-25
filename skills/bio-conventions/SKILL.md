---
name: bio-conventions
description: Guard against silent scientific errors from convention mismatches. Checks coordinates, genome builds, contig names, strand, quality encodings, IDs and units at every boundary. Use when writing or reviewing code that reads, converts or writes genomic data.
---

# bio-conventions

**The agent applies this when relevant. You do not type it.**

Most wrong-but-plausible bioinformatics results come from a convention crossing a boundary unconverted. For every boundary in the change (file in, file out, library call, join between tables), state the convention on each side and how it is converted. See `references/conventions.md` for the reference table.

## Rules

1. **One internal convention, converted at the edges.** Internally use a typed representation (0-based half-open everywhere internally, so intervals need no `convention` field) and convert only in readers and writers. Never pass raw `(chrom, start, end)` tuples across module boundaries.
2. **Build is data, not an assumption.** Carry assembly name and annotation release through the program; refuse to join or compare inputs whose builds or annotation releases differ. Check contig lengths, not only names. With more than one reference in play (a spike-in, a second species in a xenograft, a host), give contigs a per-reference prefix so names cannot collide (human `chr1` and mouse `chr1`), and keep each reference's results separate until a rule says otherwise.
3. **Contig names are normalised in one place** with an explicit mapping, never by ad hoc string stripping of `chr` (it breaks `chrM` vs `MT`, and alt/decoy contigs). If two inputs share no contig, fail loudly: a silent zero is a wrong result.
4. **Strand is an enum** (`+`, `-`, `.` / unknown), never a boolean. Reverse complement applies only where strand says so.
5. **IDs:** join on stable IDs, not symbols. When the only key is a symbol (a published table, for example), record the symbol source and date, fall back to coordinates with a stated overlap rule, report unmapped and one-to-many genes, and exclude the unmapped from denominators. Decide whether versions (`.12`) are kept or stripped and do it in one place.
6. **Quantities carry units** in names or types: `depth`, `fraction`, `phred`, `log2fc`, `tpm`, `bp`.
7. **Every conversion has a round-trip test** (convert there and back, get the original) and a hand-checked example at the edges (position 1, last base of a contig, zero-length interval, minus strand).
8. **Tables are conventions too.** State the orientation (features by samples or the reverse), the header and ID columns, any summary rows (for example `__no_feature` rows in count tables), and the units, and test the reader on each.

9. **Spreadsheets corrupt IDs.** Never pass gene lists, sample sheets or result tables through Excel. When a table has been through a spreadsheet, check for gene symbols turned into dates (`SEPT1`, `MARCH1`; HGNC renamed many of these in 2020, for example to `SEPTIN1` and `MARCHF1`), IDs that lost leading zeros, and long numbers turned into scientific notation.
10. **Tools and their options are facts, not memory.** Before using a tool's option, check it in that tool's `--help` or documentation for the installed version, and record the version. Never write placeholder output or report success without checking that the expected output exists and is not empty.

If a tool has no coordinates (for example read-level QC metrics), say "no coordinate boundary here" and check the remaining conventions: units, fractions against percentages, and what is in each denominator.

## SAM flags

Bit values are in `references/conventions.md`. Primary means neither 0x100 nor 0x800. QC-fail is usually a separate column, not a filter. Duplicate counts may include secondary and supplementary records. For a port, "well-formed" means what the reference tool accepts.

## Web apps

The same rules apply in a client-side app, with one boundary module between files and the screen: see `bio-webapp`.
