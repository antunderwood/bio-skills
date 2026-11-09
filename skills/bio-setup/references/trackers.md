# Tracker verbs

`tracker.kind` in `.bio-skills.yaml` (`github`, `gitlab` or `files`) decides how the spine skills (`bio-spec`, `bio-tickets`, `bio-implement`, `bio-router`, `bio-handoff`) reach the tracker. Skills name the verb; this file gives the command. Label names come from `tracker.labels` (the defaults are `bio:spec`, `bio:ticket`, `bio:decision`, `bio:needs-human`, `bio:ready-for-agent` and `bio:science-review`). An older `github:` block is read as `tracker` with `kind: github`, and `github: none` as `kind: files`.

Status: `github` and `files` were exercised in smoke tests. The `gitlab` column was run on 10 Nov 2026 against a private throwaway project on gitlab.com (free tier) with `glab` 1.101.0: labels, issue creation, read, list by label, comment, label add and remove, close, and a merge request with `Closes #<n>` (which closed the issue on merge) all worked, with `-R <project>` from a folder that has no remote. Not verified: GitLab on a self-managed host, other tiers, and Jira.

| Verb | `github` (`gh`) | `gitlab` (`glab`) | `files` |
| --- | --- | --- | --- |
| Create labels | `gh label create "<name>"` (skip existing) | `glab label create --name "<name>"` | none; labels are a `Labels:` header line |
| Create an issue | `gh issue create --title "<t>" --body-file <file> --label "<l>"` | `glab issue create --title "<t>" --description "$(cat <file>)" --label "<l>" --no-editor` | write `docs/spec.md` or `docs/issues/NN-slug.md` |
| Read an issue | `gh issue view <n> --comments` | `glab issue view <n> --comments` | read the file |
| List by label | `gh issue list --label "<l>" --state open` | `glab issue list --label "<l>"` | list the files whose `Labels:` line has it |
| Comment | `gh issue comment <n> --body "<t>"` | `glab issue note <n> --message "<t>"` | append to the file |
| Add or remove a label | `gh issue edit <n> --add-label "<l>"` or `--remove-label "<l>"` | `glab issue update <n> --label "<l>"` or `--unlabel "<l>"` | edit the `Labels:` line |
| Link parent and blockers | first lines of the body: `Part of: #<spec>` and `Blocked by: #<n>`; optionally GitHub's native dependencies | the same text lines; the native `--linked-issues <n> --link-type is_blocked_by` needs a paid tier (on the free tier it fails with `403 Blocked issues not available for current license` after the issue has already been created, so do not retry the create; the text lines are enough) | header lines `Part of:` and `Blocked by:` |
| Close | `gh issue close <n>` | `glab issue close <n>` | "closed" means merged to the default branch |
| Open a review request | `gh pr create --title "<t>" --body-file <file> --base <default>` | `glab mr create --title "<t>" --description "$(cat <file>)" --target-branch <default> --no-editor --yes` | no review request: merge locally and say so |

## Rules for every tracker

- Ask before running any verb that writes to a shared tracker (creating labels, issues, comments or review requests).
- Under `restricted` policy never put data records or sample identifiers in an issue, comment or review request, whichever tracker is used.
- Close keywords differ: `Closes #<n>` in the description works on both GitHub and GitLab; with `files`, skip it.
- A ticket without an open blocker gets the `ready_for_agent` label. Resolve blockers through the `Blocked by:` lines when the tracker has no native link.
- No remote yet is not the same as `kind: files`. If `tracker.kind` is `github` or `gitlab` and `tracker.project` is set, keep the declared kind and add the project to every verb (`gh ... --repo <project>`, `glab ... -R <project>`), or offer to add the remote. Use `files` only when the yaml says so or no project is recorded.
- Creation order: create the spec first, read the new issue number from the command's output (the URL printed by `gh issue create` and `glab issue create` ends in it), then create each ticket with its `Part of:` and `Blocked by:` lines; when a ticket needs a blocker created later, edit its body afterwards.
- Several labels: pass a comma-separated list (`glab --label a,b`) or repeat the flag (`gh --label a --label b`).
- `glab` prints the new issue's URL ending in `/-/work_items/<n>` on current GitLab (older hosts print `/-/issues/<n>`): take the number from the end of the URL. To fix a body afterwards use `glab issue update <n> --description "..."`.
- A tracker that is not listed (Jira, Linear, another host): ask the user once for the equivalent command for each verb, or use the company's connector, record them under `tracker.commands` in the yaml, and mark the result untested.
