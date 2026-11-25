# Rules that must always hold, worth testing on many inputs

## Sequences
- `revcomp(revcomp(s)) == s`
- `len(revcomp(s)) == len(s)`
- GC content in [0, 1]; unchanged by reverse complement
- Translating a sequence and back-translating preserves the protein

## Coordinates and intervals
- Round trip: `to_one_based(to_zero_based(iv)) == iv`
- Interval length is non-negative and convention-independent once converted
- Merging intervals: total covered bases never increases; result is sorted and non-overlapping
- Intersect(A, B) is a subset of both A and B in covered bases
- Liftover then reverse liftover returns the original for uniquely mapped intervals

## Reads and counts
- Conservation: reads_in == reads_kept + reads_filtered (per reason)
- Counts are non-negative integers before normalisation
- Assigning reads to features: each read counted at most once per feature unless the method says otherwise
- Downsampling to fraction f never increases any count

## Variants
- Normalisation (left-align, trim) gives the same result when applied twice
- Splitting multi-allelics then rejoining preserves alleles
- Allele frequency in [0, 1]; genotype allele indices within ALT count
