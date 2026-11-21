"""Post-render figure checks, matplotlib only.
Usage: issues = check(fig, min_pt=6)   # text size, clipping, overlaps
       report = palette_report(["#0072B2", "#E69F00"])   # colour-blind and greyscale separation
"""
import itertools
import warnings
import numpy as np
from matplotlib.text import Text
with warnings.catch_warnings():
    warnings.simplefilter("ignore")
    from colorspacious import cspace_convert

def _texts(fig):
    skip = set()
    for ax in fig.axes:                                  # ignore tick labels outside the view limits
        for axis, lim in ((ax.xaxis, ax.get_xlim()), (ax.yaxis, ax.get_ylim())):
            lo, hi = sorted(lim)
            for tk in axis.get_major_ticks():
                if not lo <= tk.get_loc() <= hi:
                    skip.update([tk.label1, tk.label2])
        if ax.get_legend():
            skip.update(ax.get_legend().findobj(Text))
    return [t for t in fig.findobj(Text) if t.get_visible() and t.get_text().strip() and t not in skip]

def check(fig, min_pt=6.0, scatter_pts=True):
    fig.canvas.draw()
    r = fig.canvas.get_renderer()
    issues = []
    ts = _texts(fig)
    boxes = [(t, Text.get_window_extent(t, r)) for t in ts]   # text only: an Annotation's own extent includes its arrow
    fb = fig.bbox
    for t, b in boxes:                                   # font size, clipping
        if t.get_fontsize() < min_pt:
            issues.append(f"font {t.get_fontsize():.1f}pt < {min_pt}: {t.get_text()[:30]!r}")
        if b.x0 < fb.x0 - 1 or b.y0 < fb.y0 - 1 or b.x1 > fb.x1 + 1 or b.y1 > fb.y1 + 1:
            issues.append(f"clipped by figure edge: {t.get_text()[:30]!r}")
    for (t1, b1), (t2, b2) in itertools.combinations(boxes, 2):   # text vs text
        if b1.overlaps(b2):
            issues.append(f"text overlap: {t1.get_text()[:20]!r} / {t2.get_text()[:20]!r}")
    if scatter_pts:                                      # text vs markers
        for ax in fig.axes:
            for col in ax.collections:
                off = col.get_offsets()
                if len(off) == 0:
                    continue
                if len(off) > 5000:                      # dense layer: label-over-marker not checked, say so
                    issues.append(f"note: scatter with {len(off)} points skipped for label-over-marker; check by eye")
                    continue
                xy = col.get_offset_transform().transform(off)
                for t, b in boxes:
                    if t.axes is ax and t.get_text() and ((xy[:, 0] > b.x0) & (xy[:, 0] < b.x1)
                            & (xy[:, 1] > b.y0) & (xy[:, 1] < b.y1)).any():
                        issues.append(f"label covers a marker: {t.get_text()[:20]!r}")
    for ax in fig.axes:                                  # text placed in an axes that overhangs it
        ab = ax.get_window_extent(r)
        for t in ax.texts:
            b = Text.get_window_extent(t, r)
            if t.get_visible() and t.get_text().strip() and (b.x1 > ab.x1 + 1 or b.x0 < ab.x0 - 1):
                issues.append(f"note: text overhangs the axes horizontally (intended?): {t.get_text()[:20]!r}")
    for ax in fig.axes:                                  # legend over data
        lg = ax.get_legend()
        if lg:
            lb = lg.get_window_extent(r)
            for col in ax.collections:
                off = col.get_offsets()
                if len(off):
                    xy = col.get_offset_transform().transform(off)
                    if ((xy[:, 0] > lb.x0) & (xy[:, 0] < lb.x1) & (xy[:, 1] > lb.y0) & (xy[:, 1] < lb.y1)).any():
                        issues.append("legend covers data points")
            for ln in ax.lines:
                xy = ln.get_transform().transform(np.column_stack(ln.get_data()))
                if ((xy[:, 0] > lb.x0) & (xy[:, 0] < lb.x1) & (xy[:, 1] > lb.y0) & (xy[:, 1] < lb.y1)).any():
                    issues.append("legend covers a line")
    return issues

def palette_report(hex_colours, min_dl=15, min_de=10):
    rgb = np.array([[int(h[i:i+2], 16) / 255 for i in (1, 3, 5)] for h in hex_colours])
    out = []
    views = {"normal": None}
    for k in ("deuteranomaly", "protanomaly", "tritanomaly"):
        views[k] = {"name": "sRGB1+CVD", "cvd_type": k, "severity": 100}
    for name, sp in views.items():
        s = rgb if sp is None else np.clip(cspace_convert(rgb, sp, "sRGB1"), 0, 1)
        jab = cspace_convert(s, "sRGB1", "CAM02-UCS")
        for i, j in itertools.combinations(range(len(s)), 2):
            de = np.linalg.norm(jab[i] - jab[j])
            if de < min_de:
                out.append(f"{name}: {hex_colours[i]} vs {hex_colours[j]} dE={de:.1f}")
    lum = cspace_convert(rgb, "sRGB1", "CIELab")[:, 0]   # greyscale proxy (L*, 0 to 100)
    for i, j in itertools.combinations(range(len(rgb)), 2):
        if abs(lum[i] - lum[j]) < min_dl:
            out.append(f"greyscale: {hex_colours[i]} vs {hex_colours[j]} dL*={abs(lum[i]-lum[j]):.1f}")
    return out
