---
name: bio-webapp
description: Conventions for static, client-side web apps for biological data using React, TypeScript, Vite, Vitest and Playwright: layout, typed parsing and scoring modules, fixtures with provenance, and a network-egress test proving user data never leaves the browser. Use when creating or changing a web app.
---

# bio-webapp

Static, client-side apps only: no backend, and user data never leaves the browser. The build output is one static folder. Large indexed inputs (BAM, CRAM, bigWig) and anything needing a server are out of scope; stop and tell the human.

## Layout

Parsing and scoring are typed modules with no React or DOM imports; the UI only calls them. All convention handling (0 or 1-based, build, contig names, strand) lives in one boundary module (`bio-conventions`); the rest of the app sees one internal convention.

```
package.json / package-lock.json   # one package manager, chosen in the grill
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
    *.test.ts               # Vitest, only where an independent oracle exists
tests/
    app.spec.ts             # the Playwright seam
    fixtures/               # hand-written files plus README with provenance
```

## Commands

- Scaffold by hand or with `npm create vite` (react-ts template), then delete the demo. Commit the lock file; CI uses `npm ci`, never `npm install`. Commit a `.nvmrc` holding the Node version (for example `22`): the Pages workflow reads it with `node-version-file`, so it is the one place Node is pinned.
- Dev dependencies: `vite @vitejs/plugin-react typescript vitest @playwright/test`; runtime: `react react-dom`.
- Scripts: `build` (`tsc && vite build`, output in `dist/`), `test` (Vitest), `e2e` (Playwright). Set `base: "./"` so the folder works under any path; `BASE_PATH` is in `references/deploy.md`.
- Playwright `webServer` runs `vite preview` on a fixed port with `--strictPort`. Install browsers with `npx playwright install chromium` (about 100 MB; needs network once). In CI use `--with-deps`.
- Tracer bullet first: before deepening anything, get one fixture file through to one rendered value, end to end (file input, parse, score, displayed number) in under 60 seconds of test time. That is the egress test below at its thinnest; add formats, views and styling only after it is green.
- Feedback loop: `npm test`, then `npm run build`, then `npm run e2e`.

## Egress test (the single seam)

One Playwright test runs against the built app (`vite preview`), loads a fixture through the file input, asserts the rendered expected value, and fails on any egress. It must finish in under 60 s.

- Record every `request` and `requestfailed` event whose URL is not the app's own origin (data URLs excepted).
- Also fail on console messages that mention Content Security Policy. Under a strict CSP a blocked third-party fetch produces only console messages and no `request` event, so a request-only listener passes while the app is trying to send data out. With the CSP absent the same fetch does appear as a request.
- Privacy statement: the test also asserts the privacy statement is visible (`toBeVisible` on its text) before any file is loaded, so removing or hiding it fails the build.
- Offline check, in the same test: after the page loads, call `context.setOffline(true)`, then load the fixture and assert the same expected value. This proves processing after first load only: it says nothing about the first load itself, which needs the network. A cold reload while offline is not promised without a service worker; do not add one unless the spec asks for it.
- Oversize rule: a file over the size limit stated in the app (50 MB by default) is refused with a one-line error before parsing, and a Playwright test asserts it with a valid file padded just over the limit (so a parse would visibly succeed). Check `file.size` before reading the file. Playwright refuses in-memory buffers over 50 MB in `setInputFiles`, so write the padded file to disk and pass its path.
- Prove the test can fail, with the CSP present and absent: add a deliberate third-party fetch of user-derived data, see the test red in both cases (console message when blocked, request event when not), then remove it. Also confirm it is green on the clean scaffold in both cases. Record that you did, and which cases.

## Privacy controls

- Content-Security-Policy, default (stated here once): `default-src 'self'; connect-src 'self'; img-src 'self' data:`, with no third-party origins. Only if the app uses Rust compiled to WebAssembly, use `default-src 'self'; connect-src 'self'; img-src 'self' data:; script-src 'self' 'wasm-unsafe-eval'`; never add it otherwise. Generate the policy once and emit it both as a meta tag in the built `index.html` and as a host-agnostic header snippet (`csp-header.txt`, or `preview.headers` in `vite.config.ts` to test it locally). Delivery, and why the egress test is the primary proof on GitHub Pages: `references/deploy.md`.
- Forbidden at runtime: analytics, CDN scripts, runtime web fonts (bundle fonts into the build if needed), and any `fetch` of user data.
- Show a visible privacy statement in the app that matches the actual data flow, and state the accepted formats, size limit (about 50 MB, parsed in memory) and genome build before upload.
- Errors, labels, keyboard operation and non-colour encodings: `references/accessibility-theming.md`.

## Fixtures and oracles

- Fixtures are small, hand-written or simulated, with a README recording provenance and the expected values worked out by hand (`bio-fixtures`). Never real restricted data (`bio-data-policy`).
- Oracle rules, including TypeScript and WASM expected values: `bio-tdd` (browser seam section). Unit tests only where an oracle exists; no tests of React components alone.
- Shipped precomputed data files carry provenance (tool, version, reference build, date, checksum), shown in the app (`bio-repro`): `references/provenance.md`.

## Data contract

Write one contract per table or view before building it: its columns, units, filters and n (what is counted, and per what). The fixture and its expected values trace to that contract, and a change to a column or filter changes the contract first. Keep contracts in the spec or a `docs/` file the fixture README links to, not only in code.

## Differential tests

Each parser or scorer gets one Vitest differential test on a shared fixture (`bio-tdd`, oracle level 4, applied at the browser seam). It runs the reference in the test (`execFileSync` or `execSync` from `node:child_process`) and compares with the module's output; the reference is `bedtools`, `samtools` or an awk or Python script that shares no code with the module.

- Pin the reference version and record it in the fixture README. The test needs Node typings (`@types/node` and `node` in `types`), or `tsc` fails on the test file; the test is not imported by the app, so nothing Node-specific enters the bundle.
- Design the fixture to hold the cells that differ between implementations: overlapping, nested and book-ended intervals, a zero-length interval, two contigs, both strands. Run the reference on those cells first and read what it does (for example `bedtools merge` merges book-ended intervals and keeps a zero-length one as a zero-length record); where the tool is wrong or ambiguous, fall back to a hand-worked value.
- Red first: write the test before the scorer exists and see it fail. Then show it can fail for the right reason: mutate the scorer (count overlaps twice, or shift a length by one) and see it go red, then restore.
- Also add a Playwright assertion for the rendered value, so the module and the UI agree on the same reference-derived number.

## Rust and WebAssembly

Use TypeScript first. Move parsing or scoring to Rust compiled to WebAssembly only when a measurement on a realistic input shows the TypeScript path too slow. Write the trigger into the spec as a measurement, not a feeling:

- **What to time:** parse plus score on the largest input the app accepts (the size limit above, about 50 MB), in the slowest browser and device the spec targets, as the median of at least 5 runs after one warm-up. Time it in the browser, not only in Node.
- **Threshold:** state it in the spec; a default is more than 2 s from file chosen to result shown, or any single block of the main thread over 200 ms. Try a Web Worker and a faster algorithm in TypeScript first: they are cheaper than a second language.
- **Not a trigger:** a hunch, a benchmark on a tiny input, or a speed-up under about 2 times. Copying data into WASM memory and back counts in the timing.
- **If triggered:** follow `bio-rust-tool` for the crate and differential tests against a reference tool. Use the same shared fixture and the same reference as the TypeScript test, keep the TypeScript implementation until the Rust version is green against that oracle, and use the WASM CSP variant above (`wasm-unsafe-eval`).

## Coordinates

`coords.ts` is the only module that knows about external conventions; the typed interval, declared build and contigs, and display text follow `bio-conventions` (browser boundary examples). It also owns the strand enum (flips happen here, once) and builds every input error as one line stating what was expected and what was found. The app never guesses a mapping or strips `chr` silently.

Boundary tests (Vitest, expected values worked out by hand in the fixture README, never recomputed by the code): first base, last base of a contig, a zero-length interval, a minus-strand flip, wrong build, wrong contig style, and an out-of-range position. Add one Playwright assertion that the rendered position text equals the hand-verified expected string.

## Genome views and theming

Draw custom Canvas or SVG from one view module with a single position-to-pixel function, and have every mark, axis tick and hit test go through it, so there is no second mapping to drift. A minus-strand feature flips by drawing from the same function, not by a separate formula. The function takes internal positions only and never converts conventions. Test it on hand-checked pixels at the first base, the last base and a strand flip. Marks take their colours from the tokens (`references/accessibility-theming.md`), never literals.

## References

- Deploy, including the GitHub Pages workflow, build outputs and base path: `references/deploy.md`.
- Accessibility and theming, including contrast, keyboard and input errors: `references/accessibility-theming.md`.
- Shipped data provenance, including the built-copy checksum step: `references/provenance.md`.
