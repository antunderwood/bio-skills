---
name: bio-diagnose
description: Disciplined loop for hard bugs, wrong results and performance regressions in bioinformatics code. Builds a reliable pass/fail signal first, minimises the input to a region or record, hypothesises, instruments, fixes and adds a regression test. Adapted from Pocock's diagnosing-bugs.
---

# bio-diagnose

Once there is a signal that reliably catches the bug, the rest is narrowing down. Build the signal before forming theories.

## Loop

1. **Signal.** A single command that prints PASS or FAIL for the bug, in seconds. For wrong results: compare against an oracle (hand-computed value, reference tool output, known truth). For crashes: the failing invocation. For performance: a timed run with a threshold.
2. **Minimise the input**, keeping the signal failing:
   - Other data: bisect by sample, batch, feature range or record range.
   - Genomic: bisect regions (`samtools view f.bam chr1:1-50000000`, then halve), then reads (`samtools view -s`), then a single record.
   - Samples: drop samples until one remains.
   - Pipelines: run the single failing process with its `.command.sh` in the work directory.
   - Under `restricted` policy, the human runs minimisation on real data and reports which region and how many records still fail; you then reproduce the pattern synthetically with `bio-fixtures`.
3. **Check conventions first.** Before deeper theories, run the `bio-conventions` checklist on the minimised case: most wrong results are a coordinate, build, contig name, strand or encoding mismatch.
4. **Hypothesise** at most three causes, ranked. For each, the observation that would confirm or kill it.
5. **Instrument** to test the top hypothesis (logging at boundaries, assertions on invariants, comparing intermediate files with a reference tool, viewing the region in IGV for alignments).
6. **Fix** the root cause, not the symptom. If the root cause is in public API that others may rely on, prefer a caller-side fix and record the API change as a separate decision.
7. **Regression test:** turn the minimised case into a fixture and a test at the seam (`bio-tdd`). It must fail before the fix and pass after.
8. Record in the ticket or PR: signal, minimal case, cause, fix. If the cause was a convention mismatch, add it to `bio-conventions` checks or GLOSSARY.md.

## Performance regressions

Signal = runtime or peak memory on a fixed realistic input (e.g. one chromosome) with a threshold. Profile (py-spy, scalene, cargo flamegraph, Nextflow trace report) before changing code. Fix the biggest cost first and re-measure.
