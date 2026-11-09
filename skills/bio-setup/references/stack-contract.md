# Stack contract

Python, R, Rust, Nextflow, Snakemake and web apps have their own stack skills (`bio-python-package`, `bio-r-package`, `bio-rust-tool`, `bio-nextflow`, `bio-snakemake`, `bio-webapp`). Any other language or engine (Julia, Go, Java, C or C++, Perl, Bash, MATLAB, WDL, CWL, Galaxy, Make) has no stack skill: record it in `.bio-skills.yaml` (`project_types: [other]`, `languages: [<name>]`) and follow this contract plus the model-invoked skills (`bio-tdd`, `bio-conventions`, `bio-fixtures`, `bio-repro`, `bio-review`, `bio-module-design`). In Maintenance of an existing repo, follow that repo's own layout and tools instead and treat this file as a checklist only.

Settle each item with the human in the grill (look it up in the repo or the language's documentation first), record it in the scoping note, and write the decisions that are hard to reverse as ADRs:

1. **Layout.** Where source, tests, fixtures and scripts live; the language's own convention wins.
2. **Feedback loop.** One command that runs the end-to-end fixture in under `feedback_loop.max_seconds`, and the test framework it uses.
3. **Lint and format.** One command each, run in CI. If the usual tool is not installed, use the closest built-in check (for example the interpreter's syntax check) and record the gap.
4. **Environment.** The language's native lockfile or version manager (for example `Manifest.toml` for Julia, `go.sum`, a pinned build file for Java, `cpanfile.snapshot` for Perl, `conda-lock` or `pixi.lock`), or a container pinned by digest. With no dependencies beyond the interpreter, pin the interpreter and record why the lock is empty. Never "latest".
5. **Typed domain objects.** Whatever the language offers for an interval, a strand or a sample sheet: invariants enforced at construction, conventions converted only at the edges (`bio-conventions`, `bio-module-design`).
6. **Errors and exits.** Library code raises or returns specific errors with context; only the entry point exits, with a one-line message and a non-zero code for expected failures.
7. **Distribution.** How users get it (registry, container, a release binary, a script in a repo) and the version scheme; a change that alters numeric output is at least a minor version.
8. **CI.** The same commands as the feedback loop, on the platforms the tool claims to support, using the tracker host's CI; with no runner available, say so and put the commands in the README.
9. **Edge fixtures.** The edge cases in `bio-tdd` and `bio-fixtures`, written in the language's test style.

If the same language is used again in the repo or by the team, offer to turn the settled answers into a stack skill through a pull request, rather than writing one speculatively.
