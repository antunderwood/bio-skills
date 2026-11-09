---
name: bio-module-design
description: Design deep modules for bioinformatics code: small typed interfaces hiding lots of behaviour, conventions owned in one place, I/O separated from science. Adapted from Pocock's codebase-design. Use when creating modules, refactoring, or reviewing structure.
---

# bio-module-design

## Vocabulary

- **Module:** anything with an interface (function, class, crate, Nextflow subworkflow).
- **Depth:** behaviour hidden divided by interface size. Deep is good.
- **Seam:** a boundary kept on purpose so the inside can change without breaking callers. Tests sit at seams.
- **Deletion test:** if deleting this module would concentrate its complexity in one caller, it earns its place. If the complexity would just move around, the module is shallow.

## Bioinformatics shape

Most tools and analyses decompose into three layers. Keep them separate:

1. **Readers / writers** (edges): parse formats, detect and convert conventions, normalise contig names, check assembly. All convention knowledge lives here (`bio-conventions`).
2. **Domain types:** `Interval`, `Strand`, `Variant`, `Assembly`, `SampleSheet`, with invariants enforced at construction (e.g. `start <= end`, strand is an enum). Units and conventions in the type, not in comments.
3. **Science:** pure functions over domain types. No file paths, no global state, deterministic given a seed. This is where hand fixtures and property tests bite hardest.

## Heuristics

- A function that takes `(chrom, start, end, strand, is_zero_based)` wants to be a type.
- Falsy zeros: grep for `if not start` or `if start and end` on coordinates. A zero must not mean "absent"; use `is None`.
- Prefer streaming iterators over loading whole files; make memory behaviour part of the interface contract.
- Configuration (thresholds, references) enters at the top and is passed down explicitly; no reading config deep inside science code.
- In Nextflow, a module is a process or subworkflow: one tool, one responsibility, inputs and outputs as typed channels with `meta` maps.
- In Snakemake, a rule wraps one tool or one script; science lives in `workflow/scripts/` as importable, tested functions, not inline `run:` blocks.
- In R, reuse Bioconductor classes as the domain types (GRanges, SummarizedExperiment) rather than parallel data frames.
- In a WDL task, a Galaxy tool or a Julia module the idea is the same: readers and writers at the edge, typed domain objects, pure science in the middle.
- In notebooks formalised to code, the cells that compute become science functions; the cells that load become readers; the cells that plot go to `figures/`.

## When surveying a codebase

Look for: conventions handled in more than one place; raw tuples crossing modules; science functions that open files; copy-pasted parsing; shallow wrapper modules. Report candidates and let the human choose (a survey, not a rescue).
