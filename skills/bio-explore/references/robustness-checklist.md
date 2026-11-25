# Robustness and diagnostics checklist

Most items are expert consensus; no source shows that adopting them improves outcomes. Sources are in `sources.md`. The fixed robustness set is in SKILL.md and the analysis plan.

## Design and power (core)

- Confounding: batch effects cannot be corrected when batch is aliased with biology, and tools may adapt the design matrix without a warning.
- Replicates: with 3 replicates most tools recover a minority of the genes found with many replicates, except large fold changes. Sources disagree on how many replicates are enough, so state n and the effect it can detect instead of citing a number.
- Pseudoreplication: technical or well replicates are n = 1; cells from one donor are not independent. For single-cell the choice between pseudobulk and a donor random effect is disputed: pseudobulk is the default here, the other is a logged alternative.

## Statistical practice (core unless marked)

- Filtering: independent filtering helps only if the filter is independent of the test statistic under the null. Defaults differ between tools (DESeq2 vignette, the Love workflow, edgeR `filterByExpr`), so log the filter as a choice.
- Effect sizes: shrunken fold changes are for ranking and display; p-values come from the unshrunken test. Test against a stated minimum effect (`lfcThreshold` or TREAT; in pydeseq2, `lfc_null` with `alt_hypothesis="greaterAbs"` ran in testing, but check the argument names in your version).
- P-values: a p-value does not measure effect size or importance; non-significance is not evidence of no effect.
- Large cohorts: one study found DESeq2 and edgeR false discovery rates above nominal in permutation analyses with large n (preprint) and recommended Wilcoxon; this is contested.
- Negative controls: a null that returns many hits shows miscalibration, confounding or leakage; positive controls cannot show that.
- Double dipping: do not report p-values for features chosen by the same data. Use the ranking descriptively, split the data (count splitting) or use selective inference.
- Permutation p-values (conditional): use (b + 1) / (B + 1), never zero, and record B and the seed.
- Bespoke models (conditional): simulate data with the real design and a known effect, and check the pipeline recovers it and returns a null when there is none.

## Domain notes (conditional)

- Single-cell: set QC thresholds per sample and permissively; do not validate clusters by marker-gene p-values; judge integration by more than a plot; treat trajectories as hypotheses. Clustering advice differs (Louvain versus Leiden).
- Variants and benchmarking: truth sets with confident regions, a representation-aware comparer, stratify after comparison, report intervals, and say performance is unknown outside the truth regions. See also the benchmarking section of `bio-tdd`.
- Machine learning: split by donor, chromosome or homology cluster before any preprocessing or tuning; fit those steps on training data only; include a trivial baseline; report held-out performance with an interval.

## Agent-specific failure modes

- Silently accepting library defaults for thresholds and filters: log each as a choice.
- Rerunning after seeing results until the numbers look right: count every rerun.
- Overclaiming from small n, and treating exploratory output as confirmed.
- Stating biology from memory: one study found fabricated citations in a large share of model-written references (older models). Query a database this session or label the claim unverified.
- Self-reported confidence is a poor guide to stability: state stability from the robustness set instead.
