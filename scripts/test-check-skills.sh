#!/usr/bin/env bash
# Tests scripts/check-skills.sh at its one test boundary: the exit status and the FAIL lines.
# Each case copies the repo (without .git and .claude) to a temp directory, applies ONE
# mutation, and asserts the checker exits non-zero with a message naming exactly that item.
# A clean copy must exit 0.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
w="$tmp/work"
problems=0

fresh() {
  rm -rf "$w"
  mkdir "$w"
  tar -C "$root" --exclude=.git --exclude=.claude -cf - . | tar -C "$w" -xf -
}

run() {
  (cd "$w" && scripts/check-skills.sh) > "$tmp/out" 2>&1
  status=$?
}

problem() {
  echo "NOT OK: $1"
  sed 's/^/    /' "$tmp/out"
  problems=$((problems + 1))
}

# expect_fail NAME ERE [N]: non-zero exit, a FAIL line matching ERE, and (if N is given) exactly N FAIL lines.
expect_fail() {
  local name=$1 re=$2 want=${3:-} n
  run
  n=$(grep -c '^FAIL: ' "$tmp/out")
  if [ "$status" -eq 0 ]; then
    problem "$name: exited 0"
  elif ! grep -Eq "^FAIL: $re" "$tmp/out"; then
    problem "$name: no FAIL line matching: $re"
  elif [ -n "$want" ] && [ "$n" -ne "$want" ]; then
    problem "$name: expected $want FAIL line(s), got $n"
  else
    echo "ok: $name"
  fi
}

expect_pass() {
  run
  if [ "$status" -eq 0 ]; then echo "ok: $1"; else problem "$1: exited $status"; fi
}

# drop_line FILE ERE: delete every line matching ERE from FILE.
drop_line() {
  grep -Ev "$2" "$w/$1" > "$w/$1.new"
  mv "$w/$1.new" "$w/$1"
}

# replace_in FILE FROM TO: replace the fixed text FROM by TO on every line of FILE.
replace_in() {
  awk -v from="$2" -v to="$3" '{ i = index($0, from); if (i) $0 = substr($0, 1, i - 1) to substr($0, i + length(from)); print }' "$w/$1" > "$w/$1.new"
  mv "$w/$1.new" "$w/$1"
}

em=$(printf '\342\200\224')
en=$(printf '\342\200\223')

fresh
expect_pass "clean tree"

fresh
yes word | head -2000 >> "$w/skills/bio-handoff/SKILL.md"
expect_fail "a SKILL.md body goes over the word budget" \
  "skills/bio-handoff/SKILL.md: [0-9]+ words, over the 1600 word budget" 1

fresh
drop_line skills/bio-interview/SKILL.md '^[*][*]The agent applies this'
expect_fail "a skill loses its typed-or-agent marker" \
  "skills/bio-interview/SKILL.md: the line under the title must say" 1

fresh
printf 'gene_id\tn_peaks\nGENE_A\t2\nGENE_B\t2\nGENE_C\t1\n' > "$w/examples/taster/expected_counts.tsv"
expect_fail "the taster's expected answer is wrong" \
  "examples/taster/expected_counts.tsv: does not match an independent count" 1

fresh
drop_line skills/bio-webapp/SKILL.md '^## Coordinates and drawing$'
expect_fail "bio-webapp loses its Coordinates and drawing heading" \
  "skills/bio-webapp/SKILL.md: missing heading '## Coordinates and drawing'" 1

fresh
drop_line skills/bio-scope/SKILL.md '^\| .* \| Web app \| '
expect_fail "bio-scope workflow table loses the Web app row" \
  "skills/bio-scope/SKILL.md: missing table row: Web app in the workflow table" 1

fresh
printf 'There are seven workflows.\n' >> "$w/docs/smoke-test.md"
expect_fail "stale workflow count planted in docs/smoke-test.md" \
  "\./docs/smoke-test\.md:[0-9]+: stale workflow or skill count" 1

fresh
printf 'a %s b\n' "$em" >> "$w/GLOSSARY.md"
expect_fail "em dash planted in GLOSSARY.md" \
  "\./GLOSSARY\.md:[0-9]+: em or en dash" 1

fresh
printf 'a %s b\n' "$en" >> "$w/README.md"
expect_fail "en dash planted in README.md" \
  "\./README\.md:[0-9]+: em or en dash" 1

fresh
printf 'See CONTEXT.md.\n' >> "$w/docs/review.md"
expect_fail "stale name planted in docs/review.md" \
  "\./docs/review\.md:[0-9]+: stale name" 1

fresh
replace_in skills/bio-tdd/SKILL.md 'name: bio-tdd' 'name: bio-tdx'
expect_fail "bio-tdd frontmatter name no longer matches its folder" \
  "skills/bio-tdd/SKILL.md: frontmatter name 'bio-tdx' does not match folder 'bio-tdd'" 1

fresh
drop_line skills/bio-tdd/SKILL.md '^description: '
expect_fail "bio-tdd loses its frontmatter description" \
  "skills/bio-tdd/SKILL.md: frontmatter has no description" 1

fresh
rm -rf "$w/skills/bio-figure-craft-r"
expect_fail "README skill count no longer matches the skill folders" \
  "README.md: does not say '27 skills in all'" 2
expect_fail "design doc skill count no longer matches the skill folders" \
  "docs/design.md: does not say '27 small, composable agent skills'" 2

fresh
drop_line README.md '^\| \*\*Web app\*\* '
expect_fail "README kinds-of-work table loses a row so the derived workflow count changes" \
  "README.md: missing heading '### The seven kinds of work'"

fresh
drop_line skills/bio-router/SKILL.md '^\| .*[Ww]eb app'
expect_fail "bio-router loses its web app row" \
  "skills/bio-router/SKILL.md: missing table row: web app routed to /bio-scope in the decision table" 1

fresh
replace_in docs/smoke-test.md 'Verified on a scratch app (coordinates)' 'Checked'
expect_fail "smoke-test verification notes lose the coordinates run log" \
  "docs/smoke-test.md: section '## Scratch-app verification notes for bio-webapp' lacks 'Verified on a scratch app \(coordinates\)'" 1

fresh
drop_line docs/smoke-test.md '^## Scratch-app verification notes for bio-webapp'
expect_fail "smoke-test loses the dated bio-webapp verification section" \
  "docs/smoke-test.md: missing heading '## Scratch-app verification notes for bio-webapp'" 1

fresh
drop_line skills/bio-webapp/references/deploy.md '^ +- run: npm run verify:dist$'
expect_fail "bio-webapp deploy workflow loses the built-copy provenance step" \
  "skills/bio-webapp/references/deploy.md: missing the built-copy provenance step between the build and the upload" 1

fresh
drop_line skills/bio-webapp/references/deploy.md '^# Deploy$'
expect_fail "bio-webapp deploy reference loses its heading" \
  "skills/bio-webapp/references/deploy.md: missing heading '# Deploy'" 1

fresh
replace_in skills/bio-webapp/references/provenance.md 'Built copy:' 'Dist:'
expect_fail "bio-webapp provenance reference no longer checks the built copy" \
  "skills/bio-webapp/references/provenance.md: does not say 'built copy'" 1

fresh
replace_in skills/bio-webapp/references/provenance.md 'does not prove' 'proves'
expect_fail "bio-webapp provenance reference no longer says what the check does not prove" \
  "skills/bio-webapp/references/provenance.md: does not say 'does not prove'" 1

fresh
rm "$w/skills/bio-webapp/references/provenance.md"
expect_fail "bio-webapp provenance reference file is missing" \
  "skills/bio-webapp/references/provenance.md: file is missing"

fresh
drop_line skills/bio-webapp/SKILL.md '^- .*references/accessibility-theming[.]md'
expect_fail "bio-webapp body loses its pointer to the accessibility reference" \
  "skills/bio-webapp/SKILL.md: missing the pointer to references/accessibility-theming.md" 1

fresh
printf 'Use pnpm instead.\n' >> "$w/skills/bio-webapp/SKILL.md"
expect_fail "dropped pnpm option comes back into the bio-webapp body" \
  "skills/bio-webapp/SKILL.md: still contains 'pnpm'" 1

fresh
printf 'Serve it from a _headers file.\n' >> "$w/skills/bio-webapp/references/deploy.md"
expect_fail "dropped headers-file variant comes back into the deploy reference" \
  "skills/bio-webapp/references/deploy.md: still contains '_headers'" 1

fresh
printf 'Verified on a scratch app (extra): all green.\n' >> "$w/skills/bio-webapp/SKILL.md"
expect_fail "a run log comes back into the bio-webapp body" \
  "skills/bio-webapp/SKILL.md: still contains 'scratch'" 1

fresh
printf 'A meta tag cannot cover framing.\n' >> "$w/skills/bio-webapp/SKILL.md"
expect_fail "the Pages meta-tag weakness is restated in the bio-webapp body" \
  "skills/bio-webapp/SKILL.md: still contains 'cannot cover framing'" 1

fresh
printf "Policy: default-src 'self'.\n" >> "$w/skills/bio-webapp/references/deploy.md"
expect_fail "the CSP policy is restated in the deploy reference" \
  "skills/bio-webapp/references/deploy.md: still contains 'default-src'" 1

fresh
mkdir "$w/.claude"
printf 'There are seven workflows. a %s b\n' "$em" > "$w/.claude/note.md"
expect_pass "planted content under .claude is ignored"

if [ "$problems" -ne 0 ]; then
  echo "$problems case(s) failed"
  exit 1
fi
echo "all cases passed"
