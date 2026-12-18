# 🧭 PHASE 0 — FINAL EXECUTION PLAN (2026-12-18, planning only)

| | |
|---|---|
| **Status** | ⛔ **PLAN ONLY — Phase 1 is NOT started.** Nothing in this plan authorizes downloads, restores, installs, renderer changes, CI creation, or code changes. Execution begins only on the user's explicit "start Phase 1" approval plus the Phase-1 decisions (§7). |
| **Base commit** | `a2d64991303bb73ead908ae1937cfc4ec3ba10c7` (`main`, verified by fresh clone) |
| **Sources reconciled** | `DEVELOPMENT_ROADMAP.md` Rev 2.1 (authority for scope/phases) · `GITHUB_SAVE_POLICY.md` v1.0 (authority for preservation) · `TECHNICAL_READINESS_AUDIT.md` (environment/plugin evidence + pre-flight) · `ASSET_PROVENANCE_FINAL.md` + `ASSET_LICENSE_AUDIT.md` + `ASSET_RECOVERY_PLAN.md` (asset truth) · `APPROVAL_REQUIRED.md` A–L (decision state) · `BACKUP_VERIFICATION.md` §5 (backup state @`7c922c6`, bundle+Drive+restore proven). Where sources tensioned, this plan records the resolution (§8) instead of silently picking one. |
| **Companion documents (this commit)** | `BUILD_ENVIRONMENT_STRATEGY.md` · `ASSET_RECOVERY_CHECKLIST.md` · `PLUGIN_AND_RENDERER_TEST_MATRIX.md` |

**Binding principles (from policy/roadmap, non-negotiable in every phase):** verify latest remote HEAD before starting (§1) · meaningful separate commits, pushed same session (§§2–4) · never claim "saved" before remote verification (§§7–8) · stop on push failure (§9) · milestone tag + verified bundle + Drive mirror + SHA256 manifest — GitHub is never the only backup (§§10–11, 14) · originals never deleted without explicit approval (§12) · exclusions documented with regeneration (§13) · complete history preserved, no force-push/rewrite, merges to `main` only on approval (§15) · every result platform-labelled, no claim without a test (roadmap §7).

## 1. Environment decision (detail: `BUILD_ENVIRONMENT_STRATEGY.md`)

- **PRIMARY:** GitHub Actions **standard** runners pinned to **`ubuntu-24.04`** (4 CPU / 16 GiB RAM / 14 GB SSD) on this **public** repo — minutes free + unlimited per official billing docs; used for clean-import proof, test-suite runs, Blender batch processing, and debug-signed ARM64 APK export with log artifacts. Workflow triggers (when created in Phase 1): push to branches matching `'phase*/**'` + pull requests targeting `main` — corrected glob, because `*` alone does not cross `/` in GitHub filter patterns and would never match `phase1/baseline`-style branches (detail + verification in `BUILD_ENVIRONMENT_STRATEGY.md` §3 and `ROADMAP_CHANGELOG.md`). No workflow exists yet; creating it is a Phase-1 commit under approval.
- **FALLBACK:** user local workstation (GUI editor/authoring, release signing, device work — decision K to confirm hardware) + Arena sandbox (docs/code/git, light headless smoke only; 1.9 GiB RAM ceiling proven OOM-prone). Identical pinned toolchain recipe locally and in CI — commands mirror 1:1.
- **Prohibited:** larger/paid runners, macOS runners, paid plans/accounts, signing secrets in CI/git. Connected apps have no build role (Drive = backup mirror only).

## 2. Asset recovery summary (detail: `ASSET_RECOVERY_CHECKLIST.md`)

Ordered, hash-verified, one commit per step: **(1)** restore boulder+coast `.bin`s from own history @`3171917` (blobs `b7e374c6…`/`533ec82c…`) → **(2)** restore island+dead-tree `.bin`s (`4b893cbe…`/`e58cc7e3…`) → **(3)** dead-tree 1k textures from official Poly Haven **only behind the hash gate** (PH MD5s + downloaded-bin blob == `e58cc7e3…`; mismatch = stop, no silent ship) → **(4)** kloofendal 1k sky replacement (labelled) → **(5)** aerial_sand 2k pair replacements (labelled) → **(6)** clean-import verification gate (0 missing-resource errors). All Poly Haven CC0 with GitHub+APK redistribution **[PROVEN]**; **FAB_ASSETS_VAULT excluded (BLOCKED)** until per-item licensing is proven; mountain-kingdom island-bin variant not used.

## 3. Renderer & plugin decisions summary (detail: `PLUGIN_AND_RENDERER_TEST_MATRIX.md`)

Minimum useful set, each behind measurable gates: **one renderer** (Mobile expected; Phase-1 A/B, decision B) · **one terrain engine** (Terrain3D only on full GUI-retest PASS, else HTerrain; decision C) · **one test framework** (gdUnit4 default per roadmap; GUT only on documented failure) · **one vehicle winner** (Phase-3 A/B: enhanced VehicleBody3D+Jolt vs GEVP; JoltKit only with proven added value) · PhantomCamera (Phase 3) and ProtonScatter (Phase 4) adopted only on current-environment PASS evidence · **one AI-logic option** (Beehave xor State Charts, Phase 5; LimboAI blocked/not in set). Nothing is enabled in the repo before its integration phase.

## 4. Android export configuration (exact, pinned — implemented Phase 1, proven Phase 7)

| Item | Pinned value |
|---|---|
| Godot | **4.8-stable** (exact build string recorded in-job); export templates **4.8.stable** (`version.txt` recorded) |
| JDK | **Temurin 17 LTS** (exact 17.x.y recorded; CI via `actions/setup-java`, local via `docs/TOOLCHAIN.md`) |
| Android SDK | cmdline-tools (pinned at provisioning, recorded) → **`platforms;android-36`**, **`build-tools;36.1.0`**, **`platform-tools`** |
| minSdk / targetSdk | minSdk **24** (Godot 4.x floor — confirm against template at provisioning and record actual); targetSdk = highest template-supported, intent **36** (record actual generated value; waiver note if template caps lower) |
| Gradle | Godot-managed build (`use_gradle_build=true`); wrapper + AGP versions = those shipped with the 4.8 template, **recorded from the first generated export** — never hand-bumped without a recorded test export |
| Architecture / textures | **`arm64-v8a` only**; ETC2/ASTC VRAM compression **on** |
| Permissions | **None added** beyond engine defaults — explicitly no INTERNET/ads/analytics (roadmap §10); orientation landscape |
| Package / version | `com.coastal.racer`; `versionCode`/`versionName` bumped per milestone in the preset |
| **Debug (dev/CI)** | Separate "Android Debug" preset; **ephemeral debug keystore** (generated in-runner / local user profile — throwaway by design); gates: export exit 0 + `apksigner verify` PASS + `aapt2 dump badging` shows arm64/package; artifact `coastal_racer_pN_vX.Y.Z-debug.apk` under gitignored `_builds/` |
| **Release (Phase 7/8)** | User-held keystore **outside git/CI/chat**, supplied locally only (decision J); gates: `apksigner verify` PASS → `adb install` on the real target phone → launch log → device metrics (roadmap §7/§9). **An unsigned or untested APK is never called a release.** |
| Reproducibility | Clean checkout → `docs/TOOLCHAIN.md` recipe → export; versions + badging recorded in the phase report; APK mirrored with the §11 bundle, never committed |

## 5. Execution sequence — Phases 1–8 (roadmap authority; condensed)

Per-phase ritual (every phase, no exceptions): entry gate (§7/go-no-go from previous phase report) → work on `phaseN/<slug>` branch → **each meaningful feature its own descriptive commit + same-session push + remote verification** → tests/evidence per phase acceptance → `ASSET_LEDGER.md`/`DECISIONS.md` updated → phase report (deliverables · measured results · evidence · known issues · remaining work · policy checklist with verified SHA) → annotated tag → push branch+tag → **verified bundle + SHA256 manifest + Drive mirror** → explicit **go/no-go** recorded → merge to `main` only on user approval. No original asset deletions, no history rewrites, no visibility changes at any point.

| Phase | Branch → tag | Entry gate | Core deliverables (condensed from roadmap §6) | Exit acceptance (condensed) |
|---|---|---|---|---|
| **1 — Baseline/toolchain/licenses/hygiene** | `phase1/baseline` → `phase1-baseline-v0.3.0` | **This plan approved + decisions B/C/D** (+§7 pre-flight) | `docs/TOOLCHAIN.md`; `.gitignore` (+`.godot` untracking **only if D approved**); complete export preset (§4); renderer A/B; asset recovery (§2); baseline defect fixes; test framework + 5 smoke tests; Terrain3D GUI retest; shortlist plugins copied **unenabled**; `docs/ASSET_LEDGER.md` v1; `DECISIONS.md` | Clean clone→import→headless title+race **0 ERRORs**; debug-signed APK from real preset (`apksigner` PASS, badging OK); tests 5/5; renderer+terrain decisions recorded |
| **2 — Hero vehicles** | `phaseN/vehicles` → `phase2-vehicles-v0.4.0` | P1 checkpoint + decisions E/F/K (L if Tripo pursued) | Blender inspection sheets (5 cars + candidates); license verdicts (quarantine holds); roster 4–6 through Blender workflow (PBR ≤2K, LODs, named wheels); `CarProfile`; 3D garage | Per-car sheets + ledger lines; wheel spin/steer evidence; measured 0–100 km/h spread ≥8%; budgets (LOD0 ≤35k tris, ≤8 MB ASTC/car) |
| **3 — Driving feel (Tier A)** | → `phase3-driving-v0.5.0` | P2 + PhantomCamera/Jolt/GEVP gate results | Test loop; physics **A/B** (VehicleBody3D+Jolt vs GEVP); unified input; PhantomCamera chase; wheel/suspension animation | Same-input A/B table + winner in `DECISIONS.md`; keyboard+touch laps; **Tier A: APK playable end-to-end** (platform-labelled) |
| **4 — Open world + day/night** | → `phase4-world-v0.6.0` | P3 + terrain decision (C) + ProtonScatter PASS | Terrain+ribbon roads; scatter nature (MultiMesh); village; **day/night + sun/sky + weather states** (budgets §5 roadmap: ≤+1 ms / ≤+0.5 ms); ocean shader; placeholder retirement only after screenshot proof | 6 viewpoints incl. 4×time-of-day; ≥3 km drivable loop, drive trace clean; stats shot; perf deltas within budget |
| **5 — Race systems & AI** | → `phase5-race-v0.7.0` | P4 + AI pick-one gate | Correct progress/timing/positions; visible AI (no teleports), traffic; wrong-way/reset; events | 4-car race log (positions move); AI lap 0 teleports, spline deviation <5 m; results→save verified |
| **6 — Weather/audio/polish** | → `phase6-audio-v0.8.0` | P5 + decision I budgets confirmed | **Rain + wet roads** (≤+2 ms MEDIUM); engine/surface audio (licensed), music replacement documented; haptics; damage visuals | Loudness table (−16 LUFS ±2, peaks ≤−1 dBFS); RPM→pitch trace; dry/wet comparison; 60 s mixed drive, 0 audio errors |
| **7 — Mobile optimisation & delivery** | → `phase7-mobile-v0.9.0` | P6 + decision H (named phone) + J (debug-only confirmed) | Tier mapping + auto-detect; texture/LOD/shadow budgets; APK diet; pinned export (§4); signing correctness; install verification | **Real phone:** MEDIUM ≥30 FPS avg @720p (3-min loop), p95/memory/thermal/crash record; APK ≤150 MB (or waiver); clean rebuild→signed→install→launch |
| **8 — Content complete & RC (Tier B)** | → `phase8-rc-v1.0.0` | P7 device gates green | All events; garage economy wired; settings/pause/save versioning; credits from ledger; full test suite; phone gameplay recording; `docs/DELIVERY.md` | Suite all-pass; 0 ERRORs boot/race/results; **signed + install-verified + device-tested APK**; recovery drill from tag executed |

## 6. Preservation commitments (restated from policy — they bind this plan's execution)

Originals (source downloads, history blobs, vault/toolkit contents) are never deleted/moved/overwritten; superseded-in-project originals stay preserved + ledger-referenced. `.godot/` untracking, if D is approved, is `git rm --cached` (files stay on disk; history intact). Exclusions follow policy §13 table (`.godot/`, `_builds/*.apk`, `shots/`, env installs, keystores/secrets — each documented with regeneration). Every phase checkpoint = tag + verified bundle + Drive mirror + manifest (§11); bundle restoration is re-proven at milestones (last proven @`7c922c6`, `BACKUP_VERIFICATION.md` §5). Rollback = previous tag; content is additive.

## 7. Phase 0 exit gate → Phase 1 entry checklist (all required before "start Phase 1" takes effect)

- [ ] This Phase-0 plan package (4 docs) reviewed; user gives Phase-1 approval.
- [ ] **B** — renderer A/B process approved. **C** — terrain retest process (+HTerrain fallback) approved. **D** — `.godot/` untracking approved or deferred explicitly.
- [ ] Pre-flight (tech audit §8, mapped to §1 environments): pinned toolchain provisioned + version evidence (Godot 4.8/templates, Temurin 17, SDK36/36.1.0, Blender pinned — 4.5.9 proven default, any 5.3.x only on round-trip retest); CI workflow created from §1 design in its own commit (or documented local-equivalent if Actions unavailable).
- [ ] Asset recovery approved as ordered in §2 (Routes A/B-gate/C) — execution itself happens *inside* Phase 1 per the checklist, not as a precondition.
- [ ] E/F (vehicle licences/direction), K (workstation ≥16 GiB+GPU confirmation), H (name Phase-7 phone early), I (weather budgets), J (debug-only until Phase 7/8) acknowledged at their phase gates (§5).
- [ ] Backup state known-good: latest bundle+Drive+restore proof @`7c922c6` (`BACKUP_VERIFICATION.md` §5) — a fresh bundle is cut at the Phase-1 checkpoint per §5 ritual.

## 8. Roadmap reconciliation (why `DEVELOPMENT_ROADMAP.md` is unchanged by this commit)

No roadmap edit was necessary: this plan is execution detail *under* Rev 2.1 authority and changes no scope, phase, or acceptance criterion. Three tensions found and resolved here (recorded, not hidden): **(a)** test framework — roadmap names gdUnit4 as chosen (Phase 1/§4) while the tech audit left GUT-vs-gdUnit4 open → resolved by evidence order in the matrix (gdUnit4 first; GUT only on documented failure; exactly one ships). **(b)** Blender pin — roadmap allows 5.3.x *or* proven 4.5.9 LTS → resolved by criterion (round-trip tri-count match + batch pass; 4.5.9 default), pinned in `docs/TOOLCHAIN.md` during Phase 1. **(c)** CI — roadmap assumes toolchain/builds without naming a forge-runner strategy → supplied additively by `BUILD_ENVIRONMENT_STRATEGY.md`; if the user prefers zero CI, the fallback (local + Arena) is already specified and the roadmap needs no change either way.

## 9. Risks & re-verification duties

GitHub public-runner terms/specs can change (re-verify before first CI reliance; fallback exists) · runner image drift (pin `ubuntu-24.04`, record image version) · Godot 4.8 template internals (Gradle/AGP/min-target SDK) must be recorded from the first real export, not assumed · 16 GiB CI RAM solves import OOM but GUI-only gates (Terrain3D retest, driving feel, signing, device) remain local/hardware duties · every version/hash in §2/§4 is re-verified at execution time — a mismatch stops that step (§2 checklist stopping rule).

*End of Phase 0 plan. Approvals B/C/D + "start Phase 1" are the only keys that unlock execution; until then Phase 1 remains NOT STARTED.*
