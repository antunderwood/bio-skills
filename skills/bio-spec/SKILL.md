---
name: bio-spec
description: Turn the current conversation (usually after /bio-grill) into a spec published to the tracker, including a Scientific Contract section. No re-interview; synthesise what was agreed. Adapted from Pocock's to-spec.
disable-model-invocation: true
---

# bio-spec

Run this skill only when the user asks for it by name.

Synthesise, do not re-grill. Read the scoping note from `/bio-grill` in `docs/scoping/` first: its risks feed the spec, and its blocking open questions become `bio:needs-human` tickets. If something essential is missing, ask at most three questions, together in one round and mark the rest as open questions.

## Spec structure

Write the issue body with exactly these sections:

1. **Problem.** One paragraph in GLOSSARY.md vocabulary.
2. **Outcome.** What exists when this is done; who uses it.
3. **Scientific contract.**
   - Inputs: formats, the reference if any (genome assembly and annotation, or database release; exact versions), coordinate convention, expected sizes.
   - Outputs: format and fields, coordinate convention, units.
   - Invariants that must always hold (e.g. read counts conserved through filtering: kept + discarded = input). State each as a testable predicate and check it against the oracle.
   - Scoring or matching rules and metric definitions (for a benchmarking tool: what counts as TP, FP and FN, and the denominators).
   - Oracle: how correctness is established (hand fixture, simulation, truth set, reference tool + version + tolerance).
   - Assumptions and their ADR numbers.
4. **Engineering contract.** Public interfaces (function signatures, CLI, Nextflow params), performance target, platforms.
5. **Feedback loop.** The tiny end-to-end fixture and the single command that runs it in under `feedback_loop.max_seconds`.
6. **Out of scope.**
7. **Open questions.** Each with an owner, labelled `bio:needs-human` if blocking.
8. **Data policy note.** Which policy applies and anything it rules out.

**Maintenance variant.** In place of section 3, write: current behaviour (with evidence from running it), wanted behaviour, explicitly unchanged behaviour, and intentional output changes (each with an ADR). Keep the oracle and invariants.

**Files tracker.** If `tracker.kind` is `files`, write the spec to `docs/spec.md` instead of an issue, commit on the default branch (no spec branch), and skip the tracker verbs.

## Publish

1. Show the draft in chat and ask for approval (publishing changes the remote tracker).
2. Create the spec issue (tracker verb `create an issue`, `references/trackers.md`) titled "Spec: <outcome>" with the `bio:spec` label.
3. If scientific decisions need sign-off, add the `bio:science-review` label. Do not mention or assign anyone unless the user asks.
4. Link the ADRs and GLOSSARY.md changes. Commit those files on a branch named `spec/<short-name>` and land it through a review request (tracker verb `open a review request`), or merge it locally with the `files` tracker. With a `github` or `gitlab` kind but no remote yet, merge it locally, print the review-request command with the project path, and say that it needs a pushed branch.
5. Suggest `/bio-tickets` next.

## Rules

- Never paste data records or sample identifiers into the issue under `restricted` policy.
- Prefer precise numbers with units over adjectives ("under 2 GB RAM on 30x WGS chr20", not "efficient").
