# Journal figure requirements

Checked on 26 Oct 2026 by reading the source pages where marked VERIFIED. Journals change these rules: confirm against the current author guidelines before submission, and update the "checked" column when you do.

| Journal | Widths | Fonts | Resolution and format | Status |
| --- | --- | --- | --- | --- |
| Nature | 89 mm single column, 183 mm double, maximum height 170 mm | Arial or Helvetica, 5 to 7 pt, panel labels 8 pt bold upright lowercase, TrueType embedded (type 42), text not outlined | Main figures: vector (.ai, .eps, .pdf) preferred; .png, .tiff and .jpeg are not accepted for main figures; RGB. Extended Data: up to 300 dpi, up to 10 MB | VERIFIED: https://research-figure-guide.nature.com/figures/building-and-exporting-figure-panels/ and http://research-figure-guide.nature.com/figures/preparing-figures-our-specifications/ . The page states 300 dpi in one place and 450 dpi in another without reconciling them |
| PLOS ONE | 6.68 to 19.05 cm wide (13.2 cm or less matches the text column), up to 22.23 cm tall | Arial, Times or Symbol only, 8 to 12 pt, fonts embedded or outlined in EPS | TIFF or EPS only, 300 to 600 dpi, RGB, under 10 MB, no title or figure number inside the file | VERIFIED: https://journals.plos.org/plosone/s/figures . At 600 dpi the maximum width exceeds the stated pixel cap; the page does not say which wins |
| eLife | At least 10 cm wide (20 cm for full-page figures) | No family or size rule on the page | TIFF (8-bit), JPG, EPS, AI or vector PDF, at least 300 dpi, RGB; source data one file per figure; legends give n, error bar meaning and test | VERIFIED (first 100,000 of 145,257 characters): https://elife-rp.msubmit.net/html/elife-rp_author_instructions.html |
| Cell Press | 85 mm (one column), 114 mm (1.5), 174 mm (full); some titles differ | Arial, embedded, about 6 to 8 pt, line weight 0.5 to 1.5 pt | 300 dpi colour, 500 dpi black and white, 1000 dpi line art at print size | UNVERIFIED: the page returned 403; values come from a search summary of https://www.cell.com/information-for-authors/figure-guidelines and disagree with another summary on the 1.5-column size and graphical abstract fonts |
| Science family | Science: 5.7 cm, 12.1 cm, 18.4 cm (an older guide gave 5.5 and 12 cm); Science Advances: 9 cm and 18.4 cm | Science: legible after reduction, about 7 pt, not below 5 pt; Science Advances: sans serif, 6 pt minimum | Vector preferred; raster line art at least 300 dpi, Science Advances line art at least 1200 dpi; do not upsample | UNVERIFIED: all science.org pages returned 403; sources disagree. The editor's marked copy sets the final size |

## Defaults and conflicts

The safe default in `/bio-figure` (180 mm wide, 170 mm tall, 7 pt, vector PDF with embedded fonts) meets Nature's width and height and eLife, but PLOS ONE needs 8 to 12 pt and a TIFF or EPS file, so check the venue first. A venue's rule always wins.
