# Bio Skills: Agent Skills for Bioinformatics Development

Last updated 21 Nov 2026 (version 0.4.2)

The skills in `skills/` are the source of truth for what each skill does. This document explains why the set exists and how the pieces fit together, and points to the skills for detail.

## Purpose and scope

Bio Skills is a set of 28 small, composable agent skills for building bioinformatics software and analyses, adapted from Matt Pocock's [mattpocock/skills](https://github.com/mattpocock/skills). It keeps his core moves (interview the human before building, a shared glossary, tight feedback loops, thin end-to-end pieces, modules with small interfaces, review against the spec) and changes them where bioinformatics differs.

Three differences drive every adaptation:

- **Silent wrongness.** Pocock's agents fail by producing code that breaks. Bioinformatics code more often runs cleanly and returns plausible, wrong numbers (coordinate off-by-one, wrong genome build, wrong strand).
- **The independent check problem.** If the agent writes both the code and the expected test values from one misunderstanding, the tests confirm the misunderstanding. Every test needs a source of truth independent of the implementer.
- **Data policy.** Agents read data into a model's context. Controlled-access human data must never get there, so every data-touching skill checks a per-repo `data_policy`, restricted by default.

The set covers eight kinds of work, called workflows: packages in any language (Python, R and Rust have their own skills), Rust tools (new or ported), pipelines in Nextflow, Snakemake or another engine, bespoke analyses, publication figures, maintenance of existing code, reproduction of published results, and static client-side web apps. Defaults are strict because the audience is a wider group, and every skill explains itself.

There is no evidence base yet beyond experience. The set is a hypothesis to test, not a standard to impose.

## Design principles

Each skill exists to stop a specific, recurring failure. Pocock's four failure modes carry over; four are added for bioinformatics.

| # | Failure mode | Root cause | Skills that address it |
| --- | --- | --- | --- |
| 1 | Agent builds the wrong thing | Scientific decisions left implicit (build, normalisation, model) | `bio-scope`, `bio-interview`, `bio-spec` |
| 2 | Agent and humans talk past each other | Overloaded vocabulary (sample, read, coverage, position) | `GLOSSARY.md` via `bio-scope`, decision records |
| 3 | Code does not work | No fast feedback loop; data too big to iterate on | `bio-tdd`, `bio-test-files`, `bio-diagnose` |
| 4 | Codebase becomes a ball of mud | Agents write faster than anyone reviews design | `bio-module-design`, `bio-review` |
| 5 | Code works but the science is wrong | Convention mismatches, untested assumptions | `bio-conventions`, `bio-inspect-data`, scientific axis of `bio-review` |
| 6 | Tests agree with a wrong implementation | Implementer wrote the expected values | Independent-check levels in `bio-tdd` |
| 7 | Results cannot be reproduced or data leaks | Unpinned tools and references; agent reads restricted data | `bio-repro`, `bio-data-policy` |
| 8 | Work starts in the wrong shape, or should not start at all | Wrong workflow chosen; unknown unknowns (existing tool, data surprise, hidden consumer) never surfaced | Phases 1 and 2 of `bio-scope` |

Five rules hold across every skill:

1. **Look before asking.** If a fact is in the environment (a BAM header, a pinned versions file (lockfile), a config), the agent reads it. Decisions are put to the human, one at a time, with a recommended answer.
2. **Independent check.** Expected values come from a human, a simulation with known truth, a community truth set, or an established tool, never only from the implementer.
3. **Small loops first.** Every project gets a small test input file that runs end to end in under 60 s before any step is deepened.
4. **Decisions are written down.** Scientific choices become decision records; they are the future methods section.
5. **Restricted by default.** Data-touching skills read `data_policy` and assume `restricted` if it is missing.

## Skill catalogue

The set has 10 user-invoked skills and 18 model-invoked skills, of which 8 are stack skills (the skill for one language or engine, chosen by project type). A user-invoked skill may call any model-invoked skill but never another user-invoked skill; it suggests the next one instead, so the human stays in control of each step.

**User-invoked (you type the command)**

| Skill | Purpose | Adapted from |
| --- | --- | --- |
| `/bio-setup` | One-time repo config: project type, data policy, labels, GLOSSARY.md, decision records | setup-matt-pocock-skills |
| `/bio-router` | Recommends the next skill for the situation | ask-matt |
| `/bio-scope` | Entry point for any work: picks the workflow, sweeps for unknown unknowns, runs the workflow checklist, writes a scoping note | grill-with-docs |
| `/bio-spec` | Conversation to a spec issue with a Scientific Requirements section | to-spec |
| `/bio-tickets` | Spec to tickets (thin end-to-end first version first) with blocking links | to-tickets |
| `/bio-implement` | Ticket to tested code, three-axis review, PR | implement |
| `/bio-explore` | Exploratory analysis with a lab log and anti-self-deception rules | new |
| `/bio-formalise` | Exploratory code to a tested module or pipeline step | new |
| `/bio-figure` | Claim to publication figure, data contract and source data | new |
| `/bio-handoff` | Session summary for the next session or a colleague | handoff |

**Model-invoked (the agent applies these when relevant)**

| Skill | Purpose | Adapted from |
| --- | --- | --- |
| `bio-interview` | Interview in rounds, recommended answer first, look facts up | grilling |
| `bio-data-policy` | What may enter context, test files, issues and commits | new |
| `bio-inspect-data` | Header- and aggregate-level inspection per format; detects build, contigs, encodings | new |
| `bio-conventions` | Coordinates, builds, contig names, strand, IDs, units at every boundary | new |
| `bio-tdd` | Write a failing test, make it pass, tidy, with six levels of independent check | tdd |
| `bio-test-files` | Hand-written, simulated-with-truth, or public-subsample test input files | new |
| `bio-diagnose` | Signal first, shrink to a region or record, conventions check, regression test | diagnosing-bugs |
| `bio-review` | Engineering, spec and scientific-validity axes as separate reviewing agents | code-review |
| `bio-repro` | Pinned environments, reference checksums, seeds, provenance | new |
| `bio-module-design` | Modules with small interfaces: readers, domain types, pure science functions | codebase-design |
| `bio-python-package` | Stack: uv or pixi, pytest, hypothesis, ruff, pyright; PyPI and bioconda | new |
| `bio-r-package` | Stack: renv, testthat, lintr, Bioconductor classes | new |
| `bio-rust-tool` | Stack: noodles or rust-htslib, clap, proptest, criterion | new |
| `bio-nextflow` | Stack: nf-core-style Nextflow, test profile, nf-test, pinned containers | new |
| `bio-snakemake` | Stack: workflow catalog layout, schemas, pinned wrappers and environments | new |
| `bio-figure-craft` | Stack: matplotlib at mm sizes, colour-blind palettes, statistics display | new |
| `bio-figure-craft-r` | Stack: ggplot2, patchwork, ComplexHeatmap with the same rules | new |
| `bio-webapp` | Stack: static client-side web apps and their rules (all rules live in that skill) | new |

Deliberately left out: Pocock's `triage`, `wayfinder`, `prototype` and `resolving-merge-conflicts`. They are domain-neutral and can be installed from his repo unchanged.

## Shared foundations

Every workflow rests on repo artefacts that `/bio-setup` creates once. State lives in files and the tracker, never in the tool, so any agent or colleague can pick work up.

| Artefact | What it holds | Maintained by |
| --- | --- | --- |
| `.bio-skills.yaml` | Project types, languages, `data_policy`, labels, reference assembly, science reviewer, executors | `/bio-setup`; changes recorded as decision records |
| `GLOSSARY.md` | Glossary seeded with overloaded bio terms (sample, library, read, depth, coverage, variant) | `/bio-scope`, `/bio-explore` |
| `docs/decisions/` | The folder of decision records, one file per scientific, engineering or data-policy decision; doubles as the methods section | `bio-interview` drafts; humans accept |
| `docs/scoping/` | One scoping note per piece of work: chosen workflow, prior art, facts, risks, open questions | `/bio-scope` |
| Tracker issues | `bio:spec`, `bio:ticket`, `bio:decision`, `bio:needs-human`, `bio:ready-for-agent`, `bio:science-review` labels | `/bio-spec`, `/bio-tickets`, `/bio-implement` |
| `tests/test-files/` | Small test input files, their generator script, truth files and an origin README | `bio-test-files` |

The tracker is GitHub, GitLab or local files, reached through a fixed set of actions (`skills/bio-setup/references/trackers.md`).

### Data policy

The policy is per repo, **restricted unless set otherwise**, with optional per-directory overrides for public subfolders. A missing file means restricted, so a misconfigured repo fails safe. Restricted means not public or not cleared for the agent, whatever the species. The full table of what the agent may do under each setting is in `bio-data-policy`.

The cost of restricted is slower debugging: the agent cannot look at the read that breaks things and must reproduce the failure synthetically. That cost is the point, not a flaw.

### Issue flow

1. A `bio:spec` issue holds the scientific and engineering requirements.
2. `bio:ticket` issues reference it with `Part of #n` and `Blocked by #m`.
3. Tickets without open blockers get `bio:ready-for-agent`.
4. Unresolved scientific choices become `bio:needs-human` tickets that block dependent work.
5. Scientific blockers from review get `bio:science-review`; the repo's science reviewer decides.

## How the workflows combine the skills

Eight workflows share one quality gate. Package, Rust tool, Pipeline, Maintenance and Web app follow the main path (interview, spec, tickets, implement with tests and review). Analysis and reproduction replace its front with explore and formalise. Figures run a short path of their own.

![Skill flow: eight workflows, one quality gate](figures/skill-flow-light.svg)

### The entry point: `/bio-scope`

`/bio-setup` is repo-level and runs once; it does not choose a workflow, because one repo hosts many kinds of task. Every piece of work of real size starts with `/bio-scope`, in four phases:

1. **Classify.** Map the task to a workflow (or an ordered pair, such as analysis then figures), recommend one with a runner-up, and have the user confirm. For small analyses, figures, reproductions and maintenance fixes it also offers a light path (data policy, one independent-check line, a one-paragraph note), escalating to full on surprises.
2. **Discovery sweep.** Look for unknown unknowns before asking the checklist: prior art (always), data surprises, output consumers, cost of being wrong, ways it could fail, hidden stakeholders, real scale, and whether the work is needed at all.
3. **Workflow checklist.** The per-workflow questions, skipping what the sweep or existing decision records settled. The independent-check question is never skipped.
4. **Write down and hand off.** A scoping note, decision record drafts, GLOSSARY.md updates, and the recommended next command.

`/bio-explore` and `/bio-figure` then ask only about what the note leaves open.

| Skill | Package (Python or R) | Rust tool | Pipeline (Nextflow or Snakemake) | Analysis | Figures | Maintenance | Reproduction | Web app |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `/bio-scope` | Core | Core | Core | Short, first | Short, first | Core | Short, first | Core |
| `/bio-spec`, `/bio-tickets` | Core | Core | Core | Formalisation only | Optional, one per figure | Core | Formalisation only | Core |
| `/bio-implement` | Core | Core | Core | Via formalise | Optional | Core | Via formalise | Core |
| `/bio-explore`, `/bio-formalise` |  |  |  | Core |  |  | Core |  |
| `/bio-figure` |  |  |  | Often | Core |  | Often |  |
| `bio-inspect-data` | Core | Core | Core | Core | Often | Core | Core | Core |
| `bio-conventions` | Core | Core | Core | Core | Rare | Core | Core | Core (browser boundaries) |
| `bio-tdd` | Core | Core | Core (module or script level) | In formalise | Number asserts only | Core | In formalise | Core (browser test boundary) |
| `bio-test-files` | Core | Core | Core (test profile or `.test`) | In formalise | Rare | Core | Rare | Core |
| `bio-diagnose` | Often | Often | Often | Often | Rare | Core | Often | Often |
| `bio-review` (3 axes) | Core | Core | Core | In formalise | Often | Core | In formalise | Core |
| `bio-repro` | At release | At release | Core | Core | Core | Core | Core | Core |
| `bio-module-design` | Core | Core | Modules, rules, scripts | In formalise | Split compute and plot | Core, survey first | In formalise | Core |
| Stack skill | `bio-python-package` or `bio-r-package` | `bio-rust-tool` | `bio-nextflow` or `bio-snakemake` | `bio-python-package` or `bio-r-package` at formalisation | `bio-figure-craft` or `bio-figure-craft-r` | The stack skill of the existing code | As analysis | `bio-webapp` |
| Main independent check | Hand-checked test file plus reference tool | Snapshot of the original plus hand-checked test file | Module test files plus rules that must always hold | Positive controls plus formalised tests | Numbers asserted against source | Snapshot plus hand-checked test file for new behaviour | The paper's numbers within a stated tolerance, plus positive controls | Hand-verified positions on screen, reference-tool comparison, data-leaving-the-browser test |

## Package workflow: a new Python or R package

The full main path applies: interview, spec, tickets, then implement one thin end-to-end piece at a time. Example: a package that counts reads per gene from BAM files, with a command line and a library API.

1. `/bio-setup` records project type `python-package`.
2. `/bio-scope` reads a representative BAM header and GTF first (build, contig style, sort order), classifies the task, searches for prior art (does an existing counter already fit?), then interviews on the public API, strandedness, multi-mapper policy and the independent check. Decisions such as "count fragments, not reads, for paired-end" become decision records.
3. `/bio-spec` writes the scientific requirements: inputs, output columns, the rule that `assigned + unassigned_by_reason = total`, and the independent check (hand-checked test file plus comparison with featureCounts at a pinned version).
4. `/bio-tickets` makes ticket 1 the thin end-to-end first version: the command line reads a 20-read test file, writes a counts table, and automatic checks (CI) run the tests. Later tickets add strand modes, multi-mappers, performance and packaging.
5. `/bio-implement` per ticket loads the stack skill, builds hand-written test files, tests at agreed test boundaries, checks conventions, runs the three-axis review, and the PR closes the ticket.
6. Before release, `bio-repro` confirms pinned versions and a changelog entry for anything that changes numeric output.

**Where it usually goes wrong:** 0-based coordinates leaking out of the file-reading code; strandedness assumed from metadata instead of inferred; expected counts copied from the first run.

**R variant.** The same path with `bio-r-package`. Domain types already exist (`GRanges` with `seqinfo()` set, `SummarizedExperiment`), so use them and build mismatches fail at construction. `renv.lock` pins R, CRAN and Bioconductor together. Rule-based testing on generated inputs is weaker in R, so lean harder on hand-checked test files and reference-tool comparisons.

## Rust tool workflow: a Rust tool, new or ported

Same path as the Package workflow. When porting a tool from another language, **record current behaviour before you change it**: the reference tool's output is the first independent check, and every intentional difference from it is a decision record.

- **New tool.** `/bio-scope` adds Rust decisions (noodles or rust-htslib, threading, platforms, a performance target with a number). Ticket 1 is a thin end-to-end first version with a command-line test and CI.
- **Port.** `/bio-scope` pins the reference tool and version and asks per behaviour: exact parity, within tolerance, or deliberate divergence. Ticket 1 is a **snapshot set**: run the pinned reference tool in a container on the test files and commit its outputs with the version. Then one ticket per behaviour, with each divergence shipped with a decision record and a test.

A snapshot of the original only proves parity, so pair it with hand-checked test files for anything the original might get wrong.

**Where it usually goes wrong:** silent default filters in the original (MAPQ, duplicate, secondary and supplementary flags); tie-breaking; floating-point summation order; output that changes with thread count (the skill requires a test across thread counts).

## Pipeline workflow: a Nextflow or Snakemake pipeline

The first ticket is the test profile: a two-sample sample sheet running one module end to end, before any second stage exists. Each later ticket extends it with one stage.

1. `/bio-scope` adds pipeline decisions: stages and tools, modules to reuse, sample sheet schema, where jobs run (executors), container engines, test data, and which outputs carry science that needs value assertions rather than snapshots.
2. `/bio-spec` writes a contract per stage plus pipeline-level rules that must always hold (every input sample appears in outputs; a rerun gives identical checksums).
3. `/bio-tickets` makes ticket 1 the schema, one module, the test config, a pipeline snapshot test and CI; then one ticket per stage, a resume-and-failure ticket, and a final `bio:needs-human` ticket for the full-size run.
4. `/bio-implement` loads the stack skill. Science-bearing modules assert values, not just snapshots.
5. Full-size run: the human runs it. Under restricted policy the agent sees only run reports and aggregate QC.

An engine-neutral contract (`skills/bio-scope/references/pipeline-contract.md`) means Nextflow and Snakemake are two syntaxes for the same design. Choosing between them is a decision record, usually settled by the collaborators' existing infrastructure. Snakemake uses the workflow catalog layout, with science in importable scripts tested in Python or R, which keeps the fast loop under 60 s.

**Where it usually goes wrong:** sample IDs parsed from filenames instead of metadata; snapshots that include timestamps; a test profile that skips the stage that breaks at scale.

## Analysis workflow: bespoke analysis

This is where a spec-first workflow does not fit: it would lock in assumptions before the data has been seen. Analysis runs in two phases: explore under a lab log, then formalise what matters into tested code.

**Phase A: explore** (`/bio-explore`). A short interview (at most five questions) fixes the question as a falsifiable statement, the design and confounders, and what result would change the conclusion. Each step is written to `analysis/LOG.md` before it runs. Before any model is fitted, condition is cross-tabulated against every technical covariate (an aliased covariate means "not separable"), and a plan freezes the contrast, filters, controls and robustness checks. Every result gets positive and negative controls and a fixed set of robustness checks, reported as a range. The log counts every comparison tried and labels any post hoc change.

**Phase B: formalise** (`/bio-formalise`), triggered when a result will be published, reused, or fed into a pipeline. It lists every implicit decision as a decision record or a `bio:needs-human` question, freezes current outputs with a snapshot test so restructuring cannot silently change results, adds at least one independent check (a snapshot proves "unchanged", not "right"), then rebuilds the code in tested pieces. The result's log entry becomes `pre-specified` only if the plan was logged before any outcome was viewed, and `confirmed` only if also tested on data not used to form the hypothesis; otherwise it stays `exploratory`.

**Where it usually goes wrong:** the garden of forking paths (many analyses, one reported); condition confounded with batch; a result that depends on one outlier sample; notebooks run out of order. The log and the counted comparisons are the main defence.

**Language.** `bio-explore` picks the language per step, recommending whichever has the established method (R for DESeq2, edgeR or limma; Python for scanpy). Mixed projects pass data through files with a stated schema, never through in-memory bridges in final code. Formalisation uses the stack skill for the same language.

## Figures workflow: publication figures

A figure starts from the claim it supports, not from a plot type. Computation and plotting are separated by a written data contract, so a figure can be regenerated and audited without rerunning the analysis.

1. `/bio-figure` interviews on the one-sentence claim, the venue's size and font rules (confirm with the journal), what is compared to what, and whether individual-level points are allowed under the data policy.
2. Form follows the comparison, as a field expert would choose it. The agent names the choice and the obvious alternative it rejected.
3. A `data_contract.md` per figure names the input table, the script that produced it, columns, units, filters and n per group.
4. `bio-figure-craft` (or `bio-figure-craft-r`) builds it in one deterministic script per figure with a shared style file.
5. A review loop of at most three rounds: render at final size, look at the image, list defects, fix; then automated checks and an assertion that key numbers match the source table.
6. Export vector PDF, PNG preview, source data per panel and a legend draft.

All figures in one paper use one language and one style file unless a decision record says otherwise.

**Where it usually goes wrong:** bar-of-means hiding distributions; undefined error bars; figures scaled down until text is unreadable; inconsistent colours for the same condition; numbers drifting because the figure script recomputes.

## Maintenance workflow: maintaining existing code

Changing code that already exists, in any stack: a bug fix, a refactor or an extension. **Record current behaviour before you change it**: current output is the first independent check, and every intentional change is a decision record.

1. `/bio-scope` asks what must not change, whether outputs may change numerically, and which tests exist. `bio-inspect-data` and `bio-conventions` check the code's real conventions against its documentation, because old code often disagrees with its own README.
2. `bio-module-design` runs as a survey first: agree the test boundaries before any edit.
3. Ticket 1 is always the snapshot set (current outputs on test files, with tool and data versions). A small fix can skip the spec.
4. Each behaviour change ships with a test pinning the new behaviour and, if the old behaviour was wrong, an independent check showing why.
5. Anything that changes numeric output gets a changelog entry.

**Where it usually goes wrong:** a refactor that silently changes numeric output; a fix to one convention that breaks a downstream consumer; snapshot tests that freeze a bug and then defend it.

## Reproduction workflow: reproducing a published result

Re-deriving a published result from its paper and public data. It runs like an analysis, with the paper as the stated hypothesis and its published numbers as the independent check.

1. `/bio-scope` searches for prior art (an existing reproduction, the authors' code or data, a corrigendum) and pins the exact tables, figures and numbers to reproduce.
2. `/bio-explore` records the tolerance that counts as reproduced. Accessions and versions come from the paper; everything it leaves unstated is logged as a choice.
3. A difference from the paper is a finding, not a failure: log it with candidate causes and test them one at a time.
4. Under a restricted policy the human runs anything on controlled-access data and reports aggregates.

Agreement with a paper shows the method was followed, not that the paper is right.

**Where it usually goes wrong:** tuning parameters until the numbers match, which turns reproduction into curve fitting; unstated filters or annotation versions.

## Web app workflow: a static, client-side web app

A page that shows or computes on biological data in the browser, with no backend: a results explorer (shipped, precomputed public data) or a public calculator (a small file or typed input processed locally). The main path applies, with `bio-webapp` as the stack skill, and **all web-app rules live in that skill**; this section only explains the shape.

1. `/bio-scope` makes the privacy decision first: no backend, and a data-flow policy (by default nothing leaves the browser; otherwise requests only to named public services, never carrying user data). This is recorded as a decision record (the decision record written during the scoping interview), superseded by a new one if the policy changes or a backend is ever proposed.
2. The first ticket is a thin end-to-end first version: starter skeleton, one hand-checked test file, one rendered number.
3. The single test boundary is a browser test against the built app, which also enforces the data-flow policy.

The independent checks are a hand-verified test file for positions on screen, a reference tool such as bedtools for scorers, and the data-leaving-the-browser test as the privacy proof.

## Limitations and decisions

### Known limitations

- Skills are instructions; how faithfully an agent follows long instructions varies by model and tool.
- Restricted policy makes debugging on real data slower by design.
- Tool conventions drift (Nextflow syntax, module layouts, crate APIs); stack skills need an owner who updates them.
- Journal figure specifications vary; the sizes in `bio-figure` are starting points to confirm.
- The R and Snakemake paths are newer and less tried than Python and Nextflow.

### Decided

| Question | Decision |
| --- | --- |
| Deliverable | Design doc plus installable SKILL.md files |
| Planning artefacts | A tracker (GitHub, GitLab or local files), with `bio:*` labels from `tracker.labels` |
| Nextflow conventions | nf-core style, not strict compliance |
| Python toolchain | uv or pixi, pytest, hypothesis, ruff, pyright |
| R and figures | `bio-r-package` and `bio-figure-craft-r` with renv; matplotlib or ggplot2, one language per paper |
| Snakemake | `bio-snakemake`, workflow catalog style |
| Data policy | Per-repo switch, restricted by default; restricted means not public or not cleared for the agent |
| Scientific reviewer | Set per repo by `/bio-setup`, no global default |
| Skill ownership | Team review: any member approves a skill PR (CONTRIBUTING.md) |
| Workflow taxonomy | eight workflows; Maintenance (6), Reproduction (7) and Web app (8) appended so 1 to 5 keep their numbers |
| Language scope | Any language or engine through project type `other` and the stack contract; Python, R, Rust, Nextflow, Snakemake and web apps keep stack skills |
| Agents | Claude Code supported, others best effort |
| Light path | Offered by `/bio-scope` for Analysis, Figures, Reproduction and small Maintenance fixes; escalates to full on surprises |
| Going public | After a smoke test (see `docs/smoke-test.md` and `docs/review.md`); announce as seeking feedback, with no outcome evidence yet |

### Sources

- [mattpocock/skills on GitHub](https://github.com/mattpocock/skills)
- [grilling skill text (skills.sh)](https://skills.sh/mattpocock/skills/grilling)
