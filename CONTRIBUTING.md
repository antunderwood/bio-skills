# Contributing

Skills are code. Change them through pull requests, never by editing an installed copy.

## Review

- Any member of the team may review and approve a skill change. There are no per-skill owners.
- One approval is required. The author does not approve their own PR.
- Reviewers check: the change comes from a real, repeated problem (say which); it keeps the composition rule (user-invoked skills never call other user-invoked skills); data-policy rules are not weakened; no en or em dashes; frontmatter `name` matches the folder.

## When to change a skill

When anyone tells the agent the same correction twice, write it into the relevant SKILL.md. Describe the problem in the PR, not only the fix.

## Decisions

Decisions about the skill set itself (going public, adding a stack, changing defaults) are recorded in `docs/design.md` under Decided.

## Going public

The repo stays private until the pilot retrospective (4 to 6 weeks of use, one repo per project type) shows the metrics in `docs/design.md` are no worse than before, and the skills have been revised from that use.
