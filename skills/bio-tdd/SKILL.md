---
name: bio-tdd
description: Red-green-refactor for bioinformatics with an independent oracle. Builds one vertical slice at a time, tests at agreed seams, and requires expected values that do not come from the implementer alone. Use for any feature or bug fix in package, tool or pipeline code.
---

# bio-tdd

Adapted from Matt Pocock's `tdd`, with one addition that matters most in bioinformatics: **the oracle problem**. If the same agent writes the code and the expected values from one misunderstanding, the tests pass and the science is wrong.

## Oracle hierarchy (use the strongest available)

1. **Hand-verified fixture.** Tiny input (a handful of reads, intervals, or variants) where a human computed or confirmed the expected output. The human signs off in the PR or ticket. Strongest for logic.
2. **Simulation with known truth.** Generate data where the answer is known by construction (simulated reads from a known genome with known variants or expression). See `bio-fixtures`.
3. **Community truth set.** e.g. GIAB for small variants, published benchmark datasets. Compare with the standard tool (e.g. `hap.py`) and a stated tolerance.
4. **Differential test against an established tool** (bedtools, samtools, bcftools, a published package), pinned version, stated tolerance. Agreement is evidence, not proof; both can share a bug class. Run the tool on the edge cell first: many tools mishandle zero-length intervals and other edges, and a tool that is wrong there is not an oracle for it.
5. **Invariant / property tests** (hypothesis, proptest, or a seeded loop where the language has no property library): properties that must hold for all inputs. See `references/invariants.md`.
6. **Characterisation (snapshot) tests.** Prove "unchanged", never "correct". Use only to protect behaviour during refactors or ports, alongside at least one of 1 to 4.

When a hand fixture and the reference tool disagree, investigate: do not pick one. State which levels each slice uses. A slice tested only at level 6 is not done. The exception is the characterisation-harness ticket in Maintenance or a port (while parity is partial, compare only the part ported so far): it is done when it is green on the unmodified code and a deliberate mutation turns it red; the change tickets that follow need levels 1 to 4. State who signed off any hand-computed expected values; if nobody has, label the PR "oracle unsigned".

## Benchmarking against a truth set

When the code compares calls with a truth set, settle these before building: confident regions applied to both sides (and how many truth records fall outside them); FILTER policy; duplicate records; representation and normalisation (exact match or haplotype-aware); allele-level or genotype-level matching; sample handling; and stratified denominators. A comparison derived from the truth itself checks bookkeeping, not accuracy; an established comparer (hap.py, vcfeval) is the real oracle.

## Loop

1. **Pick the next vertical slice** from the ticket. Agree the seam (public function, CLI, or Nextflow process).
2. **Red:** write one failing test at the seam with oracle-derived expected values. Run it; confirm it fails for the right reason. If the slice needs no new code because the tracer was already general, a test that passes first time is acceptable when a deliberate mutation turns it red.
3. **Green:** the simplest code that passes. Run the whole suite plus the feedback-loop command. If the suite is already red (for example it needs downloaded data), record the baseline failure set before changing anything and assert the same set afterwards. The feedback-loop command must override pytest `addopts` or `testpaths` that widen its scope.
4. **Refactor** with the tests green. Apply `bio-module-design`.
5. **Edges, every time a slice touches coordinates or sequences:** first base of a contig, last base, zero-length interval, minus strand, empty input, gzipped input, multi-allelic site, overlapping features.
6. Repeat.

## The browser seam: TypeScript and WASM oracles

For a client-side web app (`bio-webapp`) the seams are the typed parse and score modules (Vitest, no DOM) and the built page (Playwright). The oracle rules above apply unchanged, with these additions:

- **Expected values come from outside the language of the code under test.** For TypeScript or WASM parsers and scorers use a hand-verified fixture (level 1) or a differential test (level 4) against `bedtools`, `samtools`, awk or a Python script, run from the Vitest test on a shared fixture. A TypeScript expectation computed by TypeScript is not an oracle.
- **A WASM module is a port.** Keep the TypeScript implementation (or the reference tool) as the oracle until the module matches it on the shared fixture; the same fixture then feeds the TypeScript test, the native Rust test and the in-browser test. See `bio-rust-tool`.
- **Show the test can fail.** Mutate the scorer and see the differential test red, then restore. A boundary cell (zero-length interval, first or last base, strand flip) that the reference mishandles needs a hand-worked value instead.
- **Timing is not a test.** Speed claims go in the spec as a measurement (`bio-webapp`), not in the suite.

## Anti-patterns (from Pocock, plus bio)

- A simulator or generator that imports the code under test, or computes its expectations the same way. Use a different algorithm (for example brute-force sets), and say that a simulation derived from the truth checks bookkeeping, not accuracy.
- Tests coupled to internals (mock-heavy, asserting private calls). Test behaviour at the seam.
- Expected values copied from the current output without verification.
- Fixtures subsampled from restricted data. Never.
- Fixtures too big to reason about. If a human cannot check the expected output by eye, it is not level 1.
- Comparing floats with `==`. Use tolerances stated in the spec.
- Disabling or loosening a failing test without saying why.
