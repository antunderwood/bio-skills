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
index.html                  # strict CSP meta tag, no third-party origins
vite.config.ts / tsconfig.json (strict) / playwright.config.ts
src/
    coords.ts               # boundary: external convention to internal types
    parse.ts                # text to typed records; errors name the line
    score.ts                # pure science over typed records
    main.tsx                # thin UI: file input, status line, output
    theme.ts                # colour and type tokens (bio-figure-craft palette)
    *.test.ts               # Vitest, only where an independent oracle exists
tests/
    app.spec.ts             # the Playwright seam
    fixtures/               # hand-written files plus README with provenance
```

## Commands

- Scaffold by hand or with `npm create vite` (react-ts template), then delete the demo. Commit the lock file; CI uses `npm ci`, never `npm install`. Use `engines` or `.nvmrc` to pin Node.
- Dev dependencies: `vite @vitejs/plugin-react typescript vitest @playwright/test`; runtime: `react react-dom`.
- Scripts: `build` (`tsc && vite build`, output in `dist/`), `test` (Vitest), `e2e` (Playwright). Set `base: "./"` so the folder works under any path, including GitHub Pages project sites.
- Playwright `webServer` runs `vite preview` on a fixed port with `--strictPort`. Install browsers with `npx playwright install chromium` (about 100 MB; needs network once). In CI use `--with-deps`.
- Feedback loop: `npm test`, then `npm run build`, then `npm run e2e`. Verified end to end on a scratch scaffold: the build took about 1 s and the Playwright test about 2 s.

## Egress test (the single seam)

One Playwright test runs against the built app (`vite preview`), loads a fixture through the file input, asserts the rendered expected value, and fails on any egress. It must finish in under 60 s.

- Record every `request` and `requestfailed` event whose URL is not the app's own origin (data URLs excepted).
- Also fail on console messages that mention Content Security Policy. With a strict CSP in place a blocked third-party fetch produced only console messages and no `request` event, and a request-only listener passed while the app was trying to send data out (observed on a scratch scaffold, Chromium via Playwright). With the CSP absent the same fetch does appear as a request.
- Privacy statement: the test also asserts the privacy statement is visible (`toBeVisible` on its text) before any file is loaded, so removing or hiding it fails the build.
- Offline check, in the same test: after the page loads, call `context.setOffline(true)`, then load the fixture and assert the same expected value. This proves processing needs no network once loaded. A cold reload while offline is not promised without a service worker; do not add one unless the spec asks for it.
- Prove the test can fail, with the CSP present and absent: add a deliberate third-party fetch of user-derived data, see the test red in both cases (console message when blocked, request event when not), then remove it. Also confirm it is green on the clean scaffold in both cases. Record that you did, and which cases.

## Privacy controls

- Content-Security-Policy, default: `default-src 'self'; connect-src 'self'; img-src 'self' data:`, with no third-party origins. Only if the app uses Rust compiled to WebAssembly, use `default-src 'self'; connect-src 'self'; img-src 'self' data:; script-src 'self' 'wasm-unsafe-eval'`; never add it otherwise. Generate the policy once and emit it both as a meta tag in `index.html` and as a header snippet (for example the `Content-Security-Policy` value in a host headers file, or `preview.headers` in `vite.config.ts` to test it locally).
- Verified on a scratch scaffold: the same policy delivered as a header (meta tag removed) lets the app work and blocks a deliberate third-party fetch, and the egress test goes red on it via the console message.
- GitHub Pages cannot set headers, so a meta tag is all it allows (weaker: it cannot cover framing and starts only after the document parses). Hosts with a headers file give a stronger result. On Pages the egress test is the primary proof. Do not prescribe a host.
- Forbidden at runtime: analytics, CDN scripts, runtime web fonts (bundle fonts into the build if needed), and any `fetch` of user data.
- Show a visible privacy statement in the app that matches the actual data flow, and state the accepted formats, size limit (about 50 MB, parsed in memory) and genome build before upload.
- Errors for malformed files are one line naming the line (and column where known). Controls are labelled and keyboard operable; never encode meaning by colour alone.

## Fixtures and oracles

- Fixtures are small, hand-written or simulated, with a README recording provenance and the expected values worked out by hand (`bio-fixtures`). Never real restricted data (`bio-data-policy`).
- Expected values for parsers and scores come from an independent oracle: hand calculation, or a Python or Rust reference tool run on the same fixture. Never recompute the value with the code under test. Write boundary cases by hand: first base, last base, strand flips, empty file, malformed line.
- Shipped precomputed data files carry provenance (tool, version, reference build, date, checksum), shown in the app (`bio-repro`).
- Unit tests only where an oracle exists; no tests of React components alone.

## Rust and WebAssembly

Use TypeScript first. Move parsing or scoring to Rust compiled to WebAssembly only when a measurement on a realistic fixture shows the TypeScript path too slow (state the threshold in the spec). Follow `bio-rust-tool` for the crate, including differential tests against a reference tool.

## Coordinates

`coords.ts` is the only module that knows about external conventions (`bio-conventions`). It owns four things:

- **Base convention:** parse and format 0-based half-open and 1-based closed here only. Internal types carry one convention, and the genome view and scoring never see the other.
- **Declared build and contig set:** a constant naming the accepted build (for example GRCh38) and its contigs with lengths, shown in the app before upload. The boundary rejects input that declares another build, uses another naming style (`chr1` against `1`, `chrM` against `MT`), names an unknown contig, or has a position beyond the contig length. The error is one line stating what was expected and what was found, and the app never guesses a mapping or strips `chr` silently.
- **Strand:** an enum (`+`, `-`, unknown). Flips happen here, once.
- **Display text:** positions on screen are formatted here, in the convention the user expects (usually 1-based), so what is shown can be compared directly with the fixture README.

Boundary tests (Vitest, expected values worked out by hand in the fixture README, never recomputed by the code): first base, last base of a contig, a zero-length interval, a minus-strand flip, wrong build, wrong contig style, and an out-of-range position. Add one Playwright assertion that the rendered position text equals the hand-verified expected string.

Verified on a scratch app (coordinates): 19 Vitest cases and 2 Playwright tests passed against a toy build with hand-worked expected values (first base at 0 px, last base at 499.5 px on a 500 px view of a 1000 base contig, flipped view mirrored). Breaking the 1-based shift and the flip together turned 7 tests red (applied together, not separately). A toy build keeps the fixture free of unverified real coordinates; a real app takes contig lengths from the reference's chrom.sizes and records the source.

## Genome views and theming

Draw custom Canvas or SVG from one view module with a single position-to-pixel function, and have every mark, axis tick and hit test go through it, so there is no second mapping to drift. A minus-strand feature flips by drawing from the same function, not by a separate formula. The function takes internal positions only and never converts conventions. Test it on hand-checked pixels at the first base, the last base and a strand flip. Take colours and type from `theme.ts` with a colour-blind-safe default; a brand is a tokens swap, not a component change.

## Deploy

Default: a GitHub Actions workflow running `npm ci`, tests, build and e2e, then publishing `dist/` to GitHub Pages. Otherwise any static host serves `dist/` plus the CSP header snippet.
