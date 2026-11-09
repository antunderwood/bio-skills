# Pipeline contract

The rules every pipeline follows, whatever the engine. `bio-nextflow` and `bio-snakemake` give the syntax for those two engines; for WDL, CWL, Galaxy, Make or any other engine follow this contract with the stack contract in `bio-setup/references/stack-contract.md`.

1. **Tracer bullet first.** A test profile or test config with two samples runs one step end to end before a second stage exists. Each later ticket extends it by one stage.
2. **Schema-validated inputs.** The sample sheet and the config are validated against a schema at startup. Sample IDs come from the sample sheet only, never parsed from file names downstream.
3. **Distinct test samples.** Use samples with different, known truth, so a swapped or mixed-up sample changes an expected value. Two copies of one read pair cannot detect a swap.
4. **One tool per step.** Each step wraps one tool or one script. Science lives in importable, tested functions, not inline in the workflow file.
5. **Pinned software.** Every step has a pinned container (tag plus digest preferred) or an environment with exact versions. Pin the engine version too (a floor is not a pin).
6. **Reference guard.** Reference files and indexes are parameters with checksums. The assembly or database release is checked in the first step that reads it, in the tracer ticket or ticket 2 at the latest.
7. **Values, not only snapshots.** Steps that carry science assert expected values; snapshots of file checksums cover plumbing only, after timestamps and non-deterministic headers are stripped.
8. **Determinism and resume.** The same inputs give the same outputs (compare checksums across runs). After a forced failure, a resume re-runs only what failed. Sort collected inputs before they feed a step, or resume re-runs it.
9. **Execution is a profile.** The executor (local, Slurm, LSF, cloud) and the container engine (Docker, Apptainer or Singularity, Podman, conda, none) are declared in `.bio-skills.yaml` under `execution` and selected by a profile; cluster options never appear inside steps. The test profile uses the declared engine. The human runs the full-size run.
10. **Provenance.** Each run records the git commit, the command, the engine and tool versions, the lock or digest hashes and the reference checksums beside the outputs.
11. **Data policy.** The test profile uses public or synthetic data only (`bio-fixtures`). Under `restricted`, the agent reads only run reports and aggregate QC from real-data runs.
12. **Full-size run.** A `bio:needs-human` ticket for the run on real infrastructure; its result is summarised as aggregate metrics.
