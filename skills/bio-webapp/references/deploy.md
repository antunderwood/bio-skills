# Deploy

Default: a GitHub Actions workflow that publishes `dist/` to GitHub Pages. Otherwise any static host serves `dist/` plus the CSP header snippet. Do not prescribe a host beyond this default.

The workflow has two jobs. The `build` job runs `npm ci` (never `npm install`), Vitest, the build, installs Chromium and runs the Playwright egress test against the built app. Publishing is a separate `deploy` job with `needs: build`, so a red egress test stops the release before publishing. `verify:dist` (see `provenance.md`) runs right after the build and fails the job on a checksum mismatch, so nothing is published. Shape (pin action versions that are current when you write it):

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

**Build outputs.** The build emits the static folder plus `dist/csp-header.txt`, one line `Content-Security-Policy: <value>` for any host with a headers file or server config. The policy itself is stated once, under Privacy controls in `SKILL.md`. Keep it in one source (a small `csp.ts` exporting the string) that a small Vite plugin uses three ways: `transformIndexHtml` injects the meta tag, `generateBundle` emits `csp-header.txt`, and `preview.headers` can serve it locally. Do not also hand-write the meta tag in `index.html`, or the two copies drift. The snippet is deployed with the site and is harmless there.

**Base path.** A project site lives at `/<repo>/`, not `/`. The default `base: "./"` already works under any path; `BASE_PATH` (`/` or `/<repo>/`, with leading and trailing slash) overrides it for a host that wants an absolute base, and the workflow sets it from the repository name. The Playwright config reads the same `BASE_PATH` for `baseURL` and the `vite preview --base` argument, and tests navigate with `goto("./")` and relative file names, never a leading slash, so the egress test exercises the app under the path it will be published at. Fetches in the app use relative URLs (`./file.json`).

**Pages and CSP.** GitHub Pages cannot set response headers, so on Pages the policy applies only as a meta tag. That is weaker: it cannot cover framing and starts only after the document parses. The egress test is therefore the primary proof there, which is why it gates the deploy job. A host that can set headers delivers a real header from `csp-header.txt` and is the stronger option; the egress test still runs.
