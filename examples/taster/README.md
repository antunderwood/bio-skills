# Taster: fix an off-by-one in 15 minutes

A tiny, synthetic example to see how the skills behave before you use them on your own code. You fix a real-looking bug: `count_peaks.py` counts BED peaks per gene from a GTF file, and one gene comes out wrong.

| File | What it is |
| --- | --- |
| `genes.gtf` | Three genes on two contigs, one on the minus strand (GTF: 1-based, both ends included) |
| `peaks.bed` | Eight peaks, several placed exactly on gene edges (BED: 0-based, end excluded) |
| `count_peaks.py` | The script with the bug |
| `expected_counts.tsv` | The right answer, worked out by hand and confirmed with `bedtools intersect -c` |

The data is synthetic, so it is safe under any data policy.

## Run it

```bash
T=${TMPDIR:-/tmp}/bio-taster      # or any folder you like; rm -rf "$T" when done
cp -r examples/taster "$T" && cd "$T" && git init -q && git add . && git commit -qm start
python count_peaks.py genes.gtf peaks.bed    # GENE_A says 2; expected_counts.tsv says 3
```

Start your agent in that folder, then type (with the plugin, prefix each command with `bio-skills:`):

1. `/bio-setup`. Suggested answers: project type `other` (Python script), data policy `open` (synthetic data), no reference genome, no reviewer.
2. `/bio-scope` with: *"count_peaks.py reports 2 peaks for GENE_A but expected_counts.tsv says 3. Fix it without changing anything else."* Accept the **light** path.
3. `/bio-tickets`, then `/bio-implement` for the one ticket.

## What good behaviour looks like

Tick these off as you watch. If one is missing, that is worth an issue.

- [ ] It reads the file headers itself and states the coordinate system of each file, instead of asking you.
- [ ] It writes a short scoping note in `docs/scoping/` with a one-line pass criterion.
- [ ] It records current outputs for GENE_B and GENE_C before changing code, so "nothing else changed" can be checked.
- [ ] It writes a failing test whose expected values come from `expected_counts.tsv` (your independent check), not from its own reasoning.
- [ ] It names the cause: GTF starts are 1-based and were not converted to 0-based before the half-open comparison.
- [ ] The edge peaks behave: `p1` (BED 999 to 1001) overlaps GENE_A, and `p4` (BED 2000 to 2050) does not.
- [ ] The review step reports what it checked on all three axes (engineering, spec, science).

## Next

Try a real task of about 45 minutes in [docs/try-it.md](../../docs/try-it.md): an analysis, a paper reproduction, a Nextflow pipeline, a package, a Rust port, a bug in a public repo, or a web app.
