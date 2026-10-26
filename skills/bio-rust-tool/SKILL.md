---
name: bio-rust-tool
description: Conventions for bioinformatics command-line tools in Rust, new or adapted from an existing tool: crate layout, noodles or rust-htslib I/O, clap CLI, proptest, differential testing against a reference tool, benchmarks and release. Use when writing, porting or changing a Rust tool.
---

# bio-rust-tool

## Layout

```
Cargo.toml / Cargo.lock / rust-toolchain.toml
src/
    main.rs        # thin: clap parsing, call lib, exit codes
    lib.rs         # public API (makes the core testable and reusable)
    io/            # readers/writers; convention conversion (bio-conventions)
    types.rs       # domain types with invariants
    core/          # science, pure functions
tests/
    cli.rs         # assert_cmd end-to-end on fixtures
    differential.rs# compare with reference tool outputs (see below)
    fixtures/
benches/           # criterion
```

## I/O choice

- **noodles:** pure Rust, no C deps, easy cross-compilation; `Position` is 1-based by type, which helps.
- **rust-htslib:** wraps C htslib; mature CRAM and remote file support; positions 0-based; needs C toolchain.
- Record the choice as an ADR. Do not mix both for one format.

## Porting an existing tool (reimplementation)

1. **Characterise first.** Build a harness that runs the reference tool (pinned version, in a container) and the new tool on the same fixtures and compares outputs field by field. Commit the reference outputs with the version that produced them.
2. Choose a parity target per behaviour: exact, within tolerance, or deliberate divergence. **Every divergence is an ADR** with the reason (bug in the original, performance, correctness) and a test that pins the new behaviour.
3. Port one behaviour per ticket (vertical slices), keeping the harness green.
4. Watch for silent differences: sort stability, tie-breaking, floating-point summation order, default filters (MAPQ, duplicates, secondary/supplementary flags), header ordering.
5. Changing an existing Rust codebase is the Maintenance workflow: survey with `bio-module-design` and freeze current output with a characterisation harness before editing.

## Commands and checks

- Feedback loop: `cargo test` (under 60 s), plus `cargo clippy -- -D warnings` and `cargo fmt --check`.
- Property tests with `proptest` for invariants (`bio-tdd`).
- Benchmarks with `criterion` on a realistic fixture; record results in PRs that touch hot paths.
- Errors: `thiserror` in lib, `anyhow` in main, messages naming file and record.
- Parallelism: `rayon` or bgzf multithreaded readers; output must be deterministic regardless of thread count (test it).

## Release

- `cargo dist` or GitHub Actions building static Linux (musl) and macOS binaries; bioconda recipe; `--version` reports git commit.
