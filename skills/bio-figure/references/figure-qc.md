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

11. Text at least the venue minimum at final size, with no scaling afterwards (`figqc.check(fig, min_pt=...)`, matplotlib only).
12. No text clipped by the canvas or by the axes (same function).
13. Category colours are distinguishable under simulated deuteranomaly, protanomaly and tritanomaly (`figqc.palette_report(hex_list)`; the distance threshold is a working heuristic, not a standard).
14. `pdffonts figure.pdf` shows every font embedded and no Type 3.
15. Numbers drawn in the figure equal the source table, and `source_data_<panel>.csv` exists for every panel.

## Notes

- `figqc.py` checks matplotlib figures only. For ggplot2, inspect the PNG by eye and compare label and legend placement against the plan.
- Greyscale: a luminance floor is a warning only. Eight Okabe-Ito colours cannot all be far apart in greyscale, so rely on shape, line style and direct labels.
- Colour-vision simulation and the colour distance threshold are screens, not proof.
