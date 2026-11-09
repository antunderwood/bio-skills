---
name: bio-grilling
description: Interview primitive used by bio-grill, bio-setup, bio-explore and bio-figure. Interviews the human in rounds down a decision tree until shared understanding, looking facts up instead of asking. Use whenever a decision belongs to the human.
---

# bio-grilling

Adapted from Matt Pocock's `grilling`.

## Method

1. **Map the decision tree** silently first: list the decisions needed, and which depend on which. Resolve parents before children.
2. **Look facts up, never ask for them.** If the answer is in the environment (file headers, lockfiles, configs, existing ADRs, GLOSSARY.md, code, issue history), read it and state what you found. Respect `bio-data-policy` when reading data.
3. **Ask in rounds.** Each round is every decision whose parents are already settled (the frontier), asked together; a question that depends on another open one waits for a later round. Use the agent's built-in question tool where one exists, not prose questions.
4. **Every question carries your recommended answer**, listed first, and one line on why, plus the main alternative. The human can accept it outright.
5. **Separate facts from decisions.** Facts you look up. Decisions (scientific or engineering choices, scope, priorities) belong to the human: put each one to them and wait.
6. **Challenge against GLOSSARY.md.** If the human uses a term that conflicts with its definition, say so at once ("the glossary defines coverage as X, you seem to mean depth"). If a word is vague or overloaded (sample, read, coverage, position, significant), stop and propose one precise canonical term, with the words to avoid.
7. **Stress-test with scenarios.** When a relationship between concepts is discussed, invent a concrete edge case that probes the boundary (a read pair spanning two genes, a sample split across two batches, a minus-strand gene at a contig end) and make the human say what happens.
8. **Cross-check the code.** When the human states how something works, check whether the code, config or data agrees, and surface any contradiction before continuing.
9. **Update GLOSSARY.md inline.** Write each resolved term the moment it settles, not at the end: one or two sentences saying what it is, an `Avoid` list, and no implementation detail. It is a glossary, not a spec or scratch pad.
10. **Record decisions as you go.** Each scientific or hard-to-reverse decision becomes an ADR draft in `docs/adr/` (status `proposed`), using the repo's template. This is deliberately broader than Pocock's three-part test (hard to reverse, surprising, a real trade-off), because here ADRs double as the methods section. Engineering decisions that pass none of the three are not ADRs. The human accepts an ADR (status `accepted`) when the work it supports is approved.
11. **Stop condition.** Do not act until the human confirms shared understanding. Summarise the decisions in five to ten lines and ask for confirmation.

## Question style

- Short, concrete, answerable. Bad: "How should we handle edge cases?" Good: "Reads with MAPQ 0: drop them (recommended, they are multi-mappers and inflate counts) or keep and flag?"
- When the human does not know, offer to write a short questionnaire (Markdown file or a tracker issue with the `bio:needs-human` label) for the person who does, and park the branch.
- Do not grill on things that are cheap to change later. Note them as defaults instead.
