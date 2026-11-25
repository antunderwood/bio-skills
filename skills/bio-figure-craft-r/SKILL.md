---
name: bio-figure-craft-r
description: ggplot2 code for scientific figures in R: sizes in mm, fonts, palettes, ComplexHeatmap, repeatable scripts, saving as PDF with the plotted numbers. Use for any plot made in R, from a quick look to a publication figure. The figure rules live in bio-figure.
---

# bio-figure-craft-r

**The agent applies this when relevant. You do not type it.**

The R counterpart of `bio-figure-craft`. The rules (colour, statistics, layout, checks) are in `bio-figure`; this file is how to meet them in R. Layout and checking in R are untested: there is no automated overlap or palette check for ggplot2, so compare the PNG against `bio-figure/references/figure-qc.md` by eye and run `pdffonts` on the PDF.

- Shared `figures/style.R` defining `theme_pub()` (based on `theme_classic()`), palette constants and `save_fig()`; every script sources it.
- Size in mm at save time: `ggsave(path, plot, width = 85, height = 60, units = "mm")`. Design at final size.
- Fonts: `base_size` from the default profile in `bio-figure/references/venues.md`, `base_family` a journal-accepted sans. Use `ragg` or `systemfonts` for bitmaps and `cairo_pdf` for PDF so fonts embed.
- Multi-panel: `patchwork` with `plot_annotation(tag_levels = "a")` unless the journal adds panel letters. `linewidth` 0.25 to 0.5; small points.
- Colour: `palette.colors(palette = "Okabe-Ito")` or `khroma` Tol palettes, as one named vector mapping each condition to a colour, reused in every figure. Sequential: `scale_*_viridis_c()`. Diverging: `scale_fill_distiller(palette = "RdBu", limits = c(-m, m))` or `khroma`.
- Points: `geom_point(position = position_jitter(seed = 1))` with box or violin. Show n via a summarised table (for example in axis labels).
- Heatmaps: `ComplexHeatmap`; set `column_split` and `row_split` explicitly rather than relying on default dendrogram cuts. Genomic tracks: `Gviz` or `ggbio`.
- Legend placement: `theme(legend.position = "bottom")`, checked by eye.
- Labels: `ggrepel::geom_text_repel(seed = 1, max.overlaps = Inf, min.segment.length = 0)`, passing the other points in the data so labels repel them too; ggrepel silently drops labels above `max.overlaps`, so check none are missing.
- Bitmap for dense layers: `ggrastr::rasterise()`, text stays vector.
- The script reads the tidy table, with no modelling inside; use `stopifnot()` to check numbers shown against the table. Seeds for jitter and layouts.
- Save PDF via `cairo_pdf` and PNG at 300 dpi via `ragg::agg_png`, with `source_data_<panel>.csv` beside them. Record `sessionInfo()` in the figure folder (`bio-repro`).
