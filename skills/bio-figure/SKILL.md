---
name: bio-figure
description: Produce a clear, publication-quality figure from a stated claim. Grills on the claim and venue, plans the panels, writes a data contract, builds with matplotlib or ggplot2, runs a render-view-fix loop and automated checks, then exports with source data and alt text.
disable-model-invocation: true
---

# bio-figure

Run this skill only when the user asks for it by name.

A figure is an argument. Start from the claim, not the plot type, and never trust library defaults.

Read these when a step points to them: `references/chart-forms.md` (which form for which claim), `references/figure-qc.md` (the QC checklist), `references/figqc.py` (automated checks for matplotlib), `references/venues.md` (journal sizes and formats, with verification status).

## Steps

0. If there is no scoping note in `docs/scoping/` for this figure or paper, recommend `/bio-grill` first, unless the user says the figure is small and self-contained.
1. **Grill** (`bio-grilling`, in rounds; skip what the scoping note or the request already answers):
   - The one-sentence claim the figure supports, with the key number if known.
   - Audience and venue. Look the venue up in `references/venues.md`; the journal's rule always wins over the defaults. With no venue, recommend the safe default profile: 180 mm wide, up to 170 mm tall, 7 pt text (6 pt tick labels allowed; 8 pt where PLOS applies), panel letters 8 pt bold, vector PDF with embedded fonts plus a PNG preview.
   - What is compared to what, and what the eye should do first.
   - Statistics: individual points, n counted as independent biological units, summary, what the uncertainty mark means, test and correction.
   - Data policy: may individual-level points be shown?
2. **Choose the form** from `references/chart-forms.md`, as an expert in the field would. A volcano or MA plot is an overview, not the claim: for a claim about named genes also show effect size with a confidence interval and per-sample points. State the choice, the obvious alternative and why.
   **Scope the figure.** The main figure carries the claim in at most three panels and must read in about 10 seconds. QC (PCA, sample distances), robustness ranges and null checks go in a supplementary figure with the same rules. Label genes with symbols looked up from the annotation (record the source), not bare IDs or numbered references that send the reader to another panel; if no symbol exists, label the ID directly.
3. **Plan the panels** before coding. Write `figures/<fig_id>/plan.md`: for each panel its one question, encoding, axes with units, and where the legend, threshold labels and annotations will sit. Prefer direct labels to a legend, and reserve their space in the mm grid.
4. **Data contract.** `figures/<fig_id>/data_contract.md`: input file and producing script, columns and units, filters, n per group. One tidy table per panel. Computation and plotting live in separate scripts.
5. **Build** with `bio-figure-craft` (matplotlib) or `bio-figure-craft-r` (ggplot2), by the language in `.bio-skills.yaml` or the grill; for any other plotting library (Makie, D3, Observable Plot) follow this skill's rules and port the checks by hand. One deterministic script per figure, one shared style file per paper. Every number, count or label drawn on the figure comes from the table and is asserted in code.
6. **Review loop (mandatory, at most 3 rounds).**
   1. Render at the final mm size and view the PNG (open it with the agent's image-viewing tool; if the agent cannot view images, ask the human to look and report defects against the checklist).
   2. Go through `references/figure-qc.md` and list every defect, writing "none" for items that pass.
   3. Run `references/figqc.py` at the start of each round (it is cheap) and `pdffonts` on the final PDF; fix and re-render. Check a leader-line label by eye, since the script cannot judge ambiguity.
   4. Zero failures, or each remaining one waived with a reason in the legend draft.
7. **Export** vector in the venue's format with fonts embedded and text not outlined, a PNG preview, and `source_data_<panel>.csv` per panel. Under `restricted` policy, source data is aggregate only unless the human confirms the journal's controlled-access route.
8. **Legend and alt text** in `figures/<fig_id>/legend.md`: the claim as the title (kept out of the image), then each panel, n, what the error bar means, test and correction, colour-bar limits and any capped values. Add a two-part alt text: a short identification and a long description with scales and trends.

**Light mode.** If the scoping note is a light note, merge steps 3 and 4 into one file (keep `legend.md` separate), and table preparation may sit inside `plot.py`. Keep step 6 and the per-panel source data.

## Do not

- Put a legend, label or annotation over data or a threshold line.
- Use bar-of-means, truncated bar axes, dual axes, rainbow or jet colour maps, or red against green alone.
- Put QC, robustness or null-check panels in the main figure, or more than three panels in it.
- Label every gene, type numbers in by hand, or add decoration that carries no information.
- Read distances, cluster sizes or gaps in a UMAP or t-SNE as evidence.
