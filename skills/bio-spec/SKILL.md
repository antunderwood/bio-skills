---
name: bio-spec
description: Turn the current conversation (usually after /bio-scope) into a spec published to the tracker, including a Scientific Requirements section. No re-interview; synthesise what was agreed. Adapted from Pocock's to-spec.
disable-model-invocation: true
---

# bio-spec

**You type this:** `/bio-spec`. The agent never starts it by itself.

Synthesise, do not interview again. Read the scoping note from `/bio-scope` in `docs/scoping/` first: its risks feed the spec, and its blocking open questions become `bio:needs-human` tickets. If something essential is missing, or an open question blocks the first ticket or could change or cancel the project, ask it now through the question tool (chips, recommended first, with "Ignore, not needed" and "Park: ask the person who knows" where they are real choices). Never finish with "Q1 and Q3 still block /bio-tickets": a blocking question is asked before the spec is published, and only questions the user parks become `bio:needs-human` open questions.

## Spec structure

Write the issue body with exactly these sections:

1. **Problem.** One paragraph in the vocabulary of GLOSSARY.md (the project's term list).
2. **Outcome.** What exists when this is done; who uses it.
3. **Scientific requirements.** Prefer precise numbers with units over adjectives ("under 2 GB RAM on 30x WGS chr20", not "efficient").
   - Inputs: formats, the reference if any (genome assembly and annotation, or database release; exact versions), coordinate convention, expected sizes.
   - Outputs: format and fields, coordinate convention, units.
   - Rules that must always hold (e.g. read counts conserved through filtering: kept + discarded = input). State each as a check that can pass or fail, and test it against the independent check.
   - Scoring or matching rules and metric definitions (for a benchmarking tool: what counts as TP, FP and FN, and the denominators).
   - Independent check: how correctness is established (hand-written small test input file, simulation, truth set, reference tool + version + tolerance).
   - Assumptions and the numbers of their decision records (in `docs/decisions/`).
4. **Engineering requirements.** Public interfaces (function signatures, CLI, Nextflow params), performance target, platforms.
5. **Feedback loop.** The tiny end-to-end test input file and the single command that runs it in under `feedback_loop.max_seconds`.
6. **Out of scope.** Everything on the scoping note's "Not now" list, and anything the request did not ask for. The spec describes the smallest version that answers the request, not the best possible tool: do not add requirements (provenance records, extra reports, documentation, real-data runs, packaging) that the user did not ask for. Offer them as one line under Open questions at most.
7. **Open questions.** Each with an owner, labelled `bio:needs-human` if blocking.
8. **Data policy note.** Which policy applies and anything it rules out. Under `restricted` policy never paste data records or sample identifiers into the issue.

**Maintenance variant.** In place of section 3, write: current behaviour (with evidence from running it), wanted behaviour, explicitly unchanged behaviour, and intentional output changes (each with a decision record). Keep the independent check and the rules that must always hold.

**Files tracker.** If `tracker.kind` is `files`, write the spec to `docs/spec.md` instead of an issue, commit on the default branch (no spec branch), and skip the tracker commands.

## Publish

1. Show the draft in chat and ask for approval once; it covers publishing (which changes the remote tracker) and, with the `files` tracker, committing.
2. Create the spec issue (tracker command `create an issue`, see `bio-setup/references/trackers.md`) titled "Spec: <outcome>" with the `bio:spec` label.
3. If scientific decisions need sign-off, add the `bio:science-review` label. Do not mention or assign anyone unless the user asks.
4. Link the decision records and GLOSSARY.md changes. Commit those files on a branch named `spec/<short-name>` and land it through a review request (tracker command `open a review request`). Edge cases (files tracker, no remote yet) are in `bio-setup/references/trackers.md`.
5. End with one line, "Next: `/bio-tickets`", after asking any blocking question as a chip.
- Write for a bioinformatician, not a software engineer: plain words, no jargon such as "oracle" or "fixture" (word list in `bio-tdd`).
