# Bio Skills

A set of agent skills for building bioinformatics software and analyses, adapted from Matt Pocock's skills. This glossary fixes the vocabulary used in the skills and the design doc. Where a heading has an `_Avoid_` line, the avoided words are older or more technical names you may meet elsewhere.

## Language

### Skills

**User-invoked skill**:
A skill you start by typing its command. It runs one step with you and may call agent-applied skills, but never another command.
_Avoid_: Orchestrator, command

**Model-invoked skill**:
A skill the agent applies by itself when the situation calls for it; you never type it. Commands call on these.
_Avoid_: Discipline

**Stack skill**:
A model-invoked skill holding the conventions for one language or workflow engine (for example Python package, R package, Rust tool, Nextflow, Snakemake), chosen by project type. A language with no stack skill of its own uses the generic stack skill.
_Avoid_: Language skill, toolchain skill

**Stack contract**:
The list of things any stack must provide (layout, a fast check, test framework, automatic style and error checks, pinned versions file, distribution, automatic checks on every push), used as the generic fallback when a language or engine has no stack skill of its own.
_Avoid_: Generic stack skill

**Pinned versions file** (lockfile):
A file, committed with the code, that records the exact version of every software dependency so a rebuild gives the same environment.

**Automatic checks** (CI, continuous integration):
Tests and checks the hosting service runs by itself on every push to the repo.

**Fast check** (feedback loop):
One command that runs the tiny end-to-end test input in under a minute (`feedback_loop.max_seconds` in `.bio-skills.yaml`), run after every change.

**Pull request** (PR, merge request on GitLab):
A proposed set of changes on a branch, which a colleague reviews before it joins the main code.

**Diff**:
The set of lines a change adds, removes or alters, as shown by `git diff`.

**Contract**:
A written, fixed list of rules something must follow (a pipeline contract, a data contract for one figure). A spec's equivalent is its scientific and engineering requirements.

**Tracker**:
Where specs and tickets live: GitHub, GitLab or local files, set once in `.bio-skills.yaml` and used through a fixed list of actions (create an issue, list issues, link blockers) rather than tool-specific commands.
_Avoid_: Remote, issue system

### Work shapes

**Workflow**:
The kind of task a piece of work is classified into by `/bio-scope`, which fixes the skills and checklist it uses; a piece of work may be an ordered pair of workflows.
_Avoid_: Path, entry path, track

**Project type**:
A repo-level setting recorded by `/bio-setup` naming what the repo builds; one repo may list several and hosts tasks of any workflow.
_Avoid_: Repo kind

There are eight workflows: Package, Rust tool (new, or a port from another language), Pipeline (Nextflow, Snakemake or another engine), Analysis, Figures, Maintenance (changing existing code in any stack), Reproduction (re-deriving a published result) and Web app (a static, client-side page for biological data, with no backend).

**Web app**:
A static, client-side page that shows or computes on biological data in the browser, either a results explorer (shipped, precomputed public data) or a public calculator (a small user file processed locally); it has no backend, and a test of the page's network traffic enforces the data-flow policy agreed at scoping (by default, nothing leaves the browser).
_Avoid_: Dashboard, web service

**Standard sequence**:
The shared sequence scope (interview), spec, tickets, implement (with TDD and review) that the Package, Rust tool, Pipeline, Maintenance and Web app workflows follow in full; analysis, reproduction and figures replace its front or run shorter paths.
_Avoid_: Spine, Pipeline (reserved for the Pipeline workflow)

### Testing

**Independent check**:
A source of expected values that does not come from the implementer alone, so tests cannot merely confirm the implementer's own misunderstanding. Ranked strongest to weakest: hand-verified test file, simulation with known truth, community truth set, comparison with an established tool, test of a rule that must always hold, characterisation test.
_Avoid_: Oracle, reference values, golden values

**Characterisation test**:
A test that freezes current output to prove "unchanged", never "correct"; the weakest level of independent check and never sufficient alone.
_Avoid_: Snapshot test (except nf-test snapshots, which save a Nextflow run's expected output). `renv::snapshot()` in R is unrelated: it records package versions.

**Test file**:
A small input used in tests, with recorded provenance: hand-written, simulated with known truth, or a public subsample.
_Avoid_: Fixture, test data, sample data

**Test boundary**:
The point in the code where a test checks behaviour, agreed before building, so tests survive internal rewrites.
_Avoid_: Seam

**Rule that must always hold**:
A property true for every valid input (for example "output intervals never overlap"), checked on many generated inputs.
_Avoid_: Invariant

**Write a failing test, make it pass, tidy**:
The build loop for each piece of work: first a test that fails for the right reason, then the least code that passes it, then cleaning up with the tests still green.
_Avoid_: Red-green-refactor (TDD, test-driven development, is the same idea)

### Planning artefacts

**Interview**:
The structured question-and-answer round, down a decision tree, that `/bio-scope` and `bio-interview` run with you; facts are looked up rather than asked.
_Avoid_: Grill, grilling

**Decision record**:
A short file in `docs/decisions/` saying what was decided and why, written when a choice is hard to reverse, surprising without context, or the result of a real trade-off.
_Avoid_: ADR, architecture decision record

**Scoping note**:
The file `/bio-scope` writes in `docs/scoping/` recording the chosen workflow, prior art, facts, risks and open questions; it precedes the spec.

**Spec**:
The GitHub issue holding a piece of work's scientific and engineering requirements.
_Avoid_: PRD, requirements doc

**Ticket**:
One thin end-to-end piece of a spec, as a GitHub issue that says which other tickets must finish first.
_Avoid_: Task, story, vertical slice

**Thin end-to-end first version**:
The smallest version that runs from input to output on a test file in under 60 s, built before any step is deepened.
_Avoid_: Tracer bullet

**Lab log**:
The `analysis/LOG.md` file in which each analysis step is written down before it runs, with its hypothesis and what would refute it.
_Avoid_: Notebook, journal

**Data contract**:
A written specification of the tidy input table behind one figure: columns, units, filters and n per group.

### Data handling

**Data policy**:
The per-repo setting, restricted unless set to open, that governs what data may enter the agent's context, test files, issues and commits.
_Avoid_: Privacy mode, data mode

**Restricted**:
Data policy under which agents read headers and aggregates only, never records or sample identifiers; it covers data that is not public or not cleared for the agent, whatever the species.

**Open**:
Data policy for repos whose data is all public or cleared for the agent by its owner or custodian, under which agents may read records.

### Project language for user repos

**Starter terms**:
The overloaded bioinformatics words (sample, library, read, depth, coverage and so on) that `/bio-setup` writes into every user repo's glossary; their definitions live in `skills/bio-setup/references/GLOSSARY.seed.md`, not here.
