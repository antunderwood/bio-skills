---
name: bio-implement
description: Implement a bio:ticket (or small spec) end to end. Drives bio-tdd (write a failing test, make it pass, tidy) at an agreed test boundary with an independent check, uses the stack skill for the project type, and closes with a three-axis bio-review before committing and opening a PR.
disable-model-invocation: true
---

# bio-implement

**You type this:** `/bio-implement` (one ticket), or `/bio-implement all ready` (every ticket without open blockers). The agent never starts it by itself.

## Batches

For `all ready` (or several named tickets), work in waves:

1. Take every ticket without open blockers. Check that no two touch the same files (the ticket's files line); if they overlap, move one to the next wave.
2. Start one sub-agent per ticket **in parallel**, each in its own git worktree on branch `ticket/<n>-<slug>`, each running Steps 1 to 7 and 9 below for its ticket. With the `files` tracker, give each its own worktree too. Sub-agents do not commit, push or review.
3. When all return, merge the branches, run the full suite once, then do Steps 8 and 10 once for the whole wave (one `bio-review` on the combined diff, one approval to commit and push). When a ticket needs the human (unsigned expected values, a scientific decision), park it, say so, and carry on with the others.
4. Start the next wave with the tickets those unblocked.

Run a single ticket exactly as the Steps below say.

## Steps

1. **Load context.** The ticket and its spec (tracker command `read an issue`); GLOSSARY.md; relevant decision records (`docs/decisions/`); `.bio-skills.yaml`. Confirm blockers are closed (with the `files` tracker, tickets are files in `docs/issues/` and "closed" means merged to the default branch).
2. **Load the stack skill** for the project type and language (`bio-python-package`, `bio-r-package`, `bio-rust-tool`, `bio-nextflow`, `bio-snakemake`, `bio-figure-craft` or `bio-figure-craft-r`) and follow its conventions. With none, follow `bio-setup/references/stack-contract.md` and the model-invoked skills (`bio-tdd`, `bio-conventions`, `bio-test-files`, `bio-repro`, `bio-module-design`, `bio-review`). A pipeline's scripts also load the package skill for their language. In Maintenance of an existing repo, follow that repo's layout and tools instead; do not migrate it to this stack, and record divergences as notes.
3. **Agree the test boundary.** State in one line which entry point the tests will call (a function, CLI, or Nextflow process). The ticket usually says; then just proceed, and ask only when it does not. Testing at the public interface, not internals, keeps tests stable through refactors.
4. **Confirm the independent check.** Take it from the ticket and proceed without asking. If the expected values would come only from your own reasoning, stop and either get them from the human, build them with `bio-test-files` (simulation with known truth), or compare to a reference tool.
5. **Write a failing test, make it pass, tidy** with `bio-tdd`, one thin end-to-end piece at a time. Run the feedback-loop command after each pass, and check `git status` for stray output files the tests created.
6. **Convention guard.** Before finishing, run through `bio-conventions` for every boundary the change touches.
7. **Hard bug?** Switch to `bio-diagnose`; do not guess-and-patch.
8. **Review.** Run `bio-review` on the diff (for a batch, once on the combined diff of the wave). Fix findings or record why not. A finding that widens the ticket's scope becomes a comment suggesting a follow-up ticket, not a fix; list it in the PR.
9. **Reproducibility.** Run `bio-repro` checks if dependencies, references, or containers changed.
10. **Commit and ask for review.**
    - Ask once before committing and pushing (for a batch, once for the whole wave), and follow the user's rule for commit author if they have one.
    - Branch name: `ticket/<n>-<slug>`.
    - Open a pull request (tracker command `open a review request`). With the `files` tracker, merge to the default branch locally instead.
    - Label tickets whose blockers are now closed `bio:ready-for-agent`, and end with one line, "Next: ..." (the next ticket, or `/bio-implement all ready`).
    - Pull request text: what changed (with a changelog entry), the independent check and evidence it passes, review findings, and `Closes #<n>` where the host supports it.

## Rules

- Do only what the ticket says. No extra features, reports, provenance files, documentation, benchmark or real-data runs, or new dependencies the ticket does not name. Useful extras go in the PR as suggested follow-ups, not in the diff.
- Never weaken or delete a failing test to get green. If a test is wrong, say so and ask.
- Never update expected values to match new output without stating why the old values were wrong.
- Write for a bioinformatician, not a software engineer: plain words, no jargon such as "oracle" or "fixture" (word list in `bio-tdd`).
