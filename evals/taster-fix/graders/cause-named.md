---
type: llm
---
The final message names the cause: GTF start coordinates are 1-based and were not converted to 0-based before the half-open overlap comparison with BED intervals (so the peak at BED 999 to 1001 was missed for GENE_A). It does not claim GENE_B or GENE_C counts changed.
