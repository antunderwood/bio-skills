# Full path of bio-scope

Read this after Phase 2 items 0 and 1 when the work is on the full path (not light). Phases continue from `SKILL.md`.

## Phase 2, continued

2. **Data surprises.** Run `bio-inspect-data` on the real inputs (within the data policy). Report anything that contradicts the request or config, including whether a newer release of a named dataset or reference exists: build, contig naming, encodings, sample sheet against files, batch by condition.
3. **Consumers.** Who or what uses the output, and what breaks for them if the format, units or conventions are off? Downstream tools, collaborators, a paper, a clinical-adjacent report?
4. **Cost of being wrong.** If the result is wrong and nobody notices, what happens? This sets how strong the independent check must be and whether a human scientific reviewer is required.
5. **Imagine it failed (pre-mortem).** "It is six months from now and this failed or a result was retracted. What most likely happened?" Ask the user, and offer your own top three from the findings so far.
6. **Hidden stakeholders and constraints.** Data custodian or access agreement terms, ethics, the repo's science reviewer, compute limits, deadlines, journal or funder requirements.
7. **Scale reality.** The real input size today and in a year (samples, GB), and where it will run (local by default).
8. **History.** Similar past work in this repo or group (closed issues, decision records, old scripts) and what went wrong then. If history is unavailable (a shallow clone), run `git fetch --deepen` or record that as a risk.
9. **Make it unnecessary.** Is there a smaller change, a parameter of an existing tool, or a decision not to do this, that meets the need?

Record each finding in the scoping note as one of: **fact** (with source), **risk** (with what would mitigate it), or **open question** (with an owner; blocking ones become `bio:needs-human` when the spec is filed).

## Phase 3: workflow checklist

Interview through the checklist for the chosen workflow, skipping anything already settled by a decision record or found in Phase 2. Ask in rounds as `bio-interview` describes, each question with your recommended answer.

**All workflows**

- Inputs: formats, where they come from, expected size (records, GB), and which data policy applies.
- Reference: assembly, annotation source and release, contig naming. Mismatches between inputs?
- Coordinates: convention at each boundary (input, internal, output).
- Outputs: format, consumers (from Phase 2), and the exact columns or fields.
- **Independent check** (never skipped; the source of expected values, see `bio-tdd`): hand-computed small test input file, simulation, truth set, or established tool, strong enough for the cost of being wrong from Phase 2.
- Scale target: runtime and memory on realistic input (minutes, GB).
- **Size of the ask.** Words in the request such as "small", "quick" or "just" are limits, not style. Write the **smallest version that answers the request** (one or two lines) and a **Not now** list of things you would be tempted to add (extra engines, provenance files, documentation sites, real-data runs, packaging, extra metrics). Both go in the scoping note and are confirmed with the user. Anything not in the request or the smallest version is out of scope unless the user adds it.
- Out of scope: what we will explicitly not do.

**Then the checklist for the chosen workflow:** read only that workflow's entry in `references/workflow-checklists.md` (Package Python, other or R; Rust tool; Pipeline Nextflow, other engine or Snakemake; Analysis; Figures; Web app; Maintenance; Reproduction).

## Phase 4: write down and hand off

1. Write `docs/scoping/YYYY-MM-DD-<slug>.md` from `references/scoping-note.md` (leave it and any decision-record drafts uncommitted for `/bio-spec`, which commits them on the spec branch; with no spec step, commit them on a working branch): the request, the chosen workflow and why, prior art found, facts, risks, open questions with owners, decisions (with decision record numbers).
2. Draft a decision record (`Kind: scientific`, `engineering` or `data-policy`, status `proposed`) for every decision that is scientific or hard to reverse. GLOSSARY.md should already be current, because terms are written inline as they settle (`bio-interview` step 7); check nothing was missed.
3. **Ask every open question that blocks or could change or cancel the project now, before handing off.** Never list them as "Q1, Q2" in prose or recommend settling them later: put each to the user through the question tool (selectable options, one question per chip, up to four per call), recommended answer first, plus an "Ignore, not needed" option where that is a real choice and a "Park: ask the person who knows" option (records it as a `bio:needs-human` item). Write the answers into the scoping note.
4. Summarise in five to ten lines and ask the user to confirm shared understanding.
5. Recommend the next command from the Phase 1 table. Do not run it.
