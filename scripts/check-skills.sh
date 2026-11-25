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
  if grep -qF -e "$2" "$1" 2>/dev/null; then fail "$1: still contains '$2'"; fi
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
hits=$(grep -rnI -F -e "$(printf '\342\200\224')" -e "$(printf '\342\200\223')" --exclude-dir=.git --exclude-dir=.claude --exclude-dir=results . | cut -d: -f1,2)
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
table_row skills/bio-scope/SKILL.md '## Phase 1' "Web app in the workflow table" 2 '^Web app$' 3 '/bio-spec'
line_in_section skills/bio-scope/references/workflow-checklists.md '## Checklists' '^[*][*]Web app:[*][*]' "the Web app checklist"
table_row skills/bio-router/SKILL.md '## Decision table' "web app routed to /bio-scope in the decision table" 1 '[Ww]eb app' 2 '/bio-scope'
table_row README.md '### The [a-z0-9]+ kinds of work' "Web app in the kinds-of-work table" 1 '^[*][*]Web app[*][*]$'
table_row README.md '## Skills' "bio-webapp in the stack table" 2 '^`bio-webapp`$'
table_row docs/design.md '## Skill catalogue' "bio-webapp in the skill catalogue" 1 '^`bio-webapp`$'
table_row docs/design.md '### The entry point' "Web app column in the workflow matrix" 0 '^Web app$'
line_in_section GLOSSARY.md '### Work shapes' '^[*][*]Web app[*][*]:' "definition of Web app"
in_sec GLOSSARY.md '### Work shapes' 'Web app (a static'
line_in_section skills/bio-setup/references/bio-skills.template.yaml '-' '^project_types:.*webapp' "webapp in the project_types list"
in_section skills/bio-setup/SKILL.md '-' '`webapp`'
line_in_section skills/bio-scope/references/scoping-note.md '-' '^- Workflow: .*[|] Web app' "Web app in the Workflow line"
line_in_section skills/bio-scope/references/scoping-note.md '-' '^- Next command: .*/bio-spec [(].*Web app' "/bio-spec as the next command for Web app"
for f in docs/figures/skill-flow-light.svg docs/figures/skill-flow-dark.svg; do
  in_section "$f" '-' 'maintenance, web app'
done

# 5. bio-scope Web app rules.
G=skills/bio-scope/SKILL.md
line_in_section $G '## Phase 0' '^1\. .*Web app, Package, Rust tool and Pipeline' "Web app among the workflows that continue as restricted without .bio-skills.yaml"
line_in_section $G '## Phase 0' '^1\. .*record in the scoping note that no config exists' "the instruction to record that no config exists"
line_in_section $G '## Phase 1' '^ *For a new Package, Rust tool, Pipeline or Web app, skip the question and say "full [(]light does not apply[)]"' "Web app among the full-only workflows in step 3"
line_in_section $G '## Phase 1' '^5\. If the request fits the Web app row but hits the exclusions in `bio-webapp`' "step 5, the Web app exclusions rule"
in_section $G '## Phase 1' 'needs a backend or accounts, holds customer data on a server'
in_section $G '## Phase 1' 'results explorer for a small derived output'
in_section $G '## Phase 1' 'record it as uncovered and stop'
line_in_section skills/bio-scope/references/workflow-checklists.md '## Checklists' '^[*][*]Web app:[*][*] read `bio-webapp`' "the Web app checklist telling the agent to read bio-webapp"
in_section skills/bio-scope/references/workflow-checklists.md '## Checklists' 'as a decision record'
line_in_section skills/bio-scope/references/workflow-checklists.md '## Checklists' 'no `docs/decisions` yet.*skills/bio-setup/references/decision-template[.]md' "the decision-template pointer for a repo with no docs/decisions"
in_section docs/design.md '## Web app workflow' 'decision record written during the scoping interview'

# 6. bio-webapp: the body keeps the core. Deploy, Accessibility and theming and Shipped data
# provenance live in references/, with one pointer line each in the body's References section.
# Scratch-app run logs live in docs/smoke-test.md, not in the skill.
W_=skills/bio-webapp/SKILL.md
R_=skills/bio-webapp/references
S_=docs/smoke-test.md
has_heading $W_ '## Layout'
has_heading $W_ '## Commands'
has_heading $W_ '## Test that no data leaves the browser'
has_heading $W_ '## Privacy controls'
has_heading $W_ '## Test files and independent checks'
has_heading $W_ '## Data contract'
has_heading $W_ '## Comparison with a reference tool'
has_heading $W_ '## Rust and WebAssembly'
has_heading $W_ '## Coordinates and drawing'
has_heading $W_ '## References'
line_in_section $W_ '## References' 'references/deploy[.]md' "the pointer to references/deploy.md"
line_in_section $W_ '## References' 'references/accessibility-theming[.]md' "the pointer to references/accessibility-theming.md"
line_in_section $W_ '## References' 'references/provenance[.]md' "the pointer to references/provenance.md"
line_in_section $W_ '## Layout' '^[.]nvmrc ' "the .nvmrc entry in the layout"
in_section $W_ '## Commands' 'pinned versions file'
in_section $W_ '## Commands' 'Commit a `.nvmrc`'
in_section $W_ '## Commands' 'Thin end-to-end first version'
absent_in $W_ 'engines. or'
in_section $W_ '## Test that no data leaves the browser' 'request-only'
line_in_section $W_ '## Test that no data leaves the browser' 'privacy statement.*toBeVisible' "the egress test asserting the visible privacy statement"
in_section $W_ '## Test that no data leaves the browser' 'over the size limit'
in_section $W_ '## Test that no data leaves the browser' 'before parsing'
in_section $W_ '## Privacy controls' 'Content-Security-Policy'
in_section $W_ '## Privacy controls' 'privacy statement'
in_section $W_ '## Privacy controls' "script-src 'self' 'wasm-unsafe-eval'"
in_section $W_ '## Privacy controls' 'csp-header.txt'
in_section $W_ '## Data contract' 'columns, units, filters'
in_section $W_ '## Rust and WebAssembly' 'bio-rust-tool'
in_section $W_ '## Test files and independent checks' 'bio-tdd'
in_section $W_ '## Coordinates and drawing' 'bio-conventions'
in_section $W_ '## Coordinates and drawing' 'single position-to-pixel'
# Stated once: the CSP policy lives in the body, the Pages meta-tag weakness in deploy.md.
absent_in $W_ 'cannot cover framing'
absent_in $R_/deploy.md "default-src"
absent_in $R_/accessibility-theming.md "default-src"
absent_in $R_/provenance.md "default-src"
# Dropped: the speculative package manager option and the headers-file variant. No run logs in the skill.
for f in $W_ $R_/deploy.md $R_/accessibility-theming.md $R_/provenance.md; do
  absent_in $f 'pnpm'
  absent_in $f '_headers'
  absent_in $f 'scratch'
  absent_in $f 'theme.ts'
done

# The moved topics, guarded where they now live.
has_heading $R_/deploy.md '# Deploy'
in_section $R_/deploy.md '-' 'upload-pages-artifact'
in_section $R_/deploy.md '-' 'deploy-pages'
in_section $R_/deploy.md '-' 'npm ci'
in_section $R_/deploy.md '-' 'before publishing'
in_section $R_/deploy.md '-' 'csp-header.txt'
in_section $R_/deploy.md '-' 'BASE_PATH'
in_section $R_/deploy.md '-' 'one source'
in_section $R_/deploy.md '-' 'only as a meta tag'
in_section $R_/deploy.md '-' 'primary proof'
in_section $R_/deploy.md '-' 'stated once in `SKILL.md`'
# The workflow runs the built-copy check after the build and before the upload.
body_of $R_/deploy.md '-' && { printf '%s\n' "$BODY" | awk '
  /run: npm run build$/ { b = NR }
  /run: npm run verify:dist$/ { v = NR }
  /upload-pages-artifact/ { u = NR }
  END { exit !(b && v > b && u > v) }
' || fail "$R_/deploy.md: missing the built-copy provenance step between the build and the upload"; }

has_heading $R_/accessibility-theming.md '# Accessibility and theming'
in_section $R_/accessibility-theming.md '-' 'theme.css'
in_section $R_/accessibility-theming.md '-' 'WCAG'
in_section $R_/accessibility-theming.md '-' '4.5:1'
in_section $R_/accessibility-theming.md '-' '3:1'
in_section $R_/accessibility-theming.md '-' 'computed, not eyeballed'
in_section $R_/accessibility-theming.md '-' 'non-colour'
in_section $R_/accessibility-theming.md '-' 'keyboard'
in_section $R_/accessibility-theming.md '-' 'naming line and column'
in_section $R_/accessibility-theming.md '-' 'Before you upload'

has_heading $R_/provenance.md '# Shipped data provenance'
in_section $R_/provenance.md '-' 'sha256'
in_section $R_/provenance.md '-' 'built copy'
in_section $R_/provenance.md '-' 'does not prove'

# Run logs, in the dated verification section of the smoke-test document.
V_='## Scratch-app verification notes for bio-webapp'
has_heading $S_ "$V_"
in_section $S_ "$V_" 'Verified on a scratch app (provenance)'
in_section $S_ "$V_" 'Verified on a scratch app (differential)'
in_section $S_ "$V_" 'Verified on a scratch app (coordinates)'
in_section $S_ "$V_" 'Verified on a scratch app (accessibility)'
in_section $S_ "$V_" 'Verified on a scratch app (deploy)'
in_section $S_ "$V_" 'Verified on the scratch app (WASM)'
in_section $S_ "$V_" 'Measured on the scratch app'
in_section $S_ "$V_" 'not linted'
in_section $S_ "$V_" 'Not run: a screen reader'

# 7. Other skills and docs that cover the Web app workflow.
has_heading skills/bio-conventions/SKILL.md '## Web apps'
in_section skills/bio-conventions/SKILL.md '## Web apps' 'bio-webapp'
in_section skills/bio-tdd/SKILL.md '-' 'bio-webapp'
has_heading skills/bio-data-policy/SKILL.md '## Web apps'
in_section skills/bio-data-policy/SKILL.md '## Web apps' 'leaving the browser'
in_section skills/bio-data-policy/SKILL.md '## Web apps' 'never reads real restricted records'
has_heading skills/bio-repro/SKILL.md '## Shipped data provenance'
in_section skills/bio-repro/SKILL.md '-' 'package-lock.json'
in_section skills/bio-repro/SKILL.md '-' 'npm ci'
in_section skills/bio-repro/SKILL.md '## Shipped data provenance' 'checksum'
has_heading skills/bio-review/references/checklists.md '### Web app diffs'
in_section skills/bio-review/references/checklists.md '### Web app diffs' 'bio-webapp'
in_section skills/bio-review/references/checklists.md '### Web app diffs' 'provenance'
in_section skills/bio-review/references/checklists.md '### Web app diffs' 'data-leaving-the-browser'
in_section skills/bio-rust-tool/SKILL.md '-' 'wasm32-unknown-unknown'
in_section skills/bio-rust-tool/SKILL.md '-' 'bio-webapp'
has_heading docs/try-it.md '## 7[.] Web app'
for s in 'npm create vite' 'npx playwright install chromium' 'npm run e2e' '/bio-scope'; do
  in_section docs/try-it.md '## 7[.] Web app' "$s"
done
has_heading docs/smoke-test.md '## Web app case'
for s in 'not a simulated agent run' 'collector.example.invalid' 'connect-src'; do
  in_section docs/smoke-test.md '## Web app case' "$s"
done

# 7. Token budget: a SKILL.md body is read in full every time its skill runs, so keep it short.
# Move rarely-needed detail to references/ (read on demand) instead of raising the limit.
MAX_WORDS=1600
for f in skills/*/SKILL.md; do
  w=$(wc -w < "$f" | tr -d " ")
  [ "$w" -le "$MAX_WORDS" ] || fail "$f: $w words, over the $MAX_WORDS word budget (move detail to references/)"
done

# 8. Each SKILL.md says on the line under its title whether you type it or the agent applies it,
# matching its disable-model-invocation setting.
for f in skills/*/SKILL.md; do
  if grep -q '^disable-model-invocation: true' "$f"; then want='[*][*]You type this:'; else want='[*][*]The agent applies this'; fi
  sed -n '/^# /,$p' "$f" | sed -n '2,3p' | grep -q "^$want" || fail "$f: the line under the title must say whether you type it or the agent applies it"
done

# 9. The taster example still works: the planted bug reproduces, and an independent
# brute-force count (half-open overlap after converting GTF starts) matches the expected answer.
T=examples/taster
if command -v python3 >/dev/null; then
  got=$(python3 "$T/count_peaks.py" "$T/genes.gtf" "$T/peaks.bed" | awk '$1=="GENE_A"{print $2}')
  [ "$got" = 2 ] || fail "$T/count_peaks.py: the planted bug no longer reproduces (GENE_A gives '$got', expected 2)"
  truth=$(python3 - "$T" <<'PY'
import sys, re
d = sys.argv[1]
peaks = [l.split("\t")[:3] for l in open(f"{d}/peaks.bed") if l.strip()]
for l in open(f"{d}/genes.gtf"):
    f = l.rstrip("\n").split("\t")
    s, e = int(f[3]) - 1, int(f[4])          # GTF 1-based closed -> 0-based half-open
    gid = re.search(r'gene_id "([^"]+)"', f[8]).group(1)
    n = sum(1 for c, ps, pe in peaks if c == f[0] and int(ps) < e and int(pe) > s)
    print(f"{gid}\t{n}")
PY
)
  [ "$truth" = "$(tail -n +2 "$T/expected_counts.tsv")" ] || fail "$T/expected_counts.tsv: does not match an independent count"
fi

exit $bad
