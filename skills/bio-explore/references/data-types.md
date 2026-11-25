# Notes by data type

Read only the section for your data. These are expert-consensus pitfalls, not a tested method; for any type not listed, answer three questions in the plan: what the independent unit is, what a null result looks like (and how you will show it), and what the background is (what could have been detected at all). Count-data tests (bulk RNA-seq, pseudobulk) are in `count-data.md`; single-cell, variant benchmarking and machine learning are in the domain notes of `robustness-checklist.md`.

## Peaks, regions and break sites (ChIP-seq, ATAC-seq, CUT&Tag or CUT&RUN, DSB or off-target mapping)

- A call set must replicate: keep sites supported in independent biological replicates (an overlap rule or a reproducibility method such as IDR), and treat a site seen in one replicate as a hypothesis.
- Use the matching control (input, IgG, an untreated or no-nuclease sample) and state how background was estimated. Report the call set at more than one threshold, since peak or site counts depend strongly on the caller's cutoff.
- Normalisation is a choice that changes the answer when global signal differs between conditions: library size, a spike-in, or reads in peaks. Log which and why.
- Build the consensus region set without using condition labels in the test, then count and test on it. Exclude blacklisted and low-mappability regions, and say how many calls fall there.
- For break or off-target sites, report the number of sites with the number of supporting reads or replicates, and a negative control's site count at the same cutoff. A site list is not a validation of cutting.

## Variants, GWAS and population genetics

- Genome-wide association: check test-statistic inflation (lambda, a QQ plot) and adjust for population structure (principal components or a kinship matrix). The conventional genome-wide threshold depends on the number of independent variants and the ancestry, so state which you used.
- An associated variant is a locus, not a causal variant: linkage disequilibrium makes neighbours indistinguishable without fine-mapping.
- Case and control, or cohort, must match on ancestry, build and calling pipeline; a batch aliased with case status gives false associations.
- Variant filters (depth, quality, allele balance) are choices: log them, and report how many variants each removes.

## Enrichment and pathway analysis

- State the background (universe): the genes, regions or taxa that could have been detected in this experiment, not the whole genome. The wrong background is the most common cause of a spurious enrichment.
- Name the annotation database and release, and correct across all terms tested, not within a group. Many terms are redundant; report the cluster, not 40 near-identical hits.
- A ranked-list method (GSEA-style) and an over-representation test answer different questions; say which and why. Bias from gene length or expression level can drive both.

## Sequences and phylogenetics

- Report alignment quality and trimming or masking choices. A tree is an estimate: support values (bootstrap, posterior) measure stability of a split, not the truth of it.
- Name the substitution model and how it was chosen, and the rooting method. Check recombination, sampling bias and (for dated trees) that there is temporal signal before trusting dates.

## Metagenomics and microbiome

- Abundances are compositional (they sum to 1, so one taxon rising makes others fall): use methods that account for this, or state the limit.
- Include extraction and sequencing negative controls and remove or flag taxa that appear in them. Name the reference database and release, since classifications change between them.
- Depth normalisation or rarefaction is a choice with known trade-offs: log it and test sensitivity. Report host read fraction.

## Mass spectrometry (proteomics, metabolomics)

- Missing values are usually not random (below the detection limit): say how they were handled, and do not impute silently.
- State the level at which the false discovery rate is controlled (spectrum, peptide, protein) and the identification database release.
- Check run order and batch against condition; instrument drift mimics biology when order is aliased with group.

## DNA methylation arrays and bisulfite sequencing

- Remove probes affected by common variants or cross-hybridisation, and say how many.
- Cell-type composition is a major confounder in tissues and blood: estimate and adjust for it, or state the limit.
- Check array position, slide and batch against condition.

## Predictive models

- Split by the independent unit (donor, chromosome, homology cluster) before any preprocessing or tuning, fit those steps on training data only, include a trivial baseline, and report held-out performance with an interval. See `robustness-checklist.md`.
