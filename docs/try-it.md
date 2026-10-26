# Try Bio Skills on one real task (about 45 minutes)

Every test so far was simulated: an agent played the user. This page is for a person to try one kind of work with a real question tool and report what happened.

## Before you start

1. Install: `claude plugin install bio-skills --marketplace antunderwood/bio-skills` (skills are then namespaced, for example `/bio-skills:bio-grill`), or symlink `skills/*` into `~/.claude/skills/` for the short names.
2. Use a scratch git repo with no remote. Do not use data you cannot share.
3. Note the time you start, and keep a tally of every question the agent asks you.

## Pick one kind, and use a task you actually care about

| Kind | Suggested small task |
| --- | --- |
| Analysis then figure | Differential expression on the Bioconductor `pasilla` data, then one figure |
| Maintenance | A real bug in a small repo you know (check it still reproduces first) |
| Pipeline | A Nextflow pipeline on the nf-core `sarscov2` test data, per-sample mapped counts |
| Package | A small CLI that scores a query VCF against a public truth set slice |
| Rust tool | Port one counter of a tool you know to Rust, differential-tested against the original |
| Reproduction | Reproduce one table of a paper with open data and a method you know |

Start with `/bio-grill` (not `/bio-setup`) and describe the task in your own words. Accept the light path if it is offered and you think it fits.

## While you work, write down

- Each question you were asked that you did not need to answer, or that was asked twice.
- Each time you had to correct the agent, and what you told it (this is the most useful signal).
- Anything the skills made you do that you would normally skip, and anything you would normally do that they did not mention.
- Whether the agent ever put restricted-looking data, sample IDs or records into its output.

## When you finish

Answer these in a few lines each:

1. Task, kind of work, and whether you took the light path.
2. Total time, and your estimate of how long you would have taken without the skills.
3. Number of questions you answered.
4. Did it catch anything you might have missed (a bug, a confound, a convention error)?
5. What was overhead you would cut?
6. Would you use it again for this kind of task? Why or why not?

Send the answers to the maintainer, with the scoping note, lab log or ADRs the run produced if you are happy to share them.
