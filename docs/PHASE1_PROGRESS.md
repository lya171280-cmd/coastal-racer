# Phase 1 Progress — Baseline, toolchain, licences & repo hygiene

| | |
|---|---|
| **Phase 1 start date** | 2026-12-18 (user authorized Phase 1 start; Task 1 = open baseline branch) |
| **Base commit SHA** | `a17b3f47073ce9e177cbf82baa5b55273230eb7b` (exact `origin/main` at branch creation — verified before acting; tree clean) |
| **Branch** | `phase1/baseline` (created from the base commit above, pushed, remote HEAD verified = `a17b3f4…`; 36 commits, complete history) |
| **Roadmap source** | `DEVELOPMENT_ROADMAP.md` §6 "PHASE 1" + §7 evidence standards (Rev 2.1) |
| **Approvals basis** | A–L user-approved (see corrected `PHASE0_FINAL_GATE_REVIEW.md` §2). In particular: **B** renderer A/B before any selection; **C** Terrain3D GUI retest with HTerrain fallback on failure; **D** `.godot/` untracking at the appropriate Phase-1 checkpoint via `git rm --cached` only (files stay on disk, no history rewrite) — **not done yet**. |

> **Evidence rule (binding): no task is complete until its evidence exists AND its remote push is verified** (local HEAD = remote branch HEAD, files read back from GitHub). A push that cannot be verified is reported as NOT saved. No task below may be marked done on assertion alone.

## Phase 1 deliverables checklist (from DEVELOPMENT_ROADMAP.md §6 Phase 1)

- [x] Branch `phase1/baseline` from current `main` (`a17b3f4…`) — Task 1, verified on GitHub.
- [x] Pinned toolchain recipe `docs/TOOLCHAIN.md` (Task 2, commit `daea4ff0efb7fb657a365eb4a7f84ef4f8e0e995`): Godot 4.8-stable · Temurin JDK 17 · SDK `platform-36` + `build-tools;36.1.0` · templates 4.8 · Blender 4.5.9 LTS default · ffmpeg **PENDING** (unpinned — absent in sandbox, see TOOLCHAIN.md §1).
- [x] `.gitignore` for caches/builds (Task 2, commit `daea4ff…`; patterns per `GITHUB_SAVE_POLICY.md` §13, each with reason + regeneration in comments).
- [x] Untracking committed `.godot/` via `git rm --cached` **completed at the approved Phase-1 checkpoint** (Task 4, commit `f28ee80366719ffee712b8650bf8f16795cb610f`; local files stay on disk, history preserved — forward commit only, no rewrite).
- [x] Rewritten complete `export_presets.cfg` — preset "Android Debug" (Task 5): arm64-v8a only, ETC2/ASTC on (project setting), `com.coastal.racer` v1/0.3.0, template-APK path, signing **without secrets in git** (empty keystore fields; ephemeral debug keystore via env at export).
- [ ] Renderer A/B — Mobile vs Forward+ (same scene, screenshots + frame-time/variance, platform-labelled) → decision in `DECISIONS.md`. No renderer is pre-selected.
- [ ] Baseline defect fixes blocking truthful testing: screenshot path → `user://evidence/` + mkdir; missing-file guards that log loudly; restore-or-disable broken `.bin` companions; audio ordering; countdown parenting.
- [x] Asset recovery executed per `ASSET_RECOVERY_CHECKLIST.md` (Route A → B hash-gate → C CC0) — **DONE Task 6** (see T1.6 row); licences per `ASSET_LICENSE_AUDIT.md`; FAB excluded; quarantines respected.
- [ ] gdUnit4 wired with 5 smoke tests (exactly one test framework).
- [ ] Terrain3D GUI retest → terrain-engine decision recorded with evidence (HTerrain fallback if Terrain3D fails its criteria — approved item C).
- [ ] Shortlist plugins copied **unenabled until their integration phase** (ProtonScatter / PhantomCamera / JoltKit / GEVP; Terrain3D only if retest passes).
- [x] `docs/ASSET_LEDGER.md` v1 with quarantine list (roadmap §3) — created Task 6 (`7d63d5c321c02e436cd8f61dab5c6cc6a1c4b1ee`), FAB vault quarantined BLOCKED; rows completed per recovery step.
- [ ] `DECISIONS.md`: renderer, terrain engine, test framework, Blender version.
- [x] CI workflow on this branch: **initial import CI DONE** (Task 3) and **debug-APK CI DONE** (Task 5, run 50267277978 green; cache-hit demonstrated, jobs ~60–75 s). Template minSdk recorded (24).
- [ ] Phase checkpoint (only on user approval): merge to `main` → tag `phase1-baseline-v0.3.0` + bundle + Drive mirror (roadmap §8). **Not part of Task 1.**

## Acceptance checklist (roadmap Phase 1 "Tests & acceptance")

- [ ] Clean clone → import → headless title + race runs with **0 ERRORs** — import **0 ERRORs proven** (CI strict, run 50270416148) and title runs clean; race run has **0 missing-resource errors** but 7 pre-existing T1.7 defects remain (audio order, countdown parenting, sky_panorama assignment, screenshot path) → closes at T1.7.
- [ ] Xvfb screenshot saved via the fixed `user://evidence/` path — external Xvfb captures done Task 6 (`docs/evidence/phase1/task6_step6_*.png`); in-engine path fix is T1.7 (`race_builder.gd` still saves to `/home/user/shots/…`).
- [x] Debug-signed APK from the real preset builds; `aapt2` badging OK; `apksigner verify` **PASS** (local + CI, TOOLCHAIN.md §6).
- [ ] gdUnit4 **5/5** headless.
- [ ] Renderer A/B table + decision recorded in `DECISIONS.md`.
- [ ] Terrain3D keep/fallback decision recorded with evidence.

## Task log

Status key: `DONE` = evidence + verified remote push. `PENDING` = not started. `BLOCKED` = cannot proceed without the stated item.

| Task | Status | Commit SHA | Test / verification evidence | Blockers & notes |
|---|---|---|---|---|
| T1.1 Verify starting point; create + push `phase1/baseline` | **DONE** | Branch at `a17b3f47073ce9e177cbf82baa5b55273230eb7b` (no new commit — branch pointer only) | `origin/main` = required SHA exactly; tree clean; `ls-remote`: `phase1/baseline` = local HEAD = `main` = `a17b3f4…`; 36 commits; merge-base = base | None |
| T1.2 Create + push this tracking document | **DONE** | `907874f11cc20fff4a9d56e4355d490fba470ce8` | ls-remote + API branch HEAD = `907874f…`; commit added only `docs/PHASE1_PROGRESS.md` (+70); remote file 7,912 B read back; main `a17b3f4…` unchanged | None |
| T1.3 Toolchain recipe `docs/TOOLCHAIN.md` + `.gitignore` | **DONE** | `daea4ff0efb7fb657a365eb4a7f84ef4f8e0e995` | Preflight branch start `907874f…` clean. All 5 artifact SHA256s/versions cross-checked verbatim vs `PHASE0_TOOLCHAIN_VERSIONS.txt`; ffmpeg absent in sandbox → PENDING. `.godot/` still 138 tracked (no untracking/deletion/`git rm`). Push verified: ls-remote + API branch = local `daea4ff…`, main unchanged `a17b3f4…`; commit files = only `.gitignore` (+49) and `docs/TOOLCHAIN.md` (+145); both read back from GitHub (2,085 B / 12,538 B) | ffmpeg unpinned (pending first need); debug-signed APK + CI first run remain T1.5/T1.13 |
| T1.4 `.godot/` untracking checkpoint (`git rm --cached` only) | **DONE** | `f28ee80366719ffee712b8650bf8f16795cb610f` | Starting SHA `7ecd67f724ef9515827f275b118959d39756726b` (clean tree) → operation commit `f28ee80…` (parent = starting SHA). Tracked `.godot/`: **138 → 0**; tracked total: **349 → 211**. Local cache intact: **138 files / 111,908,455 B before AND after**; sample `.godot/global_script_class_cache.cfg` SHA256 `e1a12e95acef02683e627e6c55b3a4967d7e589e0cced0ebbba78748c6ba053a` identical (local vs committed blob). Commit diff = exactly 138 `.godot/` deletions, 0 other files (no source/assets/settings/presets). Remote verified: API commit = 138 removed all `.godot/`; contents `.godot/…` on branch 404, on `main` still present; ls-remote branch = `f28ee80…`, `main` unchanged `a17b3f4…`. `.gitignore` `.godot/` entry retained. | None — T1.5 not started (separate task) |
| T1.5 Complete `export_presets.cfg` (arm64/ETC2/ASTC, no secrets) + record template minSdk | **DONE** | preset+CI `3571a403d479458184b832e71dc67525d1fd80ea`, fixes `10c813922045dda435fe660ed7bf6c3c1213e3fe` + `5f81f1704ab64e0628509d0e975dd0b04d46bb3c` | Local: export exit 0, APK 142,823,123 B SHA256 `b04dd080…`, badging com.coastal.racer v0.3.0 minSdk **24**/target 36/compile 36 arm64-v8a, apksigner exit 0 (cert `0b663cc1…`). CI run **50267277978 SUCCESS** https://github.com/lya171280-cmd/coastal-racer/actions/runs/50267277978 (image ubuntu24 20261129.29.1, Godot 4.8.stable.official.6b1d9928d): CI APK 142,823,123 B SHA256 `7bbf632c…`, apksigner PASS (cert `5454973c…`), artifact `17211594725`. Template config.gradle actuals: min 24/target 36/compile 36, AGP 8.13.2, wrapper 8.14.5. Two CI failures fixed en route (licenses SIGPIPE run 50266749552; KP export run 50267063339). | Gradle path deferred explicitly (template -Xmx4536m vs sandbox; template path proven); ERROR allowlist (dead_tree_trunk.bin) removed at T1.6; local import side-effect on dead_tree .import reverted, never committed |
| T1.6 Asset recovery per checklist (Routes A/B/C) | **DONE** | ledger `7d63d5c321c02e436cd8f61dab5c6cc6a1c4b1ee`; S1 `09fcae296d86d9a562d62714f63aa693b5ef9584`; S2 `401605fc046d9f9a7813b42c799b03bac288a48d`; S3 `185a59df7b61f5bf3c27f72bdcf3df6cd6d11691`; S4 `e3ce586bb2fc717dc0c2c6e2b6d40bb1d4a08fa0`; S5 `418d9851ea94565d18d85e6bfcc6742afc2b68c1`; S6-CI `92d70d3da3e3a70c26f723739b3b12aa6672dfa7` (+ per-step progress commits) | All 10 checklist entries recovered+verified (ledger #1–#10): 4 history bins blob-exact; 3 dead-tree textures MD5-exact behind bin hash-gate **MATCH** (e58cc7e3…); sky+sand adopted as labelled REPLACEMENTS (remote blobs cb2eb465…/110cae9a…/46f57562… corroborated). CI: S1 50268789766 ✓, S2 50269126432 ✗ expected-interim (only 3 missing textures), S3 50269451969 ✓, S4 50269785235 ✓, S5 50270120451 ✓ (import ERROR 0/0), S6-strict 50270416148 ✓ (allowlist removed, ERROR 0). Local: incremental import ERROR 0; title headless 0 ERRORs; race **0 missing-resource errors** (`RACE_READY!`) but 7 T1.7 defects (sky_panorama CompressedTexture2D assignment, audio ordering ×2, countdown parenting, look_at, screenshot save_png ×2); Xvfb screenshots in `docs/evidence/phase1/` (llvmpipe, dark race frame = sky defect). | FAB untouched/excluded; no originals overwritten; generated `.import` sidecars not committed (CI regenerates); T1.7 owns the 7 race defects + screenshot path |
| T1.7 Baseline defect fixes (evidence path, missing-file guards, `.bin` companions, audio order, countdown) | PENDING | — | — | Headless/Xvfb evidence labelled by platform |
| T1.8 Renderer A/B + `DECISIONS.md` (renderer part) | PENDING | — | — | Approved process (B); sandbox is headless llvmpipe only — numbers labelled, never performance proof |
| T1.9 Terrain3D GUI retest + decision (HTerrain fallback) | PENDING | — | — | Known Terrain3D errors open until GUI retest; needs GUI-capable environment |
| T1.10 gdUnit4 + 5 smoke tests | PENDING | — | — | Exactly one framework |
| T1.11 Shortlist plugins copied unenabled | PENDING | — | — | Terrain3D only if T1.9 passes |
| T1.12 `docs/ASSET_LEDGER.md` v1 (quarantine list) | **DONE** | `7d63d5c321c02e436cd8f61dab5c6cc6a1c4b1ee` | All 10 entries w/ sources, CC0 evidence, expected hashes/sizes, verdicts present; FAB_ASSETS_VAULT BLOCKED + MK island-tree variant excluded; read back from GitHub (9,888 B, probes pass) | Rows completed step-by-step during T1.6 |
| T1.13 CI workflow on `phase1/baseline` + first-run acceptance | **DONE (import + debug-export jobs)** | `b15a6c4547fb7bd815b4bba4e72a125df0b6c39a` + `6dad97106a6c01efafa9818f5da4db11b86802b5` (import); `3571a403…`/`10c81392…`/`5f81f170…` (export); T1.6 `92d70d3da3e3a70c26f723739b3b12aa6672dfa7` (strict gate) | Import run 50263876763 SUCCESS; export run 50267277978 SUCCESS; **literal 0-ERROR clean import achieved** Task 6 (runs 50270120451 + strict-gate 50270416148, ERROR total 0, allowlist removed) | Race-runtime ERRORs (7 T1.7 defects) are outside import CI scope — they close at T1.7 |
| T1.14 Phase-1 checkpoint: merge on approval → tag + bundle + Drive mirror | PENDING | — | — | Requires explicit user approval to merge; **not Task 1** |

## Known blockers / carried Phase-0 partials (honest status)

- **Sandbox limits:** this environment has ~1.9 GiB RAM and no GPU — clean full import and GUI work are CI/workstation tasks by the Phase-0 strategy (`BUILD_ENVIRONMENT_STRATEGY.md`, `PHASE0_GITHUB_ACTIONS_READINESS.md`); sandbox numbers are never performance proof.
- **Gradle first build:** PARTIAL in-sandbox (cold-dependency timeout, root-caused); first CI/local run is a Phase-1 acceptance item with recorded timings.
- **CI execution:** not yet run anywhere (no workflow existed in Phase 0); T1.13 closes this with evidence.
- **Terrain3D:** two known errors pending the GUI retest gate (T1.9).
- **Final Phase-0 backup:** complete @ `a17b3f4…` (bundle + manifest + Drive, restore passed — `BACKUP_VERIFICATION.md` §6 + Drive record). This branch starts exactly there.

## Preservation rules for Phase 1 (binding)

`main` is not modified and nothing is merged without explicit user approval · original assets are never deleted/moved/overwritten · `.godot/` untracking only at its checkpoint via `git rm --cached` (local files preserved, no history rewrite) · no signing keys or secrets in git · repository visibility/permissions unchanged · Phase 2 does not start until this phase's checkpoint.
