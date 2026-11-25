---
name: bio-webapp
description: Conventions for static, client-side web apps for biological data using React, TypeScript, Vite, Vitest and Playwright: layout, typed parsing and scoring modules, small test input files with provenance, and a browser test enforcing the agreed data-flow policy. Use when creating or changing a web app.
---

# bio-webapp

**The agent applies this when relevant. You do not type it.**

## Browser apps

Static, client-side apps only: no backend. The build output is one static folder.

**Data-flow policy**, a decision record from `/bio-scope`:
- **None leaves** (default): requests only to the app's own origin.
- **Named public services:** listed origins (for example Ensembl REST), public identifiers only, never user file content.
- **User data sent to a server:** out of scope; stop and re-scope.
 Large indexed inputs (BAM, CRAM, bigWig) and anything needing a server are out of scope; stop and tell the human. This skill is the single home for web-app rules; other skills point here.

## Layout

Parsing and scoring are typed modules with no React or DOM imports; the UI only calls them. All convention handling (0 or 1-based, build, contig names, strand) lives in one boundary module (`bio-conventions`); the rest of the app sees one internal convention.

```
package.json / package-lock.json   # package-lock.json is the pinned versions file (lockfile); one package manager, chosen in the planning interview
.nvmrc                      # Node version; the Pages workflow reads it
index.html                  # no third-party origins; the CSP meta tag is injected at build
csp.ts                      # the one source of the CSP string (see references/deploy.md)
public/theme.css            # the one tokens file: colour, type, spacing
vite.config.ts / tsconfig.json (strict) / playwright.config.ts
src/
    coords.ts               # boundary: external convention to internal types
    parse.ts                # text to typed records; errors name the line
    score.ts                # pure science over typed records
    main.tsx                # thin UI: file input, status line, output
    app.css                 # component styles, reading tokens only
    *.test.ts               # Vitest, only where an independent check exists
tests/
    app.spec.ts             # the Playwright test of the built page
    test-files/               # small hand-written test input files plus README with provenance
```

CSP is the browser's Content-Security-Policy: a rule telling the browser which addresses the page may contact.

## Commands

- Starter skeleton by hand or with `npm create vite` (react-ts template), then delete the demo. Commit the pinned versions file; automatic checks (CI) use `npm ci`, never `npm install`. Commit a `.nvmrc` holding the Node version (for example `22`): the Pages workflow reads it, so it is the one place Node is pinned.
- Dev dependencies: `vite @vitejs/plugin-react typescript vitest @playwright/test`; runtime: `react react-dom`.
- Scripts: `build` (`tsc && vite build`, output in `dist/`), `test` (Vitest), `e2e` (Playwright), `verify:dist` (see `references/provenance.md`). Set `base: "./"` so the folder works under any path; `BASE_PATH` is in `references/deploy.md`.
- Playwright `webServer` runs `vite preview` on a fixed port with `--strictPort`. Install browsers with `npx playwright install chromium` (about 100 MB; needs network once); in CI add `--with-deps`.
- Thin end-to-end first version: before deepening anything, get one test file through to one rendered value (file input, parse, score, displayed number) in under 60 seconds of test time, with the Playwright test of the data-flow policy (`npm run e2e`) passing from this first version on. Add formats, views and styling only after it is green.
- Feedback loop: `npm test`, `npm run build`, `npm run verify:dist` (if the app ships data files), then `npm run e2e`.

## Test of the data-flow policy

One Playwright test runs against the built app (`vite preview`), loads a test file through the file input, asserts the rendered expected value, and fails on any request the policy does not allow. It must finish in under 60 s.

- Record every `request` and `requestfailed` event whose URL is not the app's own origin or a listed service (data URLs excepted). For named public services, also fail if any request URL or body contains a marker string from the test file.
- Also fail on console messages that mention Content Security Policy. Under a strict policy a blocked third-party fetch produces only console messages and no `request` event, so a request-only listener would pass while the app tries to send data out.
- Assert the privacy statement is visible (`toBeVisible`) before any file is loaded, so removing it fails the build.
- A file over the size limit stated in the app (50 MB by default) is refused with a one-line error before parsing; check `file.size` before reading. Test it with a valid file padded just over the limit, written to disk (Playwright refuses in-memory buffers over 50 MB).
- Prove the test can fail: add a deliberate fetch of user-derived data to an origin the policy does not allow, see the test go red, then remove it. Record that you did.

## Privacy controls

- Content-Security-Policy (stated here once): `default-src 'self'; connect-src 'self'; img-src 'self' data:`; under a named-services policy, add exactly those origins to `connect-src` and nothing else. Only if the app uses Rust compiled to WebAssembly, add `script-src 'self' 'wasm-unsafe-eval'`; never otherwise. Generate the policy once and emit it as a meta tag in the built `index.html` and as a header snippet (`csp-header.txt`, or `preview.headers` in `vite.config.ts` to test it locally). Delivery: `references/deploy.md`.
- Forbidden at runtime, whatever the policy: analytics, CDN scripts, runtime web fonts (bundle fonts into the build), and any `fetch` carrying user data.
- Show a visible privacy statement matching the actual data flow, and state the accepted formats, size limit (about 50 MB, parsed in memory) and genome build before upload.
- Errors, labels, keyboard operation and non-colour encodings: `references/accessibility-theming.md`.

## Test files and independent checks

- Test input files are small, hand-written or simulated, with a README recording provenance and the expected values worked out by hand (`bio-test-files`). Never real restricted data (`bio-data-policy`).
- Write unit tests only where an independent check exists (`bio-tdd`); no tests of React components alone. When a part moves to WebAssembly, the TypeScript version stays as the independent check until the new module matches it. Timing claims go in the spec, not the test suite.
- Shipped precomputed data files carry provenance (tool, version, reference build, date, checksum), shown in the app (`bio-repro`): `references/provenance.md`.

## Data contract

Write one contract per table or view before building it: its columns, units, filters and n (what is counted, and per what). The test file and its expected values trace to that contract, and a change to a column or filter changes the contract first. Keep contracts in the spec or a `docs/` file the test README links to.

## Comparison with a reference tool

Each parser or scorer gets one Vitest test that runs a reference tool on a shared test file (`execFileSync` from `node:child_process`) and compares with the module's output; the reference is `bedtools`, `samtools` or an awk or Python script sharing no code with the module (`bio-tdd`, level 4).

- Pin the reference version and record it in the test README. The test needs Node typings (`@types/node` and `node` in `types`) or `tsc` fails; nothing Node-specific enters the bundle.
- Design the test file to hold the cells where implementations differ: overlapping, nested and book-ended intervals, a zero-length interval, two contigs, both strands. Run the reference on those first and read what it does; where it is wrong or ambiguous, use a hand-worked value.
- Prove the test can fail (`bio-tdd`): break the scorer on purpose (count overlaps twice, shift a length by one), see it go red, and restore.

## Rust and WebAssembly

Use TypeScript first. Only if a timed run of parse plus score on the largest accepted input (median of 5 runs in the slowest target browser) takes over about 2 s, and a Web Worker or better algorithm does not fix it, move that part to Rust compiled to WebAssembly (browser-runnable compiled code), following `bio-rust-tool`, with the same test file and reference and the `wasm-unsafe-eval` policy above.

## Coordinates and drawing

`coords.ts` is the only module that knows external conventions. The internal interval is a typed record (contig, `start0`, `end` half-open, strand enum) built from BED (0-based) or VCF/GFF (1-based) text; the view and scoring accept only that type. A constant lists the accepted build and contig names with lengths, and a mismatch fails with one line stating what was expected and what was found (for example "expected GRCh38 contigs named chr1 to chrM, found contig 1 on line 3"). Strand flips happen once, here. The app never guesses a mapping or strips `chr` silently. Display text is made here too, so it can be compared with the test-file README: BED `chr1 0 10` shows as bases 1 to 10, and the last base of a contig of length L is internal `L - 1`, shown as `L`. General rules: `bio-conventions`.

Boundary tests (Vitest, expected values hand-worked in the test README): first base, last base of a contig, a zero-length interval, a minus-strand flip, wrong build, wrong contig style, an out-of-range position; plus one Playwright assertion that the rendered position text equals the hand-verified string.

Draw custom Canvas or SVG from one view module with a single position-to-pixel function that every mark, tick and hit test uses; minus-strand features flip through it, not a separate formula. It takes internal positions only. Test it on hand-checked pixels at the first base, last base and a strand flip. Marks take colours from the tokens (`references/accessibility-theming.md`), never literals.

## References

- `references/deploy.md`: GitHub Pages workflow, build outputs, base path.
- `references/accessibility-theming.md`: contrast, keyboard, input errors.
- `references/provenance.md`: shipped data provenance, built-copy checksum step.
