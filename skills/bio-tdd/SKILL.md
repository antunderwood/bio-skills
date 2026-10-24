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
4. **Differential test against an established tool** (bedtools, samtools, bcftools, a published package), pinned version, stated tolerance. Agreement is evidence, not proof; both can share a bug class.
5. **Invariant / property tests** (hypothesis, proptest): properties that must hold for all inputs. See `references/invariants.md`.
6. **Characterisation (snapshot) tests.** Prove "unchanged", never "correct". Use only to protect behaviour during refactors or ports, alongside at least one of 1 to 4.

State which levels each slice uses. A slice tested only at level 6 is not done.

## Loop

1. **Pick the next vertical slice** from the ticket. Agree the seam (public function, CLI, or Nextflow process).
2. **Red:** write one failing test at the seam with oracle-derived expected values. Run it; confirm it fails for the right reason.
3. **Green:** the simplest code that passes. Run the whole suite plus the feedback-loop command.
4. **Refactor** with the tests green. Apply `bio-module-design`.
5. **Edges, every time a slice touches coordinates or sequences:** first base of a contig, last base, zero-length interval, minus strand, empty input, gzipped input, multi-allelic site, overlapping features.
6. Repeat.

## Anti-patterns (from Pocock, plus bio)

- Tests coupled to internals (mock-heavy, asserting private calls). Test behaviour at the seam.
- Expected values copied from the current output ("golden" without verification).
- Fixtures subsampled from restricted data. Never.
- Fixtures too big to reason about. If a human cannot check the expected output by eye, it is not level 1.
- Comparing floats with `==`. Use tolerances stated in the spec.
- Disabling or loosening a failing test without saying why.
