# Bio Skills: Agent Skills for Bioinformatics Development

Last updated 5 Nov 2026

## Purpose and scope

Bio Skills is a set of 28 small, composable agent skills for building bioinformatics software and analyses, adapted from Matt Pocock's [mattpocock/skills](https://github.com/mattpocock/skills). It keeps his core moves (grill before building, a shared glossary, tight feedback loops, vertical slices, deep modules, review against the spec) and changes them where bioinformatics differs.

Three differences drive every adaptation:

- **Silent wrongness.** Pocock's agents fail by producing code that breaks. Bioinformatics code more often runs cleanly and returns plausible, wrong numbers (coordinate off-by-one, wrong genome build, wrong strand).
- **The oracle problem.** If the agent writes both the code and the expected test values from one misunderstanding, the tests confirm the misunderstanding. Every test needs a source of truth independent of the implementer.
- **Data policy.** Agents read data into a model's context. Controlled-access human data must never get there, so every data-touching skill checks a per-repo `data_policy`, restricted by default.

The set covers eight kinds of work, called workflows: packages in any language (Python, R and Rust have stack skills; others follow the stack contract), Rust tools (new or ported), pipelines in Nextflow, Snakemake or another engine, bespoke analyses, publication figures, maintenance of existing code, reproduction of published results, and static client-side web apps for biological data. It assumes a tracker (GitHub, GitLab or local files) for planning, uv + pytest + ruff for Python by default (pixi or conda where needed), renv + testthat + Bioconductor for R, matplotlib or ggplot2 for figures, nf-core style (not strict compliance) for Nextflow, and workflow catalog style for Snakemake, and a wider group of users, so defaults are strict and every skill explains itself.

Like the original, there is no evidence base yet beyond experience. Section 10 proposes how to measure whether it helps.

## Design principles

Each skill exists to stop a specific, recurring failure. Pocock's four failure modes carry over; three are added for bioinformatics.

| # | Failure mode | Root cause | Skills that address it |
| --- | --- | --- | --- |
| 1 | Agent builds the wrong thing | Scientific decisions left implicit (build, normalisation, model) | `bio-grill`, `bio-grilling`, `bio-spec` |
| 2 | Agent and humans talk past each other | Overloaded vocabulary (sample, read, coverage, position) | `GLOSSARY.md` via `bio-grill`, ADRs |
| 3 | Code does not work | No fast feedback loop; data too big to iterate on | `bio-tdd`, `bio-fixtures`, `bio-diagnose` |
| 4 | Codebase becomes a ball of mud | Agents write faster than anyone reviews design | `bio-module-design`, `bio-review` |
| 5 | Code works but the science is wrong | Convention mismatches, untested assumptions | `bio-conventions`, `bio-inspect-data`, scientific axis of `bio-review` |
| 6 | Tests agree with a wrong implementation | Implementer wrote the expected values | Oracle hierarchy in `bio-tdd` |
| 7 | Results cannot be reproduced or data leaks | Unpinned tools and references; agent reads restricted data | `bio-repro`, `bio-data-policy` |
| 8 | Work starts in the wrong shape, or should not start at all | Wrong workflow chosen; unknown unknowns (existing tool, data surprise, hidden consumer) never surfaced | Phases 1 and 2 of `bio-grill`, scoping note |

Five rules hold across every skill:

1. **Look before asking.** If a fact is in the environment (a BAM header, a lockfile, a config), the agent reads it. Decisions are put to the human, one at a time, with a recommended answer.
2. **Independent oracle.** Expected values come from a human, a simulation with known truth, a community truth set, or an established tool, never only from the implementer.
3. **Small loops first.** Every project gets a fixture that runs end to end in under 60 s before any step is deepened.
4. **Decisions are written down.** Scientific choices become ADRs; they are the future methods section.
5. **Restricted by default.** Data-touching skills read `data_policy` and assume `restricted` if it is missing.

## Skill catalogue

The set has 10 user-invoked skills and 18 model-invoked skills, of which 8 are stack skills chosen by project type and language. As in Pocock's design, a user-invoked skill may call any model-invoked skill but never another user-invoked skill; it suggests the next one instead, so the human stays in control of each step.

**User-invoked (you type the command)**

| Skill | Purpose | Adapted from |
| --- | --- | --- |
| `/bio-setup` | One-time repo config: project type, data policy, labels, GLOSSARY.md, ADRs | setup-matt-pocock-skills |
| `/bio-router` | Recommends the next skill for the situation | ask-matt |
| `/bio-grill` | Entry point for any work: classifies the task into a workflow, sweeps for unknown unknowns (prior art always), runs the workflow checklist, writes a scoping note | grill-with-docs |
| `/bio-spec` | Conversation to a GitHub spec issue with a Scientific Contract section | to-spec |
| `/bio-tickets` | Spec to tracer-bullet tickets with blocking edges | to-tickets |
| `/bio-implement` | Ticket to tested code, three-axis review, PR | implement |
| `/bio-explore` | Exploratory analysis with a lab log and anti-self-deception rules | new |
| `/bio-formalise` | Exploratory code to a tested module or pipeline step | new |
| `/bio-figure` | Claim to publication figure, data contract and source data | new |
| `/bio-handoff` | Session summary for the next session or a colleague | handoff |

**Model-invoked (the agent applies these when relevant)**

| Skill | Purpose | Adapted from |
| --- | --- | --- |
| `bio-grilling` | Questions in rounds, recommended answer first, look facts up | grilling |
| `bio-data-policy` | What may enter context, fixtures, issues and commits | new |
| `bio-inspect-data` | Header- and aggregate-level inspection per format; detects build, contigs, encodings | new |
| `bio-conventions` | Coordinates, builds, contig names, strand, IDs, units at every boundary | new |
| `bio-tdd` | Red-green-refactor with a six-level oracle hierarchy | tdd |
| `bio-fixtures` | Hand-written, simulated-with-truth, or public-subsample fixtures | new |
| `bio-diagnose` | Signal first, minimise to a region or record, conventions check, regression test | diagnosing-bugs |
| `bio-review` | Engineering, spec and scientific-validity axes as parallel sub-agents | code-review |
| `bio-repro` | Locked environments (uv, renv, Cargo, pinned containers and envs), reference checksums, seeds, provenance | new |
| `bio-module-design` | Deep modules: readers, domain types, pure science functions | codebase-design |
| `bio-python-package` | Stack: uv or pixi, pytest, hypothesis, ruff, pyright; src layout; PyPI and bioconda | new |
| `bio-r-package` | Stack: renv, testthat, lintr, Bioconductor classes (GRanges, SummarizedExperiment) | new |
| `bio-rust-tool` | Stack: noodles or rust-htslib, clap, proptest, differential testing, criterion | new |
| `bio-nextflow` | Stack: nf-core-style DSL2, meta maps, test profile, nf-test, pinned containers | new |
| `bio-snakemake` | Stack: workflow catalog layout, schemas, pinned wrappers and envs, `.test` config | new |
| `bio-figure-craft` | Stack: matplotlib at mm sizes, colour-blind palettes, statistics display | new |
| `bio-figure-craft-r` | Stack: ggplot2, patchwork, ComplexHeatmap with the same rules | new |
| `bio-webapp` | Stack: static client-side web apps (Vite, React, TypeScript, Vitest, Playwright), a network-egress test, shipped data provenance, GitHub Pages deploy | new |

Deliberately left out: Pocock's `triage`, `wayfinder`, `prototype` and `resolving-merge-conflicts`. They are domain-neutral and can be installed from his repo unchanged if wanted.

## Shared foundations

Every workflow below rests on five repo artefacts that `/bio-setup` creates once. State lives in files and GitHub, never in the tool, so any agent or colleague can pick work up.

| Artefact | What it holds | Maintained by |
| --- | --- | --- |
| `.bio-skills.yaml` | Project types, languages, `data_policy`, GitHub labels, reference assembly and release, contig style, science reviewer and backup, Bioconductor release, executors (local by default), feedback-loop time limit (60 s) | `/bio-setup`; changes recorded as ADRs |
| `GLOSSARY.md` | Glossary seeded with overloaded bio terms (sample, library, read, fragment, depth, coverage, variant, allele, genotype, count) | `/bio-grill`, `/bio-explore` |
| `docs/adr/` | One file per scientific, engineering or data-policy decision; doubles as the methods section | `bio-grilling` drafts; humans accept |
| `docs/scoping/` | One scoping note per piece of work: chosen workflow, prior art, facts, risks, open questions, pre-mortem | `/bio-grill`; read by `/bio-spec`, `/bio-explore`, `/bio-figure` |
| Tracker issues (GitHub, GitLab) or local files | `bio:spec`, `bio:ticket`, `bio:decision`, `bio:needs-human`, `bio:ready-for-agent`, `bio:science-review` labels | `/bio-spec`, `/bio-tickets`, `/bio-implement` |
| `tests/fixtures/` | Small fixtures, their generator script, truth files and provenance README | `bio-fixtures` |

### Data policy

The policy is per repo, **restricted unless set otherwise**, with optional per-directory overrides for public subfolders. A missing file means restricted, so a misconfigured repo fails safe.

|  | restricted | open |
| --- | --- | --- |
| Agent may read | Headers, metadata, aggregate statistics | Headers, records, aggregates |
| Sample identifiers | Never in context, issues, commits | Allowed if not personal data |
| Test fixtures | Synthetic or public only | May subsample real data (under 1 MB, provenance recorded) |
| Debugging on real data | Human runs minimisation, reports aggregates | Agent minimises directly |
| Figures | Human renders individual-level plots | Agent renders |

The cost of restricted is slower debugging: the agent cannot look at the read that breaks things and must reproduce the failure synthetically. That cost is the point, not a flaw.

### Issue flow

1. `bio:spec` issue holds the scientific and engineering contract.
2. `bio:ticket` issues reference it with `Part of #n` and `Blocked by #m`.
3. Tickets without open blockers get `bio:ready-for-agent`.
4. Unresolved scientific choices become `bio:needs-human` tickets that block dependent slices.
5. Scientific blockers from review get `bio:science-review`; the repo's science\_reviewer (set per repo by bio-setup, no global default) decides.

## How the workflows combine the skills

Eight workflows share one quality gate. The Package, Rust tool, Pipeline, Maintenance and Web app workflows follow the spine (grill, spec, tickets, implement with TDD and review); analysis and reproduction replace its front with explore and formalise; figures run a short path of their own. The matrix shows which skills each workflow leans on.

![Skill flow: eight workflows, one quality gate](skill-flow.png)

A short `/bio-grill` pass always runs first (classify, sweep, scoping note); `/bio-explore` and `/bio-figure` then ask only about what the note leaves open. Packages, tools, pipelines and maintenance run the full spine; analyses and reproductions enter through explore and join the spine only when formalised; figures run their own short path.

### The entry point: `/bio-grill`

`/bio-setup` is repo-level and runs once; it does not choose a workflow, because one repo hosts many kinds of task. Every piece of work of real size starts with `/bio-grill`, the equivalent of Pocock's grill-with-docs, in four phases:

1. **Classify.** Map the task to a workflow (or an ordered pair, such as analysis then figures), recommend one with a runner-up, and have the user confirm. A workflow outside the repo's project types is flagged.
2. **Discovery sweep.** Look for unknown unknowns before asking the checklist: prior art (always: bio.tools, nf-core, Snakemake catalog, Bioconductor, bioconda, PyPI, crates.io, papers), data surprises from the real inputs, output consumers, cost of being wrong, a pre-mortem, hidden stakeholders, real scale, history, and whether the work is needed at all. At most ten questions; everything else is recorded as a fact, risk or open question.
3. **Workflow checklist.** The per-workflow questions, skipping what Phase 2 or existing ADRs settled. The oracle question is never skipped and must match the cost of being wrong.
4. **Write down and hand off.** A scoping note in `docs/scoping/`, ADR drafts, GLOSSARY.md updates, and the recommended next command (`/bio-spec`, `/bio-explore`, `/bio-figure` or `/bio-formalise`).

| Skill | Package (Python or R) | Rust tool | Pipeline (Nextflow or Snakemake) | Analysis | Figures | Maintenance | Reproduction | Web app |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `/bio-grill` | Core | Core | Core | Short, first | Short, first | Core | Short, first | Core |
| `/bio-spec`, `/bio-tickets` | Core | Core | Core | Formalisation only | Optional, one per figure | Core | Formalisation only | Core |
| `/bio-implement` | Core | Core | Core | Via formalise | Optional | Core | Via formalise | Core |
| `/bio-explore`, `/bio-formalise` |  |  |  | Core |  |  | Core |  |
| `/bio-figure` |  |  |  | Often | Core |  | Often |  |
| `bio-inspect-data` | Core | Core | Core | Core | Often | Core | Core | Core |
| `bio-conventions` | Core | Core | Core | Core | Rare | Core | Core | Core (browser boundaries) |
| `bio-tdd` | Core | Core | Core (module or script level) | In formalise | Number asserts only | Core | In formalise | Core (browser seam) |
| `bio-fixtures` | Core | Core | Core (test profile or `.test`) | In formalise | Rare | Core | Rare | Core |
| `bio-diagnose` | Often | Often | Often | Often | Rare | Core | Often | Often |
| `bio-review` (3 axes) | Core | Core | Core | In formalise | Often | Core | In formalise | Core (web app items) |
| `bio-repro` | At release | At release | Core | Core | Core | Core | Core | Core (lock file, data provenance) |
| `bio-module-design` | Core | Core | Modules, rules, scripts | In formalise | Split compute and plot | Core, survey first | In formalise | Core (parse and score apart from the view) |
| Stack skill | `bio-python-package` or `bio-r-package` | `bio-rust-tool` | `bio-nextflow` or `bio-snakemake`, plus the package skill for scripts | `bio-python-package` or `bio-r-package` at formalisation | `bio-figure-craft` or `bio-figure-craft-r` | The stack skill of the existing code | As analysis | `bio-webapp` (plus `bio-rust-tool` only if WebAssembly is justified) |
| Main oracle | Hand fixture plus reference tool | Characterisation plus hand fixture | Module fixtures plus invariants | Positive controls plus formalised tests | Numbers asserted against source | Characterisation plus hand fixture for new behaviour | The paper's numbers within a stated tolerance, plus positive controls | Hand-verified positions on screen, a reference-tool differential test, and the network-egress test |

## Package workflow: a new Python or R package

The full spec-driven spine applies: grill, spec, tickets, then implement one tracer-bullet slice at a time. Example used below: a package that counts reads per gene from BAM files, with a CLI and a library API.

1. `/bio-setup` → project type `python-package`; policy restricted unless the target data is public.
2. `/bio-grill` → `bio-inspect-data` reads a representative BAM header and GTF first (build, contig style, sort order, annotation release). It classifies the task as the Package workflow, searches for prior art (does an existing counter already fit?), then grills on the public API, CLI vs library, strandedness handling, multi-mapper policy, and the oracle. Decisions such as "count fragments, not reads, for paired-end" become ADRs.
3. `/bio-spec` → issue with the scientific contract: inputs (coordinate-sorted BAM, GENCODE 46 GTF, 1-based closed), output columns, invariant `assigned + unassigned_by_reason = total`, oracle (hand fixture plus differential test against featureCounts at a pinned version).
4. `/bio-tickets` → ticket 1 is the tracer: CLI reads a 20-read fixture, writes a counts table, CI runs `uv run pytest`. Later tickets: strand modes, multi-mappers, property tests, CRAM, performance on one chromosome, packaging.
5. `/bio-implement` per ticket → loads `bio-python-package`; `bio-fixtures` builds hand-written SAM and a toy GTF with a minus-strand gene and an overlapping pair; `bio-tdd` red-green at the CLI and `count_reads()` seams; `bio-conventions` checks GTF to internal conversion; `bio-review` runs the three axes; PR closes the ticket.
6. Before release: `bio-repro` confirms `uv.lock`, CI matrix, and a changelog entry for anything that changes numeric output.

**Oracle mix:** level 1 (hand-counted fixture) for logic, level 4 (featureCounts) for realism, level 5 (conservation, permutation invariance) for robustness.

**Where it usually goes wrong:** pysam's 0-based coordinates leaking out of `io/`; strandedness assumed from metadata instead of inferred; expected counts copied from the first run.

**R variant.** The same spine with `bio-r-package` as the stack skill. The main difference is that domain types already exist: use `GRanges` with `seqinfo()` set and `SummarizedExperiment` rather than inventing classes, so build mismatches fail at construction. Ticket 2 is usually a Bioconductor round trip (import, check `seqinfo`, export). `renv.lock` pins R, CRAN and Bioconductor versions together. Property testing is weaker in R, so lean harder on hand fixtures and reference-tool comparisons. CRAN or Bioconductor submission is its own late ticket, not a default.

## Rust tool workflow: a Rust tool, new or ported

Same spine as the Package workflow, with one structural difference when porting a tool from another language: **characterise before you change**. The reference tool's behaviour is the first oracle, and every intentional difference from it is an ADR.

**New tool**

1. `/bio-grill` adds Rust-specific decisions: noodles vs rust-htslib (ADR), threading model, target platforms, performance target with a number (e.g. 30x WGS chr20 in under 5 min on 8 threads).
2. `/bio-spec` and `/bio-tickets` as in the Package workflow. Ticket 1: `main.rs` reads a fixture via `lib.rs` and writes output, `assert_cmd` test, CI on `cargo test`, clippy and fmt.
3. `/bio-implement` loads `bio-rust-tool`; `proptest` covers invariants; `criterion` benchmarks land with any hot-path ticket.

**Port (reimplementation of an existing tool)**

1. `/bio-grill` pins the reference tool and version, and asks per behaviour: exact parity, within tolerance, or deliberate divergence.
2. `/bio-tickets` makes ticket 1 the **characterisation harness**: run the pinned reference tool in a container on the fixtures and commit its outputs with the version.
3. One ticket per behaviour ported, harness kept green. Each divergence ships with an ADR and a test pinning the new behaviour.

**Oracle mix:** level 6 (characterisation) only proves parity, so pair it with level 1 hand fixtures for anything the original might get wrong, and level 3 truth sets where they exist.

**Where it usually goes wrong:** silent default filters in the original (MAPQ, duplicate, secondary and supplementary flags); tie-breaking and sort stability; floating-point summation order; output that changes with thread count. The skill requires a determinism test across thread counts.

## Pipeline workflow: a Nextflow or Snakemake pipeline

Pipelines follow the spine, but the tracer bullet is the test profile: a two-sample sample sheet running one module end to end, before any second stage exists. Each later ticket extends the test profile with one stage.

1. `/bio-grill` adds pipeline decisions: stages and the tool per stage, nf-core modules to reuse, sample sheet schema, executors, container engines, test-profile data, and which stage outputs carry science that needs value assertions rather than snapshots.
2. `/bio-spec` → contract per stage (inputs, outputs, `meta` fields), plus pipeline-level invariants (every input sample appears in outputs; rerun gives identical checksums).
3. `/bio-tickets` → ticket 1: sample sheet schema, one module, `conf/test.config`, nf-test pipeline snapshot, CI. Then one ticket per stage; a resume-and-failure ticket; a final `bio:needs-human` ticket for the full-size run on real infrastructure.
4. `/bio-implement` loads `bio-nextflow`. Module-level nf-test with fixture inputs from nf-core test-datasets (pinned by commit) or `bio-fixtures`. Science-bearing modules assert values, not just snapshots.
5. `bio-repro` checks container pins, `manifest.nextflowVersion`, reference checksums in params.
6. Full-size run: the human runs it. Under restricted policy the agent sees only `pipeline_info/` and aggregate QC (MultiQC general stats), and summarises them in the PR.

**Oracle mix:** module-level hand fixtures and truth sets where a tool's output is science; snapshots for plumbing; pipeline invariants (sample conservation, determinism, resume equivalence).

**Where it usually goes wrong:** sample IDs parsed from filenames instead of `meta`; snapshots that include timestamps; cache busting from changed inputs; a test profile that skips the stage that breaks at scale.

**Snakemake variant.** The same spine with `bio-snakemake`, in workflow catalog layout. The tracer bullet is a `.test` config with two samples and one rule, validated by config and sample sheet schemas, run in CI with `--use-conda` and `--lint`. Wrappers are pinned by version tag; otherwise each rule gets its own pinned env. Science lives in `workflow/scripts/` as importable functions tested with pytest or testthat (loading `bio-python-package` or `bio-r-package`), which keeps the fast loop under 60 s. `--generate-unit-tests` scaffolds per-rule tests, but those are characterisation tests and need value assertions added for science-bearing rules. Choosing between the two engines is an ADR in `/bio-grill`: typically the collaborators' existing infrastructure decides.

## Analysis workflow: bespoke analysis

This is where Pocock's spec-first workflow does not fit, and forcing it would lock in assumptions before the data has been seen. Analysis runs in two phases: explore under a lab log, then formalise what matters into tested code.

**Phase A: explore**

1. `/bio-explore` → after bio-grill has classified the task and run the discovery sweep, a short grill (at most five questions): the question as a falsifiable statement, the design (conditions, replicates, batches, confounders), and what result would change the conclusion.
2. Each step is written into `analysis/LOG.md` before it runs: hypothesis, method, what would support or refute it.
3. Before any model is fitted, `bio-explore` cross-tabulates condition against every technical covariate with a stop rule (a covariate aliased with condition means "not separable"), names the unit of replication, runs sample QC, and writes an analysis plan in LOG.md that freezes the contrast, filters, controls and robustness set.
4. Every result gets diagnostics and controls (positive and negative), and a fixed robustness set (leave-one-out, alternative filter, with and without the covariate, alternative method) whose range is reported with a stability statement, not one number.
5. Filters, thresholds and models chosen along the way become ADRs. Quick plots use `bio-figure-craft` defaults.
6. The log counts every comparison tried, and labels any post hoc change of threshold or method.

**Phase B: formalise**, triggered when a result will be published, reused, or fed into a pipeline.

1. `/bio-formalise` inventories the code and every implicit decision, turning each into an ADR or a `bio:needs-human` question.
2. A characterisation test freezes current outputs on a fixture, so restructuring cannot silently change results.
3. At least one independent oracle is added, because characterisation proves "unchanged", not "right".
4. `bio-module-design` splits loading, science and plotting; `bio-tdd` rebuilds slice by slice; `bio-review` runs the three axes.
5. The result's LOG.md entry moves to `pre-specified` if the plan was logged before any outcome result was viewed, and to `confirmed` only if it was also tested on data not used to form the hypothesis; otherwise it stays `exploratory`.

**Where it usually goes wrong:** the garden of forking paths (many analyses, one reported); confounding of condition with batch; a result that depends on a single outlier sample; notebooks run out of order. The log and the counted comparisons are the main defence.

**Language.** `bio-explore` picks the language per step from the repo's `languages` setting, recommending whichever has the established method (R for DESeq2, edgeR or limma; Python for scanpy). R steps run from Quarto or scripts under `renv`, Python steps under uv. Mixed projects pass data through files with a stated schema (Parquet, h5ad, RDS), never through in-memory bridges in final code. Formalisation goes to `bio-r-package` or `bio-python-package` in the same language as the analysis, or into a pipeline script.

## Figures workflow: publication figures

A figure starts from the claim it supports, not from a plot type. Computation and plotting are separated by a written data contract, so a figure can be regenerated and audited without rerunning the analysis.

1. `/bio-figure` grills on: the one-sentence claim; the venue's width (roughly 85 to 90 mm single column, 170 to 180 mm double; confirm with the journal), minimum font size, and file format; what is compared to what; which statistics are shown; whether individual-level points are allowed under the data policy.
2. Form follows the comparison, as a field expert would choose it (a volcano plot is an overview, not the claim; named genes also get effect size with a confidence interval and per-sample points): points plus box or violin for distributions, connected points for paired data, a clustered heatmap with stated scaling for genes by samples. The agent names the choice and the obvious alternative it rejected.
3. A `data_contract.md` per figure names the tidy input table, the script that produced it, columns and units, filters, and n per group.
3b. The panels are planned before coding (one question per panel, where legends and annotations sit).
4. `bio-figure-craft` builds it in one deterministic script per figure using a shared `style.py`: sizes in mm, editable fonts, colour-blind-safe palettes, defined error bars.
5. A mandatory review loop of at most three rounds: render at final size, open the image, list defects against a QC checklist, fix; then automated checks (text overlap, clipping, font size, legend over data, colour-vision simulation, embedded fonts) and an assertion that key numbers match the source table.
6. Export PDF (vector), PNG preview, `source_data_<panel>.csv` and a legend draft whose title states the claim, with alt text.

For a paper, `/bio-tickets` can make one ticket per figure plus one for the shared style, and `/bio-implement` runs `bio-review` with the scientific axis checking that the statistics shown match the methods.

**Where it usually goes wrong:** bar-of-means hiding distributions; undefined error bars; figures scaled down in layout software until text is unreadable; inconsistent colours for the same condition across figures; numbers drifting from the analysis because the figure script recomputes.

**R variant.** `bio-figure-craft-r` applies the same rules with ggplot2: `ggsave()` in mm, `theme_pub()` in a shared `style.R`, patchwork for panels, ComplexHeatmap for heatmaps, `cairo_pdf` and `ragg` for correct font embedding. All figures in one paper use one language and one style file unless an ADR says otherwise, so fonts and colours match across panels.

## Maintenance workflow: maintaining existing code

Changing code that already exists, in any stack: a bug fix, a refactor or an extension. The full spine applies, but **characterise before you change**: the code's current behaviour is the first oracle, and every intentional change to it is an ADR.

1. `/bio-grill` asks what must not change, whether outputs may change numerically, and which tests already exist. `bio-inspect-data` and `bio-conventions` check the code's actual conventions against its documentation, because old code often disagrees with its own README.
2. `bio-module-design` runs as a survey first: agree the seams before any edit.
3. `/bio-spec` and `/bio-tickets` as in the Package workflow. Ticket 1 is always the **characterisation harness**: freeze current outputs on fixtures, with the tool and data versions recorded. A small fix can skip the spec and go straight to `/bio-implement` on a single ticket.
4. `/bio-implement` loads the stack skill of the existing code. Each behaviour change ships with a test pinning the new behaviour and, if the old behaviour was wrong, a level 1 to 4 oracle showing why.
5. Anything that changes numeric output gets a changelog entry; `bio-repro` checks that the lockfile and containers still match.

**Oracle mix:** level 6 (characterisation) proves unchanged, so pair it with level 1 hand fixtures for any behaviour the existing code might get wrong.

**Where it usually goes wrong:** a refactor that silently changes numeric output; a fix to one convention that breaks a downstream consumer; characterisation tests that freeze a bug and then defend it.

## Reproduction workflow: reproducing a published result

Re-deriving a published result from its paper and public data, to check it or to build on it. It runs like an analysis (explore under a lab log), with the paper as the stated hypothesis and its published numbers as the oracle.

1. `/bio-grill` classifies the task, searches for prior art (an existing reproduction, a code or data deposit by the authors, a corrigendum), and pins the exact tables, figures and numbers to reproduce.
2. `/bio-explore` records the tolerance that counts as reproduced, then each step in the lab log before it runs. Data accessions and tool versions come from the paper; everything it leaves unstated is logged as a choice.
3. Where the result differs from the paper, the difference is a finding, not a failure: log it with the candidate causes (version, filter, reference, unstated parameter) and test them one at a time.
4. Under a restricted data policy only public data enters the agent's context; the human runs anything on controlled-access data and reports aggregates.
5. Formalisation via `/bio-formalise` is optional and only if the reproduction will be reused.

**Oracle mix:** the paper's numbers within a stated tolerance, plus positive controls. Agreement with a paper shows the method was followed, not that the paper is right.

**Where it usually goes wrong:** tuning parameters until the numbers match, which turns reproduction into curve fitting; unstated filters or annotation versions; a figure that looks the same while the underlying counts differ.

## Web app workflow: a static, client-side web app

A page that shows or computes on biological data in the browser, with no backend. Two kinds: a results explorer (shipped, precomputed public data) or a public calculator (a small file or typed input that is processed locally). The spine applies, with `bio-webapp` as the stack skill. Example: a calculator that scores a small BED file against shipped regions.

1. `/bio-grill` classifies the task as the Web app workflow. The first decision is the privacy one: no backend, and user data never leaves the browser (an ADR written during the grill, superseded by a new ADR if a backend is ever proposed). It also fixes the genome build, the coordinate display convention, the size limit and the accessibility target.
2. `/bio-spec` and `/bio-tickets` write the scientific contract and a tracer-bullet first ticket: scaffold, one fixture file, one rendered number.
3. `/bio-implement` loads `bio-webapp`. The single seam is a Playwright test against the built app that loads a hand-verified fixture, asserts the rendered positions and totals, fails on any request outside the app's own origin (and on Content Security Policy console messages), and repeats the check offline.
4. Shipped data carries a provenance record with a checksum; parsers and scorers get a differential test against a reference tool; colour tokens get a computed contrast check; the Pages workflow runs `npm ci`, the unit tests and the egress test before publishing.

**Oracle mix:** hand-verified fixture (level 1) for positions on screen, a reference tool such as bedtools (level 4) for scorers, and the egress test as the privacy proof.

**Where it usually goes wrong:** a request-only listener that misses requests blocked by the Content Security Policy; coordinates converted in two places so the view and the numbers disagree; a Pages project site served from a path the build did not expect.

## Adoption, measurement and open questions

Treat the skill set as a hypothesis to test, not a standard to impose. Neither Pocock's set nor this one has evidence beyond experience reports.

### Adoption plan

1. **Pilot:** one real repo per project type, one owner each, for 4 to 6 weeks. Install only `bio-setup`, `bio-grill`, `bio-tdd`, `bio-fixtures`, `bio-conventions`, `bio-data-policy` first.
2. **Add the spine** (`bio-spec`, `bio-tickets`, `bio-implement`, `bio-review`) once grilling and fixtures feel natural.
3. **Edit skills from real pain.** When anyone tells the agent the same correction twice, it goes into the relevant SKILL.md through a PR. Skills are code; review them as code.
4. **Retrospective** at the end of the pilot against the metrics below, then decide what to keep, cut, or merge.

### What to measure

| Metric | Why it matters | Source |
| --- | --- | --- |
| Convention bugs found after merge | Direct measure of silent wrongness escaping | Issues labelled `bug` with cause recorded by `bio-diagnose` |
| Share of tickets with an oracle at level 1 to 4 | Guards against tests agreeing with wrong code | Ticket and PR bodies |
| Blockers per review axis | Shows whether the scientific axis earns its cost | `bio-review` output in PRs |
| Time to first green tracer bullet | Feedback-loop health | Ticket 1 open to close |
| Human minutes spent grilling per spec | Cost side of the trade | Self-reported |
| Data-policy incidents | Must be zero | Review findings, audits |

Compare against the previous 4 to 6 weeks on the same repos where possible. Small numbers mean this is directional, not proof.

### Known limitations

- Skills are instructions; how faithfully an agent follows long instructions varies by model and harness.
- Restricted policy makes debugging on real data slower by design.
- Tool conventions drift (Nextflow syntax, nf-core module layout, crate APIs); stack skills need an owner who updates them.
- Journal figure specifications vary; the mm and pt values in `bio-figure` are starting points to confirm.
- The R and Snakemake paths are newer and less tried than Python and Nextflow; property testing in R is also less mature, so R work leans more on hand fixtures.

### Open questions

None at present. New questions from the pilot go here, then move to Decided.

### Decided

| Question | Decision |
| --- | --- |
| Deliverable | Design doc plus installable SKILL.md files |
| Planning artefacts | A tracker (GitHub, GitLab or local files) reached through eight verbs (`bio-setup/references/trackers.md`), with `bio:*` labels from `tracker.labels` |
| Nextflow conventions | nf-core style, not strict compliance |
| Data policy | Per-repo switch, restricted by default |
| Python toolchain | uv (default) or pixi (non-Python deps), pytest, hypothesis, ruff, pyright |
| R support | Language-aware skills plus `bio-r-package` and `bio-figure-craft-r`; renv |
| Snakemake | `bio-snakemake`, workflow catalog style |
| Figures | matplotlib and ggplot2, one language per paper |
| Scientific reviewer | Primary and backup set per repo by `/bio-setup`, no global default |
| Audience | Wider group, so strict defaults and self-explaining skills |
| Skill ownership | Team review: any member approves a skill PR; no per-skill owners (CONTRIBUTING.md) |
| Bioconductor release | Latest release at setup, recorded in an ADR; upgrades are deliberate tickets |
| Pipeline executors | Declared in `.bio-skills.yaml` `execution` (local with Docker by default); any declared executor or container engine needs a profile, not an ADR |
| Publication | Private repo `antunderwood/bio-skills`, MIT licence, copyright Anthony Underwood, credits Pocock |
| Workflow taxonomy | Eight workflows; Maintenance (6), Reproduction (7) and Web app (8) appended so 1 to 5 keep their numbers |
| Language scope | Any language or engine through project type `other` and the stack contract; Python, R, Rust, Nextflow, Snakemake and web apps keep stack skills; generic guidance is a reference file, not a skill |
| Engines | An engine-neutral pipeline contract (`bio-grill/references/pipeline-contract.md`); Nextflow and Snakemake are syntax adapters |
| Agents | Claude Code supported, others best effort (body sentence on invocation, sequential review fallback) |
| Data policy | Restricted means not public or not cleared for the agent, whatever the species |
| Light path | Offered by `/bio-grill` for Analysis, Figures, Reproduction and small Maintenance fixes; keeps the data policy, one oracle line and a one-paragraph note; escalates to full on surprises |
| Going public | After a smoke test: one open dataset per kind of work run end to end (see docs/review.md), plus seeded-bug checks. Announce as v0.1 seeking feedback; state that there is no outcome evidence yet. The 4 to 6 week pilot becomes a post-announcement activity |

### Sources

- [mattpocock/skills on GitHub](https://github.com/mattpocock/skills)
- [mattpocock/skills: The Skill Pack Topping GitHub Trending (mer.vin, Sep 2026)](https://mer.vin/news/mattpocock-skills-the-skill-pack-topping-github-trending/)
- [mattpocock/skills review (DEV Community)](https://dev.to/yimtheppariyapol/mattpocockskills-review-a-real-engineers-claude-160k-stars-4d3f)
- [grilling skill text (skills.sh)](https://skills.sh/mattpocock/skills/grilling)
