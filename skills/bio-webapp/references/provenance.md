# Shipped data provenance

A data file the app ships (in `public/`, served from the app's own origin so the CSP and egress test are unaffected) sits beside a provenance JSON with `file`, `tool`, `version`, `build`, `date` and `sha256`. The app fetches the JSON and shows the values next to the results, with the checksum in full (`bio-repro`).

- Vitest: the recorded checksum equals the SHA-256 of the file on disk (`node:crypto`), and the record has every field.
- Playwright: the page shows each value, and the expected checksum is computed in the test from the file, not read back from the JSON.
- Prove it can fail: change one byte of the data file without updating the record; both tests must go red. Restore, and see both green.
- Built copy: the build can alter a file in `public/`, so a `verify:dist` script (Node, `node:crypto`) also hashes each shipped data file in the built static folder (`dist/`) and compares it with the recorded `sha256`; a mismatch or missing file exits non-zero. The deploy workflow runs it, see `deploy.md`. Test it the same way: alter one byte of a file in `dist/` and it must fail, then rebuild and it must pass.
- The hash is an integrity check against accidental drift or the build altering the file. It does not prove who produced the file or that the record is honest: anyone who can change the file can change the record, so do not describe it as tamper-proofing.
- Reviewers check this on the scientific axis (`bio-review`).
