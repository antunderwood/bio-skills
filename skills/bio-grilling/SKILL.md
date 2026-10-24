---
name: bio-grilling
description: Interview primitive used by bio-grill, bio-setup, bio-explore and bio-figure. Interviews the human one question at a time down a decision tree until shared understanding, looking facts up instead of asking. Use whenever a decision belongs to the human.
---

# bio-grilling

Adapted from Matt Pocock's `grilling`.

## Method

1. **Map the decision tree** silently first: list the decisions needed, and which depend on which. Resolve parents before children.
2. **Look facts up, never ask for them.** If the answer is in the environment (file headers, lockfiles, configs, existing ADRs, CONTEXT.md, code, issue history), read it and state what you found. Respect `bio-data-policy` when reading data.
3. **Ask one question at a time.** Multiple questions at once produce sloppy answers.
4. **Every question carries your recommended answer** and one line on why, plus the main alternative. The human can accept with "yes".
5. **Separate facts from decisions.** Facts you look up. Decisions (scientific or engineering choices, scope, priorities) belong to the human: put each one to them and wait.
6. **Use CONTEXT.md vocabulary.** If a word is ambiguous (sample, read, coverage, position, significant), stop and pin its meaning before continuing; record it in CONTEXT.md.
7. **Record as you go.** Each scientific or hard-to-reverse decision becomes an ADR draft in `docs/adr/` (status `proposed`), using the repo's template.
8. **Stop condition.** Do not act until the human confirms shared understanding. Summarise the decisions in five to ten lines and ask for confirmation.

## Question style

- Short, concrete, answerable. Bad: "How should we handle edge cases?" Good: "Reads with MAPQ 0: drop them (recommended, they are multi-mappers and inflate counts) or keep and flag?"
- When the human does not know, offer to write a short questionnaire (Markdown file or GitHub issue labelled `bio:needs-human`) for the person who does, and park the branch.
- Do not grill on things that are cheap to change later. Note them as defaults instead.
