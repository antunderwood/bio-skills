# Bio Skills

A set of agent skills for building bioinformatics software and analyses, adapted from Matt Pocock's skills. This glossary fixes the vocabulary used in the skills and the design doc.

## Language

### Skills

**User-invoked skill**:
A skill the user triggers by typing its command; it orchestrates a step and may use model-invoked skills but never another user-invoked skill.
_Avoid_: Orchestrator, command

**Model-invoked skill**:
A skill the agent applies by itself when the situation calls for it, and which user-invoked skills call on.
_Avoid_: Discipline

**Stack skill**:
A model-invoked skill holding the conventions for one language or workflow engine (for example Python package, R package, Rust tool, Nextflow, Snakemake), chosen by project type. A language with no stack skill of its own uses the generic stack skill.
_Avoid_: Language skill, toolchain skill

**Stack contract**:
The list of things any stack must provide (layout, a fast feedback loop, test framework, lint and format, lockfile, distribution, CI), used as the generic fallback when a language or engine has no stack skill of its own.
_Avoid_: Generic stack skill

**Tracker**:
Where specs and tickets live: GitHub, GitLab or local files, set once in `.bio-skills.yaml` and reached through a small set of verbs rather than tool-specific commands.
_Avoid_: Remote, issue system

### Work shapes

**Workflow**:
The kind of task a piece of work is classified into by `/bio-grill`, which fixes the skills and checklist it uses; a piece of work may be an ordered pair of workflows.
_Avoid_: Path, entry path, track

**Project type**:
A repo-level setting recorded by `/bio-setup` naming what the repo builds; one repo may list several and hosts tasks of any workflow.
_Avoid_: Repo kind

There are eight workflows: Package, Rust tool (new, or a port from another language), Pipeline (Nextflow, Snakemake or another engine), Analysis, Figures, Maintenance (changing existing code in any stack), Reproduction (re-deriving a published result) and Web app (a static, client-side page for biological data, with no backend).

**Web app**:
A static, client-side page that shows or computes on biological data in the browser, either a results explorer (shipped, precomputed public data) or a public calculator (a small user file processed locally); it has no backend, and user data never leaves the browser, which a network-egress test proves.
_Avoid_: Dashboard, web service

**Spine**:
The shared sequence grill, spec, tickets, implement (with TDD and review) that the Package, Rust tool, Pipeline, Maintenance and Web app workflows follow in full; analysis, reproduction and figures replace its front or run shorter paths.
_Avoid_: Pipeline (reserved for the Pipeline workflow)

### Testing

**Oracle**:
An independent source of expected values, so tests cannot merely confirm the implementer's own misunderstanding. Ranked strongest to weakest: hand-verified fixture, simulation with known truth, community truth set, differential test against an established tool, invariant test, characterisation test.
_Avoid_: Reference values, golden values

**Characterisation test**:
A test that freezes current output to prove "unchanged", never "correct"; the weakest oracle level and never sufficient alone.
_Avoid_: Snapshot test (except for Nextflow plumbing snapshots)

**Fixture**:
A small input used in tests, with recorded provenance: hand-written, simulated with known truth, or a public subsample.
_Avoid_: Test data, sample data

### Planning artefacts

**Scoping note**:
The file `/bio-grill` writes in `docs/scoping/` recording the chosen workflow, prior art, facts, risks and open questions; it precedes the spec.

**Spec**:
The GitHub issue holding a piece of work's scientific and engineering contract.
_Avoid_: PRD, requirements doc

**Ticket**:
One tracer-bullet slice of a spec, as a GitHub issue with blocking edges.
_Avoid_: Task, story

**Tracer bullet**:
The thinnest end-to-end slice that runs on a fixture in under 60 s before any step is deepened.

**Lab log**:
The `analysis/LOG.md` file in which each analysis step is written down before it runs, with its hypothesis and what would refute it.
_Avoid_: Notebook, journal

**Data contract**:
A written specification of the tidy input table behind one figure: columns, units, filters and n per group.

### Data handling

**Data policy**:
The per-repo setting, restricted unless set to open, that governs what data may enter the agent's context, fixtures, issues and commits.
_Avoid_: Privacy mode, data mode

**Restricted**:
Data policy under which agents read headers and aggregates only, never records or sample identifiers; it covers data that is not public or not cleared for the agent, whatever the species.

**Open**:
Data policy for repos whose data is all public or cleared for the agent by its owner or custodian, under which agents may read records.

### Project language for user repos

**Seeded terms**:
The overloaded bioinformatics words (sample, library, read, depth, coverage and so on) that `/bio-setup` writes into every user repo's glossary; their definitions live in `skills/bio-setup/references/GLOSSARY.seed.md`, not here.
