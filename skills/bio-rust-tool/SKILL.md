---
name: bio-rust-tool
description: Conventions for bioinformatics command-line tools in Rust, new or adapted from an existing tool: crate layout, noodles or rust-htslib I/O, clap CLI, proptest (randomised tests), comparison testing against a reference tool, benchmarks and release. Use when writing, porting or changing a Rust tool.
---

# bio-rust-tool

**The agent applies this when relevant. You do not type it.**

## Layout

Start flat for a small tool (one `lib.rs`); split into the layout below when a file passes about 300 lines.

```
Cargo.toml / Cargo.lock (pinned versions file) / rust-toolchain.toml
src/
    main.rs        # thin: clap parsing, call lib, exit codes
    lib.rs         # public API (makes the core testable and reusable)
    io/            # readers/writers; convention conversion (bio-conventions)
    types.rs       # domain types, checked on creation
    core/          # science, pure functions
tests/
    cli.rs         # assert_cmd end-to-end on test files
    differential.rs# compare with reference tool outputs (see below)
    test-files/           # small test input files
benches/           # criterion
```

## I/O choice

- **noodles:** pure Rust, no C deps, easy cross-compilation; `Position` is 1-based by type, which helps.
- **rust-htslib:** wraps C htslib; mature CRAM and remote file support; positions 0-based; needs C toolchain.
- Record the choice as a decision record (see bio-setup). Do not mix both for one format.

## Porting an existing tool (reimplementation)

1. **Snapshot the reference first.** Build a script that runs the reference tool (pinned by container image digest and platform, noting any emulated platform) and the new tool on the same small test input files and compares outputs field by field, comparing bytes not lines. Commit the reference outputs with the version that produced them and the test file source hashes.
2. Choose a target per behaviour: exact match, within tolerance, or deliberate divergence. **Every divergence gets a decision record** (see bio-setup) with the reason (bug in the original, performance, correctness) and a test that pins the new behaviour.
3. Port one behaviour at a time (a thin end-to-end piece per issue), keeping the script green.
4. Watch for silent differences: sort stability, tie-breaking, floating-point summation order, rounding and integer width, default filters (MAPQ, duplicates, secondary or supplementary flags), header ordering.
5. Define well-formed input as what the reference accepts. Probe it (a malformed file, a spec-forbidden flag, a missing EOF block) and record the malformed-input policy as a decision record early.
6. Where the input space is small (for example 12 flag bits), sweep it exhaustively. Deliberately break the implementation in a few ways: a break that survives the hand tests means a missing test file.
7. Prefer the I/O library that shares no code with the reference, so the comparison stays independent.

## Commands and checks

- Feedback loop: `cargo test` (under 60 s), plus `cargo clippy -- -D warnings` and `cargo fmt --check`.
- Randomised tests with `proptest` for rules that must always hold (`bio-tdd`).
- Benchmarks with `criterion` on a realistic test file; record results in PRs that touch hot paths.
- Errors: `thiserror` in lib, `anyhow` in main, messages naming file and record.
- Parallelism: `rayon` or bgzf multithreaded readers; output must be deterministic regardless of thread count (test it; if the tool is single-threaded, say so in the spec and skip this).

## Compiling for the browser (WebAssembly)

Only when `bio-webapp` has measured the need (its Rust and WebAssembly section). Keep the core a plain library crate with no file or thread use, build for `wasm32-unknown-unknown`, and expose a thin `wasm-bindgen` layer. Run the same reference comparison as the TypeScript version, natively and through the built module in the browser; the page needs the `wasm-unsafe-eval` policy variant from `bio-webapp`. Threads and file I/O do not carry over; say so in the spec.

## Release

- `cargo dist` or GitHub Actions building static Linux (musl) and macOS binaries; bioconda recipe; `--version` reports git commit.
