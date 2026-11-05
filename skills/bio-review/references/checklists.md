# Review checklists

## Engineering axis
- [ ] Public interfaces small and deep; complexity concentrated, not spread (deletion test)
- [ ] I/O and convention handling separated from computation
- [ ] Tests exercise the seam, not internals; no mock-heavy tests of private calls
- [ ] Errors are specific and actionable (which file, which record number, which contig), never silent
- [ ] No quadratic loops over reads/variants where a sorted or indexed approach exists
- [ ] Streaming where inputs may exceed memory
- [ ] Types and names carry units and conventions
- [ ] Lint, format and type checks pass

## Spec-faithfulness axis
- [ ] Every acceptance item in the ticket is met and tested
- [ ] Nothing beyond the ticket was added without a note
- [ ] Inputs and outputs match the scientific contract (formats, fields, coordinate convention, units)
- [ ] Invariants listed in the spec have tests
- [ ] Oracle named in the ticket is the one actually used

## Scientific-validity axis
- [ ] Coordinate conventions correct at every boundary (bio-conventions checklist)
- [ ] Assembly and annotation versions checked, not assumed
- [ ] Oracle strength: at least one of hand fixture, simulation, truth set, or reference tool; not only snapshots
- [ ] Expected values were not derived solely from the implementation
- [ ] Biological edge cases: minus strand, overlapping features, multi-mapping reads, duplicates, multi-allelic sites, sex chromosomes, MT, alt/decoy contigs, zero-length features
- [ ] Statistics: model assumptions plausible (independence, distribution, replicates), multiple-testing correction applied where claimed, effect sizes reported
- [ ] Filtering applied in the stated order (e.g. before vs after normalisation)
- [ ] Results would survive the sentence a methods section would say about them
- [ ] Data policy respected in code, tests, fixtures, logs and PR text

### Web app items (when the diff touches a web app, `bio-webapp`)
- [ ] Coordinates: one boundary module owns base convention and strand; displayed positions equal the hand-verified strings in the fixture README; no second position-to-pixel mapping
- [ ] Build and contigs: the accepted build and contig set are declared and shown before upload; a wrong build or contig style is rejected with a one-line error, never mapped silently
- [ ] Provenance: every shipped data file records tool, version, build, date and checksum, shows them in the app, and a test fails if the checksum differs from the file (`bio-repro`)
- [ ] Egress: the egress test covers request and console events, the offline check and the visible privacy statement, and it was shown to fail on a deliberate third-party fetch, with the CSP present and absent
- [ ] Fixtures are hand-written, simulated or public, with provenance; no real restricted records in tests, screenshots or shipped data files (`bio-data-policy`)
- [ ] Expected values come from an independent oracle, not from the code under test
