---
name: bio-figure-craft
description: Matplotlib conventions for scientific figures: sizes in mm, fonts, colour-blind-safe palettes, statistics display, deterministic scripts, vector export and source data. Use for any plot, from a quick exploratory look to a publication figure.
---

# bio-figure-craft

## Setup

- One shared style module `figures/style.py` with `apply_style()` and palette constants; every figure script imports it. Quick looks may use defaults plus `apply_style()`.
- Size in mm: `fig = plt.figure(figsize=(w_mm / 25.4, h_mm / 25.4))`. Design at final size; never scale in the layout software.
- `constrained_layout=True` or explicit gridspec; panel letters as text in the figure (bold, 8 pt) unless the journal adds them.
- Fonts: a sans-serif the journal accepts (e.g. Arial or Helvetica, falling back to DejaVu Sans); 6 to 8 pt for labels, never below the journal minimum. `pdf.fonttype = 42` and `ps.fonttype = 42` so text stays editable.
- Lines 0.5 to 1 pt; markers small; despine top and right.

## Colour

- Categorical: a colour-blind-safe palette (e.g. Okabe-Ito, or Paul Tol's qualitative sets); at most about 7 categories; same category = same colour in every figure of the paper. If the project or user states a brand palette, use it after checking colour-blind safety and greyscale legibility; otherwise Okabe-Ito. The stock Okabe-Ito blue and vermillion differ by only about 0.12 in luminance: darken the blue, or encode the category by position as well.
- Sequential (expression, depth): perceptually uniform (viridis family). Diverging (log2FC, z-scores): centred on zero with symmetric limits, a colour-blind-safe diverging map.
- Never encode meaning by red vs green alone; check in greyscale.

## Statistics display

- Show data points when n is small (under about 30 per group); box or violin with points beyond that.
- No bar-of-means for continuous data without points.
- Error bars defined (SD, SEM, 95% CI) in the legend; n per group shown or stated.
- Volcano: thresholds drawn and stated; label only a chosen, justified set of genes; state how many genes were plotted against tested (genes with an undefined adjusted p are omitted) and consider a y-axis cap for extreme values.
- Heatmaps: state scaling (row z-score, log), clustering distance and linkage.

## Determinism and output

- Script reads the tidy table from the data contract (`bio-figure`), no computation beyond display transforms (log10, binning, medians, counts).
- Fixed seeds for jitter, layouts, embeddings.
- Assert key numbers shown in the figure against the source table.
- Save `fig.savefig(path.pdf)` (vector) plus `path.png` at 300 dpi for preview; `source_data_<panel>.csv` beside it.
- Rasterise only dense layers (`rasterized=True` on scatter with many points) to keep PDFs small.
