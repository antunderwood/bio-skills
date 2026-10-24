# Bio Skills

Agent skills for bioinformatics software and analysis, adapted from Matt Pocock's [mattpocock/skills](https://github.com/mattpocock/skills) (MIT). Same philosophy: small, composable skills you invoke yourself; state lives in your repo (GLOSSARY.md, ADRs, GitHub Issues). Adapted for the failures that matter in bioinformatics: silently wrong results, tests that agree with a wrong implementation, and restricted data.

Design rationale and per-workflow guidance: [docs/design.md](docs/design.md).

## Install

Copy or symlink `skills/*` into your agent's skills directory:

- Claude Code, per project: `.claude/skills/`
- Claude Code, per user: `~/.claude/skills/`
- Other agents: wherever they load `SKILL.md` folders

Then, in each repo: `/bio-setup`.

Do not install these alongside Pocock's skills of the same purpose without deciding which to use; names are prefixed `bio-` so they do not collide, but two grilling skills in one session is noise.

## Skills

User-invoked (you type the command):

| Skill | Purpose |
| --- | --- |
| `/bio-setup` | One-time repo config, data policy, labels, GLOSSARY.md, ADRs |
| `/bio-router` | Which skill next? |
| `/bio-grill` | Start here for any work: classifies the task into one of seven workflows (package, Rust tool, pipeline, analysis, figures, maintenance, reproduction), sweeps for unknown unknowns (prior art, data surprises, cost of being wrong), then grills through the workflow checklist |
| `/bio-spec` | Conversation to GitHub spec issue with scientific contract |
| `/bio-tickets` | Spec to tracer-bullet tickets with blocking edges |
| `/bio-implement` | Ticket to tested code to three-axis review to PR |
| `/bio-explore` | Exploratory analysis with a lab log |
| `/bio-formalise` | Exploratory code to tested module or pipeline step |
| `/bio-figure` | Claim to publication figure with source data |
| `/bio-handoff` | Session summary for the next session or colleague |

Model-invoked (the agent applies these when relevant; user-invoked skills call these):

`bio-grilling`, `bio-data-policy`, `bio-inspect-data`, `bio-conventions`, `bio-tdd`, `bio-fixtures`, `bio-diagnose`, `bio-review`, `bio-repro`, `bio-module-design`

Stack skills (model-invoked, chosen by project type and language):

| Stack | Skill |
| --- | --- |
| Python package (uv, pytest, hypothesis, ruff, pyright) | `bio-python-package` |
| R package or R analysis code (renv, testthat, Bioconductor) | `bio-r-package` |
| Rust tool (noodles or rust-htslib, proptest) | `bio-rust-tool` |
| Nextflow pipeline (nf-core style) | `bio-nextflow` |
| Snakemake pipeline (workflow catalog style) | `bio-snakemake` |
| Figures in Python (matplotlib) | `bio-figure-craft` |
| Figures in R (ggplot2, ComplexHeatmap) | `bio-figure-craft-r` |

Composition rule: user-invoked skills may use any model-invoked skill, never another user-invoked skill directly (they suggest it as the next step instead).

## Data policy

`restricted` by default. Under `restricted`, agents read headers and aggregates only, never records or sample identifiers, and build fixtures from synthetic or public data. Set `data_policy: open` in `.bio-skills.yaml` only when all data in scope is public or non-human, and record the decision as an ADR.

## Licence and credit

MIT, see [LICENSE](LICENSE). The approach (grilling, GLOSSARY.md, ADRs, tracer-bullet tickets, TDD at seams, deep modules, multi-axis review) is adapted from Matt Pocock's [mattpocock/skills](https://github.com/mattpocock/skills), also MIT. The text of these skills is new.
