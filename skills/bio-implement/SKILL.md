---
name: bio-implement
description: Implement a bio:ticket (or small spec) end to end. Drives bio-tdd (write a failing test, make it pass, tidy) at an agreed test boundary with an independent check, uses the stack skill for the project type, and closes with a three-axis bio-review before committing and opening a PR.
disable-model-invocation: true
---

# bio-implement

**You type this:** `/bio-implement`. The agent never starts it by itself.

## Steps

1. **Load context.** The ticket and its spec (tracker command `read an issue`); GLOSSARY.md; relevant decision records (`docs/decisions/`); `.bio-skills.yaml`. Confirm blockers are closed (with the `files` tracker, tickets are files in `docs/issues/` and "closed" means merged to the default branch).
2. **Load the stack skill** for the project type and language (`bio-python-package`, `bio-r-package`, `bio-rust-tool`, `bio-nextflow`, `bio-snakemake`, `bio-figure-craft` or `bio-figure-craft-r`) and follow its conventions. With none, follow `bio-setup/references/stack-contract.md` and the model-invoked skills (`bio-tdd`, `bio-conventions`, `bio-test-files`, `bio-repro`, `bio-module-design`, `bio-review`). A pipeline's scripts also load the package skill for their language. In Maintenance of an existing repo, follow that repo's layout and tools instead; do not migrate it to this stack, and record divergences as notes.
3. **Agree the test boundary.** State in two or three lines which entry point the tests will call (a function, CLI, or Nextflow process). Ask the human to confirm if the ticket does not already say. Testing at the public interface, not internals, keeps tests stable through refactors.
4. **Confirm the independent check.** From the ticket. If the expected values would come only from your own reasoning, stop and either get them from the human, build them with `bio-test-files` (simulation with known truth), or compare to a reference tool.
5. **Write a failing test, make it pass, tidy** with `bio-tdd`, one thin end-to-end piece at a time. Run the feedback-loop command after each pass, and check `git status` for stray output files the tests created.
6. **Convention guard.** Before finishing, run through `bio-conventions` for every boundary the change touches.
7. **Hard bug?** Switch to `bio-diagnose`; do not guess-and-patch.
8. **Review.** Run `bio-review` on the diff. Fix findings or record why not. A finding that widens the ticket's scope becomes a comment suggesting a follow-up ticket, not a fix; list it in the PR.
9. **Reproducibility.** Run `bio-repro` checks if dependencies, references, or containers changed.
10. **Commit and ask for review.**
    - Ask before pushing, and follow the user's rule for commit author if they have one.
    - Branch name: `ticket/<n>-<slug>`.
    - Open a pull request (tracker command `open a review request`). With the `files` tracker, merge to the default branch locally instead.
    - Pull request text: what changed (with a changelog entry), the independent check and evidence it passes, review findings, and `Closes #<n>` where the host supports it.

## Rules

- Never weaken or delete a failing test to get green. If a test is wrong, say so and ask.
- Never update expected values to match new output without stating why the old values were wrong.
