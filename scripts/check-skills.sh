#!/usr/bin/env bash
# Checks the rules CONTRIBUTING.md asks reviewers to check by hand.
# Every failure is one line, "FAIL: <file>: <the missing item>". scripts/test-check-skills.sh
# mutates a copy of the repo and asserts these messages, so keep the wording stable.
#
# Checks are structural where the text has a structure: headings, table rows, frontmatter
# fields, counts derived from the repo. in_section and line_in_section are the phrase
# checks that remain, each a single condition scoped to the heading it belongs under.
set -u
bad=0
seen=""

fail() {
  case "$seen" in *"|$1|"*) return ;; esac
  seen="$seen|$1|"
  echo "FAIL: $1"
  bad=1
}

# section FILE 'LEVEL TEXT': print the body of the heading '## TEXT' (TEXT is a regex matched
# at the start of the heading text) up to the next heading of the same or a higher level.
# Exit 1 if there is no such heading. Headings inside code fences are ignored.
section() {
  local lvl="${2%% *}" re="${2#* }"
  awk -v n="${#lvl}" -v re="$re" '
    /^```/ { fence = !fence }
    !fence && /^#+ / {
      match($0, /^#+/); l = RLENGTH
      if (on && l <= n) on = 0
      if (!on && l == n && substr($0, l + 2) ~ ("^" re)) { on = 1; found = 1; next }
    }
    on { print }
    END { exit !found }
  ' "$1"
}

# body_of FILE SPEC: the text a check looks at; '-' means the whole file. Reports a missing
# file or heading once and returns 1.
body_of() {
  # Not called in a $(...) so that fail() keeps its state; the text is left in $BODY.
  BODY=
  if [ ! -f "$1" ]; then fail "$1: file is missing"; return 1; fi
  if [ "$2" = "-" ]; then BODY=$(cat "$1"); return 0; fi
  if BODY=$(section "$1" "$2"); then return 0; fi
  fail "$1: missing heading '$2'"
  return 1
}

# has_heading FILE SPEC: the heading exists.
has_heading() { body_of "$1" "$2"; }

# in_section FILE SPEC TEXT: the section contains TEXT (fixed string, any case).
in_section() {
  body_of "$1" "$2" || return 0
  printf '%s\n' "$BODY" | grep -qiF -e "$3" && return 0
  if [ "$2" = "-" ]; then fail "$1: does not say '$3'"; else fail "$1: section '$2' lacks '$3'"; fi
}

# absent_in FILE TEXT: the whole file must not contain TEXT.
absent_in() {
  if grep -qF -e "$2" "$1"; then fail "$1: still contains '$2'"; fi
}

# line_in_section FILE SPEC ERE DESC: some line in the section matches ERE.
line_in_section() {
  body_of "$1" "$2" || return 0
  printf '%s\n' "$BODY" | grep -qE -e "$3" || fail "$1: missing $4"
}

# table_row FILE SPEC DESC COL ERE [COL ERE]: the section has a table row whose column COL
# (1-based, 0 for any column) matches ERE, and the same row's second COL matches its ERE.
# Avoid backslashes in the patterns (awk would rewrite them); use [*] and [.] instead.
table_row() {
  body_of "$1" "$2" || return 0
  printf '%s\n' "$BODY" | awk -F'|' -v c1="$4" -v r1="$5" -v c2="${6:-0}" -v r2="${7:-}" '
    function cell(c, re,   i, v) {
      for (i = 2; i < NF; i++) {
        if (c != 0 && i != c + 1) continue
        v = $i; gsub(/^ +| +$/, "", v)
        if (v ~ re) return 1
      }
      return 0
    }
    /^\|/ { if (cell(c1, r1) && (r2 == "" || cell(c2, r2))) f = 1 }
    END { exit !f }
  ' || fail "$1: missing table row: $3"
}

# Words for the derived counts, so docs can be checked against the repo.
numword() {
  case "$1" in
    1) echo one;; 2) echo two;; 3) echo three;; 4) echo four;; 5) echo five;; 6) echo six;;
    7) echo seven;; 8) echo eight;; 9) echo nine;; 10) echo ten;; 11) echo eleven;; 12) echo twelve;;
    *) echo "$1";;
  esac
}
skills=$(ls -d skills/*/ | wc -l | tr -d ' ')
workflows=$(section README.md '### The [a-z0-9]+ kinds of work' | grep -c '^| [*][*]')
W=$(numword "$workflows")
# expand: @W@ is the workflow count as a word, @N@ as a number, @S@ the number of skill folders.
expand() { echo "$1" | sed -e "s/@W@/$W/g" -e "s/@N@/$workflows/g" -e "s/@S@/$skills/g"; }
says() { in_section "$1" "-" "$(expand "$2")"; }
has_section() { has_heading "$1" "$(expand "$2")"; }
in_sec() { in_section "$1" "$(expand "$2")" "$(expand "$3")"; }

# 1. Every skill folder: frontmatter name matches the folder, description is present.
for d in skills/*/; do
  n=$(basename "$d"); f="skills/$n/SKILL.md"
  if [ ! -f "$f" ]; then fail "$f: file is missing"; continue; fi
  fm=$(awk 'NR == 1 && $0 != "---" { exit } NR > 1 && $0 == "---" { exit } NR > 1 { print }' "$f")
  name=$(printf '%s\n' "$fm" | sed -n 's/^name: *//p' | head -1)
  if [ -z "$name" ]; then fail "$f: frontmatter has no name"
  elif [ "$name" != "$n" ]; then fail "$f: frontmatter name '$name' does not match folder '$n'"; fi
  printf '%s\n' "$fm" | grep -q '^description: ' || fail "$f: frontmatter has no description"
done

# 2. Repo-wide rules. Each reports file:line. This script and its test hold the patterns
# and the planted examples, so they are excluded from the stale-name and stale-count scans.
hits=$(grep -rnI -F -e "$(printf '\342\200\224')" -e "$(printf '\342\200\223')" --exclude-dir=.git --exclude-dir=.claude . | cut -d: -f1,2)
for h in $hits; do fail "$h: em or en dash"; done
hits=$(grep -rnI -e 'CONTEXT\.md' -e 'bio-promote' --exclude-dir=.git --exclude-dir=.claude --exclude=check-skills.sh --exclude=test-check-skills.sh . | cut -d: -f1,2)
for h in $hits; do fail "$h: stale name"; done
hits=$(grep -rnIiE -e '\bseven (kinds|workflows)' -e '\b27 (small|agent|skills)' -e 'one of seven' --exclude-dir=.git --exclude-dir=.claude --exclude=check-skills.sh --exclude=test-check-skills.sh . | cut -d: -f1,2)
for h in $hits; do fail "$h: stale workflow or skill count"; done

# 3. Counts, derived from the repo (skill folders, rows of the README kinds-of-work table).
has_section README.md '### The @W@ kinds of work'
says README.md 'one of @W@ workflows'
says README.md '@S@ skills in all'
says docs/design.md '@W@ kinds of work, called workflows'
says docs/design.md '@S@ small, composable agent skills'
says docs/design.md 'Skill flow: @W@ workflows'
says docs/design.md '@W@ workflows share one quality gate'
in_sec docs/design.md '### Decided' '@W@ workflows; Maintenance'
in_sec docs/design.md '### Decided' 'Web app (@N@)'
says GLOSSARY.md 'There are @W@ workflows'

# 4. The Web app workflow is routed, defined and listed everywhere a workflow should be.
[ -f skills/bio-webapp/SKILL.md ] || fail "skills/bio-webapp/SKILL.md: file is missing"
table_row skills/bio-grill/SKILL.md '## Phase 1' "Web app in the workflow table" 2 '^Web app$' 3 '/bio-spec'
line_in_section skills/bio-grill/SKILL.md '## Phase 3' '^[*][*]Web app:[*][*]' "the Web app checklist in Phase 3"
table_row skills/bio-router/SKILL.md '## Decision table' "web app routed to /bio-grill in the decision table" 1 '[Ww]eb app' 2 '/bio-grill'
table_row README.md '### The [a-z0-9]+ kinds of work' "Web app in the kinds-of-work table" 1 '^[*][*]Web app[*][*]$'
table_row README.md '## Skills' "bio-webapp in the stack table" 2 '^`bio-webapp`$'
table_row docs/design.md '## Skill catalogue' "bio-webapp in the skill catalogue" 1 '^`bio-webapp`$'
table_row docs/design.md '### The entry point' "Web app column in the workflow matrix" 0 '^Web app$'
line_in_section GLOSSARY.md '### Work shapes' '^[*][*]Web app[*][*]:' "definition of Web app"
in_sec GLOSSARY.md '### Work shapes' 'Web app (a static'
line_in_section skills/bio-setup/references/bio-skills.template.yaml '-' '^project_types:.*webapp' "webapp in the project_types list"
in_section skills/bio-setup/SKILL.md '-' '`webapp`'
line_in_section skills/bio-grill/references/scoping-note.md '-' '^- Workflow: .*[|] Web app' "Web app in the Workflow line"
line_in_section skills/bio-grill/references/scoping-note.md '-' '^- Next command: .*/bio-spec [(].*Web app' "/bio-spec as the next command for Web app"
line_in_section docs/skill-flow.dot '-' '^ *grill -> spec .*web app' "web app on the grill to spec edge"
in_section docs/skill-flow.dot '-' 'webapp'

# 5. bio-grill Web app rules.
G=skills/bio-grill/SKILL.md
line_in_section $G '## Phase 0' '^1\. .*Web app, Package, Rust tool and Pipeline' "Web app among the workflows that continue as restricted without .bio-skills.yaml"
line_in_section $G '## Phase 0' '^1\. .*record that no config exists' "the instruction to record that no config exists"
line_in_section $G '## Phase 1' '^3\. .*For a new Package, Rust tool, Pipeline or Web app, skip the question and say "full [(]light does not apply[)]"' "Web app among the full-only workflows in step 3"
line_in_section $G '## Phase 1' '^5\. If the request fits the Web app row but hits its exclusions' "step 5, the Web app exclusions rule"
in_section $G '## Phase 1' 'needs a backend or accounts, holds customer data on a server'
in_section $G '## Phase 1' 'results explorer for a small derived output'
in_section $G '## Phase 1' 'record it as uncovered and stop'
line_in_section $G '## Phase 3' '^[*][*]Web app:[*][*] Read the `bio-webapp` skill' "the Web app checklist telling the agent to read bio-webapp"
in_section $G '## Phase 3' 'record this as an ADR during the grill'
line_in_section $G '## Phase 3' 'no `docs/adr` yet.*skills/bio-setup/references/adr-template[.]md' "the ADR template pointer for a repo with no docs/adr"
in_section docs/design.md '## Web app workflow' 'ADR written during the grill'

# 6. bio-webapp: required sections, then what each must say.
W_=skills/bio-webapp/SKILL.md
has_heading $W_ '## Layout'
has_heading $W_ '## Commands'
has_heading $W_ '## Egress test'
has_heading $W_ '## Privacy controls'
has_heading $W_ '## Fixtures and oracles'
has_heading $W_ '## Data contract'
has_heading $W_ '## Shipped data provenance'
has_heading $W_ '## Differential tests'
has_heading $W_ '## Rust and WebAssembly'
has_heading $W_ '## Coordinates'
has_heading $W_ '## Genome views and theming'
has_heading $W_ '## Accessibility and theming'
has_heading $W_ '## Deploy'
line_in_section $W_ '## Layout' '^[.]nvmrc ' "the .nvmrc entry in the layout"
in_section $W_ '## Commands' 'lock file'
in_section $W_ '## Commands' 'Commit a `.nvmrc`'
in_section $W_ '## Commands' 'Tracer bullet first'
absent_in $W_ 'engines. or'
in_section $W_ '## Egress test' 'request-only'
line_in_section $W_ '## Egress test' 'privacy statement.*toBeVisible' "the egress test asserting the visible privacy statement"
in_section $W_ '## Egress test' 'setOffline'
in_section $W_ '## Egress test' 'after first load only'
in_section $W_ '## Egress test' 'oversize'
in_section $W_ '## Egress test' 'before parsing'
in_section $W_ '## Egress test' 'with the CSP present and absent'
in_section $W_ '## Privacy controls' 'Content-Security-Policy'
in_section $W_ '## Privacy controls' 'privacy statement'
in_section $W_ '## Privacy controls' "script-src 'self' 'wasm-unsafe-eval'"
in_section $W_ '## Data contract' 'columns, units, filters'
in_section $W_ '## Differential tests' 'Verified on a scratch app (differential)'
in_section $W_ '## Rust and WebAssembly' 'median of at least 5 runs'
in_section $W_ '## Rust and WebAssembly' 'main thread over 200 ms'
in_section $W_ '## Rust and WebAssembly' 'bio-rust-tool'
in_section $W_ '## Coordinates' 'Verified on a scratch app (coordinates)'
in_section $W_ '## Genome views and theming' 'single position-to-pixel'
in_section $W_ '## Accessibility and theming' 'theme.css'
in_section $W_ '## Accessibility and theming' 'theme.bsb.css'
absent_in $W_ 'theme.ts'
in_section $W_ '## Accessibility and theming' 'WCAG'
in_section $W_ '## Accessibility and theming' '4.5:1'
in_section $W_ '## Accessibility and theming' '3:1'
in_section $W_ '## Accessibility and theming' 'computed, not eyeballed'
in_section $W_ '## Accessibility and theming' 'non-colour'
in_section $W_ '## Accessibility and theming' 'Swap test'
in_section $W_ '## Accessibility and theming' 'keyboard'
in_section $W_ '## Accessibility and theming' 'naming line and column'
in_section $W_ '## Accessibility and theming' 'Before you upload'
in_section $W_ '## Accessibility and theming' 'Verified on a scratch app (accessibility)'
in_section $W_ '## Deploy' 'upload-pages-artifact'
in_section $W_ '## Deploy' 'deploy-pages'
in_section $W_ '## Deploy' 'npm ci'
in_section $W_ '## Deploy' 'before publishing'
in_section $W_ '## Deploy' 'csp-header.txt'
in_section $W_ '## Deploy' 'BASE_PATH'
in_section $W_ '## Deploy' 'one source'
in_section $W_ '## Deploy' 'only as a meta tag'
in_section $W_ '## Deploy' 'primary proof'
in_section $W_ '## Deploy' 'Verified on a scratch app (deploy)'
in_section $W_ '## Shipped data provenance' 'built copy'
in_section $W_ '## Shipped data provenance' 'does not prove'
# The workflow runs the built-copy check after the build and before the upload.
body_of $W_ '## Deploy' && { printf '%s\n' "$BODY" | awk '
  /run: npm run build$/ { b = NR }
  /run: npm run verify:dist$/ { v = NR }
  /upload-pages-artifact/ { u = NR }
  END { exit !(b && v > b && u > v) }
' || fail "$W_: missing the built-copy provenance step between the build and the upload"; }
in_section $W_ '## Deploy' 'not linted'
in_section $W_ '-' 'bio-review'

# 7. Other skills and docs that cover the Web app workflow.
has_heading skills/bio-conventions/SKILL.md '## Browser boundary'
has_heading skills/bio-tdd/SKILL.md '## The browser seam'
has_heading skills/bio-data-policy/SKILL.md '## Runtime'
in_section skills/bio-data-policy/SKILL.md '## Runtime' 'never transmit'
in_section skills/bio-data-policy/SKILL.md '## Runtime' 'never reads real restricted records'
has_heading skills/bio-repro/SKILL.md '## Shipped data provenance'
in_section skills/bio-repro/SKILL.md '-' 'package-lock.json'
in_section skills/bio-repro/SKILL.md '-' 'npm ci'
in_section skills/bio-repro/SKILL.md '## Shipped data provenance' 'checksum'
has_heading skills/bio-review/references/checklists.md '### Web app items'
in_section skills/bio-review/references/checklists.md '### Web app items' 'egress'
in_section skills/bio-review/references/checklists.md '### Web app items' 'provenance'
in_section skills/bio-review/references/checklists.md '### Web app items' 'build'
in_section skills/bio-rust-tool/SKILL.md '-' 'wasm32-unknown-unknown'
in_section skills/bio-rust-tool/SKILL.md '-' 'bio-webapp'
has_heading docs/try-it.md '## 7[.] Web app'
for s in 'npm create vite' 'npx playwright install chromium' 'npm run e2e' '/bio-grill'; do
  in_section docs/try-it.md '## 7[.] Web app' "$s"
done
has_heading docs/smoke-test.md '## Web app case'
for s in 'not a simulated agent run' 'collector.example.invalid' 'connect-src'; do
  in_section docs/smoke-test.md '## Web app case' "$s"
done

exit $bad
