---
name: bio-router
description: Not sure which bio-* skill to use? Describe the situation and this recommends the next user-invoked skill and why. Good starting point for new users.
disable-model-invocation: true
---

# bio-router

Run this skill only when the user asks for it by name.

Recommend the next skill. Do not run it; tell the user which skill to invoke (a slash command in Claude Code) and why, in two or three lines.

## Decision table

| Situation | Next skill |
| --- | --- |
| Repo has no `.bio-skills.yaml` | `/bio-setup` |
| New idea, feature, analysis, or bug of real size; nothing written down yet; or unsure which workflow fits | `/bio-grill` (it classifies the task and sweeps for unknowns) |
| Grilling done in this conversation; need it on the tracker | `/bio-spec` |
| A spec issue exists; needs breaking into work | `/bio-tickets` |
| A ticket labelled `bio:ready-for-agent` | `/bio-implement` |
| Open question about data; not sure what the answer looks like | `/bio-explore` |
| A static, client-side web app for biological data (results explorer or public calculator) | `/bio-grill` (it classifies the task as the Web app workflow) |
| Reproduce a paper's numbers from its public data | `/bio-grill`, then `/bio-explore` (reproduction mode) |
| Change existing code (fix, refactor, extension) and outputs must stay trustworthy | `/bio-grill`; it routes to `/bio-spec` and `/bio-tickets` with a characterisation harness first |
| An exploratory result needs to become reliable code or a pipeline step | `/bio-formalise` |
| Need a figure for a paper, talk or report | `/bio-figure` |
| Context window filling up, or stopping for the day | `/bio-handoff` |
| Small, obvious fix (typo, one-line change) | No skill. Just ask, then run the tests. |

## How to answer

1. Check repo state: `.bio-skills.yaml`, scoping notes in `docs/scoping/`, open issues carrying the `tracker.labels` (verb `list by label`, for example the spec label), recent ADRs, `analysis/LOG.md`.
2. Pick one skill. If two are plausible, name the first and say when to use the second.
3. If the user describes a hard bug, point out that `bio-diagnose` will be used automatically inside `/bio-implement`, or they can ask for it directly.
