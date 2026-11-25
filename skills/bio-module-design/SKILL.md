---
name: bio-module-design
description: Structure bioinformatics code so each part takes a few clear inputs and does a lot behind them, conventions are handled in one place, and file reading and writing is kept apart from the science. Use when creating modules, refactoring, or reviewing structure.
---

# bio-module-design

**The agent applies this when relevant. You do not type it.**

## Vocabulary

- **Module:** any piece of code other code calls: a function, class, crate or Nextflow process or subworkflow. Its **inputs and outputs** are what callers see.
- **Good module:** a few inputs and outputs, a lot done inside. A wrapper that only passes its inputs on adds nothing.
- **Test boundary:** a place kept stable on purpose so the inside can change without breaking callers. Tests sit here.
- **Removal test:** if removing a module would force its work to be copied into its callers, it earns its place. If the work would just move around, merge it away.

## Bioinformatics shape

Most tools and analyses decompose into three layers. Keep them separate:

1. **Readers / writers** (edges): parse formats, detect and convert conventions, normalise contig names, check assembly. All convention knowledge lives here (`bio-conventions`).
2. **Small records that check themselves:** `Interval`, `Strand`, `Variant`, `Assembly`, `SampleSheet`, each refusing invalid values when it is made (for example `start <= end`, strand only `+`, `-` or unknown). Units and conventions live in the record, not in comments.
3. **Science:** functions that compute only from their inputs (these records). No file paths, no hidden state, the same output every run given a seed. This is where hand-checked test inputs and rule-based tests (`bio-tdd`) catch the most.

## Heuristics

- A function that takes `(chrom, start, end, strand, is_zero_based)` wants to be a record.
- Zero treated as missing: in Python and R a 0 can read as false, silently dropping position 0. Search for `if not start` or `if start and end` on coordinates; test for missing explicitly (`is None`).
- Prefer reading files record by record over loading them whole, and state the memory use a caller can expect.
- Configuration (thresholds, references) enters at the top and is passed down explicitly; no reading config deep inside science code.
- In Nextflow, a module is a process or subworkflow: one tool, one responsibility, inputs and outputs as channels carrying a `meta` map (the sample's details) plus its files.
- In notebooks formalised to code, the cells that compute become science functions; the cells that load become readers; the cells that plot go to `figures/`.

## When surveying a codebase

Look for: conventions handled in more than one place; bare `(chrom, start, end)` tuples passed between modules; science functions that open files; copy-pasted parsing; wrappers that add nothing. Report candidates and let the human choose (a survey, not a rescue).
