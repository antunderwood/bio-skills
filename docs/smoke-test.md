# Smoke test, 26 Oct 2026

Three kinds of work were run end to end in scratch directories by subagents that followed the skills as written and answered each question with the skill's own recommendation. These are simulated runs with no real human, in Python only (R was not installed), and nothing was written to GitHub.

| Kind | Task | Result |
| --- | --- | --- |
| Maintenance | pyfaidx: issue #250 was already closed and declined, so a zero-length BED interval bug (`chr1 0 0` treated as the whole contig) was found and fixed instead | Characterisation harness green before and after, and red under a deliberate mutation. 8 new tests red then green. The fix covers four output modes only; the review found follow-ups |
| Analysis then Figures | pasilla knock-down vs control | Library type is crossed with condition, with no confound found. 1,113 DE genes at adjusted p < 0.05 with a design of library type plus condition, but the count ranges from 481 to 1,547 when one sample is dropped. 7 samples in the package against 6 stated accessions |
| Reproduction | Himes 2014 (airway counts) | Table 1: 17 of 17 genes recovered with the same direction. Table S3 recall 98.7%. The 316-gene count diverged (3,893 found). The supplementary table's fold-change sign is reversed in all 316 rows |

## What the skills added

- The characterisation harness with a mutation check made "change nothing else" verifiable.
- The `bio-conventions` zero-length row and the edge-case loop exposed the silent whole-contig mask.
- The oracle hierarchy stopped the agent copying bedtools output, which aborts on `0 0`.
- Pre-registered targets and counted comparisons kept the Reproduction result honest.
- Fixing the model in an ADR first, plus leave-one-out, exposed the fragile DE count.
- None of the agents judged that the skills improved the analysis itself.

## Overhead

- The Maintenance route took about five times longer than a direct fix (about 10 minutes), with a better-evidenced result.
- 15 to 25 simulated questions per task, with the same tolerance, claim or venue asked up to three times.
- About a third of the process (human-genomics glossary seeding, GitHub labels for scratch repos, competitor searches) had no bearing on the result.

## Fixes applied (text changes to the skills)

- `bio-grill`: premise check, proportionate prior art per kind, skip questions the request already answers, small-fix routing, design power and split leakage.
- `bio-explore`: do not re-ask what the scoping note holds, fallback when a language is missing, uv and `references.yaml` steps, comparison definition, leave-one-out, tolerance stated both ways, candidate-cause rule, published-table checks.
- `bio-figure` and `bio-figure-craft`: per-panel tables and source data, greyscale test, default venue, palette rule, volcano reporting.
- `bio-tdd`: oracle validity at the edge, unsigned oracles, red-suite baseline, characterisation exception, "golden" removed.
- `bio-setup`, `bio-data-policy`, `bio-inspect-data`, `bio-conventions`, `bio-spec`, `bio-tickets`, `bio-fixtures`, `bio-implement`, `bio-review`, `bio-diagnose`, `bio-module-design`, `bio-python-package`: Maintenance and Reproduction variants, no-remote and organism-agnostic setup, symbol joins, scope-widening findings.
- Design doc and README now agree that a short `/bio-grill` pass runs first.

## Open

- **Light path** for small, public, self-contained tasks: a design decision, still to do.
- **Not smoke-tested:** Package, Pipeline, Rust tool, and the R stack. The `gh` steps were printed, not run.
- **Weak oracle:** the pyfaidx fix's expected values were signed off only by the agent, and its follow-ups are unresolved. This was a test of the skills, not a contribution to pyfaidx.
