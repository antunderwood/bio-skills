# Figure QC checklist

Apply after rendering at final size. Write the result of every item ("pass", "fix: ..." or "waived: ...") in the review loop.

## Look at the image (open the PNG; zoom to 200% for items 2 and 3)

1. The claim can be read in about 10 seconds, and the title states it.
2. No label touches or covers a marker, or another label.
3. Highlight rings are centred on their points.
4. No legend or annotation sits over data, a threshold line or a mean line.
5. Every summary has an uncertainty mark, and individual points are visible.
6. Outliers do not squash the bulk. Capped values have an edge marker and a legend note.
7. Dense scatter shows density, not a solid blob.
8. Axes carry units. Bars start at zero. Log axes are labelled. No dual axes.
9. A greyscale copy still separates the categories by shape, label or position.
10. The legend draft states n (independent units), the error bar meaning, the test and correction, and any colour-bar limits.

## Run the checks

11. Text at least the venue minimum at final size, with no scaling afterwards (`figqc.check(fig, min_pt=...)`).
12. No text clipped by the canvas or by the axes (same function).
13. Category colours are distinguishable under simulated deuteranomaly, protanomaly and tritanomaly (`figqc.palette_report(hex_list)`; the distance threshold is a working heuristic, not a standard).
14. `pdffonts figure.pdf` shows every font embedded and no Type 3.
15. Numbers drawn in the figure equal the source table, and `source_data_<panel>.csv` exists for every panel.

## Notes

- `figqc.py` checks matplotlib figures only. For ggplot2, render the PNG, inspect it by eye, and compare label and legend placement against the plan; no automated check for R has been tested.
- Greyscale: a numeric luminance floor is a warning only. Eight Okabe-Ito colours cannot all be 0.15 apart in luminance, so rely on redundant coding (shape, line style, direct labels) as the primary defence.
- Colour-vision simulation is approximate (colorspacious uses the Machado model). Treat it as a screen, not proof.
- Dimension-reduction plots are illustrations: label the axes UMAP1 and UMAP2 (or t-SNE), state the seed, neighbours or perplexity and input space, and pair the plot with a summary in the original space.
- Contrast floors (4.5:1 for text, 3:1 for thin marks that carry meaning) come from Nature's figure guide and WCAG, applied here as a heuristic for print.
