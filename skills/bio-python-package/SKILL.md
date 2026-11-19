---
name: bio-python-package
description: Conventions for bioinformatics Python packages using uv or pixi, pytest, hypothesis, ruff and pyright: src layout, typed domain objects, CLI, fixtures and distribution via PyPI and bioconda. Use when creating or changing a Python package.
---

# bio-python-package

In Maintenance of an existing repo, follow its layout and tools instead of the stack below; record divergences as notes, not tickets.

## Environment manager

Pick one in the grill and record it; do not mix them in one repo.

- **uv** (default): all dependencies are on PyPI as wheels (pysam, numpy, polars and similar).
- **pixi**: the package or its tests need non-Python tools or libraries only on conda (samtools, bcftools, bedtools, htslib CLIs, R, compiled libs), or the same environment must serve a bioconda recipe. Use `pixi` with `[pypi-dependencies]` for the package itself (editable).

pytest, hypothesis, ruff, pyright, src layout and all conventions below are identical under both.

## Layout

```
pyproject.toml          # project metadata, [tool.ruff], [tool.pytest.ini_options], [tool.pyright]
uv.lock                 # or pixi.lock (pixi.toml, or [tool.pixi] in pyproject.toml)
src/<pkg>/
    __init__.py         # public API re-exports only
    io/                 # readers and writers; all convention handling (bio-conventions)
    types.py            # Interval, Strand, Assembly ... with invariants
    core/               # science: pure functions over types
    cli.py              # thin: parse args, call core, write output
tests/
    fixtures/           # bio-fixtures; make_fixtures.py; README.md
    test_<seam>.py
    test_properties.py  # hypothesis
```

## Commands (uv)

- Create: `uv init --package --lib <name>`; Python version from the grill (default: the oldest still supported that the deps allow; check the end-of-life dates, for example on endoflife.date). Delete the generated `hello()` stub.
- Add deps: `uv add pysam` (or `polars`, `numpy`); dev: `uv add --dev pytest hypothesis ruff pyright pytest-cov`.
- Feedback loop: `uv run pytest -x -q` (keep under 60 s); add `uv run ruff check && uv run ruff format --check && uv run pyright`.
- CI: the tracker host's CI (GitHub Actions or GitLab CI) running the same commands with `uv sync --locked` on Linux and macOS (and Windows if the package claims to support it) for each supported Python.

## Commands (pixi)

- Create: `pixi init --format pyproject <name>` (or `pixi init` for `pixi.toml`); set `channels = ["conda-forge", "bioconda"]`, `requires-python`, and add the package with `pixi add --pypi --editable ./`.
- Add deps: `pixi add samtools pysam` (conda first, `--pypi` only when absent from conda-forge/bioconda); dev: `pixi add --feature dev pytest hypothesis ruff pyright pytest-cov`.
- Feedback loop: `pixi run pytest -x -q`, then `pixi run ruff check && pixi run ruff format --check && pixi run pyright` (define these as `[tasks]`).
- CI: same commands with `pixi install --locked` (for example via `prefix-dev/setup-pixi`) on each supported OS and Python.

## Conventions

- Type hints everywhere; pyright in `standard` or `strict` mode on `src/`.
- Domain types as frozen dataclasses (or attrs) validating in `__post_init__`; enums for strand and convention.
- Library code raises specific exceptions with context (file, record number, contig); only `cli.py` exits, and it turns expected errors (missing file, unknown sample) into one-line messages with exit code 2, not raw tracebacks.
- Logging via `logging`, never `print` in library code.
- Heavy optional deps (e.g. plotting) behind extras: `[project.optional-dependencies]`.
- pysam objects stay inside `io/`; convert to domain types at the edge (pysam is 0-based half-open internally).
- Hypothesis strategies for domain types live in `tests/strategies.py` and are reused across property tests (`bio-tdd` invariants).
- CLI with `argparse` or `typer`; every option documented; `--version` prints package and key dependency versions.

## Distribution

- PyPI via trusted publishing from a GitHub release workflow.
- Bioconda recipe once the package has CLI users who need non-Python deps; pin minimum versions, not exact, in the recipe.
- Tag releases; changelog per release noting any change that alters numeric output.
