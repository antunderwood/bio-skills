---
name: bio-review
description: Three-axis review of a diff for bioinformatics code: engineering quality, faithfulness to the spec, and scientific validity. Runs each axis as an independent sub-agent so reviews do not contaminate each other. Use before committing or merging any non-trivial change.
---

# bio-review

**The agent applies this when relevant. You do not type it.**

Review has three axes, run in parallel by separate reviewer agents. The third axis is specific to bioinformatics: code can match the spec and pass review while computing the wrong science.

## Run

1. Gather: the diff (`git diff <base>...HEAD`, where the base is the default branch or, after local merges, the recorded commit), the ticket and spec issues, linked decision records (in `docs/decisions/`), GLOSSARY.md, test output.
2. Launch three reviewer agents **in parallel**, each with only the material it needs and the checklist in `references/checklists.md`, and wait for all three in the same turn: never end a step while a review is still running. Run the engineering and spec reviewers on a cheaper model (`sonnet`); they check against written checklists. The scientific reviewer runs on a strong model different from yours where possible.
   - Give each the absolute path of the repo and tell it to use `git -C <path>` (worktree isolation can leave reviewers with nothing to read).
   - Include the before-and-after test evidence (the failing run, then passing).
   - Reviewers run only fast unit tests (or none), using the repo's own test command with any option that widens its scope overridden (for example pytest `addopts`), and check `git status` afterwards. Slow or networked suites are run by the implementer, who passes the evidence.
   - Use a different model for the scientific axis when one is available: reviewers from one model share its blind spots.
   - Reviewers must not see each other's findings. If the agent cannot run sub-agents, run the three axes one after another in fresh contexts, writing each finding list to a file before starting the next.
   - **Engineering:** readability, module depth (`bio-module-design`), tests at the test boundary, error handling, performance, smells.
   - **Spec faithfulness:** does the diff do what the ticket and spec say, no more and no less; scientific requirements honoured; out-of-scope respected.
   - **Scientific validity:** conventions (`bio-conventions` checklist), strength of the independent check (`bio-tdd` hierarchy), statistical assumptions, the biological edge cases and methods-section test in the checklist. For a web app diff, also the checks in `bio-webapp`.
3. Merge findings into one list with severity: **blocker** (wrong result possible, data policy breach, failing test, or a deliberate mutation that survives every test), **should fix**, **note**. Each finding names file, line and a concrete fix.
4. If the scientific axis finds a blocker that needs judgement, label the PR or ticket `bio:science-review`, name the repo's `science_reviewer` (and `science_reviewer_backup`, if the user says the primary is away) from `.bio-skills.yaml` in your message to the user (do not tag or notify them yourself), and ask the human; do not decide it yourself.

## Rules

- A reviewer that only praises has failed. Each axis must report at least what it checked.
- A blocker that widens the ticket's scope holds the merge until a follow-up ticket exists and is linked.
- Reviewers do not edit code. The implementer fixes or explains.
- For high-stakes changes (anything feeding a publication or clinical-adjacent output), recommend a human scientific reviewer in addition.
- Write for a bioinformatician, not a software engineer: plain words, no jargon such as "oracle" or "fixture" (word list in `bio-tdd`).
