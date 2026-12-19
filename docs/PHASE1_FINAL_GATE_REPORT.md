# ✅ PHASE 1 FINAL GATE AUDIT — checkpoint package (DO NOT MERGE)

**Audit date:** 2026-12-18 (workspace local date) · **Repository:** `lya171280-cmd/coastal-racer`
**Audited branch:** `phase1/baseline` · **Base:** `main` (unchanged — see §1)

> **Gate disposition:** the Phase 1 checkpoint package is complete and independently verified (branch state, documentation, CI on the code HEAD, APK, bundle + restore test, Drive backup — all below). **Phase 1 acceptance is NOT claimed complete**: T1.9 remains BLOCKED, D1 remains NO DECISION, and T1.14 (merge → tag → mirror) remains **PENDING explicit user approval**. **No merge was performed, no release tag was created, and Phase 2 has NOT started.**

## 1. Branch state (verified against the remote)

| Item | Value |
|---|---|
| Remote `main` HEAD | `a17b3f47073ce9e177cbf82baa5b55273230eb7b` — **unchanged throughout Phase 1** |
| Remote `phase1/baseline` HEAD at audit start | `23ef611ba7ed2a62b9711da3a04d896e069dc646` (T1.9-retry evidence commit) |
| Local clone HEAD at audit start | `23ef611…` — **equals remote HEAD**; working tree **clean** (0 porcelain lines) |
| Commits on `phase1/baseline` beyond `main` | 54 |
| Audit reconciliation commit | `88e72c5d22c900a4f0908f0daf211397268db043` (docs-only: 2 stale status lines in `PHASE1_PROGRESS.md` + 1 PENDING-example line in `TOOLCHAIN.md`; pushed and verified during this audit) |
| Final remote HEAD after this report | the commit adding this file (child of `88e72c5…`; docs-only — CI paths-ignore applies, see §3) |

Plugin/production-state verification on the audited HEAD:

- `addons/` contains exactly: `gdUnit4`, `gevp`, `jolt_kit`, `phantom_camera`, `proton_scatter`.
- `project.godot` has **no `[editor_plugins]` section** — no editor plugin is enabled in production (gdUnit4 is executed via its headless command-line tool, per D3). Renderer remains `forward_plus`.
- **No Terrain3D or HTerrain folder exists in production** (`addons/terrain_3d`, HTerrain paths absent); no production terrain scene or renderer setting was modified by any T1.9 attempt (all plugin work was in disposable copies).
- The four T1.11 shortlist plugins remain **staged disabled** (D4); Terrain3D remains excluded (D2).

## 2. Task statuses (T1.1–T1.14)

| Task | Status | Note |
|---|---|---|
| T1.1 Starting point + branch | ✅ DONE | Branch created from `a17b3f4…` and pushed |
| T1.2 Tracking document | ✅ DONE | `docs/PHASE1_PROGRESS.md` |
| T1.3 Toolchain recipe | ✅ DONE | `docs/TOOLCHAIN.md` (pins + CI evidence) |
| T1.4 `.godot/` untracking | ✅ DONE | Checkpoint commit, local files preserved |
| T1.5 Android preset (export_presets.cfg) | ✅ DONE | arm64 preset; CI export green (§3) |
| T1.6 Asset recovery (Routes A→B→C) | ✅ DONE | Strict zero-ERROR import gate (run 50270416148) |
| T1.7 Baseline defect fixes | ✅ DONE | 7 race-runtime defects fixed in separate commits; race 0 ERRORs |
| T1.8 Renderer A/B (D1) | ✅ DONE (benchmark) / ⛔ selection DEFERRED | **D1 = NO DECISION** (llvmpipe-only null result; real-GPU benchmark required) |
| T1.9 Terrain3D GUI retest (D2) | ⛔ **BLOCKED** | Original sandbox attempt + 2026-12-19 virtual-desktop retry both BLOCKED (automation unreliable; no Terrain3D defect reproduced). Evidence: `docs/evidence/phase1/terrain3d_gui_test/` + `retry_2026-12-19/RETRY_REPORT.md` |
| T1.10 gdUnit4 + 5 smoke tests (D3) | ✅ DONE | **D3 = DECIDED** (exactly one framework); 5/5 evidence in §3 |
| T1.11 Shortlist plugins staged (D4) | ✅ DONE (staged) | **D4 = STAGED — DISABLED**; copied ≠ works |
| T1.12 Asset ledger v1 | ✅ DONE | `docs/ASSET_LEDGER.md` |
| T1.13 CI on `phase1/baseline` | ✅ DONE | Import + gdUnit + Android export jobs (§3) |
| T1.14 Checkpoint: merge → tag + bundle + Drive mirror | ⏳ **PENDING USER APPROVAL** | This audit prepares the package; merge/tag explicitly **not** performed |

Documentation reconciliation (§2 of the audit brief): `PHASE1_PROGRESS.md`, `DECISIONS.md`, `TOOLCHAIN.md`, `ASSET_LEDGER.md`, `PLUGIN_SHORTLIST.md` were reviewed against the branch. D1 NO DECISION, D2 BLOCKED, D3 DECIDED (5/5), D4 STAGED-DISABLED, T1.9 BLOCKED and T1.14 PENDING all confirmed as recorded. Two factual corrections were made (`88e72c5…`): the carried-over Phase-0 bullets claiming CI “not yet run anywhere” and the Gradle first build as a pending acceptance item were updated to record T1.13 closure, and the `TOOLCHAIN.md` PENDING-label examples no longer list the completed CI first run / real-preset export. No other inconsistencies were found; no decision status was altered. (The unchecked checklist line “`DECISIONS.md`: renderer, terrain engine, test framework, Blender version” correctly remains open while D1/D2 are unresolved.)

## 3. CI evidence — exact final code HEAD

Workflow `.github/workflows/ci.yml` triggers on `phase1/**` pushes (docs-only pushes are ignored by `paths-ignore`, by design). The code HEAD `23ef611…` (identical code to candidate `88e72c5…`, which differs only in two `.md` status lines) was verified by:

- **Run ID:** **50444463115** · **Conclusion:** ✅ **success** (both jobs) · created 2026-12-19T04:39:28Z
- **Artifact `import-log-23ef611ba7ed2a62b9711da3a04d896e069dc646`** (8,219 B): import log + gdUnit log + versions.
- **Artifact `debug-apk-23ef611ba7ed2a62b9711da3a04d896e069dc646`** (239,727,214 B): APK + `verification-report.txt` + `badging.txt` + `apksigner.txt` + export/import logs.

Job results (from the authenticated job logs):

- **Clean headless import:** `import exit: 0 | ERROR total: 0` (zero required; allowlist removed at T1.6) — in **both** jobs.
- **gdUnit4 (headless):** `Overall Summary: 5 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`; suites 4/4, cases **5/5**, runner exit 0, no `SCRIPT ERROR` lines (job gate fails otherwise). Suites: `test_autoloads` (init/data consistency), `test_title_screen` (**title headless check**), `test_race_scene` + `test_race_flow` (**race headless checks**: scene build incl. player/8 checkpoints/HUD, countdown/checkpoint state machine, pay-once rewards) — all PASSED.
- **Android debug export:** preset export succeeded; in-job `Verify APK (aapt2 + apksigner, recorded)` step passed, including greps for `package: name='com.coastal.racer'` and `native-code: 'arm64-v8a'`; ephemeral in-job debug keystore (no secrets in git).

### APK verification (CI-recorded + independently re-run locally)

APK: `_builds/coastal_racer_phase1_debug.apk` — **244,470,268 B**, SHA-256 `339e0880a0c0241f51bd6667188acd4474d45815c0e855f874ebf925d5eefe24` (CI-recorded hash == hash of the downloaded artifact file).

CI-recorded badging: `package: name='com.coastal.racer' versionCode='1' versionName='0.3.0' compileSdkVersion='36'`, `minSdkVersion:'24'`, `targetSdkVersion:'36'`, `native-code: 'arm64-v8a'`; signer `CN=Coastal Racer Debug`, cert SHA-256 `58f2b6ae52c7d956c8bec0969f123c76a2ef651b170fb8432357a22b7e550a95`, SHA-1 `6020efeff5d892a6941fca8112d926619faed635`, MD5 `60786287ae22005e2271b808dc32b295`.

Independent local re-verification during this audit (Android build-tools 36.1.0 `aapt2`/`apksigner` run on the downloaded CI APK): `aapt2 dump badging` exit 0 with output **identical** to CI `badging.txt`; `apksigner verify --print-certs` exit 0 with output **identical** to CI `apksigner.txt`. ✅

## 4. Independent backup (bundle + manifest + restore test + Drive)

| Item | Value |
|---|---|
| Bundle | `coastal_racer_phase1_baseline_88e72c5_2026-12-18.bundle` |
| Bundle HEADs | `phase1/baseline` + `HEAD` = `88e72c5d22c900a4f0908f0daf211397268db043`; `main` = `a17b3f47073ce9e177cbf82baa5b55273230eb7b` (complete history, `git bundle verify` OK) |
| Bundle size | **298,577,123 B** |
| Bundle SHA-256 | `d7f41a34261869f949dcb42f42157362451352bec71aa57f12dfc19ff444d259` |
| Manifest | `SHA256_MANIFEST_coastal_racer_phase1_baseline_88e72c5_2026-12-18.txt` (646 B; SHA-256 `240a9e79760489e05c385f06ab90f12995a6f2ecf8e5bd935772f1005e9d490b`) — entries: bundle + 4 parts; `sha256sum -c` → **all OK** |
| Parts (90 MiB split for the 100 MB connector limit) | part1 94,371,840 B `ba2d9e3f…`; part2 94,371,840 B `5b0094ff…`; part3 94,371,840 B `e13b3bae…`; part4 15,461,603 B `4553160b…`; reassembly (`cat part1..4`) SHA-256 == bundle SHA-256 ✅ |
| Restore test | Cloned from the bundle into a clean directory → checked out `phase1/baseline` == `88e72c5…`, `main` == `a17b3f4…`, working tree clean, **`git fsck --full` exit 0** ✅ |
| Drive folder | *Coastal Racer Backups* (`1UPskMxB2SlAaj7hhrGqfEbbI4-REqp2q`) — the existing Phase-0 backup folder |
| Drive uploads (verified) | part1 `1pZxsmmS6lS5Mr5TKeDH7w3kuYJGuqkkb`, part2 `1Wa1_QOdFOmq24gqDB2kbBp2oC4lFQIMf`, part3 `1EyNGvWDXenjpVQFNdZTVj-83QZgOrewF`, part4 `18WGHOeIwvhI-eb7Gpttw2tz9GqBSxSqS`, manifest `1fMNLyaIuvGQCERNqQCHjv0Gt4m1F-vZu` — **`get_file` size + `md5Checksum` + `sha256Checksum` exact match with local files for all 5** ✅ |

## 5. Remaining risks and blockers

1. **T1.9 / D2 BLOCKED:** no terrain engine is selected and none is installed in production; Terrain3D validation (GUI activation, heightmap import, Android export) and HTerrain (licence unverified) both remain open items for a future, properly equipped attempt (see the retry report's automation-fix list).
2. **D1 NO DECISION:** renderer remains `forward_plus` without a real-GPU/device benchmark; the llvmpipe A/B was a null result and proves nothing about device performance.
3. **Staged plugins unadopted (D4):** ProtonScatter/PhantomCamera/JoltKit/GEVP are copied but disabled and unproven in-game; adoption remains gated per plugin. (Noted during the T1.9 retry: in a fresh GUI-editor scan the staged GEVP folder can surface a global-class conflict error; CI import stays at 0 ERRORs with everything disabled — adoption must resolve this first.)
4. **CI artifacts expire** (14-day retention): the durable records are this report, the branch, and the Drive bundle + manifest above — not the Actions artifacts.
5. **Sandbox limits:** no local Godot/GPU in the audit sandbox; all runtime/export proof is CI-based (llvmpipe-class rendering in CI import/gdUnit steps is headless-logic only, no visual assertions).
6. Minor carry-overs: ffmpeg unpinned/absent in sandbox; project preset uses `use_gradle_build=false` (Gradle-builder path untested); per-asset Blender round-trip records incomplete.
7. **Credential hygiene:** a repo PAT was supplied in-session to push this audit's commits and read CI logs/artifacts; it was used only for those operations and kept out of git — the owner should revoke/rotate it now that the gate is complete.

## 6. Explicit stop statement

**Phase 2 has NOT started.** No merge into `main` was performed, no Phase 1 release tag was created, repository visibility/permissions were not changed, and no original assets were deleted or moved. `main` remains at `a17b3f47073ce9e177cbf82baa5b55273230eb7b`. The merge (and tag + mirror steps of T1.14) remain subject to explicit user approval.

*Recorded 2026-12-18 during the Phase 1 final gate audit. This report prepares the checkpoint package; it does not close T1.9, decide D1/D2, adopt any plugin, or approve the merge.*
