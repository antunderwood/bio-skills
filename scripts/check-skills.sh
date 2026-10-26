#!/usr/bin/env bash
# Checks the rules CONTRIBUTING.md asks reviewers to check by hand.
set -u
fail=0
for d in skills/*/; do
  n=$(basename "$d"); f="$d/SKILL.md"
  [ "$(sed -n 's/^name: //p' "$f" | head -1)" = "$n" ] || { echo "name does not match folder: $n"; fail=1; }
  grep -q '^description: ' "$f" || { echo "missing description: $n"; fail=1; }
done
if grep -rnI -e '—' -e '–' --exclude-dir=.git --exclude=check-skills.sh . ; then echo "em or en dash found"; fail=1; fi
if grep -rnI -e 'CONTEXT\.md' -e 'bio-promote' --exclude-dir=.git --exclude=check-skills.sh . ; then echo "stale name found"; fail=1; fi
exit $fail
