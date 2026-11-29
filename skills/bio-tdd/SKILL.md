---
name: bio-tdd
description: Test-first development for bioinformatics (write a failing test, make it pass, tidy) with an independent check of the expected values. Builds one thin end-to-end piece at a time, tests at agreed test boundaries, and requires expected values that do not come from the implementer alone. Use for any feature or bug fix in package, tool or pipeline code.
---

# bio-tdd

**The agent applies this when relevant. You do not type it.**

**Write for a bioinformatician, not a software engineer**, in code comments, commit messages, pull requests, documents and chat. Say "independent check" or "expected values", never "oracle"; "test file", not "fixture"; "stand-in", not "mock" or "stub"; "restructure", not "refactor"; "gives the same result when run again", not "idempotent"; "randomised tests", not "property-based tests"; "a change broke something that worked", not "regression". If a software term is unavoidable, explain it in a few words the first time.

The loop is: write a failing test, make it pass, tidy. The addition that matters most in bioinformatics is an **independent check** of the expected values. If the same agent writes the code and the expected values from one misunderstanding, the tests pass and the science is wrong.

## Independent checks (use the strongest available)

1. **Hand-verified small test input file.** Tiny input (a handful of reads, intervals, or variants) where a human computed or confirmed the expected output. The human signs off in the pull request or ticket. Strongest for logic.
2. **Simulation with known truth.** Generate data where the answer is known by construction (simulated reads from a known genome with known variants or expression). See `bio-test-files`.
3. **Community truth set.** e.g. GIAB for small variants, published benchmark datasets. Compare with the standard tool (e.g. `hap.py`) and a stated tolerance (the allowed numeric difference). When code compares calls with a truth set, read `references/truth-sets.md` first.
4. **Comparison with an established tool** (bedtools, samtools, bcftools, a published package), pinned version, stated tolerance. Get the tool at the version already named in the request, scoping note or setup, in this order: a container already pulled or named there, then a project-local `pixi` environment from bioconda with `pixi.lock` committed, then the repo's own manager. Never `brew install`, a global conda install, or a different version; if none is available, ask which of these to use as a chip (pixi recommended). Agreement is evidence, not proof; both can share a bug class. Run the tool on the edge case first: many tools mishandle zero-length intervals, and a tool that is wrong there cannot check them.
5. **Rules that must always hold,** tested on many generated inputs (a random-input testing library such as Python's `hypothesis` or Rust's `proptest`, or a seeded loop elsewhere). See `references/invariants.md`.
6. **Characterisation tests** (record today's output, check it is unchanged). They prove "unchanged", never "correct". Use only to protect behaviour during refactors or ports, alongside at least one of 1 to 4.

When a hand-checked test input and the comparison tool disagree, investigate: do not pick one. State which levels each piece uses. A piece tested only at level 6 is not done (exception: a ticket whose only job is to add characterisation tests to existing code is done when they pass on the unmodified code and a deliberate change turns them red). State who signed off any hand-computed expected values; if nobody has, label the pull request "expected values unsigned".

## Loop

1. **Pick the next thin end-to-end piece** from the ticket. Agree the test boundary (public function, CLI, or Nextflow process).
2. **Failing test:** write one test at the boundary with expected values from an independent check. Run it; confirm it fails for the right reason. A test that passes first time is acceptable only when a deliberate change to the code turns it red.
3. **Make it pass:** the simplest code that passes. Run the whole suite plus the feedback-loop command (the fast check; make sure it runs only the fast tests: in pytest, override any `addopts` or `testpaths` that widen it).
4. **Tidy** with the tests passing. Apply `bio-module-design`.
5. **Edges, every time a piece touches coordinates or sequences:** first base of a contig, last base, zero-length interval, minus strand, empty input, gzipped input, multi-allelic site, overlapping features.
6. Repeat.

For a client-side web app, the same rules apply: see `bio-webapp`. Expected values must come from outside the language of the code under test (for example bedtools or a Python script, not TypeScript computing its own answer).

## Anti-patterns

- A simulator or generator that imports the code under test, or computes its expectations the same way. Use a different algorithm (for example brute-force sets).
- Tests that check how the code works inside (fake stand-in objects, calls to private functions) instead of what it outputs. Test behaviour at the boundary.
- Expected values copied from the current output without verification.
- Test files subsampled from restricted data. Never.
- Test files too big to reason about. If a human cannot check the expected output by eye, it is not level 1.
- Comparing floats with `==`. Use tolerances stated in the spec.
- Disabling or loosening a failing test without saying why.
