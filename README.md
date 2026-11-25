# Bio Skills

Agent skills for bioinformatics software and analysis, adapted from Matt Pocock's [mattpocock/skills](https://github.com/mattpocock/skills) (MIT). Same philosophy: small, composable skills you invoke yourself; state lives in your repo (GLOSSARY.md, decision records, GitHub Issues). Adapted for the failures that matter in bioinformatics: silently wrong results, tests that agree with a wrong implementation, and restricted data.

Design rationale and per-workflow guidance: [docs/design.md](docs/design.md).

## Install

The repo is private, so you need GitHub access first (`gh auth login`, or an SSH key on your account). Pick one method per agent, because installing both gives you every skill twice.

### Claude Code (plugin, updates itself)

```bash
claude plugin install bio-skills --marketplace antunderwood/bio-skills
```

This needs Claude Code 2.1.275 or later. On older versions, run `claude plugin marketplace add antunderwood/bio-skills` and then `claude plugin install bio-skills@bio-skills`.

Plugin skills are namespaced, so the commands appear as `/bio-skills:bio-scope`, `/bio-skills:bio-setup` and so on. The shorter `/bio-scope` form used elsewhere in these docs works only with the manual method below.

### Other agents (Cursor, Codex, OpenCode and others)

```bash
npx skills@latest add antunderwood/bio-skills -a <agent>   # omit -a to choose interactively
```

When asked which skills to take, include all of them, since many call each other. See the [skills CLI](https://github.com/vercel-labs/skills) for the supported agents and flags.

### Manual copy or symlink (any agent, short command names)

```bash
git clone git@github.com:antunderwood/bio-skills.git
ln -s "$PWD"/bio-skills/skills/* ~/.claude/skills/      # per user
ln -s "$PWD"/bio-skills/skills/* <project>/.claude/skills/   # or per project
```

For other agents, link or copy `skills/*` to wherever they load `SKILL.md` folders, then restart the agent.

### Updating

Plugin: `claude plugin marketplace update bio-skills`, then `claude plugin update bio-skills`, then restart Claude Code. `npx skills`: `npx skills@latest update`. Symlinked clone: `git pull`. Maintainers: bump `version` in both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` when skills change.

### After installing

In each repo, run `/bio-setup` once (`/bio-skills:bio-setup` if you installed the plugin), then start any piece of work with `/bio-scope`.


## Scope

Bio Skills is a process layer for **authoring and verifying** bioinformatics code and analyses: how work is scoped, tested against an independent check, recorded and reproduced. It does not teach an agent how to run DESeq2 or Seurat, and it is not a library of domain methods.

Out of scope: machine-learning model development, web services with a backend, dashboards that need a server, clinical or regulated pipeline validation, operating HPC or cloud infrastructure, teaching material. Writing a pipeline that will run on a cluster or the cloud is in scope; running the cluster is not. There is no evidence yet that the skills improve results, so treat this as an early release and tell us what breaks.

**What is not tied to one stack.** Any language or workflow engine can be used: Python, R, Rust, Nextflow, Snakemake and web apps have their own stack skills, and everything else follows the list of requirements in `skills/bio-setup/references/stack-contract.md` and `skills/bio-scope/references/pipeline-contract.md`. Specs and tickets live in GitHub, GitLab or local files (`skills/bio-setup/references/trackers.md`; Jira and self-managed GitLab are untested). Pipelines record where they run and which container engine they use under `execution` in `.bio-skills.yaml`, so a cluster with Apptainer and no Docker works. The skills were written and tested mainly on bulk short-read genomics: for other data types (single-cell, proteomics, microbiome, imaging) the process rules apply, but the domain notes are thinner.

**Regulated and clinical use.** The records these skills produce (a spec with a scientific contract, decision records, an independent check, provenance records, a named scientific reviewer) are compatible with GxP-style documentation, but they are not a validation. Not provided: electronic signatures, audit trails, locked approved decisions, requirement-to-test traceability, qualification protocols, or independent human validation.

**Other agents and platforms.** Claude Code is the supported agent; others are best effort. The ten skills you type yourself are marked `disable-model-invocation`, so the agent cannot start them on its own; only Claude Code enforces this setting. On Windows use WSL2 (samtools and most bioconda tools have no native Windows build). On arm64 machines, amd64-only container images run under emulation and are slower.

## How the skills fit together

You type a command, the agent works through one step with you, and it suggests the next command when it finishes. It never runs the next one itself, so you stay in control. `/bio-router` tells you where you are.

Every piece of work starts with `/bio-scope`. It interviews you, picks one of eight workflows (28 skills in all) and asks whether to run **light** (small, public, self-contained, low stakes: a one-paragraph note plus the data policy) or **full**. Each workflow is a fixed order of commands you type; the other skills (testing, test files, data policy and so on) run inside them automatically.

```
/bio-setup (once per repo)
   |
/bio-scope  (interview, classify, scoping note)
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

`/bio-scope` sorts each task into one of these. The name is what you will see in the scoping note (the short record `/bio-scope` writes of what you chose and why).

| Kind of work | Use it when | Example | Skills in order |
| --- | --- | --- | --- |
| **Package** (Python or R) | You are building a reusable library or CLI | A package that counts reads per gene from BAM files, with a CLI and a library API | `/bio-scope`, `/bio-spec`, `/bio-tickets`, `/bio-implement` |
| **Rust tool** | You need a fast or memory-lean tool, or a port of an existing one | A Rust reimplementation of a Python BAM filter that must match it exactly on chr20 | `/bio-scope`, `/bio-spec`, `/bio-tickets`, `/bio-implement` |
| **Pipeline** (Nextflow or Snakemake) | You chain tools over many samples and need reruns | FASTQ to counts for 200 samples, tested first on a two-sample profile | `/bio-scope`, `/bio-spec`, `/bio-tickets`, `/bio-implement` |
| **Analysis** | You have a question and do not yet know the shape of the answer | Is gene X differentially expressed between treated and control, once batch is accounted for? | `/bio-scope`, `/bio-explore`, then `/bio-formalise` if the result matters |
| **Figures** | You are turning a claim into a publication figure | A figure showing DSB counts per condition, with source data | `/bio-scope`, `/bio-figure` |
| **Maintenance** | You are changing code that already exists | Fix a strandedness bug in an existing counter without changing any other output | `/bio-scope`, `/bio-spec`, `/bio-tickets` (first ticket freezes current output), `/bio-implement` |
| **Reproduction** | You are re-deriving a published result from its public data | Reproduce a table from a published off-target study and log where your numbers differ | `/bio-scope`, `/bio-explore` |
| **Web app** | You are building a static, client-side page that shows or computes on biological data in the browser, with no backend | A results explorer for a public off-target table, or a calculator that scores a small BED file the user drops in, with the file never leaving the browser | `/bio-scope`, `/bio-spec`, `/bio-tickets`, `/bio-implement` |

**Web app is experimental.** No real app has yet gone from spec to release with a human answering (see `docs/smoke-test.md`).

Some work is two kinds in order: for example an analysis whose key result then needs a figure (**Analysis**, then **Figures**), or an exploratory result that must become a reusable tool (**Analysis**, then **Package**).

`/bio-explore` and `/bio-formalise` are two stages of one analysis, run in this order:

1. **`/bio-explore`**: answer an open question under a lab log (`analysis/LOG.md`). Code is scratch and results are labelled `exploratory`.
2. **`/bio-formalise`**: once a result will be published, reused or fed into a pipeline, turn its exploratory code into a tested module or pipeline step. It records current outputs, adds an independent check, restructures, rebuilds test-first, runs the three-part review (engineering quality, faithfulness to the spec, scientific validity) and archives the scratch code. It does what `/bio-implement` does, so you do not run `/bio-implement` afterwards.
3. **Only if the formalising work is large**, ticket it: `/bio-spec` and `/bio-tickets` cover just that work. If the result never matters beyond the exploration, you stop after step 1.

Design detail: [docs/design.md](docs/design.md).

![Skill flow: from /bio-scope to tested code or a checked figure](docs/skill-flow.png)

## Skills

There are two kinds. **Commands you type** start a step and work with you; each also names the next command but never runs it. **Skills the agent applies** are rules and methods the commands (and the agent, when relevant) pull in; you never type them. Each SKILL.md says which kind it is on the line under its title.

Commands you type:

| Skill | Purpose |
| --- | --- |
| `/bio-setup` | One-time repo config, data policy, labels, GLOSSARY.md, decision records (in `docs/decisions/`) |
| `/bio-router` | Which skill next? |
| `/bio-scope` | Start here for any work: classifies the task into one of eight workflows (package, Rust tool, pipeline, analysis, figures, maintenance, reproduction, web app), checks for surprises (prior art, data problems, cost of being wrong), then interviews you through the workflow checklist |
| `/bio-spec` | Conversation to GitHub spec issue with scientific contract |
| `/bio-tickets` | Spec to thin end-to-end tickets that say which must finish first |
| `/bio-implement` | Ticket to tested code to three-part review to pull request |
| `/bio-explore` | Step 1 of an analysis or reproduction: exploratory work under a lab log, until a result matters |
| `/bio-formalise` | Step 2, after `/bio-explore`: turns its exploratory code into a tested module or pipeline step |
| `/bio-figure` | Claim to publication figure with source data |
| `/bio-handoff` | Session summary for the next session or colleague |

Skills the agent applies by itself when relevant (the commands above call these):

`bio-interview` (the interview), `bio-data-policy`, `bio-inspect-data`, `bio-conventions`, `bio-tdd` (test-first building), `bio-test-files` (test files), `bio-diagnose`, `bio-review`, `bio-repro`, `bio-module-design`

Stack skills (applied by the agent, chosen by project type and language):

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

## Data policy

`restricted` by default. Under `restricted`, agents read headers and aggregates only, never records or sample identifiers, and build test files from synthetic or public data. Set `data_policy: open` in `.bio-skills.yaml` only when all data in scope is public or has been cleared for the agent by its owner or custodian (confidential or unpublished data is not open, whatever the species), and write that decision down in `docs/decisions/`.

## Licence and credit

MIT, see [LICENSE](LICENSE). The approach (interviews, GLOSSARY.md, decision records, thin end-to-end tickets, test-first development at agreed test boundaries, deep modules, multi-part review) is adapted from Matt Pocock's [mattpocock/skills](https://github.com/mattpocock/skills), also MIT. The text of these skills is new.
