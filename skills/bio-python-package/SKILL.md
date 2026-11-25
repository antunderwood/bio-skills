---
name: bio-python-package
description: Conventions for bioinformatics Python packages using uv or pixi, pytest, hypothesis (randomised tests), ruff and pyright: src layout, typed domain objects, CLI, small test input files and distribution via PyPI and bioconda. Use when creating or changing a Python package.
---

# bio-python-package

**The agent applies this when relevant. You do not type it.**

When changing existing code, follow the repo's own layout and tools instead of the stack below. Record any divergence as a note in the pull request; only a change of output format or numbers needs a decision record (see bio-setup).

## Environment manager

Pick one in the planning interview and record it; do not mix them in one repo.

- **uv** (default): all dependencies are on PyPI as wheels (pysam, numpy, polars and similar).
- **pixi**: the package or its tests need non-Python tools or libraries only on conda (samtools, bcftools, bedtools, htslib CLIs, R, compiled libs), or the same environment must serve a bioconda recipe. Use `pixi` with `[pypi-dependencies]` for the package itself (editable).

pytest, hypothesis, ruff, pyright, src layout and all conventions below are identical under both.

## Layout

```
pyproject.toml          # project metadata, [tool.ruff], [tool.pytest.ini_options], [tool.pyright]
uv.lock                 # pinned versions file (lockfile), or pixi.lock (pixi.toml, or [tool.pixi] in pyproject.toml)
src/<pkg>/
    __init__.py         # public API re-exports only
    io/                 # readers and writers; all convention handling (bio-conventions)
    types.py            # Interval, Strand, Assembly ... with rules that must always hold (checked on creation)
    core/               # science: pure functions over types
    cli.py              # thin: parse args, call core, write output
tests/
    test-files/           # small test input files (bio-test-files); make_test_files.py; README.md
    test_<boundary>.py  # one test file per test boundary
    test_properties.py  # hypothesis: randomised tests of rules that must always hold
```

## Commands

- Create (uv): `uv init --package --lib <name>`. Python version from the planning interview (default: the oldest still supported that the dependencies allow; see endoflife.date). Delete the generated `hello()` stub.
- Create (pixi): `pixi init --format pyproject <name>`; set `channels = ["conda-forge", "bioconda"]` and `requires-python`; add the package with `pixi add --pypi --editable ./`.
- Add dependencies: uv `uv add pysam`, dev `uv add --dev pytest hypothesis ruff pyright pytest-cov`. pixi `pixi add samtools pysam` (conda first, `--pypi` only when absent from conda-forge and bioconda), dev `pixi add --feature dev pytest hypothesis ruff pyright pytest-cov`.
- Feedback loop (prefix with `uv run` or `pixi run`; define pixi ones as `[tasks]`): `pytest -x -q` (keep under 60 s), then `ruff check && ruff format --check && pyright`.
- Automatic checks (CI) on GitHub Actions or GitLab CI: the same commands on Linux and macOS (Windows if supported) for each supported Python, installing from the pinned versions file (`uv sync --locked`, or `pixi install --locked` via `prefix-dev/setup-pixi`).

## Conventions

- Type hints everywhere; pyright in `standard` or `strict` mode on `src/`.
- Domain types as frozen dataclasses (or attrs) validating in `__post_init__`; enums for strand and convention.
- Library code raises specific exceptions with context (file, record number, contig); only `cli.py` exits, and it turns expected errors (missing file, unknown sample) into one-line messages with exit code 2, not raw tracebacks.
- Logging via `logging`, never `print` in library code.
- Heavy optional deps (e.g. plotting) behind extras: `[project.optional-dependencies]`.
- pysam objects stay inside `io/`; convert to domain types at the edge (pysam is 0-based half-open internally).
- Hypothesis strategies for domain types live in `tests/strategies.py` and are reused across property tests (`bio-tdd`).
- CLI with `argparse` or `typer`; every option documented; `--version` prints package and key dependency versions.

## Distribution

- PyPI release from a GitHub release workflow using trusted publishing (PyPI trusts the workflow, so no password or token is stored).
- Bioconda recipe once the package has CLI users who need non-Python deps; pin minimum versions, not exact, in the recipe.
- Tag releases; changelog per release noting any change that alters numeric output.
