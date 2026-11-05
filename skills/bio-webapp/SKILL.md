---
name: bio-webapp
description: Conventions for static, client-side web apps for biological data using React, TypeScript, Vite, Vitest and Playwright: layout, typed parsing and scoring modules, fixtures with provenance, and a network-egress test proving user data never leaves the browser. Use when creating or changing a web app.
---

# bio-webapp

Static, client-side apps only: no backend, and user data never leaves the browser. The build output is one static folder. Large indexed inputs (BAM, CRAM, bigWig) and anything needing a server are out of scope; stop and tell the human.

## Layout

Parsing and scoring are typed modules with no React or DOM imports; the UI only calls them. All convention handling (0 or 1-based, build, contig names, strand) lives in one boundary module (`bio-conventions`); the rest of the app sees one internal convention.

```
package.json / package-lock.json (or pnpm-lock.yaml)   # one package manager, chosen in the grill
.nvmrc                      # Node version; the Pages workflow reads it
index.html                  # no third-party origins; the CSP meta tag is injected at build
csp.ts                      # the one source of the CSP string (see Deploy)
public/theme.css            # the one tokens file: colour, type, spacing
vite.config.ts / tsconfig.json (strict) / playwright.config.ts
src/
    coords.ts               # boundary: external convention to internal types
    parse.ts                # text to typed records; errors name the line
    score.ts                # pure science over typed records
    main.tsx                # thin UI: file input, status line, output
    app.css                 # component styles, reading tokens only
    *.test.ts               # Vitest, only where an independent oracle exists
tests/
    app.spec.ts             # the Playwright seam
    fixtures/               # hand-written files plus README with provenance
```

## Commands

- Scaffold by hand or with `npm create vite` (react-ts template), then delete the demo. Commit the lock file; CI uses `npm ci`, never `npm install`. Commit a `.nvmrc` holding the Node version (for example `22`): the Pages workflow reads it with `node-version-file`, so it is the one place Node is pinned and local runs, CI and the deploy agree.
- Dev dependencies: `vite @vitejs/plugin-react typescript vitest @playwright/test`; runtime: `react react-dom`.
- Scripts: `build` (`tsc && vite build`, output in `dist/`), `test` (Vitest), `e2e` (Playwright). Set `base: "./"` so the folder works under any path, including GitHub Pages project sites; see Deploy for `BASE_PATH`.
- Playwright `webServer` runs `vite preview` on a fixed port with `--strictPort`. Install browsers with `npx playwright install chromium` (about 100 MB; needs network once). In CI use `--with-deps`.
- Tracer bullet first: before deepening anything, get one fixture file through to one rendered value, end to end (file input, parse, score, displayed number) in under 60 seconds of test time. That is the egress test below at its thinnest; add formats, views and styling only after it is green.
- Feedback loop: `npm test`, then `npm run build`, then `npm run e2e`. Verified end to end on a scratch scaffold: the build took about 1 s and the Playwright test about 2 s.

## Egress test (the single seam)

One Playwright test runs against the built app (`vite preview`), loads a fixture through the file input, asserts the rendered expected value, and fails on any egress. It must finish in under 60 s.

- Record every `request` and `requestfailed` event whose URL is not the app's own origin (data URLs excepted).
- Also fail on console messages that mention Content Security Policy. With a strict CSP in place a blocked third-party fetch produced only console messages and no `request` event, and a request-only listener passed while the app was trying to send data out (observed on a scratch scaffold, Chromium via Playwright). With the CSP absent the same fetch does appear as a request.
- Privacy statement: the test also asserts the privacy statement is visible (`toBeVisible` on its text) before any file is loaded, so removing or hiding it fails the build.
- Offline check, in the same test: after the page loads, call `context.setOffline(true)`, then load the fixture and assert the same expected value. This proves processing after first load only: it says nothing about the first load itself, which needs the network. A cold reload while offline is not promised without a service worker; do not add one unless the spec asks for it.
- Oversize rule: a file over the size limit stated in the app (50 MB by default) is refused with a one-line error before parsing, and a Playwright test asserts it with a valid file padded just over the limit (so a parse would visibly succeed). Check `file.size` before reading the file. Playwright refuses in-memory buffers over 50 MB in `setInputFiles`, so write the padded file to disk and pass its path.
- Prove the test can fail, with the CSP present and absent: add a deliberate third-party fetch of user-derived data, see the test red in both cases (console message when blocked, request event when not), then remove it. Also confirm it is green on the clean scaffold in both cases. Record that you did, and which cases.

## Privacy controls

- Content-Security-Policy, default: `default-src 'self'; connect-src 'self'; img-src 'self' data:`, with no third-party origins. Only if the app uses Rust compiled to WebAssembly, use `default-src 'self'; connect-src 'self'; img-src 'self' data:; script-src 'self' 'wasm-unsafe-eval'`; never add it otherwise. Generate the policy once and emit it both as a meta tag in the built `index.html` and as a header snippet (`csp-header.txt`, or `preview.headers` in `vite.config.ts` to test it locally); see Deploy.
- Verified on a scratch scaffold: the same policy delivered as a header (meta tag removed) lets the app work and blocks a deliberate third-party fetch, and the egress test goes red on it via the console message.
- GitHub Pages cannot set headers, so a meta tag is all it allows (weaker: it cannot cover framing and starts only after the document parses). Hosts with a headers file give a stronger result. On Pages the egress test is the primary proof. Do not prescribe a host.
- Forbidden at runtime: analytics, CDN scripts, runtime web fonts (bundle fonts into the build if needed), and any `fetch` of user data.
- Show a visible privacy statement in the app that matches the actual data flow, and state the accepted formats, size limit (about 50 MB, parsed in memory) and genome build before upload.
- Errors, labels, keyboard operation and non-colour encodings: see Accessibility and theming.

## Fixtures and oracles

- Fixtures are small, hand-written or simulated, with a README recording provenance and the expected values worked out by hand (`bio-fixtures`). Never real restricted data (`bio-data-policy`).
- Expected values for parsers and scores come from an independent oracle: hand calculation, or a Python or Rust reference tool run on the same fixture. Never recompute the value with the code under test. Write boundary cases by hand: first base, last base, strand flips, empty file, malformed line.
- Shipped precomputed data files carry provenance (tool, version, reference build, date, checksum), shown in the app (`bio-repro`). See Shipped data provenance below.
- Unit tests only where an oracle exists; no tests of React components alone.

## Data contract

Write one contract per table or view before building it: its columns, units, filters and n (what is counted, and per what). The fixture and its expected values trace to that contract, and a change to a column or filter changes the contract first. Keep contracts in the spec or a `docs/` file the fixture README links to, not only in code.

## Shipped data provenance

A data file the app ships (in `public/`, served from the app's own origin so the CSP and egress test are unaffected) sits beside a provenance JSON with `file`, `tool`, `version`, `build`, `date` and `sha256`. The app fetches the JSON and shows the values next to the results, with the checksum in full.

- Vitest: the recorded checksum equals the SHA-256 of the file on disk (`node:crypto`), and the record has every field.
- Playwright: the page shows each value, and the expected checksum is computed in the test from the file, not read back from the JSON.
- Prove it can fail: change one byte of the data file without updating the record; both tests must go red. Restore, and see both green.
- Built copy: the build can alter a file in `public/`, so a `verify:dist` script (Node, `node:crypto`) also hashes each shipped data file in the built static folder (`dist/`) and compares it with the recorded `sha256`; a mismatch or missing file exits non-zero. The deploy workflow runs it, see Deploy. Test it the same way: alter one byte of a file in `dist/` and it must fail, then rebuild and it must pass.
- The hash is an integrity check against accidental drift or the build altering the file. It does not prove who produced the file or that the record is honest: anyone who can change the file can change the record, so do not describe it as tamper-proofing.
- Reviewers check this on the scientific axis (`bio-review`).

Verified on a scratch app (provenance): a 2-line BED with a hand-written provenance JSON passed 2 Vitest cases and 1 Playwright test; the full scratch suite was 23 Vitest and 5 Playwright tests, all green. Changing one coordinate in the data file without touching the record turned the checksum Vitest case and the Playwright test red; restoring turned both green. The Playwright test was written before the display existed, but was not run red before the display was added; the red evidence is the mutation. Chromium via Playwright, Node only for the checksum.

## Differential tests

Each parser or scorer gets one Vitest differential test on a shared fixture (`bio-tdd`, oracle level 4, applied at the browser seam). It runs the reference in the test (`execFileSync` or `execSync` from `node:child_process`) and compares with the module's output; the reference is `bedtools`, `samtools` or an awk or Python script that shares no code with the module.

- Pin the reference version and record it in the fixture README. The test needs Node typings (`@types/node` and `node` in `types`), or `tsc` fails on the test file; the test is not imported by the app, so nothing Node-specific enters the bundle.
- Design the fixture to hold the cells that differ between implementations: overlapping, nested and book-ended intervals, a zero-length interval, two contigs, both strands. Run the reference on those cells first and read what it does (for example `bedtools merge` merges book-ended intervals and keeps a zero-length one as a zero-length record); where the tool is wrong or ambiguous, fall back to a hand-worked value.
- Red first: write the test before the scorer exists and see it fail. Then show it can fail for the right reason: mutate the scorer (count overlaps twice, or shift a length by one) and see it go red, then restore.
- Also add a Playwright assertion for the rendered value, so the module and the UI agree on the same reference-derived number.

Verified on a scratch app (differential): a union-of-covered-bases scorer was compared with `bedtools merge` (v2.31.1) plus awk on a 9-line fixture with overlap, nesting, a book-ended pair, a zero-length interval and two contigs. It failed first (function missing) and passed after (20 Vitest cases in the app, 1 of them the differential). Counting overlaps twice turned it red, and so did a length off by one; restoring turned the suite green again. Adding the Node import made `tsc` fail until `@types/node` was installed.

## Rust and WebAssembly

Use TypeScript first. Move parsing or scoring to Rust compiled to WebAssembly only when a measurement on a realistic input shows the TypeScript path too slow. Write the trigger into the spec as a measurement, not a feeling:

- **What to time:** parse plus score on the largest input the app accepts (the size limit above, about 50 MB), in the slowest browser and device the spec targets, as the median of at least 5 runs after one warm-up. Time it in the browser, not only in Node.
- **Threshold:** state it in the spec; a default is more than 2 s from file chosen to result shown, or any single block of the main thread over 200 ms. Try a Web Worker and a faster algorithm in TypeScript first: they are cheaper than a second language.
- **Not a trigger:** a hunch, a benchmark on a tiny input, or a speed-up under about 2 times. Copying data into WASM memory and back counts in the timing.
- **If triggered:** follow `bio-rust-tool` for the crate and differential tests against a reference tool. Use the same shared fixture and the same reference as the TypeScript test, keep the TypeScript implementation until the Rust version is green against that oracle, and use the CSP variant above (`wasm-unsafe-eval`).

Measured on the scratch app (Node, Apple silicon, synthetic 24.7 MB BED of 1 million lines): TypeScript parse took about 375 ms and scoring about 145 ms; a Rust scorer in WASM took about 5 ms, including copying input. Parse dominates, and the whole path is far under the 2 s default at near the size limit, so on that input the trigger is not met and TypeScript stays. This is a Node timing, not a browser one.

Verified on the scratch app (WASM): a 20 KB Rust module built with the `wasm32-unknown-unknown` target (no `wasm-pack`, which was not installed) returned the same value as the bedtools-derived expected value when loaded under the `script-src 'self' 'wasm-unsafe-eval'` policy, and instantiation failed under the default policy. Chromium via Playwright, 2 tests. A full `wasm-pack` or `wasm-bindgen` build was not run.

## Coordinates

`coords.ts` is the only module that knows about external conventions (`bio-conventions`). It owns four things:

- **Base convention:** parse and format 0-based half-open and 1-based closed here only. Internal types carry one convention, and the genome view and scoring never see the other.
- **Declared build and contig set:** a constant naming the accepted build (for example GRCh38) and its contigs with lengths, shown in the app before upload. The boundary rejects input that declares another build, uses another naming style (`chr1` against `1`, `chrM` against `MT`), names an unknown contig, or has a position beyond the contig length. The error is one line stating what was expected and what was found, and the app never guesses a mapping or strips `chr` silently.
- **Strand:** an enum (`+`, `-`, unknown). Flips happen here, once.
- **Display text:** positions on screen are formatted here, in the convention the user expects (usually 1-based), so what is shown can be compared directly with the fixture README.

Boundary tests (Vitest, expected values worked out by hand in the fixture README, never recomputed by the code): first base, last base of a contig, a zero-length interval, a minus-strand flip, wrong build, wrong contig style, and an out-of-range position. Add one Playwright assertion that the rendered position text equals the hand-verified expected string.

Verified on a scratch app (coordinates): 19 Vitest cases and 2 Playwright tests passed against a toy build with hand-worked expected values (first base at 0 px, last base at 499.5 px on a 500 px view of a 1000 base contig, flipped view mirrored). Breaking the 1-based shift and the flip together turned 7 tests red (applied together, not separately). A toy build keeps the fixture free of unverified real coordinates; a real app takes contig lengths from the reference's chrom.sizes and records the source.

## Genome views and theming

Draw custom Canvas or SVG from one view module with a single position-to-pixel function, and have every mark, axis tick and hit test go through it, so there is no second mapping to drift. A minus-strand feature flips by drawing from the same function, not by a separate formula. The function takes internal positions only and never converts conventions. Test it on hand-checked pixels at the first base, the last base and a strand flip. Marks take their colours from the tokens (see Accessibility and theming below), never literals.

## Accessibility and theming

One tokens file, `public/theme.css`, holds every colour, font and spacing value as CSS custom properties; `app.css` and the SVG marks read them with `var(--name)` and carry no literal colours, fonts or spacing. It is linked from `index.html` (same origin, so the CSP and egress test are unaffected). The default is neutral with colour-blind-safe accents taken from the `bio-figure-craft` palette (Okabe-Ito: blue, vermillion, bluish green) on white, with a system font stack. A brand is the same file with other values, not a component change.

- **Brand example (BSB), documented, not the default:** keep it beside the default as `public/theme.bsb.css`, marked as an example override: Pearl `#F0F0F7` background, Midnight `#161026` text, Steel `#68637A` muted text, Fog `#CDCBD8` borders, accents Orange `#E2643A`, Magenta `#BA335C`, Purple `#87338B`, DM Sans. Adopting it means replacing `theme.css` with it. Name the font first in the stack and keep the system fallback after it; use DM Sans only if the font file is bundled into the build (`@font-face` with a local file), never from a font CDN.
- **Swap test (Playwright):** intercept the request for the tokens file and serve the example override, reload, and assert computed styles (body background, a mark's fill) change to the override values, on the same build. This proves restyling needs no component edit. Prove it can fail by hard-coding one colour in a component and seeing the test red.
- **Contrast is computed, not eyeballed:** a Vitest test reads the token pairs from each tokens file and computes WCAG 2.x contrast ratios (relative luminance). Require at least 4.5:1 for text pairs (text on background, muted text on background) and at least 3:1 for graphical marks and focus indicators. Check the formula against independent worked values (black on white is 21:1, `#777777` on white is about 4.48:1), not against itself. Run it over every shipped tokens file, the example override included, and report the ratios. A brand accent can pass for marks and fail for text: use it for marks only if so.
- **Keyboard and labels (Playwright):** Tab reaches the file input first, then each control in reading order; the checkbox toggles with Space; every `input` has an associated label (assert via `labels`); a focus indicator is visible (computed outline is not `none`). Native controls pass most of this for free, so these tests mostly guard against regressions such as an `outline: none` rule; do not claim they were red first unless you saw them red.
- **Non-colour encodings:** never let colour carry a category. Strand and similar categories also get a stroke pattern (for example a dashed outline), a text label or a position, and the test asserts the computed style or text, not the colour.
- **Input errors:** one line, no line breaks, naming line and column (1-based character column of the offending field), what was expected and what was found. `coords.ts` builds the message, so the position logic lives in one place. Test columns with values worked by hand in the fixture README (for example the second field after a 4-character name and a tab starts at column 6), and add a malformed fixture and a Playwright assertion that the status line matches and has one line.
- **Before upload:** a labelled region ("Before you upload") states accepted formats, the size limit and the genome build, visible before any file is chosen; a Playwright test asserts each.

Verified on a scratch app (accessibility), Chromium via Playwright, copied from the coordinates and provenance scratch app: 38 Vitest cases and 10 Playwright tests passed. Tests written first and seen red: the contrast test (module missing), the four line-and-column error cases, and the before-upload, swap and non-colour Playwright tests; the keyboard and labels test passed on first run (native controls), so it was not red first. Mutations seen red: lightening the BSB orange to `#F09070` failed the 3:1 contrast case; `outline: none` failed the keyboard test; a literal colour in a component failed the swap test; all restored to green. Computed ratios against each background: default tokens text 17.40:1, muted 7.00:1, accents 5.19, 3.87 and 3.42:1; BSB example text 16.29:1, muted 5.07:1, Orange 3.03:1 (marks only, it fails 4.5:1 for text), Magenta 4.98:1, Purple 6.44:1. Not run: a screen reader, a colour-vision simulation, Firefox or WebKit, a bundled DM Sans font file (the system fallback was used), and an automated audit such as axe.

## Deploy

Default: a GitHub Actions workflow that publishes `dist/` to GitHub Pages. Otherwise any static host serves `dist/` plus the CSP header snippet. Do not prescribe a host beyond this default.

The workflow has two jobs. The `build` job runs `npm ci` (never `npm install`), Vitest, the build, installs Chromium and runs the Playwright egress test against the built app. Publishing is a separate `deploy` job with `needs: build`, so a red egress test stops the release before publishing. `verify:dist` (see Shipped data provenance) runs right after the build and fails the job on a checksum mismatch, so nothing is published. Shape (pin action versions that are current when you write it):

```yaml
on: { push: { branches: [main] }, workflow_dispatch: {} }
permissions: { contents: read }
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with: { node-version-file: .nvmrc, cache: npm }
      - run: npm ci
      - run: npm test
      - run: npm run build
        env: { BASE_PATH: "/${{ github.event.repository.name }}/" }
      - run: npm run verify:dist
      - run: npx playwright install --with-deps chromium
      - run: npm run e2e
        env: { BASE_PATH: "/${{ github.event.repository.name }}/" }
      - uses: actions/upload-pages-artifact@v3
        with: { path: dist }
  deploy:
    needs: build
    runs-on: ubuntu-latest
    permissions: { pages: write, id-token: write }
    environment: { name: github-pages, url: "${{ steps.deployment.outputs.page_url }}" }
    steps:
      - id: deployment
        uses: actions/deploy-pages@v4
```

**Build outputs.** The build emits the static folder plus `dist/csp-header.txt`, one line `Content-Security-Policy: <value>` for any host with a headers file or server config. Keep the policy in one source (a small `csp.ts` exporting the string) that a small Vite plugin uses three ways: `transformIndexHtml` injects the meta tag, `generateBundle` emits `csp-header.txt`, and `preview.headers` can serve it locally. Do not also hand-write the meta tag in `index.html`, or the two copies drift. The snippet is deployed with the site and is harmless there.

**Base path.** A project site lives at `/<repo>/`, not `/`. The default `base: "./"` already works under any path; `BASE_PATH` (`/` or `/<repo>/`, with leading and trailing slash) overrides it for a host that wants an absolute base, and the workflow sets it from the repository name. The Playwright config reads the same `BASE_PATH` for `baseURL` and the `vite preview --base` argument, and tests navigate with `goto("./")` and relative file names, never a leading slash, so the egress test exercises the app under the path it will be published at. Fetches in the app use relative URLs (`./file.json`).

**Pages and CSP.** GitHub Pages cannot set response headers, so on Pages the policy applies only as a meta tag. That is weaker: it cannot cover framing and starts only after the document parses. The egress test is therefore the primary proof there, which is why it gates the deploy job. A host with a headers file (for example `_headers` on Netlify or Cloudflare Pages, built from `csp-header.txt`) delivers a real header and is the stronger option; the egress test still runs.

Verified on a scratch app (deploy), copied from the accessibility scratch app, Chromium via Playwright: `npm ci`, 38 Vitest cases and a build with `BASE_PATH=/myrepo/` passed, and the build contained `csp-header.txt` and the meta tag. All 10 Playwright tests (egress test included) passed against `vite preview --base /myrepo/`, and also with the default relative base served at `/` and at `/other/`. A build made for `/myrepo/` but tested at `/` failed 8 of 10 tests, so a base path mistake turns the suite red. The workflow YAML was parsed (two jobs, steps in the order above) but was not linted: `actionlint` was not installed. The workflow was not run, nothing was pushed, and no real GitHub Pages deploy, `actions/*` action behaviour or Pages meta-tag behaviour on the live site was tested. The meta-tag-only weakness is from the platform's lack of header support, not measured here. The header form was verified earlier (see Privacy controls).
