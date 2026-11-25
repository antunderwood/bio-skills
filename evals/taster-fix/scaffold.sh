#!/usr/bin/env bash
# Runs in the agent's empty working folder: copy the taster in and commit it.
set -eu
cp "$(dirname "$0")"/../../examples/taster/{genes.gtf,peaks.bed,count_peaks.py,expected_counts.tsv} .
cat > .bio-skills.yaml <<'YAML'
# Written by the eval scaffold in place of /bio-setup (an agent cannot start a user-typed command).
version: 1
project_types: [other]
languages: [python]
data_policy: open                 # synthetic data
data_types: [other]
controlled_access: false
tracker: {kind: files}
reference: none
environment: other
science_reviewer: none
feedback_loop: {max_seconds: 60}
YAML
git init -q && git add . && git -c user.name=eval -c user.email=eval@example.invalid commit -qm start
