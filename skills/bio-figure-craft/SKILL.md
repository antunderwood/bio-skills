---
name: bio-figure-craft
description: Matplotlib code for scientific figures: sizes in mm, fonts, palettes, repeatable scripts, saving as PDF with the plotted numbers. Use for any plot in Python, from a quick look to a publication figure. The figure rules live in bio-figure.
---

# bio-figure-craft

**The agent applies this when relevant. You do not type it.**

The rules (colour, statistics, layout, checks) are in `bio-figure`. This file is how to meet them in matplotlib.

- One shared `figures/style.py` with `apply_style()` and palette constants; every script imports it. Quick looks may use defaults plus `apply_style()`.
- Size in mm: `fig = plt.figure(figsize=(w_mm / 25.4, h_mm / 25.4))`. Design at final size; never scale afterwards. `fig.add_axes` takes figure fractions, so give axes as mm divided by figure width and height. Otherwise use `constrained_layout=True` or a gridspec (grid layout).
- Fonts: a sans-serif the journal accepts (Arial or Helvetica, falling back to DejaVu Sans), sizes from the default profile in `bio-figure/references/venues.md`. Set `pdf.fonttype = 42` and `ps.fonttype = 42` so text stays editable. Panel letters are bold text in the figure unless the journal adds them.
- Lines 0.5 to 1 pt; small markers; despine top and right.
- Jitter, layouts and embeddings use fixed seeds. The script reads the tidy table and does only display transforms (log10, binning, medians, counts, a stated cap, label positions); use `assert` to check numbers shown against the table.
- Save `fig.savefig("path.pdf")` plus `path.png` at `dpi=300`, and `source_data_<panel>.csv` beside them.
- Bitmap for dense layers: `rasterized=True`, `linewidth=0`; resolution via `savefig(dpi=...)`.
- `constrained_layout` only manages tick labels, axis labels, titles and legends, so other text can still collide or clip.
- Label with `adjust_text(texts, x=x, y=y, ax=ax, ensure_inside_axes=True, arrowprops=dict(arrowstyle="-", lw=0.5))`, called last after axis limits are final and the points are drawn (`x` and `y` alone are enough; passing a scatter as `objects` failed). It cannot spread many labels along one clipped row at the cap: add headroom above the cap and use staggered slots with plain-line leaders.
- Check the palette with `bio-figure/references/figqc.py` (`palette_report`) and a greyscale copy; run the check loop in `bio-figure` before calling a figure done.
