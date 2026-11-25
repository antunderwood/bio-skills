# Benchmarking against a truth set

Read when the code compares calls with a truth set (for example GIAB).

When the code compares calls with a truth set, settle these before building: confident regions applied to both sides (and how many truth records fall outside them); FILTER policy; duplicate records; representation and normalisation (exact match or haplotype-aware); allele-level or genotype-level matching; sample handling; and stratified denominators. A comparison derived from the truth itself checks bookkeeping, not accuracy; an established comparer (hap.py, vcfeval) is the real independent check.
