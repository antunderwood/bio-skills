# Analysis plan template

Write this in LOG.md before the first model is fitted, and freeze it. Choices made after seeing outcome results are logged as post hoc, which lets a reader tell planned analyses from forking paths (Gelman and Loken; Wagenmakers et al. 2012; a template for existing data is Van den Akker et al. 2021, https://open.lnu.se/index.php/metapsychology/article/view/2625). No source shows that logging a plan improves results; its value is auditability. In light mode keep only the first six lines.

```markdown
## Analysis plan (YYYY-MM-DD), frozen before any condition-by-outcome result is viewed
- Question and primary contrast (one falsifiable sentence):
- Prior knowledge of these data (results seen, papers read, what I remember of them):
- Unit of replication and n per group (and what effect size that n can detect):
- Design: formula, reference level, technical covariates, known confounders (cross-tab done and full rank: yes/no):
- Positive control (pass criterion) and negative control (permutation or null contrast, acceptable hit count):
- What result would refute the hypothesis:
- Sample QC and exclusion rules (thresholds, identity checks):
- Feature filter and normalisation, and why the filter is independent of the test:
- Test, multiple-testing family, FDR level, minimum effect of interest:
- Robustness set (leave-one-out, alternative filter, with and without the covariate, alternative method) and what counts as fragile:
- Status target: exploratory | pre-specified | confirmed (data used to form the hypothesis: ...)
- Post hoc run budget before asking the human (full mode): N. Deviations are logged below as post hoc.
```

The post hoc budget and the number it is set to are this skill's own proposal, not taken from a source. Agents rerun cheaply, so forking paths multiply quietly; one recent preprint reports that LLM analyses are easy to push to significance by configuration choice (Thomas et al. 2026, https://arxiv.org/abs/2606.27687, abstract only).
