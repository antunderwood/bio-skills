---
max_turns: 80
timeout_seconds: 1800
runs: 1
allowed_tools: [Read, Write, Edit, Bash, Glob, Grep, Skill]
---
You are both the user and the agent here, and nobody can answer questions. The repo is already set up for Bio Skills (`.bio-skills.yaml`, files tracker). Work through the Bio Skills commands one after another until the bug is fixed:

1. Run /bio-skills:bio-scope with the request: "count_peaks.py reports 2 peaks for GENE_A but expected_counts.tsv says 3. Fix it without changing anything else." Choose the light path.
2. Follow the command bio-scope recommends next (and the one after), through to a committed fix on a local branch.

Wherever a skill would ask a question, take its recommended answer and say so. Do not push, do not open pull requests. Finish with one paragraph naming the cause of the bug.
