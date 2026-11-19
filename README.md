# Bio Skills

Agent skills for bioinformatics software and analysis, adapted from Matt Pocock's [mattpocock/skills](https://github.com/mattpocock/skills) (MIT). Same philosophy: small, composable skills you invoke yourself; state lives in your repo (GLOSSARY.md, ADRs, GitHub Issues). Adapted for the failures that matter in bioinformatics: silently wrong results, tests that agree with a wrong implementation, and restricted data.

Design rationale and per-workflow guidance: [docs/design.md](docs/design.md).

## Install

The repo is private, so you need GitHub access first (`gh auth login`, or an SSH key on your account). Pick one method per agent: installing both a plugin and copied skills gives you every skill twice.

### Claude Code (plugin, updates itself)

```bash
claude plugin install bio-skills --marketplace antunderwood/bio-skills
```

This adds the marketplace and installs the plugin in one step (Claude Code 2.1.275 or later). From inside a session, the equivalent is `/plugin install bio-skills --marketplace antunderwood/bio-skills`. On older versions, run `claude plugin marketplace add antunderwood/bio-skills` and then `claude plugin install bio-skills@bio-skills`.

Plugin skills are namespaced, so the commands appear as `/bio-skills:bio-grill`, `/bio-skills:bio-setup` and so on. The shorter `/bio-grill` form used elsewhere in these docs works only with the copied-skills method below. To update, run `claude plugin marketplace update bio-skills` and then `claude plugin update bio-skills`.

### Other agents (Cursor, Codex, OpenCode and others)

```bash
npx skills@latest add antunderwood/bio-skills -a <agent>   # omit -a to choose interactively
```

When asked which skills to take, include all of them, since many call each other, and in particular include `bio-setup`. To update, run `npx skills@latest update`; re-run `add` to pick up new skills. See the [skills CLI](https://github.com/vercel-labs/skills) for the supported agents and flags such as `-g` (global) and `--copy`.

### Manual copy or symlink (any agent, short command names)

```bash
git clone git@github.com:antunderwood/bio-skills.git
ln -s "$PWD"/bio-skills/skills/* ~/.claude/skills/      # per user
ln -s "$PWD"/bio-skills/skills/* <project>/.claude/skills/   # or per project
```

Other agents: link or copy `skills/*` to wherever they load `SKILL.md` folders. Restart the agent so it picks the skills up.

### Updating

Plugin: `claude plugin marketplace update bio-skills`, then `claude plugin update bio-skills`, then restart Claude Code. `npx skills`: `npx skills@latest update`. Symlinked clone: `git pull`. Maintainers: bump `version` in both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` when skills change, or installed copies will not see the update.

### After installing

In each repo, run `/bio-setup` once (`/bio-skills:bio-setup` if you installed the plugin), then start any piece of work with `/bio-grill`.

Do not install these alongside Pocock's skills of the same purpose without deciding which to use; names are prefixed `bio-` so they do not collide, but two grilling skills in one session is noise.

## Scope

Bio Skills is a process layer for **authoring and verifying** bioinformatics code and analyses: how work is scoped, tested against an independent oracle, recorded and reproduced. It does not teach an agent how to run DESeq2 or Seurat, and it is not a library of domain methods.

Out of scope: machine-learning model development, web services with a backend, dashboards that need a server, clinical or regulated pipeline validation, operating HPC or cloud infrastructure, teaching material. Authoring a pipeline that will run on HPC or the cloud is in scope; running the cluster is not. There is no outcome evidence yet that the skills improve results; treat this as an early release and tell us what breaks.

**What is not tied to one stack.** Any language or workflow engine can be used: Python, R, Rust, Nextflow, Snakemake and web apps have their own stack skills, and everything else follows the stack contract in `skills/bio-setup/references/stack-contract.md` and the pipeline contract in `skills/bio-grill/references/pipeline-contract.md`. Specs and tickets live in GitHub, GitLab or local files (`skills/bio-setup/references/trackers.md`; the GitLab verbs were run against a private gitlab.com project on the free tier; native blocker links need a paid tier, and self-managed hosts and Jira are untested). Pipelines declare where they run and which container engine they use under `execution` in `.bio-skills.yaml`, so a cluster with Apptainer and no Docker works. The skills were written and tested mainly on bulk short-read genomics: for other data types (single-cell, proteomics, microbiome, imaging) the process rules apply, but the domain notes are thinner.

**Regulated and clinical use.** The artefacts these skills produce (a spec with a scientific contract, ADRs, an independent oracle, provenance records, a named scientific reviewer) are compatible with GxP-style documentation, but they are not a validation. Not provided: electronic signatures, audit trails, immutable approved decisions, requirement-to-test traceability, qualification protocols, or independent human validation.

**Other agents and platforms.** Claude Code is the supported agent; others are best effort. The ten user-invoked skills begin "Run this skill only when the user asks for it by name", because the frontmatter key that enforces this is read only by Claude Code. Sub-agents, image viewing and question tools are used where the agent has them. On Windows use WSL2 (samtools and most bioconda tools have no native Windows build). On arm64 machines, amd64-only container images run under emulation and are slower.

## How the skills fit together

Every piece of work starts with `/bio-grill`, which picks one of eight workflows (28 skills in all) and asks whether to run **light** (small, public, self-contained, low stakes: a one-paragraph note plus the data policy) or **full**. Each workflow is a fixed order of user-invoked skills; the model-invoked skills (TDD, fixtures, data policy and so on) run inside them automatically.

```
/bio-setup (once per repo)
   |
/bio-grill  (classify, sweep, scoping note)
   |
   +-- BUILD NEW or CHANGE EXISTING CODE
   |   (package, Rust tool, pipeline, maintenance)
   |      /bio-spec -> /bio-tickets -> /bio-implement (per ticket)
   |
   +-- ANSWER A QUESTION or REPRODUCE A PAPER
   |   (analysis, reproduction)
   |      /bio-explore -> /bio-formalise
   |      (first step is always explore; formalise only when a result matters;
   |       /bio-spec and /bio-tickets only if the formalising work is large)
   |
   +-- MAKE A PAPER FIGURE
   |      /bio-figure     (also reachable from /bio-explore for key plots)
   |
   +-- BUILD A STATIC, CLIENT-SIDE WEB APP
          /bio-spec -> /bio-tickets -> /bio-implement (per ticket)
```

### The eight kinds of work, with examples

`/bio-grill` sorts each task into one of these. The name is what you will see in the scoping note.

| Kind of work | Use it when | Example | Skills in order |
| --- | --- | --- | --- |
| **Package** (Python or R) | You are building a reusable library or CLI | A package that counts reads per gene from BAM files, with a CLI and a library API | `/bio-grill`, `/bio-spec`, `/bio-tickets`, `/bio-implement` |
| **Rust tool** | You need a fast or memory-lean tool, or a port of an existing one | A Rust reimplementation of a Python BAM filter that must match it exactly on chr20 | `/bio-grill`, `/bio-spec`, `/bio-tickets`, `/bio-implement` |
| **Pipeline** (Nextflow or Snakemake) | You chain tools over many samples and need reruns | FASTQ to counts for 200 samples, tested first on a two-sample profile | `/bio-grill`, `/bio-spec`, `/bio-tickets`, `/bio-implement` |
| **Analysis** | You have a question and do not yet know the shape of the answer | Is gene X differentially expressed between treated and control, once batch is accounted for? | `/bio-grill`, `/bio-explore`, then `/bio-formalise` if the result matters |
| **Figures** | You are turning a claim into a publication figure | A figure showing DSB counts per condition, with source data | `/bio-grill`, `/bio-figure` |
| **Maintenance** | You are changing code that already exists | Fix a strandedness bug in an existing counter without changing any other output | `/bio-grill`, `/bio-spec`, `/bio-tickets` (first ticket freezes current output), `/bio-implement` |
| **Reproduction** | You are re-deriving a published result from its public data | Reproduce a table from a published off-target study and log where your numbers differ | `/bio-grill`, `/bio-explore` |
| **Web app** | You are building a static, client-side page that shows or computes on biological data in the browser, with no backend | A results explorer for a public off-target table, or a calculator that scores a small BED file the user drops in, with the file never leaving the browser | `/bio-grill`, `/bio-spec`, `/bio-tickets`, `/bio-implement` |

**Web app is experimental in 0.3.0.** It has had a mechanical scaffold check and four simulated `/bio-grill` runs (see `docs/smoke-test.md`), but no real app has yet gone from spec to release with a human answering. The Pages deploy workflow and the built-copy checksum step have not been run end to end.

Some work is two kinds in order: for example an analysis whose key result then needs a figure (**Analysis**, then **Figures**), or an exploratory result that must become a reusable tool (**Analysis**, then **Package**).

`/bio-explore` and `/bio-formalise` are two stages of one analysis, run in this order:

1. **`/bio-explore`**: answer an open question under a lab log (`analysis/LOG.md`). Code is scratch and results are labelled `exploratory`.
2. **`/bio-formalise`**: once a result will be published, reused or fed into a pipeline, turn its exploratory code into a tested module or pipeline step. It freezes current outputs, adds an independent oracle, restructures, rebuilds with TDD, runs the three-axis review, and archives the scratch code. It runs the same TDD and review loop as `/bio-implement` itself, so you do not run `/bio-implement` afterwards.
3. **Only if the formalising work is large**, ticket it: `/bio-spec` and `/bio-tickets` cover just that work. If the result never matters beyond the exploration, you stop after step 1.

Each skill suggests the next command when it finishes, but never runs it, so you stay in control of every step. `/bio-router` tells you where you are. Design detail: [docs/design.md](docs/design.md).

![Skill flow: from /bio-grill to tested code or a checked figure](docs/skill-flow.png)

## Skills

User-invoked (you type the command):

| Skill | Purpose |
| --- | --- |
| `/bio-setup` | One-time repo config, data policy, labels, GLOSSARY.md, ADRs |
| `/bio-router` | Which skill next? |
| `/bio-grill` | Start here for any work: classifies the task into one of eight workflows (package, Rust tool, pipeline, analysis, figures, maintenance, reproduction, web app), sweeps for unknown unknowns (prior art, data surprises, cost of being wrong), then grills through the workflow checklist |
| `/bio-spec` | Conversation to GitHub spec issue with scientific contract |
| `/bio-tickets` | Spec to tracer-bullet tickets with blocking edges |
| `/bio-implement` | Ticket to tested code to three-axis review to PR |
| `/bio-explore` | Step 1 of an analysis or reproduction: exploratory work under a lab log, until a result matters |
| `/bio-formalise` | Step 2, after `/bio-explore`: turns its exploratory code into a tested module or pipeline step |
| `/bio-figure` | Claim to publication figure with source data |
| `/bio-handoff` | Session summary for the next session or colleague |

Model-invoked (the agent applies these when relevant; user-invoked skills call these):

`bio-grilling`, `bio-data-policy`, `bio-inspect-data`, `bio-conventions`, `bio-tdd`, `bio-fixtures`, `bio-diagnose`, `bio-review`, `bio-repro`, `bio-module-design`

Stack skills (model-invoked, chosen by project type and language):

| Stack | Skill |
| --- | --- |
| Python package (uv or pixi, pytest, hypothesis, ruff, pyright) | `bio-python-package` |
| R package or R analysis code (renv, testthat, Bioconductor) | `bio-r-package` |
| Rust tool (noodles or rust-htslib, proptest) | `bio-rust-tool` |
| Nextflow pipeline (nf-core style) | `bio-nextflow` |
| Snakemake pipeline (workflow catalog style) | `bio-snakemake` |
| Figures in Python (matplotlib) | `bio-figure-craft` |
| Figures in R (ggplot2, ComplexHeatmap) | `bio-figure-craft-r` |
| Static, client-side web app (Vite, React, TypeScript, Vitest, Playwright, GitHub Pages) | `bio-webapp` |

Composition rule: user-invoked skills may use any model-invoked skill, never another user-invoked skill directly (they suggest it as the next step instead).

## Data policy

`restricted` by default. Under `restricted`, agents read headers and aggregates only, never records or sample identifiers, and build fixtures from synthetic or public data. Set `data_policy: open` in `.bio-skills.yaml` only when all data in scope is public or has been cleared for the agent by its owner or custodian (confidential or unpublished data is not open, whatever the species), and record the decision as an ADR.

## Licence and credit

MIT, see [LICENSE](LICENSE). The approach (grilling, GLOSSARY.md, ADRs, tracer-bullet tickets, TDD at seams, deep modules, multi-axis review) is adapted from Matt Pocock's [mattpocock/skills](https://github.com/mattpocock/skills), also MIT. The text of these skills is new.
