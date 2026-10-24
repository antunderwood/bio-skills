# Invariants worth property-testing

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
- Normalisation (left-align, trim) is idempotent
- Splitting multi-allelics then rejoining preserves alleles
- Allele frequency in [0, 1]; genotype allele indices within ALT count

## Statistics and normalisation
- Library-size normalisation is invariant to scaling all counts by a constant (where the method claims this)
- Permuting sample order does not change per-feature results
- Adjusted p-values are monotone in raw p-values and never smaller than raw

## Pipelines
- Running twice with the same inputs and seed gives identical outputs (checksums)
- Resume after interruption gives the same outputs as an uninterrupted run
- Output sample set equals input sample set (nothing silently dropped)
