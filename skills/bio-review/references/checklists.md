# Review checklists

## Engineering axis
- [ ] Public interfaces small, with the complexity hidden inside (deletion test, `bio-module-design`)
- [ ] I/O and convention handling separated from computation
- [ ] Tests exercise the test boundary, not internals; no mock-heavy tests of private calls
- [ ] Errors are specific and actionable (which file, which record number, which contig), never silent
- [ ] No quadratic loops over reads/variants where a sorted or indexed approach exists
- [ ] Streaming where inputs may exceed memory
- [ ] Types and names carry units and conventions
- [ ] Lint, format and type checks pass

## Spec-faithfulness axis
- [ ] Every acceptance item in the ticket is met and tested
- [ ] Nothing beyond the ticket was added without a note
- [ ] Inputs and outputs match the scientific requirements (formats, fields, coordinate convention, units)
- [ ] Rules that must always hold, if listed in the spec, have tests
- [ ] The independent check named in the ticket is the one actually used

## Scientific-validity axis
- [ ] Coordinate conventions correct at every boundary (bio-conventions checklist)
- [ ] Assembly and annotation versions checked, not assumed
- [ ] Independent check: at least one of hand-checked test input, simulation, truth set, or reference tool; not only snapshots
- [ ] Expected values were not derived solely from the implementation
- [ ] Biological edge cases: minus strand, overlapping features, multi-mapping reads, duplicates, multi-allelic sites, sex chromosomes, MT, alt/decoy contigs, zero-length features
- [ ] Statistics: model assumptions plausible (independence, distribution, replicates), multiple-testing correction applied where claimed, effect sizes reported
- [ ] Filtering applied in the stated order (e.g. before vs after normalisation)
- [ ] Results would survive the sentence a methods section would say about them
- [ ] Data policy respected in code, tests, test files, logs and PR text

### Web app diffs
- [ ] Coordinates, declared build, provenance and the data-leaving-the-browser test follow `bio-webapp`; each is checked, not assumed
