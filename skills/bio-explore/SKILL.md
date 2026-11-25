---
name: bio-explore
description: Rigorous exploratory or bespoke analysis. Writes an analysis plan before the first model, keeps a lab log with counted comparisons, checks the design and controls, runs a fixed robustness set and reports effect sizes with uncertainty and a stability statement. Also runs the Reproduction workflow. Use when the answer's shape is not yet known, to explore data from your own group (unpublished, in-house), or to re-derive a paper's numbers.
disable-model-invocation: true
---

# bio-explore

**You type this:** `/bio-explore`. The agent never starts it by itself.

Spec-first does not fit work whose answer is unknown. This skill keeps exploration honest and traceable: exploration generates hypotheses, it does not confirm them. Checklists live in `references/`: `analysis-plan.md`, `robustness-checklist.md`, `count-data.md`, `setup.md`, `reproduction.md`, `data-types.md`. Literature sources for them are in `references/sources.md`.

**Data sources.** Public data, a paper's data (Reproduction), or your own group's data (unpublished, in-house). Own-group data has no published answer to check against, so the controls, robustness set and status labels carry the whole burden of trust. Its data policy is usually `restricted` (see `bio-data-policy`): read headers and aggregates only, and log which samples and metadata the human supplied.

**Modes.** Full mode is the default. Light mode is for a quick look: the plan keeps only its first seven lines, and sample QC and diagnostics take one line each (or a reason they do not apply).

## Status vocabulary

- `exploratory`: the default. Anything the data suggested, or any choice made after seeing outcome results.
- `pre-specified`: the plan was logged before any outcome-by-condition result was viewed. Inspecting the design, metadata and sample QC first is allowed.
- `confirmed`: pre-specified and tested on data not used to form the hypothesis. A frozen plan on the same data gives `pre-specified` at most, because prior knowledge of public data biases hypotheses and analyses.
- Reproduction targets close as `reproduced`, `diverged` or `not reproducible` (see Reproduction).

## Setup

1. Read `.bio-skills.yaml`, GLOSSARY.md (the project's term list) and the decision records in `docs/decisions/`, and apply `bio-data-policy`. Create `analysis/LOG.md` and `analysis/explore/`. Language, environment and download rules are in `references/setup.md`; a substituted tool is logged as a choice.
2. No scoping note in `docs/scoping/`: stop and recommend `/bio-scope`. Otherwise copy into LOG.md the answers it holds and ask (`bio-interview`, the interview skill, at most five questions) only about what it leaves open.

## Before the first model

1. **Design check with a stop rule.** Cross-tabulate condition against every technical covariate (library type, lanes, depth, date, donor). Check the design matrix is full rank. If a covariate is aliased with condition, stop and report "not separable" instead of fitting; tools can drop columns silently.
2. **Unit of replication and n.** Name the independent unit (donor, animal, culture) and n per group, and test at that unit, never per cell or read. For single-cell differential expression sum counts per sample (pseudobulk) by default (a mixed model with a donor effect is a logged alternative; the literature disagrees). With 3 or fewer replicates per group, label results hypothesis-generating: modest effects are mostly missed.
3. **Sample QC and identity** with exclusion rules written down first (library size, detected features, and identity checks against metadata where the data allows, for example sex markers). Log each excluded sample and rerun with and without it.
4. **Write the analysis plan** in LOG.md from `references/analysis-plan.md` before any model is fitted. Every later change is logged as post hoc (made after seeing results).

## Loop (each step)

1. **Intent in LOG.md first:** hypothesis, method, what would support or refute it.
2. **Inspect before computing** (`bio-inspect-data`). **Run** under `analysis/explore/` in the environment pinned by `bio-repro`, with seeds set.
3. **Diagnostics before interpretation**, suited to the data type: always sample-level structure coloured by condition and by each technical covariate, and outlier flags; for count data also a p-value histogram, dispersion and MA plots (`references/count-data.md`). State beforehand what a failure looks like.
4. **Controls:** known positive controls with pass criteria stated beforehand, and a negative control (a label-permutation null or a within-condition split) with the number of hits it yields. A failed control is a finding to log, not a bug to patch.
5. **Count every comparison.** A comparison is each distinct model, filter or contrast fitted to answer the question; per-gene tests inside one fit count once. Every choice not fixed in the plan (threshold, filter, default) is logged with the alternatives and who or what chose it (you, a tool default, a paper). In full mode set a post hoc run budget in the plan and ask the human when it is reached.
6. **Log the result** (command or cell, output path, n per group, features or samples before and after each filter, test and design formula, software versions, seed) and mark its status. Decisions go to decision records, or to the scoping note or LOG.md in light mode. Quick looks use `bio-figure-craft` defaults; figures for others go through `/bio-figure`.

## Robustness and reporting

- Run the fixed robustness set from the plan and report the range, not one number: leave-one-unit-out (drop the independent unit: a donor or cell line in a paired design, a sample otherwise), one alternative filter, with and without the technical covariate, and (when the result matters) one alternative method. Details in `references/robustness-checklist.md`; pitfalls by data type (peaks and break sites, variants and GWAS, enrichment, phylogenetics, metagenomics, mass spectrometry, methylation, predictive models) in `references/data-types.md`: read only your section.
- Keep any selection or filter (of features, sites, variants, taxa) independent of the test statistic, and set the adjusted-p cutoff equal to the error rate you report. Test against a stated minimum effect rather than filtering on the observed effect afterwards. For count data, fold-change shrinkage and display-set rules are in `references/count-data.md`.
- Do not report p-values for items chosen with the same data (genes that define a cluster, then tested between clusters; peaks called on the samples being compared).
- Any test of a set (enrichment, overlap with regions or motifs) needs a stated background: what could have been detected here, not the whole genome.
- Before trusting a set of calls (peaks, sites, variants, taxa, genes), check that it replicates across independent units; a set seen in one unit is a hypothesis.
- Every cutoff (peak score, variant quality, abundance, adjusted p) is a choice: log it and report the headline set at more than one cutoff, or its sensitivity to the cutoff.
- Report effect sizes with intervals. Never write "no effect" from a non-significant result: write "inconclusive" unless the interval excludes effects of interest.
- State the conclusion's stability across the robustness set, not your own confidence, and put a fragile result in the first line of the summary. A fragile headline count with the conclusion and controls intact is reported with its range, not escalated.
- Where several contrasts or models answer one question, report the total number and adjust across them, or label the best one exploratory. List abandoned analyses and failed controls beside the surviving result.
- Never assert a gene symbol for an ID from memory: take symbols from the annotation file or a query and record the source. Any claim about gene function, pathway or prior literature cites a source you queried this session (database, release or date, ID) or is marked "from model memory, unverified". Cite only references whose PMID or DOI you resolved.

## Reproduction and exit

When the scoping note's workflow is Reproduction, follow `references/reproduction.md`.

When a result matters (goes in a paper, is reused, or feeds a pipeline), suggest `/bio-formalise`. When pausing, suggest `/bio-handoff`.

## LOG.md result entry

```markdown
## YYYY-MM-DD: <short title>
- Plan reference / hypothesis:
- Method / command, design formula, filters (features or samples before and after):
- n per group (independent units), software versions, seed:
- Result (path), effect size with interval:
- Robustness range and stability statement:
- Controls (positive, negative) and outcome:
- Interpretation:
- Status: exploratory | pre-specified | confirmed (reproduction: reproduced | diverged | not reproducible) | abandoned
- Comparisons so far in this question: N planned, M post hoc
```
