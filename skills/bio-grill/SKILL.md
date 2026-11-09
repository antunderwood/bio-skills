---
name: bio-grill
description: Start every piece of work of real size here. Classifies the task into a workflow, sweeps for unknown unknowns (prior art, data surprises, consumers, cost of being wrong), then grills through the workflow checklist, updating GLOSSARY.md, ADRs and a scoping note. Adapted from Pocock's grill-with-docs.
disable-model-invocation: true
---

# bio-grill

Run this skill only when the user asks for it by name.

Reach shared understanding before anything is built, including about the things nobody has thought to ask yet. Uses `bio-grilling` (method), `bio-inspect-data` (facts from data), `bio-conventions`, and `bio-data-policy`.

The output is understanding written down: a scoping note, GLOSSARY.md updates and ADR drafts. Do not start building.

## Phase 0: load context

1. Read `.bio-skills.yaml`, `GLOSSARY.md`, ADRs in `docs/adr/`, earlier scoping notes in `docs/scoping/`, and open issues carrying the repo's `tracker.labels` (none with the `files` tracker). If `.bio-skills.yaml` is missing, suggest `/bio-setup` and treat the repo as `restricted`. For Web app, Package, Rust tool and Pipeline the light path never applies, so if the user declines setup, continue as `restricted` and record that no config exists (in the scoping note). For other workflows, carry on if the user chooses the light path (Phase 1, step 3), otherwise stop until setup is done.
2. Restate the request in one sentence using GLOSSARY.md terms. If a term is ambiguous, pin it now.

## Phase 1: classify the task

A repo's project type (from `/bio-setup`) is not the same as the task's workflow: a pipeline repo can host a bespoke analysis, a package repo can need a figure.

1. Classify the task with the table below. It may be more than one workflow; if so, order them (e.g. analysis first, then figures).
2. State your recommendation and the runner-up with one line each on why, then ask the user to confirm.
3. For Analysis, Figures, Reproduction or a small Maintenance fix, fold the light-or-full question into the step 2 confirmation (one combined question), asking whether to run **light** or **full** (one question, recommending light when all of these hold: one dataset or a few files, public or open data, one question or deliverable, no new reusable code, and nothing feeding a publication or a clinical-adjacent output; a figure styled to publication standard does not count, a result being submitted does). For a new Package, Rust tool, Pipeline or Web app, skip the question and say "full (light does not apply)". If light, follow "Light path" below instead of Phases 2 to 4.
4. If the chosen workflow is not among the repo's `project_types`, say so and ask whether to add it (record as an ADR) or whether the work belongs in another repo.
5. If the request fits the Web app row but hits its exclusions (it needs a backend or accounts, holds customer data on a server, or takes a large indexed input such as BAM, CRAM or bigWig), say so and name the closest workflow or workflows (Pipeline, Analysis, Package, Rust tool, and a small Web app results explorer for a small derived output). Ask whether to re-scope. If nothing fits, record it as uncovered and stop rather than force a fit.

| The task is mainly... | Workflow | Next command after grilling |
| --- | --- | --- |
| Reusable library or CLI, in any language | Package | `/bio-spec` |
| A new fast or memory-lean tool in Rust, or a port of an existing tool to Rust | Rust tool | `/bio-spec` |
| Chaining tools over many samples, rerunnable | Pipeline (Nextflow, Snakemake or another engine) | `/bio-spec` |
| Answering a question whose answer shape is unknown | Analysis | `/bio-explore` |
| Turning a result into a figure for others | Figures | `/bio-figure` |
| Changing code that already exists (bug fix, refactor, extension) in any stack | Maintenance | `/bio-spec`, or `/bio-tickets` directly for a small fix (one file, no output-format change, under about 30 changed lines) |
| Re-deriving a published result from its paper and public data | Reproduction | `/bio-explore` |
| A static, client-side web app that shows or computes on biological data in the browser, with no backend | Web app | `/bio-spec` |
| Making an existing exploratory result reliable | 4 then 1 or 3 | `/bio-formalise` |

## Light path

For small, self-contained, low-stakes work. It keeps the data policy and a written record, and drops the rest of the ceremony.

1. **Data policy (never skipped).** Apply `bio-data-policy`. Public, provenance-recorded data may be read as `open`: record that as one line in the note, not an ADR. If `.bio-skills.yaml` is missing, treat the repo as `restricted`, carry on without stopping for `/bio-setup`, and say so in the note.
2. **Premise check and prior art, one line each** (Phase 2 items 0 and 1 only), plus one line on the reference assembly and annotation release of the data and whether they fit the question. Say whether each was looked up or is from memory and unverified.
3. **One round of at most three questions** (separate from the combined confirmation, so five asks at most): the question or claim; the pass criterion or oracle in one line (never skipped); anything the data policy rules out. Skip any the request already answers.
4. **Short note** (about ten lines, not the full scoping note) in `docs/scoping/YYYY-MM-DD-<slug>.md`: request, workflow, data and policy, premise and prior-art lines, pass criterion, decisions. No ADRs (decisions go in the note or LOG.md), no glossary seeding, no pre-mortem, no spec or tickets. Analysis and Reproduction also keep the lab log (`/bio-explore`).
5. **Hand off** to `/bio-explore`, `/bio-figure` or `/bio-tickets`.

**Escalate to full** the moment any of these appears: the data contradicts the request, the result will be published or reused, controlled-access human data is involved, the pass criterion cannot be stated in one line, or the conclusion flips or a control fails under a declared robustness check. A headline count that is fragile (for example under leave-one-out) while the conclusion and controls hold is reported in the note and the figure legend with its range, not escalated.

## Phase 2: discovery sweep (unknown unknowns)

Checklists only find what someone anticipated. This phase looks for what nobody has thought of. Do the lookups yourself first, then ask only about what remains. Aim for at most ten questions in this phase; record everything else as a finding.

0. **Premise check.** If the request cites an issue, bug or claim, re-run it against the current code and read the issue's current state and last comments. If it is closed, declined, already fixed or no longer reproduces, say so and re-scope before anything else.
1. **Prior art (always, proportionate).** Search the registries that fit the task before anything is built, and record which you skipped and why. For Maintenance this means: is it already fixed or tracked upstream, and which established tool could be a differential oracle (and is it valid at the edge case?). For Reproduction: the authors' code and data deposits, corrigenda, existing re-analyses, processed-data packages and supplementary files. Otherwise: bio.tools, nf-core pipelines and modules, the Snakemake workflow catalog, Bioconductor, bioconda, PyPI, crates.io, the registry of the language or engine in use (CPAN, Julia General, Maven, npm, Dockstore, WorkflowHub), and recent papers. Report the closest two or three with version, licence, maintenance status and fit. "Use or extend an existing tool" is a valid outcome; recommend it when it fits.
2. **Data surprises.** Run `bio-inspect-data` on the real inputs (within the data policy). Report anything that contradicts the request or config, including whether a newer release of a named dataset or reference exists: build, contig naming, encodings, sample sheet against files, batch by condition.
3. **Consumers.** Who or what uses the output, and what breaks for them if the format, units or conventions are off? Downstream tools, collaborators, a paper, a clinical-adjacent report?
4. **Cost of being wrong.** If the result is wrong and nobody notices, what happens? This sets how strong the oracle must be and whether a human scientific reviewer is required.
5. **Pre-mortem.** "It is six months from now and this failed or a result was retracted. What most likely happened?" Ask the user, and offer your own top three from the findings so far.
6. **Hidden stakeholders and constraints.** Data custodian or access agreement terms, ethics, the repo's science reviewer, compute limits, deadlines, journal or funder requirements.
7. **Scale reality.** The real input size today and in a year (samples, GB), and where it will run (local by default).
8. **History.** Similar past work in this repo or group (closed issues, ADRs, old scripts) and what went wrong then. If history is unavailable (a shallow clone), run `git fetch --deepen` or record that as a risk.
9. **Make it unnecessary.** Is there a smaller change, a parameter of an existing tool, or a decision not to do this, that meets the need?

Record each finding in the scoping note as one of: **fact** (with source), **risk** (with what would mitigate it), or **open question** (with an owner; blocking ones become `bio:needs-human` when the spec is filed).

## Phase 3: workflow checklist

Grill through the checklist for the chosen workflow, skipping anything already settled by an ADR or found in Phase 2. Ask in rounds as `bio-grilling` describes, each question with your recommended answer.

**All workflows**

- Inputs: formats, where they come from, expected size (records, GB), and which data policy applies.
- Reference: assembly, annotation source and release, contig naming. Mismatches between inputs?
- Coordinates: convention at each boundary (input, internal, output).
- Outputs: format, consumers (from Phase 2), and the exact columns or fields.
- **Oracle** (never skipped): hand-computed fixture, simulation, truth set, or established tool (`bio-tdd`), strong enough for the cost of being wrong from Phase 2.
- Scale target: runtime and memory on realistic input (minutes, GB).
- Out of scope: what we will explicitly not do.

**Package, Python:** public API (functions and types users import); CLI or library or both; supported Python versions; heavy dependencies to avoid; distribution (PyPI, bioconda).

**Package, other language:** public API; CLI or library or both; supported runtime versions, test framework, formatter and linter, lockfile and environment, distribution channel and CI (the stack contract in `bio-setup/references/stack-contract.md`).

**Package, R:** exported functions and the Bioconductor classes they take and return; R and Bioconductor release; target (GitHub only, CRAN, or Bioconductor); heavy dependencies to avoid.

**Rust tool:** new tool or port; if a port, the reference tool and version whose behaviour we must match, and where we intend to differ; the parity target per behaviour (exact, within tolerance, divergence); what counts as well-formed input (what the reference accepts, not only what the spec allows) and the malformed-input policy; where a benchmark input will come from; I/O crates (noodles, rust-htslib); threading model; target platforms. Changing an existing Rust codebase is the Maintenance workflow.

**Pipeline, Nextflow:** (see `references/pipeline-contract.md` for the rules shared with every engine) stages and the tools for each; which nf-core modules to reuse; sample sheet schema; where it will run and the container engine (the `execution` block: local, Slurm or cloud; Docker, Apptainer, Podman, conda or none); resume behaviour; the test profile's data.

**Pipeline, other engine (WDL, CWL, Galaxy, Make):** the engine and its runner; stages and the tool for each; sample sheet and parameter schema; where it will run and the container engine; the test data. Follow `references/pipeline-contract.md`.

**Pipeline, Snakemake:** rules and the tool for each; which Snakemake wrappers to reuse; config and sample sheet schemas; where it will run and how software is deployed (the `execution` block: local, Slurm or cloud; conda, Apptainer, container or none); conda envs vs containers; the `.test` data. If the engine is not yet chosen, that is the first question and an ADR.

**Analysis:** language (Python, R, another, or several, and which steps in which); the question as a falsifiable statement; experimental design (conditions, replicates, batches, confounders); statistical model and multiple-testing correction; what result would change the conclusion; how much is exploratory vs confirmatory; replicates per group and whether the design can detect the expected effect; for machine-learning questions, how train and test are split (leakage by homology, chromosome or patient). Keep this short: `/bio-explore` continues it.

**Figures:** language and library (matplotlib and ggplot2 have craft skills; any other follows the `bio-figure` rules by hand); the single claim each figure supports; the journal and its size limits (mm) and font rules; colour-blind-safe palette; which statistics are shown and how; source data requirements. Keep this short: `/bio-figure` continues it.

**Web app:** Read the `bio-webapp` skill before asking, since its rules shape the questions. Static and client-side only, with no backend; user data never leaves the browser (record this as an ADR during the grill, `Kind: engineering`, status `proposed`; if the repo has no `docs/adr` yet, create it and write the ADR from `skills/bio-setup/references/adr-template.md`; a later proposal for a backend supersedes that ADR instead of quietly changing the app). The kind: results explorer (shipped, precomputed public data) or public calculator (small file or typed values computed in the browser); an internal operations app or a large indexed input (BAM, CRAM, bigWig) is out of scope for this workflow. Inputs: formats (BED, TSV or CSV, VCF, JSON), size limit (about 50 MB parsed in memory), and what is shipped versus user-supplied. Every position the app shows or accepts: genome build, coordinate convention, contig naming and strand. A data contract for each table or view. Prior art: existing browsers and calculators. Genome view: custom Canvas or SVG, or tables and charts only. Theming: neutral defaults or a brand tokens file. Hosting: host-agnostic static output, GitHub Pages by default. How "no user data leaves the browser" will be proved (a network-egress test). Keep this short: `/bio-spec` continues it.

**Maintenance:** the change wanted (fix, refactor or extension) and the behaviour that must not change; the stack and its existing tests; whether outputs may change numerically (if so, a changelog entry and an ADR); which seams exist today (survey with `bio-module-design` before any edit); the characterisation harness to freeze current output first. Follow the existing repo's layout and tools; do not plan a migration to this set's stack.

**Reproduction:** the paper (PMID or DOI) and the exact tables, figures and numbers to reproduce; the tolerance that counts as reproduced; public data accessions and tool versions the paper states, and what it leaves unstated; the tolerance stated both ways (recall and precision), since a one-sided overlap criterion is trivially met by a permissive method; where your method or data will differ from the paper's (a divergence table in the scoping note); anything controlled-access, which the human runs under `bio-data-policy`. Keep this short: `/bio-explore` continues it.

## Phase 4: write down and hand off

1. Write `docs/scoping/YYYY-MM-DD-<slug>.md` from `references/scoping-note.md` (leave it and any ADR drafts uncommitted for `/bio-spec`, which commits them on the spec branch; with no spec step, commit them on a working branch): the request, the chosen workflow and why, prior art found, facts, risks, open questions with owners, decisions (with ADR numbers).
2. Draft an ADR (`Kind: scientific` or `engineering`, status `proposed`) for every decision that is scientific or hard to reverse. GLOSSARY.md should already be current, because terms are written inline as they settle (`bio-grilling` steps 6 to 9); check nothing was missed.
3. Summarise in five to ten lines and ask the user to confirm shared understanding.
4. Recommend the next command from the Phase 1 table. Do not run it.

## Rules

- Ask in rounds (all questions whose parents are settled), each with a recommended answer, using the built-in question tool where available. Facts are looked up, never asked.
- Never skip Phase 1 or the prior-art step, even for tasks that look obvious.
- Respect `bio-data-policy` in every lookup, note and ADR.
- If the request already answers a checklist question, state the answer as a fact and do not ask it. A small, public, self-contained task needs a few questions, not the full sweep.
- Update GLOSSARY.md the moment a term settles, not in a batch at the end.
