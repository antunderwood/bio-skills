---
name: bio-figure-craft
description: Matplotlib conventions for scientific figures: sizes in mm, fonts, colour-blind-safe palettes, statistics display, deterministic scripts, vector export and source data. Use for any plot, from a quick exploratory look to a publication figure.
---

# bio-figure-craft

## Setup

- One shared style module `figures/style.py` with `apply_style()` and palette constants; every figure script imports it. Quick looks may use defaults plus `apply_style()`.
- Size in mm: `fig = plt.figure(figsize=(w_mm / 25.4, h_mm / 25.4))`. Design at final size; never scale in the layout software. `fig.add_axes` takes figure fractions, so place axes as mm divided by the figure width and height.
- `constrained_layout=True` or explicit gridspec; panel letters as text in the figure (bold, 8 pt) unless the journal adds them.
- Fonts: a sans-serif the journal accepts (e.g. Arial or Helvetica, falling back to DejaVu Sans); 6 to 8 pt for labels (the venue's range wins: Nature 5 to 7 pt, PLOS ONE 8 to 12 pt; see `bio-figure/references/venues.md`), never below the journal minimum. `pdf.fonttype = 42` and `ps.fonttype = 42` so text stays editable.
- Lines 0.5 to 1 pt; markers small; despine top and right.

## Colour

- Categorical: a colour-blind-safe palette (e.g. Okabe-Ito, or Paul Tol's qualitative sets); at most about 7 categories (label directly beyond about 8, and never more than 9 qualitative colours: use a sequential map or facets); same category = same colour in every figure of the paper. If the project or user states a brand palette, use it after checking colour-blind safety and greyscale legibility; otherwise Okabe-Ito. Colour alone must not carry the category: add shape, line style, position or a direct label, because eight Okabe-Ito colours cannot all be far apart in greyscale.
- Sequential (expression, depth): perceptually uniform (viridis, cividis or Crameri maps). Diverging (log2FC, z-scores): centred on zero with symmetric limits, a colour-blind-safe diverging map. No rainbow or jet. Every colour map gets a colour bar with a title, units and any clipped limits.
- Never encode meaning by red vs green alone. Check the palette with `bio-figure/references/figqc.py` (`palette_report`) and look at a greyscale copy.

## Statistics display

- Show data points when n is small (under about 30 per group); box or violin with points beyond that.
- No bar-of-means for continuous data without points.
- Error bars defined (SD, SEM, 95% CI) in the legend; n per group shown or stated.
- Volcano: an overview, not a claim figure. Thresholds drawn and stated; label only a chosen, justified set of genes; state how many genes were plotted against tested (genes with an undefined adjusted p are omitted) and consider a y-axis cap for extreme values.
- Heatmaps: state scaling (row z-score, log), clustering distance and linkage.

## Determinism and output

- Script reads the tidy table from the data contract (`bio-figure`), no computation beyond display transforms (log10, binning, medians, counts, a stated cap and label positions).
- Fixed seeds for jitter, layouts, embeddings.
- Assert key numbers shown in the figure against the source table.
- Save `fig.savefig(path.pdf)` (vector) plus `path.png` at 300 dpi for preview; `source_data_<panel>.csv` beside it.
- Rasterise dense layers (`rasterized=True` above about 5,000 points) with small markers and `linewidth=0`, and keep axes and text as vector; set the resolution in `savefig(dpi=...)`. If the centre saturates, use a hexbin or 2-D histogram, not more transparency.

## Layout and labels

- Plan where legends, threshold labels and annotations go before plotting; `constrained_layout` only manages tick labels, axis labels, titles and legends, so other text can still collide or clip.
- Prefer direct labels to a legend. A legend goes outside the axes or in a verified empty region, never on data or a threshold line.
- Label a chosen set of about 10 to 20 features. Draw the points first, then call `adjust_text(texts, x=x, y=y, ax=ax, ensure_inside_axes=True, arrowprops=dict(arrowstyle="-", lw=0.5))` last, after the axis limits are final, so labels repel the points as well as each other (passing a scatter as `objects` failed on an invisible scatter in testing; `x` and `y` alone are enough). adjust_text cannot spread many labels along one clipped row at the cap: add headroom above the cap and place those labels in staggered slots with plain-line leaders.
- Draw highlight rings by re-plotting the same rows (same x and y arrays) with a larger ring marker, never from separately computed coordinates, and assert the count.
- Cap a skewed axis at a stated quantile (for example the 99.5th percentile of -log10 adjusted p), draw clipped values as open triangles at the edge, and state the cap and the number clipped in the legend.
- Align panels with a gridspec, share axes across comparable panels, and keep panel letters small and in the figure font. Anchor every annotation (bracket or leader line); never leave text floating.
- Run the review loop in `bio-figure` (render, view, list defects, fix) and `bio-figure/references/figqc.py` before calling a figure done.
- Dimension-reduction plots are illustrations: unlabelled axes distances mean nothing, and state the seed and parameters.
