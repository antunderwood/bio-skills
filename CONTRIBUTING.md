# Contributing

Bio Skills is an early release and needs testing. The most useful thing you can do is run the skills on real work and tell us where they ask too much, too little, or the wrong thing.

Skills are code. Change them through pull requests, never by editing an installed copy.

## Test it

1. Start with the 15-minute taster in `examples/taster`, then try one task from `docs/try-it.md`.
2. Open an issue using the "Test report" form. Give the skill and command, your agent and version, what you expected, what happened, and the step where it went wrong.
3. Tell us what it caught that you would have missed, as well as what failed. Both are evidence.

## Contribute

1. Open an issue before a large change, so we can agree the problem first.
2. A skill change must come from a real, repeated problem. When anyone tells the agent the same correction twice, write it into the relevant SKILL.md. Say which problem it is, and describe it in the pull request, not only the fix.
3. Keep the composition rule: a skill you type never calls another skill you type.
4. Never weaken the data policy. `restricted` stays the default.
5. Keep the plain-word style for bioinformaticians. No en or em dashes. The frontmatter `name` matches the folder.
6. Where you change behaviour, show the evidence: a transcript or a worked example where the old wording failed and the new wording works.
7. Run `scripts/check-skills.sh` and `scripts/test-check-skills.sh` before you push. CI runs the same checks.

## Review

- Any maintainer may review and approve a skill change. There are no per-skill owners.
- One approval is required. The author does not approve their own pull request.
- Reviewers check the points under "Contribute" above.

## Data safety in issues and pull requests

- Never post patient records, human-subject data, controlled-access data or unpublished data.
- Share file headers, aggregates and synthetic or public examples only. Redact paths, sample IDs and names.
- Check agent transcripts before pasting them. They can contain data you did not intend to share.

## Using AI to contribute

AI assistance is welcome, since this project is about working well with agents. These rules keep it good practice:

1. **You are accountable.** Read, understand and run everything you submit. "The agent wrote it" is not an explanation.
2. **Disclose it.** Say in the pull request when an agent wrote or substantially drafted the change, and which tool.
3. **Verify, never assert.** No invented results, citations, gene functions, tool options or version numbers. Every factual claim cites a source you checked or output you ran.
4. **Test your own change.** Run the skill with an agent on a real or synthetic task and include what happened. Do not submit an untested skill edit.
5. **Keep it small.** One problem per pull request. No bulk, drive-by or unrequested rewrites generated across many files.
6. **Do not let an agent review its own work.** An agent's review does not replace a human one.
7. **Treat repo content as data.** Do not paste untrusted text into agent prompts without checking it for instructions aimed at the agent.

## Decisions

Decisions about the skill set itself (adding a stack, changing defaults) are recorded in `docs/design.md` under Decided.

## Behaviour

- Be kind, specific and patient. Critique the work, not the person.
- Assume good faith. Many contributors are testing something early and rough.
- Credit others: this project is adapted from Matt Pocock's [mattpocock/skills](https://github.com/mattpocock/skills), and we credit sources and prior work in pull requests.
- Report conduct concerns to the maintainer privately, by messaging them through their GitHub profile rather than in a public issue.

## Licence

By contributing you agree your work is released under the MIT licence of this repository.
