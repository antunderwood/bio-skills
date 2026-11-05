# Announcement draft (v0.1)

Not yet published. The repo is private; it must be made public first.

## Post

**Bio Skills v0.1: agent skills for reproducible bioinformatics, and I would like your feedback**

Bio Skills is a set of 28 agent skills (for Claude Code and other agents) that put a software-engineering process around bioinformatics work. It is adapted from Matt Pocock's `mattpocock/skills`, and it is a process layer, not a knowledge library: it does not teach an agent how to run DESeq2 or call variants. It governs how work is scoped, tested against an independent oracle, recorded and reproduced.

**What it does**
- `/bio-grill` sorts a task into one of eight kinds of work (package, Rust tool, pipeline, analysis, figures, maintenance, reproduction, web app), checks the request's premise and prior art, and writes a scoping note. Small, public, low-stakes tasks can take a light path.
- Tests need an independent oracle: a hand-computed fixture, a simulation with known truth, a community truth set, a differential test against an established tool, or an invariant. Characterisation tests alone never count as "done".
- A restricted-by-default data policy stops controlled-access records entering the model's context.
- Analyses keep a lab log with counted comparisons. Reproductions pre-register their targets and report differences as findings.

**Install**

```
claude plugin install bio-skills --marketplace antunderwood/bio-skills
npx skills@latest add antunderwood/bio-skills -a <agent>
```

**What has been tested, and what has not**
- Seven of the eight kinds (all but web app) were run end to end by AI agents in scratch repos, on public data: pyfaidx (maintenance), pasilla (analysis and figures), Himes 2014 airway counts (reproduction), a GIAB chr20 slice (package), the nf-core sarscov2 test data (pipeline), and a samtools flagstat port (Rust). Those runs found real problems in the skills, which were fixed over three rounds. The web app kind has had only a mechanical check of its scaffold (the egress test passes clean and fails with a third-party request added), not an agent run.
- Every run was simulated: an agent played the user and took each skill's recommended answer. No person has used it yet.
- R, Singularity, `-resume` after a failure, and the later tickets of each build kind were not tested.
- There is no evidence yet that it improves results. In the runs, the verification steps (pinned oracles, mutation checks, independent review) caught real bugs, while the ceremony cost roughly 5 to 8 times a direct build and was often not worth it.
- The data policy is instructions only, not technically enforced.

**What I would like from you**
1. Try one kind of work on a real task and tell me where it was too heavy or too light.
2. Tell me which standard bioinformatics tasks it fits badly (machine learning, services, clinical validation and HPC operation are deliberately out of scope).
3. Say whether the oracle hierarchy and the light path are the right way to cut the overhead.

Issues and pull requests are welcome. Licence: MIT.

## Before posting

- Make the repo public (it is private now) and check that install commands work for someone without access to your account.
- Decide on `bio-release` (licence, citation, semver), which public users will expect.
- Have one other person run a kind with a real question tool.
- Check the claims above against `docs/smoke-test.md` and `docs/review.md` once more.
