# Chart forms by claim

Position on a common scale is the most accurate encoding; use colour for categories and secondary variables. Sources: Weissgerber et al. 2015 (https://journals.plos.org/plosbiology/article?id=10.1371/journal.pbio.1002128), Cumming et al. 2007 (https://pmc.ncbi.nlm.nih.gov/articles/PMC2064100/), Gehlenborg and Wong 2012 (heat maps), Chari and Pachter 2023 (https://journals.plos.org/ploscompbiol/article?id=10.1371/journal.pcbi.1011288), Wilke, Fundamentals of Data Visualization (https://clauswilke.com/dataviz/). The genome-track, dot-plot and forest rows are domain recommendations, not tied to a single source.

| Claim or comparison | Use | Avoid |
| --- | --- | --- |
| Groups differ in a measured value, small n (under about 30) | Jittered points (fixed seed), median or mean, 95% CI | Bar of mean with SEM; SEM alone |
| The same with large n | Violin or box with a thin point layer, or a 2-D density | Plain overplotted scatter |
| Paired or repeated measures | Connected points, plus a summary of the differences | Unconnected group means |
| Differential expression overview | Volcano or MA plot, rasterised points, 10 to 20 chosen labels, thresholds drawn | Labelling every hit; axes squashed by a few outliers |
| Differential expression claim for named genes | Forest or caterpillar plot of log2 fold change with CI, plus per-sample points for the named genes | A volcano plot as the only evidence |
| Effect sizes across many features, with uncertainty | Ranked dot plot with CI | Ranked bar chart |
| Many genes by many samples | Heatmap with stated scaling, symmetric diverging map for signed data, annotation tracks, a limited number of rows | Rainbow maps; unstated scaling; clustering columns that have a natural order |
| Ordered samples (time, dose) | Profile or line plots per gene, small multiples | A heatmap alone (colour is read less accurately than position) |
| Enrichment | Dot plot: effect on x, term on y, size for count, colour for adjusted p | Pie charts; unsorted bars |
| Sample relationships (PCA) | Scatter with percent variance on the axes, replicates visible | Interpreting distances in a UMAP |
| Cell populations (UMAP or t-SNE) | Embedding as an illustration, plus a quantitative summary in the original space (marker heatmap, cluster statistics) | Claims from distance, cluster size or gaps |
| Position along the genome | Track view: coverage as a filled line, called peaks as blocks, assembly and scale stated | Overlapping features with no collapse mode |
| Two quantities agreeing | Scatter with the x = y line and shared limits | A dual-axis plot |
| Proportions of a few categories | Dot or bar with CI; stacked only for 2 to 3 parts | Pie or 3-D charts |
| Many groups with the same plot type | Small multiples with shared, aligned axes | Different axis scales without saying so |
| Counts on a log axis with zeros | State the zero handling (pseudo-count, symlog, or excluded with n stated) | Silently dropping zeros |

## Notes

- DESeq2's own MA plot draws values beyond the plotting window as open triangles at the edge: use the same convention when capping an axis, and say so in the legend.
- If log2 fold changes are shrunken (`lfcShrink`), label the axis as shrunken and state that adjusted p comes from the unshrunken test.
- Sources disagree on error-bar overlap: Cumming gives rules of thumb (mainly for n of 10 or more), Wilke recommends showing a CI of the difference instead. Mark significance only from the stated test.
