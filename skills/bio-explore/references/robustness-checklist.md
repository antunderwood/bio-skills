# Robustness and diagnostics checklist

Evidence grade: O = source opened and read, S = abstract or search snippet only. Most items are expert consensus; no source shows that adopting them improves outcomes.

## Fixed robustness set (core)

Run and report the range: leave-one-sample-out; one alternative expression filter; the design with and without the technical covariate; and, when the result matters, one alternative method (for example limma-voom or edgeR if DESeq2 is primary). A conclusion is fragile if it flips under any plausible member. Why: 29 teams analysing one dataset reached odds ratios from 0.89 to 2.93 (Silberzahn 2018, S, https://eprints.whiterose.ac.uk/145795); 70 teams on one fMRI dataset varied widely (Botvinik-Nezer 2020, S, https://edoc.unibas.ch/73872). Multiverse and specification-curve analyses only reveal sensitivity to the choices you list (Steegen 2016, S; Simonsohn 2020, S), so four to six named alternatives are enough.

## Design and power (core)

- Confounding: batch effects cannot be corrected when batch is aliased with biology, and tools may adapt the design matrix without a warning (Leek 2010, O, https://pmc.ncbi.nlm.nih.gov/articles/PMC3880143; Luecken and Theis 2019, O, https://pmc.ncbi.nlm.nih.gov/articles/PMC6582955).
- Replicates: with 3 replicates most of 11 tools recovered a minority of the genes found with many replicates, except large fold changes (Schurch 2016, S, https://rnajournal.cshlp.org/content/22/6/839.abstract). One yeast experiment; sources disagree on how many replicates are enough, so state n and the effect it can detect instead of citing a number.
- Pseudoreplication: technical or well replicates are n = 1; cells from one donor are not independent (Lazic 2010, S; Squair 2021, S). For single-cell the choice between pseudobulk and a donor random effect is disputed (Zimmerman 2021; Murphy and Skene 2022): pseudobulk is the default here, the other is a logged alternative.

## Statistical practice (core unless marked)

- Filtering: independent filtering helps only if the filter is independent of the test statistic under the null (Bourgon 2010, S, https://pmc.ncbi.nlm.nih.gov/articles/PMC2906865). Defaults differ between tools (DESeq2 vignette, the Love workflow, edgeR `filterByExpr`), so log the filter as a choice.
- Effect sizes: shrunken fold changes are for ranking and display; p-values come from the unshrunken test (DESeq2 vignette, O, https://bioconductor.org/packages/devel/bioc/vignettes/DESeq2/inst/doc/DESeq2.html). Test against a stated minimum effect (`lfcThreshold` or TREAT; in pydeseq2, `lfc_null` with `alt_hypothesis="greaterAbs"` ran in testing, but check the argument names in your version).
- P-values: a p-value does not measure effect size or importance (ASA statement, S); non-significance is not evidence of no effect (Amrhein 2019, S).
- Large cohorts: one study found DESeq2 and edgeR false discovery rates above nominal in permutation analyses with large n (Li 2022, S, preprint) and recommended Wilcoxon; this is contested.
- Diagnostics: a p-value histogram, dispersion and MA plots, PCA and sample distances coloured by condition and by each technical covariate (Leek 2010; Breheny 2018, S).
- Negative controls: a null that returns many hits shows miscalibration, confounding or leakage; positive controls cannot show that (Lipsitch 2010, S).
- Double dipping: do not report p-values for features chosen by the same data. Use the ranking descriptively, split the data (count splitting) or use selective inference (Kriegeskorte 2009, S; Neufeld 2022, S).
- Permutation p-values (conditional): use (b + 1) / (B + 1), never zero, and record B and the seed (Phipson and Smyth 2010, S).
- Bespoke models (conditional): simulate data with the real design and a known effect, and check the pipeline recovers it and returns a null when there is none (Gelman et al., Bayesian Workflow, S).

## Domain notes (conditional)

- Single-cell: set QC thresholds per sample and permissively; do not validate clusters by marker-gene p-values; judge integration by more than a plot; treat trajectories as hypotheses (Luecken and Theis 2019; Heumos 2023, O, https://pmc.ncbi.nlm.nih.gov/articles/PMC10066026). Clustering advice differs (Louvain versus Leiden).
- Variants and benchmarking: truth sets with confident regions, a representation-aware comparer, stratify after comparison, report intervals, and say performance is unknown outside the truth regions (Krusche 2019, O, https://pmc.ncbi.nlm.nih.gov/articles/PMC6699627). See also the benchmarking section of `bio-tdd`.
- Machine learning: split by donor, chromosome or homology cluster before any preprocessing or tuning; fit those steps on training data only; include a trivial baseline; report held-out performance with an interval (Kapoor and Narayanan 2023, S, https://pmc.ncbi.nlm.nih.gov/articles/PMC10499856).

## Agent-specific failure modes

- Silently accepting library defaults for thresholds and filters: log each as a choice.
- Rerunning after seeing results until the numbers look right: count every rerun.
- Overclaiming from small n, and treating exploratory output as confirmed.
- Stating biology from memory: one study found fabricated citations in 55% (GPT-3.5) and 18% (GPT-4) of references (Walters and Wilder 2023, S, https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10484980/; old models, one prompt design). Query a database this session or label the claim unverified.
- Self-reported confidence is a poor guide to stability (one preprint, abstract only: https://arxiv.org/abs/2604.11003): state stability from the robustness set instead.

## Deliberately not required

Formal OSF or journal preregistration for exploratory work, a full multiverse over hundreds of specifications, power calculations for data that already exist (state n and the detectable effect instead), a second method on every analysis, and forms such as DOME for non-ML work.
