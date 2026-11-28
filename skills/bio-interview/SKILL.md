---
name: bio-interview
description: The interview method used by bio-scope, bio-setup, bio-explore and bio-figure. Asks the human questions in rounds, settling dependent decisions in order, until you both agree, and looks facts up instead of asking. Use whenever a decision belongs to the human.
---

# bio-interview (the interview method)

**The agent applies this when relevant. You do not type it.**

Adapted from Matt Pocock's `grilling`.

## Method

1. **List the decisions silently first**, and which depend on which. Settle the ones others depend on before those that depend on them.
2. **Look facts up, never ask for them.** If the answer is in the environment (file headers, lock files, configs, existing decision records, GLOSSARY.md, code, issue history), read it, state what you found, and check it against anything the human says. Respect `bio-data-policy` when reading data. Decisions (scientific or engineering choices, scope, priorities) belong to the human: put each one to them and wait.
3. **Ask in rounds.** Each round is every decision whose dependencies are already settled, asked together; a question that depends on another open one waits for a later round. Use the agent's built-in question tool where one exists, not prose questions.
4. **Every question carries your recommended answer**, listed first and marked "(Recommended)", with one line on why, plus the main alternative. The human can accept it outright. Never recommend an option that breaks another skill's rule (for example skipping the failing test that `bio-tdd` requires).
5. **Challenge against GLOSSARY.md** (the project's list of agreed terms). If the human uses a term that conflicts with its definition, say so at once ("the glossary defines coverage as X, you seem to mean depth"). If a word is vague or overloaded (sample, read, coverage, position, significant), stop and propose one precise canonical term, with the words to avoid.
6. **Stress-test with scenarios.** When a relationship between concepts is discussed, invent a concrete edge case that probes the boundary (a read pair spanning two genes, a sample split across two batches, a minus-strand gene at a contig end) and make the human say what happens.
7. **Update GLOSSARY.md inline.** Write each resolved term the moment it settles, not at the end: one or two sentences saying what it is, an `Avoid` list, and no implementation detail. It is a glossary, not a spec or scratch pad.
8. **Record decisions as you go.** Each scientific or hard-to-reverse decision becomes a draft decision record in `docs/decisions/` (status `proposed`), using the repo's template, because here decision records double as the methods section. Engineering decisions that are easy to reverse (CI, conventions, test tiers, provenance extras, file layout, tool versions) never get one: put them in one line of the spec. Only decisions that change a scientific result get a record, and a small piece of work should need about one to three. If you are about to write more than five, you have widened the scope: stop and re-check the smallest version. The human accepts a decision record (status `accepted`) when the work it supports is approved.
9. **Stop condition.** Do not act until the human confirms shared understanding. Summarise the decisions in five to ten lines and ask for confirmation.

## Thorough mode

When the user types `/bio-scope thorough` (or asks to be grilled), drop the budget and follow the original grilling method: ask the whole frontier each round, ask cheap-to-change choices too instead of defaulting them, dispatch sub-agents for facts without blocking the other questions, and stop only when the frontier is empty and nothing is silently assumed. Thorough mode always uses the full path, never light.

## Question style

- **Never settle a results-changing decision yourself.** Thresholds, filters, tolerances, normalisation, what counts as a match, and anything else that changes a number in the output belong to the human. Ask each as a chip with your recommendation first, even when working alone or in one pass. Record who decided in the decision record; "agent" is never the decider of a scientific choice.
- **Never ask in prose.** Do not write "Q1: ... Q2: ..." or "I recommend settling Q1 and Q2 first" and move on. Every question that needs the human goes through the question tool as a selectable chip, with an "Ignore, not needed" option where that is a real choice. A question you recommend settling is a question you ask now.
- **End every command with one clear next action.** Finish with a line starting "Next:" that names exactly one thing the user should do or type, and put any decision or missing prerequisite that blocks it (a needs-human ticket, a tool that is not installed) to the user as a chip in the same turn, not as "I can walk you through it if you like". Do not close with a list of gaps and no action.
- **Format, every question, no exceptions:** the recommended option is the first option and its label ends with "(Recommended)".
- Short, concrete, answerable. Bad: "How should we handle edge cases?" Good: "Reads with MAPQ 0: drop them (recommended, they are multi-mappers and inflate counts) or keep and flag?"
- When the human does not know, offer to write a short questionnaire (Markdown file or a tracker issue with the `bio:needs-human` label) for the person who does, and park the branch.
- Do not interview on things that are cheap to change later (interface shape, output layout, supported versions, file locations, test boundary). State them as defaults in the confirmation summary, where the human can correct them in one reply.
- **Default budget:** about ten questions per command, spent on the choices below, with the rest stated as defaults. The budget never applies to scientific or hard-to-reverse decisions (anything that changes a number in the output, what counts as a match, the data policy, whether to build this at all): ask every one, however many there are. It only limits questions about cheap-to-change choices.
- Do not ask about things the skills already require: a test that fails before a code change and passes after it ("change nothing else" limits the code, never that test), an independent check of expected values (`bio-tdd`), and the data policy. State them as facts; ask only when there is a real choice of how.
