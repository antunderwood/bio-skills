---
name: bio-rust-tool
description: Conventions for bioinformatics command-line tools in Rust, new or adapted from an existing tool: crate layout, noodles or rust-htslib I/O, clap CLI, proptest, differential testing against a reference tool, benchmarks and release. Use when writing, porting or changing a Rust tool.
---

# bio-rust-tool

## Layout

Start flat for a small tool (one `lib.rs`); split into the layout below when a file passes about 300 lines.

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
5. Pin the reference by image digest and platform (note an emulated platform) and commit fixture source hashes.
6. Define well-formed input as what the reference accepts. Probe it (a malformed file, a spec-forbidden flag, a missing EOF block) and record the malformed-input policy as an ADR early.
7. Probe the reference's arithmetic and output formatting (rounding, integer width, single versus double precision, trailing whitespace) and compare bytes, not lines.
8. Where the input space is small (for example 12 flag bits), sweep it exhaustively. Run several deliberate mutations on the implementation, not only the harness: a mutation that survives the hand tests means a missing fixture.
9. Prefer the I/O library that shares no code with the reference, so the differential test stays independent.
10. Changing an existing Rust codebase is the Maintenance workflow: survey with `bio-module-design` and freeze current output with a characterisation harness before editing.

## Commands and checks

- Feedback loop: `cargo test` (under 60 s), plus `cargo clippy -- -D warnings` and `cargo fmt --check`.
- Property tests with `proptest` for invariants (`bio-tdd`).
- Benchmarks with `criterion` on a realistic fixture; record results in PRs that touch hot paths.
- Errors: `thiserror` in lib, `anyhow` in main, messages naming file and record.
- Parallelism: `rayon` or bgzf multithreaded readers; output must be deterministic regardless of thread count (test it; if the tool is single-threaded, say so in the spec and skip this).

## Compiling for the browser (WebAssembly)

Only when `bio-webapp` has measured the need (its Rust and WebAssembly section sets the trigger). Keep the core a plain library crate with no file or thread use, build it for the `wasm32-unknown-unknown` target (`rustup target add` once), and expose a thin `cdylib` or `wasm-bindgen` layer. Run the same differential test against the reference tool on the same fixture as the TypeScript version, natively with `cargo test` and again through the built module in the browser seam. The page needs the `wasm-unsafe-eval` CSP variant from `bio-webapp`. Rayon threads and file I/O do not carry over to this target; say so in the spec.

## Release

- `cargo dist` or GitHub Actions building static Linux (musl) and macOS binaries; bioconda recipe; `--version` reports git commit.
