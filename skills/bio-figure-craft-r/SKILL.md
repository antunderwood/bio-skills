---
name: bio-figure-craft-r
description: ggplot2 conventions for scientific figures in R: sizes in mm, fonts, colour-blind-safe palettes, statistics display, ComplexHeatmap, deterministic scripts, vector export and source data. Use for any plot made in R, from a quick look to a publication figure.
---

# bio-figure-craft-r

The R counterpart of `bio-figure-craft`. The rules on claim, statistics, colour and checks are the same; this file covers how to meet them in R.

## Setup

- Shared `figures/style.R` defining `theme_pub()` (based on `theme_classic()` or `theme_minimal()`), palette constants, and `save_fig()`; every figure script sources it.
- Size in mm at save time: `ggsave(path, plot, width = 85, height = 60, units = "mm")`. Design at final size; never rescale in layout software.
- Fonts: `base_size` 7, `base_family` a journal-accepted sans (e.g. Arial or Helvetica). Use `ragg` or `systemfonts` for raster output and `cairo_pdf` for PDF so fonts embed correctly.
- Multi-panel: `patchwork` with `plot_annotation(tag_levels = "a")` unless the journal adds panel letters.
- Line widths: `linewidth` 0.25 to 0.5 (in mm-based ggplot units); small points.

## Colour

- Categorical: Okabe-Ito (`palette.colors(palette = "Okabe-Ito")`) or `khroma` Tol palettes; one named vector mapping each condition to a colour, reused in every figure.
- Sequential: `scale_*_viridis_c()`. Diverging: centred on zero with symmetric `limits` (e.g. `scale_fill_distiller(palette = "RdBu", limits = c(-m, m))` or `khroma` diverging).
- Check greyscale; never red vs green alone.

## Statistics display

- `geom_point(position = position_jitter(seed = 1))` with box or violin; no bar-of-means for continuous data without points.
- Error bars defined in the legend; n per group shown (e.g. in axis labels via a summarised table).
- Heatmaps: `ComplexHeatmap` with stated scaling, distance and clustering method; set `column_split`/`row_split` explicitly rather than relying on default dendrogram cuts.
- Genomic tracks: `Gviz` or `ggbio` with the assembly stated.

## Determinism and output

- Script reads the tidy table from the data contract (`bio-figure`); no modelling inside the figure script.
- Seeds for jitter and layouts; `stopifnot()` that key numbers shown match the source table.
- Save PDF via `cairo_pdf` (vector) and PNG at 300 dpi via `ragg::agg_png`; write `source_data.csv` beside them.
- Rasterise dense layers with `ggrastr::rasterise()` to keep PDFs small.
- Record `sessionInfo()` in the figure folder (`bio-repro`).
