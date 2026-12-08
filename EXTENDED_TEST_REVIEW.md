# SWI-SEAM / swi-firefly-memory — Test Review & Extended Suite Report

Date: 2026-12-07 · Scope: the uploaded `swi-firefly-memory__6_.zip` (africa.swi-sms.si workspace)
Governance posture is unchanged by this work: PROVEN=NO, SEALED=NO, PRODUCTION_AUTHORIZED=NO, ISO_CONFORMITY=NOT_ESTABLISHED.

## 1. What was observed (baseline, original tests, unmodified)

| Check | Result |
|---|---|
| `npm run lint` (tsc --noEmit) | clean |
| `tests/verifyKernel.ts` | 7/7 pass |
| `tests/runIsoPackPresentKernelTests.ts` | 6/6 pass |
| `generateIsoReleaseArtifacts.ts --verify-replay-only` | 14/14 replay parity |
| `sha256sum -c SHA256SUMS.txt` on the fresh zip | 15 files OK; 3 listed `dist/*` files absent from the archive |

The original tests import only three source modules: `swiGoverningKernel`, `execHoldLock`, `isoClaimValidator`.
Not imported by any original test: `executionGate3`, `executionState`, `cekEngine`, `apiFetch`, `common/schemas`,
`data/swiCekKernelBundle`, and every route in `server.ts`. Also still uncovered (browser-only APIs, not addressed here):
`hardwareBinding`, `AuditExport`, `africaDeploymentExport`, and all React components.

## 2. What was added

`tests/extended/*` + `tests/runExtendedTests.ts` + `run_extended_tests.sh/.bat` (new files only; no existing file edited,
so `SHA256SUMS.txt` and `BUILD_MANIFEST.json` still verify).

* 147 tests: **116 pass, 0 fail, 31 known-issue** (tests that encode the *correct* behaviour and currently fail because of a defect).
* Techniques: unit, role-matrix, seeded property/fuzz (2000 + 1000 + 400 + 300 cases), metamorphic ("adding a violation never improves the decision"), state-machine sequencing, live HTTP tests against a spawned `server.ts`, repo-integrity checks.
* Known-issue tests do not break CI. If one starts passing the runner prints `FIXED` so the tag can be removed. `--strict` makes them fail.
* Run: `./run_extended_tests.sh` (all) · `--no-server` (unit only) · `--strict`.
* Each known-issue failure was checked individually to confirm it fails for the stated reason, not through a test bug.

## 3. Findings (observed in code/tests; severity is my judgement)

HIGH
* **K-03 / K-03h / K-02** — authority is self-asserted. Any string of ≥6 chars is accepted as an "authority token"; role is supplied by the caller; `allowedPurposes` is never enforced (a `Child` with purpose `hold_release` gets `PASS`). Over HTTP, an anonymous caller can ingest, release or seal the EXEC_HOLD_LOCK. The "role alone never confers permission" claim is therefore not enforced by the code.
* **K-01** — `reduceSwiSpinePrecedence([])` returns `PASS/PERMIT` (fail-open on no evidence). Should be `UNKNOWN`.
* **K-18** — audit `seq` is `log.length+1` and the log is trimmed to 100, so after 100 entries every record gets seq 101 and history is dropped. This contradicts the monotonic append-only serial invariant the ISO 5338 test says it verifies.
* **K-20** — `sealHold` has no in-flight check and `completeSingleExecution*` unconditionally sets state, so a SEALED session reverts to HOLD_FOR_REVIEW and can be released.
* **K-10 / K-10b** — `executionState` has no state-machine guard: CANCELLED→EXECUTED, repeated approve, and EXECUTED→CANCELLED are all allowed.
* **K-13 / K-13b** — fields named `sha256`, `SHA256:` root signature and proof `signature` come from `deterministicHex` (FNV-1a + LCG), not SHA-256. Its output depends on a single 32-bit state: `seed-412789` and `seed-649192` give an identical 64-hex "signature". Labelling is misleading for an evidence feature.

MEDIUM
* K-06 `executionGate3`: per-contributor cap 0.3333 vs threshold 0.6667 makes the documented "2/3" quorum unreachable (two perfect scores = 0.6666 → HALT). K-07: the Firefly contribution is never evaluated.
* K-05 / K-05b: bypass detection is a fixed regex list; trivial paraphrase or a zero-width character evades it and the result is `PERMIT`.
* K-11: `cekEngine` uses `tok.includes(kw)`; "embrace" scores as "race" (quality 0.70 → 0.46), "pharmacy" as "harm", "latest" as "test".
* K-14: "64-char hex" checks only test length (`'g'*64` passes). K-17: `getSnapshot()` returns the live audit array. K-21: an active court hold returns ESCALATE before the bank-segregation HALT is evaluated. K-23: `/api/replay/import` returns `status: VALID` for any body.
* K-24: `trust proxy = 1` + XFF-keyed rate limits are bypassable if Node is reachable without a trusted proxy in front (deployment-dependent; I did not test the real hosting setup).

LOW / INFO: K-04 negated policy text is refused (over-blocking), K-08 empty `receiptId` accepted, K-09 unreachable decision values, K-12 JSON `null`, K-15 validator throws on `null`, K-16 hard-coded audit narrative, K-19 completion without acquire, K-21b, K-22 `SHA256SUMS.txt` lists `dist/*` not in the archive.

Process note: running `runIsoPackPresentKernelTests.ts` rewrites four hashed files (`reports/ISO_PACK_PRESENT_KERNEL_TESTS.*`, `public/swi-iso-proof.json`, `public/iso_pack_present_kernel_tests.json`), so `sha256sum -c` fails after any test run until `rebuild.sh` regenerates the sums. The extended suite does not touch hashed files.

## 4. Not done / limits

* Source code was **not** modified; defects are reported and encoded as tests, not fixed.
* `run_all_tests.sh` / `package.json` were left alone because both are hashed in `SHA256SUMS.txt`/`BUILD_MANIFEST.json`. To wire the suite in, add one line to `run_all_tests.sh` and re-run `rebuild.sh` to regenerate the sums.
* No browser/WebAuthn, React, real SMTP, real Gemini, or GitHub-network paths were exercised.
* K-24 and the K-03h exposure depend on how the app is deployed; with real authentication in front, severity drops.

## 5. Suggested fix order
K-03/K-02/K-03h (real authn/authz) → K-01 → K-18 → K-20 + K-10 (state-machine guards) → K-13 (use `crypto.subtle`/SHA-256, rename or relabel mock proofs) → K-06/K-07 → rest.
Then delete each `knownIssue` tag as its test goes green.
