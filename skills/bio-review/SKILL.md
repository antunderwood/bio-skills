---
name: bio-review
description: Three-axis review of a diff for bioinformatics code: engineering quality, faithfulness to the spec, and scientific validity. Runs each axis as an independent sub-agent so reviews do not contaminate each other. Use before committing or merging any non-trivial change.
---

# bio-review

Pocock's `code-review` reviews coding standards and faithfulness to the spec in parallel sub-agents. Bioinformatics adds a third axis, because code can match the spec and pass review while computing the wrong science.

## Run

1. Gather: the diff (`git diff <base>...HEAD`, where the base is the default branch or, after local merges, the recorded commit), the ticket and spec issues, linked ADRs, GLOSSARY.md, test output.
2. Launch three sub-agents **in parallel** (give each the absolute path of the repo under review and tell them to use `git -C <path>`; worktree isolation anchors on the session's own repo and can leave reviewers with nothing to read), each with only the material it needs and the checklist in `references/checklists.md`. Include the before-and-after test evidence (the red run, then green), and tell reviewers to run tests only with the repo's own test command, overriding any option that widens its scope (for example pytest `addopts`), and to check `git status` afterwards. Reviewers may run only fast unit tests (or none), and no commands that delete files; slow or networked suites such as nf-test are run by the implementer, who passes the evidence. They must not see each other's findings. If the agent cannot run sub-agents, run the three axes one after another in fresh contexts, writing each finding list to a file before starting the next, so the axes still do not contaminate each other.
   - **Engineering:** readability, module depth (`bio-module-design`), tests at the seam, error handling, performance, smells.
   - **Spec faithfulness:** does the diff do what the ticket and spec say, no more and no less; scientific contract fields honoured; out-of-scope respected.
   - **Scientific validity:** conventions (`bio-conventions` checklist), oracle strength (`bio-tdd` hierarchy), statistical assumptions, edge cases in biology (minus strand, multi-mappers, multi-allelics, sex chromosomes, MT, alt contigs), whether the code does what a methods section would claim. For a web app diff, also the web app items in `references/checklists.md` (coordinates, build, provenance, egress).
3. Merge findings into one list with severity: **blocker** (wrong result possible, data policy breach, failing test, or a deliberate mutation that survives every test), **should fix**, **note**. Each finding names file, line and a concrete fix.
4. If the scientific axis finds a blocker that needs judgement, label the PR or ticket `bio:science-review`, name the repo's `science_reviewer` (and `science_reviewer_backup`, if the user says the primary is away) from `.bio-skills.yaml` in your message to the user (do not tag or notify them yourself), and ask the human; do not decide it yourself.

## Rules

- A reviewer that only praises has failed. Each axis must report at least what it checked.
- A blocker that widens the ticket's scope holds the merge until a follow-up ticket exists and is linked.
- Reviewers do not edit code. The implementer fixes or explains.
- For high-stakes changes (anything feeding a publication or clinical-adjacent output), recommend a human scientific reviewer in addition.
