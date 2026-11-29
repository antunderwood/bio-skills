---
name: bio-scope
description: Start every piece of work of real size here. Picks the workflow for the task, looks for things nobody has asked yet (prior art, data surprises, consumers, cost of being wrong), then interviews you through that workflow's checklist, updating GLOSSARY.md, decision records and a scoping note. Adapted from Pocock's grill-with-docs.
disable-model-invocation: true
---

# bio-scope (the planning interview)

**You type this:** `/bio-scope`, or `/bio-scope thorough` (full path, no question budget; see `bio-interview`). The agent never starts it by itself.

Reach shared understanding before anything is built, including about the things nobody has thought to ask yet. Uses `bio-interview` (the interview method), `bio-inspect-data` (facts from data), `bio-conventions`, and `bio-data-policy`.

The output is understanding written down: a scoping note, GLOSSARY.md updates (the project's list of agreed terms) and draft decision records (in `docs/decisions/`). Do not start building.

## Phase 0: load context

1. Read `.bio-skills.yaml`, `GLOSSARY.md`, decision records in `docs/decisions/`, earlier scoping notes in `docs/scoping/`, and open issues carrying the repo's `tracker.labels` (none with the `files` tracker). If `.bio-skills.yaml` is missing, suggest `/bio-setup` and treat the repo as `restricted`. Setup is required before continuing, except that Analysis, Figures, Reproduction and small Maintenance fixes may take the light path (Phase 1, step 3) without it. For Web app, Package, Rust tool and Pipeline, if the user declines setup, continue as `restricted` and record in the scoping note that no config exists.
2. Restate the request in one sentence using GLOSSARY.md terms. If a term is ambiguous, pin it now.

## Phase 1: classify the task

A repo's project type (from `/bio-setup`) is not the same as the task's workflow: a pipeline repo can host a bespoke analysis, a package repo can need a figure.

Never skip this phase or the prior-art step, even for tasks that look obvious.

1. Classify the task with the table below. It may be more than one workflow; if so, order them (e.g. analysis first, then figures).
2. State your recommendation and the runner-up with one line each on why, then ask the user to confirm.
3. In thorough mode, skip this step: the path is full. For Analysis, Figures, Reproduction or a small Maintenance fix, **light is the default**: fold "light or full?" into the step 2 confirmation (one combined question). Recommend full instead when any of these holds:
   - more than one dataset or a few files, or data that is not public or open;
   - more than one question or deliverable, or new reusable code;
   - the result feeds a publication or a clinical-adjacent output (a figure styled to publication standard does not count; a result being submitted does).

   For a new Package, Rust tool, Pipeline or Web app, skip the question and say "full (light does not apply)". If light, follow "Light path" below instead of Phases 2 to 4.
4. If the chosen workflow is not among the repo's `project_types`, say so and ask whether to add it (record as a decision record) or whether the work belongs in another repo.
5. If the request fits the Web app row but hits the exclusions in `bio-webapp` (it needs a backend or accounts, holds customer data on a server, or takes a large indexed input), name the closest workflow or workflows (a small Web app results explorer for a small derived output may fit) and ask whether to re-scope. If nothing fits, record it as uncovered and stop rather than force a fit.

| The task is mainly... | Workflow | Next command after scoping |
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

1. **Data policy (never skipped).** Apply `bio-data-policy`. Public, provenance-recorded data may be read as `open`: record that as one line in the note, not a decision record. If `.bio-skills.yaml` is missing, treat the repo as `restricted` and say so in the note.
2. **Premise check and prior art, one line each** (Phase 2 items 0 and 1 only), plus one line on the reference assembly and annotation release of the data and whether they fit the question. Say whether each was looked up or is from memory and unverified.
3. **One round of at most three questions** (separate from the combined confirmation): the question or claim; how we will know the result is right, in one line (never skipped); never ask whether to add a failing test or an independent check, since both are always required (`bio-tdd`): name the check you will use, and ask only if there is a real choice between checks; anything the data policy rules out. Skip any the request already answers.
4. **Short note** (about ten lines, with the smallest version and a "Not now" list) in `docs/scoping/YYYY-MM-DD-<slug>.md`: request, workflow, data and policy, premise and prior-art lines, pass criterion, decisions. No decision records (put decisions in the note or LOG.md), no spec or tickets. Analysis and Reproduction also keep the lab log (`/bio-explore`).
5. **Ask any open question that could change or cancel the work** as chips (see `bio-interview`), then **hand off** to `/bio-explore`, `/bio-figure` or `/bio-tickets`. Other defects found while scoping are listed in the note as follow-ups, never added to this piece of work.

**Escalate to full** the moment any of these appears:
- the data contradicts the request;
- the result will be published or reused;
- controlled-access human data is involved;
- the pass criterion cannot be stated in one line;
- the conclusion flips, or a control fails, under a declared robustness check.

A headline count that is fragile (for example under leave-one-out) while the conclusion and controls hold is reported in the note and the figure legend with its range, not escalated.

## Phase 2: discovery sweep (things nobody has asked yet)

Checklists only find what someone anticipated. This phase looks for what nobody has thought of. Do the lookups yourself first, then ask only about what remains. Aim for at most ten questions here, never dropping a scientific or hard-to-reverse one; record the rest as findings. No limit in thorough mode.

0. **Premise check.** If the request cites an issue, bug or claim, re-run it against the current code and read the issue's current state and last comments. If it is closed, declined, already fixed or no longer reproduces, say so and re-scope before anything else.
1. **Prior art (always, proportionate).** Search the registries that fit the task before anything is built, and record which you skipped and why. For Maintenance this means: is it already fixed or tracked upstream, and which established tool could serve as a comparison (and is it valid at the edge case?). For Reproduction: the authors' code and data deposits, corrigenda, existing re-analyses, processed-data packages and supplementary files. Otherwise search, by kind:
   - Tool catalogues: bio.tools (ELIXIR), Galaxy ToolShed (also shows which tools Galaxy already wraps), BioContainers (Quay.io; shows what is containerised).
   - Packages: bioconda and conda-forge, Bioconductor (software, annotation and experiment-data packages) and CRAN, PyPI, crates.io, and the registry of any other language in use (CPAN, Julia General, Maven, npm).
   - Workflows: nf-core pipelines and modules, the Snakemake workflow catalog, Galaxy IWC, WorkflowHub, Dockstore.
   - Code and archives: GitHub and GitLab search (repository and code), Zenodo, Software Heritage (finds code that has since disappeared), and community "awesome" lists for the field.
   - Literature: PubMed or Europe PMC, bioRxiv and medRxiv, and the "methods" sections of recent comparison or benchmark papers; benchmarks (for example OpenEBench) show which tool is valid at the edge case.
   Avoid relying on OMICtools or other old directories (stale, unclear licence); check any tool's last release before trusting a listing.
   **Use web search** (and fetch the page) for this step whenever the agent has it; registries change faster than model memory. Cite the URL and the date visited for every candidate, and mark anything from memory as "unverified". With no web access, say so in the scoping note and ask the human to check the registries listed. Report the closest two or three with version, licence, maintenance status (date of last release or commit) and fit. "Use or extend an existing tool" is a valid outcome; recommend it when it fits.

Full path only: read `references/full-path.md` for the rest of Phase 2 (data surprises, consumers, cost of being wrong, pre-mortem, stakeholders, scale, history, "make it unnecessary"), Phase 3 (the interview through the workflow checklist) and Phase 4 (write the scoping note and hand off). The light path stops after Phase 2 items 0 and 1.
