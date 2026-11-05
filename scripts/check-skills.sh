#!/usr/bin/env bash
# Checks the rules CONTRIBUTING.md asks reviewers to check by hand.
set -u
fail=0
for d in skills/*/; do
  n=$(basename "$d"); f="$d/SKILL.md"
  [ "$(sed -n 's/^name: //p' "$f" | head -1)" = "$n" ] || { echo "name does not match folder: $n"; fail=1; }
  grep -q '^description: ' "$f" || { echo "missing description: $n"; fail=1; }
done
if grep -rnI -e '—' -e '–' --exclude-dir=.git --exclude-dir=.claude --exclude=check-skills.sh . ; then echo "em or en dash found"; fail=1; fi
if grep -rnI -e 'CONTEXT\.md' -e 'bio-promote' --exclude-dir=.git --exclude-dir=.claude --exclude=check-skills.sh . ; then echo "stale name found"; fail=1; fi
grep -q '^| .* | Web app | ' skills/bio-grill/SKILL.md || { echo "bio-grill workflow table has no Web app row"; fail=1; }
grep -q '^\*\*Web app:\*\*' skills/bio-grill/SKILL.md || { echo "bio-grill Phase 3 has no Web app checklist"; fail=1; }
grep -q '`webapp`' skills/bio-setup/SKILL.md || { echo "bio-setup does not list the webapp project type"; fail=1; }
grep -q 'webapp' skills/bio-setup/references/bio-skills.template.yaml || { echo "setup template does not mention webapp"; fail=1; }
grep -qi '^| .*web app.* | `/bio-grill`' skills/bio-router/SKILL.md || { echo "bio-router has no web app row"; fail=1; }
[ -f skills/bio-webapp/SKILL.md ] || { echo "bio-webapp skill is missing"; fail=1; }
grep -qi '^## .*egress' skills/bio-webapp/SKILL.md || { echo "bio-webapp does not describe the network-egress test"; fail=1; }
grep -q '^## Layout' skills/bio-webapp/SKILL.md && grep -q 'lock file' skills/bio-webapp/SKILL.md || { echo "bio-webapp has no Layout section or does not mention the lock file"; fail=1; }
for s in 'Content-Security-Policy' 'provenance' 'oracle' 'privacy statement'; do
  grep -qi "$s" skills/bio-webapp/SKILL.md || { echo "bio-webapp does not mention: $s"; fail=1; }
done
grep -q 'setOffline' skills/bio-webapp/SKILL.md || { echo "bio-webapp egress test does not exercise the offline check"; fail=1; }
grep -q 'privacy statement.*toBeVisible' skills/bio-webapp/SKILL.md || { echo "bio-webapp egress test does not assert the visible privacy statement"; fail=1; }
grep -q "script-src 'self' 'wasm-unsafe-eval'" skills/bio-webapp/SKILL.md || { echo "bio-webapp has no CSP variant for Rust/WASM"; fail=1; }
grep -q 'with the CSP present and absent' skills/bio-webapp/SKILL.md || { echo "bio-webapp mutation check does not cover CSP present and absent"; fail=1; }
grep -qi 'request-only' skills/bio-webapp/SKILL.md || { echo "bio-webapp does not record the request-only listener gap"; fail=1; }
grep -q '^## Coordinates' skills/bio-webapp/SKILL.md || { echo "bio-webapp has no Coordinates section"; fail=1; }
grep -qi '^## .*browser' skills/bio-conventions/SKILL.md || { echo "bio-conventions has no browser boundary examples section"; fail=1; }
grep -q 'single position-to-pixel' skills/bio-webapp/SKILL.md || { echo "bio-webapp does not require a single position-to-pixel mapping"; fail=1; }
grep -q 'Verified on a scratch app (coordinates)' skills/bio-webapp/SKILL.md || { echo "bio-webapp does not record the coordinates verification"; fail=1; }
grep -q '^## Differential tests' skills/bio-webapp/SKILL.md && grep -q 'Verified on a scratch app (differential)' skills/bio-webapp/SKILL.md || { echo "bio-webapp has no Differential tests section or does not record its verification"; fail=1; }
grep -q 'median of at least 5 runs' skills/bio-webapp/SKILL.md && grep -q 'main thread over 200 ms' skills/bio-webapp/SKILL.md && grep -q 'bio-rust-tool' skills/bio-webapp/SKILL.md || { echo "bio-webapp Rust/WASM trigger has no measured criteria or no pointer to bio-rust-tool"; fail=1; }
grep -q 'wasm32-unknown-unknown' skills/bio-rust-tool/SKILL.md && grep -q 'bio-webapp' skills/bio-rust-tool/SKILL.md || { echo "bio-rust-tool does not cover the WebAssembly target or point to bio-webapp"; fail=1; }
grep -q '^## .*browser seam' skills/bio-tdd/SKILL.md || { echo "bio-tdd has no browser seam section"; fail=1; }
grep -q '^## Runtime' skills/bio-data-policy/SKILL.md && grep -q 'never transmit' skills/bio-data-policy/SKILL.md && grep -q 'never reads real restricted records' skills/bio-data-policy/SKILL.md || { echo "bio-data-policy has no runtime section with the transmit rule and the agent rule"; fail=1; }
grep -q 'package-lock.json' skills/bio-repro/SKILL.md && grep -q 'npm ci' skills/bio-repro/SKILL.md && grep -q '^## Shipped data provenance' skills/bio-repro/SKILL.md && grep -q 'checksum' skills/bio-repro/SKILL.md || { echo "bio-repro does not cover JavaScript lock files and shipped data provenance"; fail=1; }
grep -q '^### Web app items' skills/bio-review/references/checklists.md && grep -q 'bio-review' skills/bio-webapp/SKILL.md && grep -qi 'egress' skills/bio-review/references/checklists.md && grep -qi 'provenance' skills/bio-review/references/checklists.md && grep -qi 'build' skills/bio-review/references/checklists.md || { echo "bio-review scientific axis has no web app items, or bio-webapp does not point to bio-review"; fail=1; }
grep -q '^## Accessibility and theming' skills/bio-webapp/SKILL.md && grep -q 'theme.css' skills/bio-webapp/SKILL.md && ! grep -q 'theme.ts' skills/bio-webapp/SKILL.md && grep -q 'theme.bsb.css' skills/bio-webapp/SKILL.md || { echo "bio-webapp has no Accessibility and theming section with a single theme.css tokens file and a BSB example override"; fail=1; }
grep -q 'WCAG' skills/bio-webapp/SKILL.md && grep -q '4.5:1' skills/bio-webapp/SKILL.md && grep -q '3:1' skills/bio-webapp/SKILL.md && grep -qi 'computed, not eyeballed' skills/bio-webapp/SKILL.md || { echo "bio-webapp does not require a computed WCAG contrast check on token pairs"; fail=1; }
grep -qi 'non-colour' skills/bio-webapp/SKILL.md && grep -q 'Swap test' skills/bio-webapp/SKILL.md && grep -qi 'keyboard' skills/bio-webapp/SKILL.md && grep -qi 'naming line and column' skills/bio-webapp/SKILL.md && grep -q 'Before you upload' skills/bio-webapp/SKILL.md || { echo "bio-webapp lacks the swap test, keyboard, non-colour, line-and-column or before-upload rules"; fail=1; }
grep -q 'Verified on a scratch app (accessibility)' skills/bio-webapp/SKILL.md || { echo "bio-webapp does not record the accessibility and theming verification"; fail=1; }
grep -q '^## Deploy' skills/bio-webapp/SKILL.md && grep -q 'upload-pages-artifact' skills/bio-webapp/SKILL.md && grep -q 'deploy-pages' skills/bio-webapp/SKILL.md && grep -q 'npm ci' skills/bio-webapp/SKILL.md && grep -qi 'before publishing' skills/bio-webapp/SKILL.md || { echo "bio-webapp Deploy section has no Pages workflow that runs npm ci and the egress test before publishing"; fail=1; }
grep -q 'csp-header.txt' skills/bio-webapp/SKILL.md && grep -q 'BASE_PATH' skills/bio-webapp/SKILL.md && grep -q 'one source' skills/bio-webapp/SKILL.md || { echo "bio-webapp Deploy does not emit the header snippet from one policy source or honour a project-site base path"; fail=1; }
grep -q 'only as a meta tag' skills/bio-webapp/SKILL.md && grep -q 'primary proof' skills/bio-webapp/SKILL.md && grep -q 'Verified on a scratch app (deploy)' skills/bio-webapp/SKILL.md && grep -qi 'not linted' skills/bio-webapp/SKILL.md || { echo "bio-webapp does not document the Pages meta-tag limitation or record the deploy verification and what was not run"; fail=1; }
grep -q 'one of eight workflows' README.md && grep -q '^### The eight kinds of work' README.md && grep -q '^| \*\*Web app\*\* ' README.md && grep -q '28 skills' README.md && grep -q '`bio-webapp`' README.md || { echo "README does not say eight workflows and 28 skills, or lacks a Web app row and the bio-webapp stack entry"; fail=1; }
grep -q 'eight kinds of work, called workflows' docs/design.md && grep -q '28 small, composable agent skills' docs/design.md && grep -q '^Eight workflows share one quality gate' docs/design.md && grep -q 'Eight workflows; Maintenance (6), Reproduction (7) and Web app (8)' docs/design.md && grep -q 'Skill flow: eight workflows' docs/design.md && grep -q 'Web app' docs/design.md || { echo "design doc does not say eight workflows and 28 skills with Web app"; fail=1; }
grep -q 'There are eight workflows' GLOSSARY.md && grep -q '^\*\*Web app\*\*:' GLOSSARY.md && grep -q 'Web app (a static' GLOSSARY.md || { echo "glossary does not say eight workflows or define Web app"; fail=1; }
grep -q 'Commit a `.nvmrc`' skills/bio-webapp/SKILL.md && ! grep -q 'engines. or' skills/bio-webapp/SKILL.md && grep -q '^.nvmrc ' skills/bio-webapp/SKILL.md || { echo "bio-webapp scaffold guidance does not commit a .nvmrc (the Pages workflow reads it)"; fail=1; }
grep -q '^## 7\. Web app' docs/try-it.md && grep -q 'npm create vite' docs/try-it.md && grep -q 'npx playwright install chromium' docs/try-it.md && grep -q 'npm run e2e' docs/try-it.md && grep -q '/bio-grill' docs/try-it.md || { echo "try-it has no Web app example with commands"; fail=1; }
grep -q '^## Web app case' docs/smoke-test.md && grep -q 'not a simulated agent run' docs/smoke-test.md && grep -q 'collector.example.invalid' docs/smoke-test.md && grep -q 'connect-src' docs/smoke-test.md || { echo "smoke-test has no web app case recording the egress check failing with a third-party request, or does not say it was a mechanical check"; fail=1; }
grep -q 'webapp' docs/skill-flow.dot && grep -q 'web app' docs/skill-flow.dot || { echo "skill-flow.dot does not show the Web app workflow"; fail=1; }
grep -q 'Tracer bullet first' skills/bio-webapp/SKILL.md && grep -q '^## Data contract' skills/bio-webapp/SKILL.md && grep -qi 'columns, units, filters' skills/bio-webapp/SKILL.md || { echo "bio-webapp has no tracer-bullet-first instruction or data contract guidance"; fail=1; }
grep -q 'after first load only' skills/bio-webapp/SKILL.md && grep -qi 'oversize' skills/bio-webapp/SKILL.md && grep -q 'before parsing' skills/bio-webapp/SKILL.md || { echo "bio-webapp does not say the offline check proves processing after first load only, or has no oversize-file rule"; fail=1; }
grep -q 'record this as an ADR during the grill' skills/bio-grill/SKILL.md && grep -q 'ADR written during the grill' docs/design.md || { echo "bio-grill Web app checklist and design.md do not record the privacy decision as an ADR written during the grill"; fail=1; }
if grep -rnIiE -e '\bseven (kinds|workflows)' -e '\b27 (small|agent|skills)' -e 'one of seven' --exclude-dir=.git --exclude-dir=.claude --exclude=check-skills.sh .; then echo "stale workflow or skill count found"; fail=1; fi
grep -q '^1\. Read `.bio-skills.yaml`.*Web app, Package, Rust tool and Pipeline.*record that no config exists' skills/bio-grill/SKILL.md || { echo "bio-grill Phase 0 does not say what to do for Web app, Package, Rust tool and Pipeline without .bio-skills.yaml (suggest /bio-setup, else continue as restricted and record that no config exists)"; fail=1; }
grep -q 'For a new Package, Rust tool, Pipeline or Web app, skip the question and say "full (light does not apply)"' skills/bio-grill/SKILL.md || { echo "bio-grill Phase 1 step 3 does not list Web app among the full-only workflows"; fail=1; }
grep -q '^- Workflow: .*| Web app (and order' skills/bio-grill/references/scoping-note.md && grep -q '^- Next command: .*/bio-spec (.*Web app' skills/bio-grill/references/scoping-note.md || { echo "scoping-note template does not list Web app as a workflow or /bio-spec as its next command"; fail=1; }
grep -q '^\*\*Web app:\*\* Read the `bio-webapp` skill' skills/bio-grill/SKILL.md || { echo "bio-grill Web app checklist does not tell the agent to read the bio-webapp skill"; fail=1; }
grep -q '^5\. If the request fits the Web app row but hits its exclusions' skills/bio-grill/SKILL.md && grep -q 'needs a backend or accounts, holds customer data on a server' skills/bio-grill/SKILL.md && grep -q 'results explorer for a small derived output' skills/bio-grill/SKILL.md && grep -q 'record it as uncovered and stop' skills/bio-grill/SKILL.md || { echo "bio-grill Phase 1 has no rule for a request that fits the Web app row but hits its exclusions"; fail=1; }
grep -q 'no `docs/adr` yet.*skills/bio-setup/references/adr-template.md' skills/bio-grill/SKILL.md || { echo "bio-grill Web app checklist does not point to the ADR template when the repo has no docs/adr"; fail=1; }
exit $fail
