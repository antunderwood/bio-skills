---
name: bio-figure
description: Produce a publication-quality figure from a stated claim. Grills on the claim, journal constraints and statistics, writes a data contract, builds the figure with matplotlib (bio-figure-craft) or ggplot2 (bio-figure-craft-r), runs checks, and exports with source data.
disable-model-invocation: true
---

# bio-figure

A figure is an argument. Start from the claim, not the plot type.

## Steps

0. If there is no scoping note in `docs/scoping/` for this figure or paper, recommend `/bio-grill` first (prior art, consumers, cost of being wrong), unless the user says the figure is small and self-contained.
1. **Grill** (`bio-grilling`, in rounds; skip what the scoping note or the request already answers):
   - The one-sentence claim the figure supports, with the key number if known.
   - Audience and venue: journal, talk, report. Size limits in mm (e.g. single column about 85 to 90 mm, double about 170 to 180 mm; check the journal), font family and minimum size (the journal minimum always wins; often 5 to 7 pt). If no venue is given, recommend a generic double-column profile: 180 mm wide, up to 240 mm tall, 6 pt minimum, PDF plus 300 dpi PNG, file format (PDF/EPS vector, TIFF raster at 300 to 600 dpi).
   - What is compared to what. What the reader's eye should do first.
   - Statistics shown: individual points, n per group, error bar meaning (SD, SEM, CI), test and correction. Error bars always defined in the legend.
   - Data policy: may individual-level points be shown?
2. **Choose the form** by the comparison, as an expert in the field would: distributions → points plus box or violin, not bar-of-means; paired data → connected points; many genes × samples → clustered heatmap with stated scaling; genomic position → track; enrichment → dot plot of effect and significance. State the choice and the obvious alternative, and why.
3. **Data contract.** Write `figures/<fig_id>/data_contract.md`: input file and the script that produced it, columns and units, filters applied, n per group. The figure script reads only these tidy tables, one per panel, each listed in the contract. Computation and plotting live in separate scripts.
4. **Build** with `bio-figure-craft` (matplotlib) or `bio-figure-craft-r` (ggplot2), by the language in `.bio-skills.yaml` or the grill. One script per figure: `figures/<fig_id>/plot.py` or `plot.R`, deterministic, no notebooks for final output. All figures in one paper use one language and one shared style file, unless an ADR says otherwise, so fonts and colours match.
5. **Check** (render and look at it):
   - Readable at final print size (render at 100% of the mm size).
   - Colour-blind safe and greyscale-legible (convert the PNG with `PIL.Image.convert('L')` and check that categories differ in luminance by at least 0.15); colour encodes meaning consistently across figures.
   - Axes labelled with units; no truncated axes on bars; log scales labelled.
   - n, error-bar meaning, and test stated in the legend draft.
   - Numbers in the figure match the source table (assert in code).
6. **Export** vector plus PNG preview, and `source_data_<panel>.csv`, one per panel (many journals require it). Under `restricted` policy, source data is aggregate only unless the human confirms the journal's controlled-access route.
7. **Legend draft** in `figures/<fig_id>/legend.md`: title as the claim, then panels, statistics, n.

**Light mode.** If the scoping note is a light note, collapse steps 3 to 7: one tidy table per panel is still required, but the data contract and legend may share one file, and the table preparation may sit inside `plot.py`. Keep the checks in step 5 and the per-panel source data in step 6.
