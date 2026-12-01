<h1 align="center">Bio Skills</h1>

<p align="center"><b>Skills for AI coding agents that help catch bioinformatics results that look right but are wrong.</b></p>

<p align="center">
  <a href="LICENSE"><img alt="MIT licence" src="https://img.shields.io/badge/licence-MIT-blue"></a>
  <img alt="Claude Code plugin" src="https://img.shields.io/badge/Claude%20Code-plugin-8A63D2">
  <img alt="Early release" src="https://img.shields.io/badge/status-early%20release-orange">
</p>

<p align="center">
  <a href="#see-what-the-skills-produce">Worked examples</a> ·
  <a href="#try-it-in-15-minutes">Try it</a> ·
  <a href="#install">Install</a> ·
  <a href="#how-the-skills-fit-together">How it works</a> ·
  <a href="#skills">Skills</a> ·
  <a href="docs/design.md">Design</a>
</p>

A set of small skills for Claude Code and other coding agents. You start each one yourself. They are adapted from Matt Pocock's [mattpocock/skills](https://github.com/mattpocock/skills) for the problems that matter in bioinformatics. What they produce (a glossary, decision records, specs and tickets) is saved in your own repository.

https://github.com/user-attachments/assets/39cb7d71-c7d9-4a16-8d1d-8629c7c87d9b

| What goes wrong | What the skills do |
| --- | --- |
| **Silently wrong results:** a genome build, coordinate system or contig name crosses a boundary unconverted | Read every input's header first, carry the build and annotation release through the code, and stop when they disagree |
| **Tests that agree with a wrong implementation:** the agent writes the code and the expected values from one misunderstanding | Require expected values from an independent check: a hand-worked file, a simulation with known truth, a truth set or an established tool |
| **Overstated analyses:** one cherry-picked model, a p-value from data used twice | Plan first, count every comparison, rerun under a fixed robustness set, and report the range |
| **Leaked data:** patient records or unpublished data copied into prompts, tests or issues | A per-repo data policy, `restricted` by default: the agent reads headers and aggregates only |

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/figures/skill-flow-dark.svg">
  <img alt="Skill flow: /bio-setup once, then /bio-scope picks one of three routes (build or change code; answer a question or reproduce a paper; make a figure). Code routes end in the /bio-implement quality gate: failing test, independent check, three-part review." src="docs/figures/skill-flow-light.svg">
</picture>

## See what the skills produce

New here? Read a finished project before you install anything. Each repository below was built in Claude Code with these skills, with one bioinformatician answering the agent's questions. They are worked examples, not maintained tools, so they may not match the current version of the skills exactly.

| Repository | Task | What it shows | Start with |
| --- | --- | --- | --- |
| [rust-flagstat](https://github.com/antunderwood/rust-flagstat) | Port `samtools flagstat` to Rust (try-it example 5) | Porting an existing tool: the reference tool is run first and its output recorded, the expected values come from that tool, and review found a real difference in how it rounds percentages | [`docs/bio-skills-walkthrough.md`](https://github.com/antunderwood/rust-flagstat/blob/main/docs/bio-skills-walkthrough.md) |
| [trial-sarscov2-pipeline](https://github.com/antunderwood/trial-sarscov2-pipeline) | A small Nextflow pipeline counting mapped reads (try-it example 3) | A vague metric ("mapped read count") defined before any code was written, a first test that could not tell the possible definitions apart until review caught it, and tickets run in parallel | [`docs/bio-skills-walkthrough.md`](https://github.com/antunderwood/trial-sarscov2-pipeline/blob/main/docs/bio-skills-walkthrough.md) |
| [rust-mapper](https://github.com/antunderwood/rust-mapper) | A short-read mapper with its own FM-index, to learn how mapping works (not from try-it) | The whole chain on a new idea, from an empty repository through scoping, spec, tickets and building to a benchmark against BWA-MEM2, with the result reported as it came out | [`docs/bio-skills-walkthrough.md`](https://github.com/antunderwood/rust-mapper/blob/main/docs/bio-skills-walkthrough.md) |

### How to judge the skills from these repositories (about 20 minutes)

1. **Read one walkthrough's command table.** It lists each command, what it produced and what you were asked, so you can see how much work the process involves.
2. **Open the scoping note** in `docs/scoping/` and look for the "Not now" list. This is how a "small" request stays small.
3. **Open one decision record** in `docs/decisions/`. Ask whether it is a choice you would want to make yourself, and whether it is written in words you can read.
4. **Open one ticket** in `docs/issues/`. Each one names its independent check (where the expected values come from) and ends with a Result section.
5. **Find "What the skills caught"** in the walkthrough and ask whether you would have caught each item. This is the main evidence for the skills, and it comes from one run of each example.
6. **Check a claim yourself.** For rust-flagstat run `cargo test`; for the pipeline run `nf-test test`; for rust-mapper run the tests (see its README).

The process takes time. You answer questions at each step, and it produces documents you might not otherwise write. We do not yet have evidence that it improves results beyond these examples. If that is too much for your work, `/bio-scope` has a light path for small tasks.

When you are ready to try it yourself, start with the 15-minute taster below.

## Try it in 15 minutes

Before using the skills on your own code, fix a planted bug in a tiny synthetic example: [`examples/taster`](examples/taster). `count_peaks.py` miscounts BED peaks on a gene because of a classic off-by-one between GTF and BED coordinates. You run `/bio-setup`, `/bio-scope`, `/bio-tickets` and `/bio-implement`, and check that the agent does the right things: reading headers itself, freezing current output, a failing test built from hand-checked expected values, and a three-part review.

Then try a real task of about 45 minutes in [docs/try-it.md](docs/try-it.md). Each example has two stages: shell commands in your terminal, then the slash commands inside Claude Code.

| Example | Kind of work |
| --- | --- |
| Pasilla knock-down, then a figure | Analysis, Figures |
| Himes 2014 airway data | Reproduction |
| nf-core sarscov2 test data | Pipeline (Nextflow) |
| Score a VCF against a GIAB truth slice | Package |
| Port `samtools flagstat` | Rust tool |
| A real bug in a small public repo | Maintenance |
| A BED summary page that never uploads your file | Web app |

## Install

Pick one method per agent, because installing both gives you every skill twice.

### Claude Code (plugin, updates itself)

```bash
claude plugin install bio-skills --marketplace antunderwood/bio-skills
```

This needs Claude Code 2.1.275 or later. On older versions, run `claude plugin marketplace add antunderwood/bio-skills` and then `claude plugin install bio-skills@bio-skills`.

Plugin skills carry a prefix, so the commands appear as `/bio-skills:bio-scope`, `/bio-skills:bio-setup` and so on. The shorter `/bio-scope` form used elsewhere in these docs works only with the manual method below.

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

In each repo, run `/bio-setup` once (`/bio-skills:bio-setup` if you installed the plugin), then start any piece of work with `/bio-scope`. See [How to use them](#how-to-use-them).

## How to use them

1. **Prepare in a normal terminal**: create the project folder, download or copy the data, install dependencies. Then start your agent in that folder (`claude`). Shell commands in the docs are meant for the terminal, not for the agent prompt (inside Claude Code, a leading `!` runs one).
2. **Run `/bio-setup` once per repo, before anything else**, unless the work is a quick Analysis, Figures or Reproduction. It records the project type, data policy and reviewer in `.bio-skills.yaml`, and every later command reads it.
3. **Start each piece of work with `/bio-scope` and your request on the same line**, for example `/bio-scope Fix the strandedness bug in count_reads.py without changing other output`. If the agent says it got no request text, paste the request again.
4. **Follow the command it suggests next.** Each command does one step and stops. Code work runs `/bio-spec`, then `/bio-tickets`, then `/bio-implement`.
5. **Use `/bio-implement all ready` when a spec has several tickets.** Tickets with no open blockers run in parallel, each in its own worktree, with one review and one approval per wave. Plain `/bio-implement` does one ticket.

Add `thorough` (`/bio-scope thorough <request>`) when you want the agent to question you in depth: it takes the full path and asks about every decision, with no limit on the number of questions. By default it asks about every scientific or hard-to-reverse decision and states easy-to-change choices as defaults.

Expect to answer questions at each step. Where the ticket or scoping note already states something (test boundary, independent check), the agent should proceed without asking. If it asks something it could look up, or asks twice, tell it so.

## How the skills fit together

You type a command, the agent works through one step with you, and it suggests the next command when it finishes. It never runs the next one itself, so you stay in control. `/bio-router` tells you where you are.

Every piece of work starts with `/bio-scope`. It interviews you, picks one of eight workflows and recommends **light** for small, public, low-stakes work (a short note plus the data policy) or **full** for anything published, reused or built as code. Each workflow is a fixed order of commands you type; the other skills (testing, test files, data policy and so on) run inside them automatically.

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

## Skills

There are two kinds. **Commands you type** start a step and work with you; each also names the next command but never runs it. **Skills the agent applies** are rules and methods the commands (and the agent, when relevant) pull in; you never type them. Each SKILL.md says which kind it is on the line under its title.

Commands you type:

| Skill | Purpose |
| --- | --- |
| `/bio-setup` | One-time repo config, data policy, labels, GLOSSARY.md, decision records (in `docs/decisions/`) |
| `/bio-router` | Which skill next? |
| `/bio-scope` | Start here for any work: classifies the task into one of eight workflows (package, Rust tool, pipeline, analysis, figures, maintenance, reproduction, web app), checks for surprises (prior art, data problems, cost of being wrong), then interviews you through the workflow checklist |
| `/bio-spec` | Conversation to a GitHub spec issue with scientific requirements |
| `/bio-tickets` | Spec to thin end-to-end tickets that say which must finish first |
| `/bio-implement` | One ticket, or `all ready` (parallel waves), to tested code, three-part review and pull request |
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

## Scope and limits

Bio Skills covers how bioinformatics code and analyses are **written and checked**: how work is scoped, tested against an independent check, recorded and reproduced. It does not teach an agent how to run DESeq2 or Seurat, and it is not a library of domain methods.

Out of scope: machine-learning model development, web services with a backend, dashboards that need a server, clinical or regulated pipeline validation, operating HPC or cloud infrastructure, teaching material. Writing a pipeline that will run on a cluster or the cloud is in scope; running the cluster is not. There is no evidence yet that the skills improve results, so treat this as an early release and tell us what breaks.

<details>
<summary>Stacks, regulated use, other agents and platforms</summary>

**What is not tied to one stack.** Any language or workflow engine can be used: Python, R, Rust, Nextflow, Snakemake and web apps have their own stack skills, and everything else follows the list of requirements in `skills/bio-setup/references/stack-contract.md` and `skills/bio-scope/references/pipeline-contract.md`. Specs and tickets live in GitHub, GitLab or local files (`skills/bio-setup/references/trackers.md`; Jira and self-managed GitLab are untested). Pipelines record where they run and which container engine they use under `execution` in `.bio-skills.yaml`, so a cluster with Apptainer and no Docker works. The skills were written and tested mainly on bulk short-read genomics: for other data types (single-cell, proteomics, microbiome, imaging) the process rules apply, but the domain notes are thinner.

**Regulated and clinical use.** The records these skills produce (a spec with scientific requirements, decision records, an independent check, provenance records, a named scientific reviewer) are compatible with GxP-style documentation, but they are not a validation. Not provided: electronic signatures, audit trails, locked approved decisions, requirement-to-test traceability, qualification protocols, or independent human validation.

**Other agents and platforms.** Claude Code is the supported agent; others are best effort. The skills you type yourself are marked `disable-model-invocation`, so the agent cannot start them on its own; only Claude Code enforces this setting. On Windows use WSL2 (samtools and most bioconda tools have no native Windows build). On arm64 machines, amd64-only container images run under emulation and are slower.

</details>

## Report a problem or contribute

This is an early release and needs testing. Open an issue using the "Test report" form to say where a skill asked too much, too little or the wrong thing, or what it caught that you would have missed. Do not post patient, human-subject, controlled-access or unpublished data. See [CONTRIBUTING.md](CONTRIBUTING.md) for how to propose a change.

## Licence and credit

MIT, see [LICENSE](LICENSE). The approach (interviews, GLOSSARY.md, decision records, thin end-to-end tickets, test-first development at agreed test boundaries, small modules with simple interfaces, three-part review) is adapted from Matt Pocock's [mattpocock/skills](https://github.com/mattpocock/skills), also MIT. The text of these skills is new.
