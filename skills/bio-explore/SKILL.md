---
name: bio-explore
description: Exploratory or bespoke analysis loop. Frames the question, keeps a lab log of hypotheses, decisions and results, separates exploratory from confirmatory work, and marks code for later formalisation. Also runs Workflow 7, reproducing a published result. Use when the answer's shape is not yet known, or to re-derive a paper's numbers.
disable-model-invocation: true
---

# bio-explore

Spec-first does not fit work whose answer is unknown. This skill keeps exploration honest and traceable instead of forcing a spec.

## Setup (first call in a project)

1. Read `.bio-skills.yaml`, GLOSSARY.md, ADRs. Apply `bio-data-policy`.
2. Create `analysis/LOG.md` if missing (template below) and `analysis/explore/` for scratch code.
3. Pick the language per step from `.bio-skills.yaml` `languages` (ask if both are listed and the step could go either way; recommend whichever has the established method, e.g. R for DESeq2/edgeR/limma, Python for scanpy). Environment: Python via a uv project, R via `renv` (`bio-repro`). Prefer scripts or Quarto documents (`.qmd`) run top to bottom over notebooks executed out of order. Mixed projects exchange data through files (Parquet, CSV, h5ad, RDS with a stated schema), never through in-memory bridges in final code.
4. If there is no scoping note in `docs/scoping/` for this question, stop and recommend `/bio-grill` first: it classifies the task and runs the discovery sweep (prior art, data surprises, cost of being wrong). Otherwise read the note, then grill briefly (`bio-grilling`, at most five questions): the question as a falsifiable statement; the design (conditions, replicates, batches, known confounders); what result would change the conclusion; what is already decided.

## Loop

For each step:

1. **Write the intent in LOG.md first:** hypothesis, method, what result would support or refute it.
2. **Inspect before computing** (`bio-inspect-data`). Check sample sheet against data: counts per condition, batch by condition cross-tab, missingness.
3. **Run the analysis** in a script or notebook under `analysis/explore/`, using the environment pinned by `bio-repro`. Set seeds.
4. **Sanity checks every time:** known positive controls behave as expected (e.g. sex genes separate by sex, housekeeping genes stable); the effect is not explained by batch, depth, or a single sample; numbers add up (inputs vs outputs).
5. **Log the result** with the exact command or cell, output path, and a one-line interpretation. Mark it `exploratory`.
6. **Decisions** (filters, thresholds, model) go to ADRs, not just the log.
7. Quick looks use `bio-figure-craft` (Python) or `bio-figure-craft-r` (R) defaults; publication figures go through `/bio-figure` later.

## Reproduction mode (Workflow 7)

Use when the scoping note's workflow is 7 Reproduction. The paper is the hypothesis and its published numbers are the oracle.

1. **Fix the target before running anything.** In LOG.md list each table, figure or number to reproduce, with the paper's PMID or DOI, and the tolerance that counts as reproduced (e.g. counts within 1%, same top 10 genes, p-values within an order of magnitude). Do not change it afterwards without logging a post hoc change.
2. **Take inputs from the paper.** Data accessions, tool versions, reference and annotation releases. Anything the paper leaves unstated is logged as a **choice** with the alternatives considered, not assumed silently.
3. **Public data only in context.** Under `restricted`, anything controlled-access is run by the human, who reports aggregates (`bio-data-policy`).
4. **Differences are findings.** If a number differs beyond tolerance, log candidate causes (version, filter, reference, unstated parameter) and test them one at a time, counting each as a comparison tried. Never tune parameters until the numbers match: that is curve fitting, not reproduction.
5. **Close each target** as `reproduced`, `diverged` (with the best-supported cause) or `not reproducible` (inputs or methods unavailable). Agreement shows the method was followed, not that the paper is right.

## Guarding against self-deception

- Count and log every test or comparison tried, not just the ones that worked. Report the number when presenting results.
- If a threshold or method is changed after seeing results, log it explicitly as a post hoc change.
- Before calling a result confirmed, ask: was the analysis plan fixed before looking? If not, it is exploratory and must be labelled so.
- Prefer effect sizes with intervals over p-values alone.

## Exit

When a result matters (goes in a paper, is reused, or feeds a pipeline), suggest `/bio-formalise`. When pausing, suggest `/bio-handoff`.

## LOG.md template

```markdown
# Analysis log

## YYYY-MM-DD: <short title>
- Hypothesis:
- Method / command:
- Result (path):
- Interpretation:
- Status: exploratory | confirmed | abandoned (reproduction: reproduced | diverged | not reproducible)
- Tests tried so far in this question: N
```
