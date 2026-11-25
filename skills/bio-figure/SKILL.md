---
name: bio-figure
description: Produce a clear, publication-quality figure from a stated claim. Interviews you on the claim and venue, plans the panels, writes data notes, builds with matplotlib or ggplot2, runs a draw-look-fix loop with automated checks, then saves the figure with the plotted numbers and alt text.
disable-model-invocation: true
---

# bio-figure

**You type this:** `/bio-figure`. The agent never starts it by itself.

A figure is an argument. Start from the claim, not the plot type, and never trust library defaults. This skill holds all the figure rules; `bio-figure-craft` (Python) and `bio-figure-craft-r` (R) only give the code for them.

References, read when a step points to them: `references/chart-forms.md` (which chart for which claim), `references/figure-qc.md` (checklist), `references/figqc.py` (automated checks, matplotlib only), `references/venues.md` (journal sizes and the default profile), `references/sources.md` (papers and web pages behind the advice).

## Steps

0. If there is no scoping note in `docs/scoping/` for this figure or paper, recommend `/bio-scope` first, unless the user says the figure is small and self-contained.
1. **Interview** (`bio-interview`, in rounds; skip what the scoping note or the request already answers):
   - The one-sentence claim the figure supports, with the key number if known.
   - Audience and venue. Look the venue up in `references/venues.md`; the journal's rule always wins. With no venue, use the default profile there.
   - What is compared to what, and what the eye should do first.
   - Statistics: individual points, n counted as independent biological units, summary, what the uncertainty mark means, test and correction.
   - Data policy: may individual-level points be shown?
2. **Choose the chart** from `references/chart-forms.md`, as an expert in the field would. A volcano or MA plot is an overview, not the claim: for a claim about named genes also show effect size with a confidence interval and per-sample points. State the choice, the obvious alternative and why.
   **Scope the figure.** The main figure carries the claim in at most three panels and must read in about 10 seconds. QC (PCA, sample distances), robustness ranges and null checks go in a supplementary figure with the same rules. Label genes with symbols looked up from the annotation (record the source); if no symbol exists, label the ID directly.
3. **Plan the panels and the data** before coding, in `figures/<fig_id>/plan.md`: for each panel its one question, encoding, axes with units, and where the legend, threshold labels and annotations will sit; then the data notes: input file and producing script, columns and units, filters, n per group, one tidy table (one row per observation) per panel. Computation and plotting live in separate scripts.
4. **Build** with `bio-figure-craft` (matplotlib) or `bio-figure-craft-r` (ggplot2), by the language in `.bio-skills.yaml` or the interview. One repeatable script per figure (same output every run, fixed random seeds), one shared style file per paper. Every number, count or label drawn on the figure comes from the table and is checked in code.
5. **Check loop (mandatory, at most 3 rounds).** Draw at the final mm size and view the PNG (if you cannot view images, ask the human to look and report defects against the checklist). Go through `references/figure-qc.md`, writing "none" for items that pass; run `figqc.py` each round and `pdffonts` on the final PDF; fix and redraw. Zero failures, or each remaining one waived with a reason in the legend draft.
6. **Save** as PDF or SVG in the venue's format (stays sharp when enlarged) with fonts embedded and text not outlined, a 300 dpi PNG preview, and `source_data_<panel>.csv` per panel (the plotted numbers). Under `restricted` policy, plotted numbers are aggregate only unless the human confirms the journal's controlled-access route.
7. **Legend and alt text** in `figures/<fig_id>/legend.md`: the claim as the title (kept out of the image), then each panel, n, what the error bar means, test and correction, colour-bar limits and any capped values. Add a two-part alt text: a short identification and a long description with scales and trends.

## Rules (the craft skills implement these)

**Colour.**
- Categories: a colour-blind-safe palette (Okabe-Ito or Paul Tol), at most 7 colours; with more categories label directly or use small multiples. The same category has the same colour in every figure of the paper. A brand palette is allowed after checking colour-blind safety and greyscale legibility.
- Colour alone must not carry the category: add shape, line style, position or a direct label.
- Continuous values: a perceptually uniform map (viridis, cividis, Crameri). Signed values (log2FC, z-scores): diverging, centred on zero with symmetric limits. Every colour map gets a colour bar with title, units and clipped limits.

**Statistics display.**
- Show points when n is under about 30 per group; box or violin with points beyond that. Define error bars (SD, SEM, 95% CI) in the legend and show n per group.
- Volcano plots: draw and state thresholds, label a chosen, justified set of 10 to 20 genes, state genes plotted against genes tested (undefined adjusted p are omitted), consider an axis cap.
- Heatmaps: state scaling (row z-score, log), clustering distance and linkage.
- Dimension-reduction plots (UMAP, t-SNE) are illustrations: label the axes, state the seed and parameters, and pair with a summary in the original space.

**Layout.**
- Prefer direct labels to a legend. A legend goes outside the axes or in a verified empty region, never on data or a threshold line. Anchor every annotation (bracket or leader line).
- Highlight rings are re-plotted from the same rows as the points, and the count is checked.
- Cap a skewed axis at a stated quantile (for example the 99.5th percentile of -log10 adjusted p), draw clipped values as open triangles at the edge, and state the cap and the number clipped in the legend.
- Align panels on a grid, share axes across comparable panels, panel letters small and in the figure font.
- Dense layers (above about 5,000 points): turn them into a bitmap with small markers, keep axes and text as vectors. If the centre saturates, use a hexbin or 2-D histogram, not more transparency.

## Do not

- Put a legend, label or annotation over data or a threshold line.
- Use bar-of-means, truncated bar axes, dual axes, rainbow or jet colour maps, or red against green alone.
- Put QC, robustness or null-check panels in the main figure, or more than three panels in it.
- Label every gene, type numbers in by hand, or add decoration that carries no information.
- Read distances, cluster sizes or gaps in a UMAP or t-SNE as evidence.
