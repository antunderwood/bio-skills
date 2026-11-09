# Count-data differential analysis notes

Used when the analysis tests features (genes, transcripts, peaks) between conditions on counts, for example bulk RNA-seq with DESeq2, edgeR, limma-voom or pydeseq2. Other data types need diagnostics suited to them: missingness and intensity distributions for proteomics, QC-pool drift for metabolomics, compositionality for microbiome, segmentation checks for imaging, and inflation and population structure for association studies. State the data type's diagnostics and their failure criteria in the analysis plan.

## Diagnostics before interpretation

PCA or sample distances coloured by condition and by each technical covariate, a p-value histogram, dispersion and MA plots, and outlier flags. State beforehand what a failure looks like.

## Sample identity

Sex-gene concordance with metadata (for example XIST and Y-linked genes) is a flag to investigate, where the organism has sex-linked markers; it is not proof of a swap.

## Fold changes and filters

- Rank and plot shrunken fold changes, and say so; state that the p-value comes from the unshrunken test.
- Give any gene set chosen for display a minimum mean count, since low-count genes shrink unpredictably.
- Keep the expression filter independent of the test statistic, and set the adjusted-p cutoff equal to the FDR you report.
- Test against a stated minimum effect rather than filtering on observed fold change afterwards.
