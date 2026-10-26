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
- Colour alone must not carry the category (add shape, line type or direct labels); never red vs green alone; no rainbow or jet; every colour map gets a labelled colour bar. Check the palette and a greyscale copy by eye. The automated palette check in `bio-figure/references/figqc.py` is Python only.

## Statistics display

- `geom_point(position = position_jitter(seed = 1))` with box or violin; no bar-of-means for continuous data without points.
- Error bars defined in the legend; n per group shown (e.g. in axis labels via a summarised table).
- Heatmaps: `ComplexHeatmap` with stated scaling, distance and clustering method; set `column_split`/`row_split` explicitly rather than relying on default dendrogram cuts.
- Genomic tracks: `Gviz` or `ggbio` with the assembly stated.

## Layout and labels (untested in R)

- Plan the panel layout before plotting; prefer direct labels to legends and keep legends off the data and threshold lines (`theme(legend.position = "bottom")` or `inset` placement checked by eye).
- Label a chosen set of about 10 to 20 features with `ggrepel::geom_text_repel(seed = 1, max.overlaps = Inf, min.segment.length = 0)`, passing the other points in the data so labels repel them too; ggrepel drops labels silently above `max.overlaps`, so check none are missing.
- Draw highlight rings from the same rows as the points. Cap skewed axes with a stated quantile, show clipped values as open triangles at the edge, and say so in the legend.
- Rasterise dense point layers with `ggrastr::rasterise()` and keep text vector.
- Run the review loop in `bio-figure` (render, open the PNG, list defects, fix). There is no tested automated overlap check for ggplot2: compare the rendered PNG against `bio-figure/references/figure-qc.md` by eye, and run `pdffonts` on the PDF.

## Determinism and output

- Script reads the tidy table from the data contract (`bio-figure`); no modelling inside the figure script.
- Seeds for jitter and layouts; `stopifnot()` that key numbers shown match the source table.
- Save PDF via `cairo_pdf` (vector) and PNG at 300 dpi via `ragg::agg_png`; write the per-panel source data beside them.
- Rasterise dense layers with `ggrastr::rasterise()` to keep PDFs small.
- Write `source_data_<panel>.csv` per panel.
- Record `sessionInfo()` in the figure folder (`bio-repro`).
