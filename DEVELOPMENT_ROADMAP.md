# 🗺️ DEVELOPMENT ROADMAP (REV 2) — Coastal Racer → AAA-style Open-World Mobile Racer

| | |
|---|---|
| **Revision** | Rev 2.1 — 2026-12-18 (branch `roadmap/revision-2026-12-18`, base `main` @ `4eb097c`). Supersedes Rev 1; Rev 2.1 adds the mandatory `GITHUB_SAVE_POLICY.md` (v1.0) across all phases. Changes: see `ROADMAP_CHANGELOG.md`. |
| **Baseline** | Godot **4.8-stable**, project `lya171280-cmd/coastal-racer`, audit merged to `main` (PR #1, commit `4eb097c`). Audit evidence: `AUDIT_REPORT.md` + `audit_evidence/`. GitHub write access verified (`push: true`) — see `GITHUB_ACCESS_VERIFICATION.md`. |
| **Status** | ⛔ **DOCUMENTATION ONLY — awaiting explicit approval. Phase 1 has NOT started.** |

**Execution rules (binding for every phase):** independently testable · measurable acceptance criteria · evidence (screenshots/logs/recordings) · known-issues updated · **verified GitHub checkpoint before the next phase** · no claim without a test · never silently downgrade quality/scope · never delete original assets (cleanup = verified temp/generated files only, after a verified remote backup) · **`GITHUB_SAVE_POLICY.md` (v1.0) is mandatory in all eight phases — no task or phase is complete until its work is committed, pushed, and remotely verified (§8.1).**

> **Renumbering note:** phases below restart at Phase 1 = baseline (the old in-repo "Phase 5/6" history does not map 1:1). Old claims are re-verified, never inherited.

---

## 1. Scope tiers — what "done" means at each level (no silent downgrades)

| Tier | Definition | Includes |
|---|---|---|
| **A. Vertical slice** (end of Phase 3) | One polished, playable loop on a test track: best hero car(s), proven driving feel, chase camera, touch+keyboard, HUD, debug-signed APK installed on a device/emulator. | Driving model, 1 hero car minimum, title→race→results loop, fixed baseline defects. |
| **B. Complete open-world game** (end of Phase 8) | The full coastal region, multiple events, traffic + AI opponents, weather & day/night, garage/economy/save completed, audio finished, mobile-optimised, signed release APK + delivery docs. | Everything in §2–§7. |
| **C. Needs extra resources/decisions** | Valuable but gated: photoreal hero-car roster beyond downloaded bases (needs asset sourcing/polish time), cockpit interiors for every car, release (non-debug) signing keystore custody, extra biomes/city districts, full weather variety (snow/storm). | Each item appears in `APPROVAL_REQUIRED.md` with its gate; none is quietly dropped or quietly promised. |

## 2. Hero vehicles (binding standards)

- **Source order:** inspect existing GitHub assets first (`coastal-racer` cars → `GODOT_UNIVERSAL_TOOLKIT` `car_kit`/PHOTOREALISTIC → `FAB_ASSETS_VAULT` candidates), *then* consider new downloads (incl. optionally Tripo-generated bases via the saved `TRIPO_3D_MCP`, subject to its API-key/Blender-addon prerequisites — availability is an approval item).
- **Hero-car minimums** (acceptance-tested in Phase 2): separate named wheel nodes (FL/FR/RL/RR) that spin/steer in code · PBR materials (≤2K maps, ASTC budget ≤8 MB VRAM/car) · LOD0 ≤35k tris (plus generated LOD1/2) · correct real-world scale/collision per car · brake-light + glass/paint material separation · documented Blender inspection (screenshot sheet + tri/material counts) before adoption.
- **No crude low-poly hero vehicles without your explicit written approval.** Kenney/Quaternius-tier models are approved *only* for traffic/parked props where they don't represent the player's car.
- Every missing asset class is documented in `docs/ASSET_LEDGER.md` with proposed alternatives and a decision state (adopt / polish-in-Blender / replace / pending-approval).

## 3. Asset licenses & protection (binding)

- **Per-asset ledger before inclusion:** every shipped asset gets source, exact license text/spdx, attribution need, and distributable-APK verdict in `docs/ASSET_LEDGER.md`. No ledger entry → not in the APK.
- **Quarantined until resolved** (from audit §7): `car_01_pickup.glb` (Sketchfab "Mini Pickup Truck 2" — license unverified), `ZF_Car_07_*` / `ZF_Car_36_*` (provenance undocumented), `assets/audio/music.wav` (provenance undocumented), and **all Fab-vault items** (mixed CC-BY / Fab Standard — per-item verification required; nothing Fab-derived ships on assumption).
- **Never redistribute Fab assets** without a license that permits it. **Never change any repository's visibility/permissions** (incl. the public `FAB_ASSETS_VAULT`) without your permission. (Its current public state is flagged in `APPROVAL_REQUIRED.md` — decision yours, no action taken.)
- **Originals are preserved:** source downloads and upstream repos are never deleted/moved/overwritten. Project copies are *derived* (Blender-exported GLBs) with the original retained and referenced in the ledger.

## 4. Engine, Blender & plugins

- **Godot 4.8-stable** is the pinned baseline. **Mobile Renderer vs Forward+** is decided in Phase 1 by a measured A/B (same scene; screenshots + frame-time/variance on available hardware, labelled by platform per §7) and recorded in `DECISIONS.md` — standing rules prefer Mobile; evidence rules the final pick.
- **Blender is in the real workflow for every adopted 3D asset:** import → inspect (scale/normals/wheels/materials) → optimise (decimate/LOD plan, texture ≤2K) → export GLB → Godot import. Evidence per asset: Blender screenshot + before/after tri counts in the ledger. (Proven in audit: Blender 4.5.9 round-trip of a hero GLB matched triangle counts exactly; Phase 1 pins the exact Blender version — 5.3.x per standing rules or the proven 4.5.9 LTS.)
- **Plugins must earn their place:** each adopted plugin gets a row `plugin → actual contribution in-game → evidence (log/screenshot/test) → status`. Compatibility is tested *before* dependency status (editor load + runtime smoke + APK export where native code exists, per audit §5):
  - ✅ Tested in audit: **ProtonScatter** (scatter/MultiMesh — Phase 4), **PhantomCamera** (chase cam — Phase 3), **JoltKit/native Jolt** (physics — Phase 3), **GEVP** (vehicle-system candidate — Phase 3 A/B).
  - ⚠️ Partial: **Terrain3D** (loads + Android lib bundles, but editor/export-plugin script errors — Phase 1 GUI retest decides Terrain3D vs HTerrain fallback).
  - ◐ Present, untested — candidates only with Phase-appropriate tests: LimboAI/Beehave/State Charts (Phase 5 AI), gdUnit4 (Phase 1, chosen test framework), Cyclops/WiggleBone (optional), DebugDraw3D (dev-only, stripped from release).
  - Explicitly out: GodotSteam, dialogue/quest/inventory/SQLite stacks, character controllers, Dialogic (incompatible folder). Installing ≠ using.

## 5. World, weather & game systems

**Open world:** heightmap coastal terrain (beach→hills→mountain ring, ~1–2 km², road corridors flattened), ribbon-mesh road network with PBR asphalt/markings/props (no box-segment roads in final content), ProtonScatter vegetation/rocks/poles (MultiMesh + culling), village/building clusters, drivable off-road, LOD/streaming discipline. Primitive placeholders (cone mountains, sphere trees, box ground) are retired **only after** screenshot-verified replacements — never before.

**Weather & day/night (restored to scope — Rev 2):**

| System | Implementation phase | Technical approach | Perf budget (MEDIUM tier, real device) | Acceptance |
|---|---|---|---|---|
| Dynamic day/night cycle + sun/sky | **Phase 4** (core), polished Phase 6 | Time-of-day drives sun angle/colour, sky (2K HDRI panorama blended by elevation or ProceduralSky gradient), fog colour/density, ambient; Environment tonemap ACES kept; night = dim sun + headlights (spotlights limited to player) | ≤ +1 ms GPU frame vs fixed-noon baseline (measured §7 protocol) | Screenshots at 06:00/12:00/18:00/22:00 from one fixed vista; sun-shadow direction matches clock log |
| Weather transitions (clear↔cloudy) | **Phase 4** (cloud/fog states), events in Phase 6 | Weather state machine (clear → overcast → rain), fog density + sky desaturation transitions over 10–20 s, cloud layer via sky/fog settings (no volumetric clouds on mobile) | Fog/sky changes ≤ +0.5 ms | Transition clip/log: state timestamps + 3 screenshots (clear/overcast/rain) |
| Rain + wet roads | **Phase 6** | GPU particle rain around camera (pooled, quality-scaled), road material wetness: roughness ↓ + albedo darkened + env reflection ↑ via a wetness uniform blended by weather state; puddle mask on asphalt texture; tire spray particles | Rain tier ≤ +2 ms GPU on MEDIUM; auto-off on LOW | Dry-vs-wet same-corner screenshots (reflection/roughness visibly different) + skid/audio change log; LOW tier disables rain cleanly |
| Lighting/shadow discipline | Phases 4 & 7 | Single directional shadow (atlas scaled per tier), no SSAO on MEDIUM/LOW, headlight shadows off | Per Phase 7 tier budgets | Tier table with shadow/MSAA settings recorded and screenshot-verified |

**Systems preserved (all phases):** traffic + **visible** AI opponents (meshes+wheels, no teleports) · vehicle physics/handling (Phase 3 A/B winner) · racing events & progression (circuit, sprint, drift) · professional HUD/menus (anchored layouts, all screens reachable, pause with resume) · audio & environmental effects (engine/skid/wind/surfaces/rain) · save system with versioning + player progression (garage/economy where every upgrade measurably works or is removed from UI).

## 6. The eight phases

### PHASE 1 — Baseline, toolchain, licences & repo hygiene
**Deliverables:** pinned toolchain recipe (`docs/TOOLCHAIN.md`: Godot 4.8-stable · Temurin JDK 17 · SDK `platform-36`+`build-tools;36.1.0` · templates 4.8 · Blender pinned version · ffmpeg); branch `phase1/baseline` from current `main`; `.gitignore` for caches/builds (untracking committed `.godot/` via `git rm --cached` **only with your approval** — files stay on disk); rewritten complete `export_presets.cfg` (arm64, ETC2/ASTC, signing config without secrets in git); renderer A/B (Mobile vs Forward+); baseline defect fixes that block truthful testing (screenshot path→`user://evidence/`+mkdir, missing-file guards that log loudly, restore-or-disable broken `.bin` companions, audio ordering, countdown parenting); gdUnit4 wired with 5 smoke tests; Terrain3D GUI retest → terrain-engine decision; shortlist plugins copied **unenabled until their integration phase** (ProtonScatter/PhantomCamera/JoltKit/GEVP; Terrain3D only if retest passes); `docs/ASSET_LEDGER.md` v1 with quarantine list (§3); `DECISIONS.md` (renderer, terrain engine, test framework, Blender version).
**Tests & acceptance:** clean clone → import → headless title+race runs with **0 ERRORs**; Xvfb screenshot saved via fixed path; debug-signed APK from the real preset builds, `aapt2` badging OK, `apksigner verify` PASS; gdUnit4 5/5 headless; renderer A/B table + decision recorded; Terrain3D keep/fallback decision recorded with evidence.
**Evidence:** logs, screenshot set, APK badging+signature output, A/B table. **Known issues:** list updated in phase report (template: `docs/PHASE_REPORT_TEMPLATE.md`). **Checkpoint:** branch merged only on approval → tag `phase1-baseline-v0.3.0` + bundle + Drive mirror (§8).

### PHASE 2 — Hero vehicle roster (inspect → license → wire wheels)
**Deliverables:** Blender inspection sheets for current 5 cars + reassembled Fab candidates + toolkit kits; license verdict per car (quarantine unresolved ones — §3); adopted roster (target 4–6) processed through the Blender workflow with PBR polish (≤2K), LODs, correct scale/colliders, named spinning/steering wheels, brake-light hooks; `CarProfile` resources actually driving physics/UI stats; 3D garage preview. Missing-asset proposals documented (§2).
**Tests & acceptance:** per-car sheet (tris/materials/wheels/cockpit) + ledger license line; in-game wheel spin/steer evidence (screenshot sequence/clip); measured 0–100 km/h per car with ≥8% spread slowest→fastest; budgets honoured (LOD0 ≤35k tris, ≤8 MB ASTC/car); car_oga_sports either adopted properly or removed from *project content* (original download preserved in vaults).
**Evidence:** Blender sheets, garage screenshots, timing logs. **Checkpoint:** `phase2-vehicles-v0.4.0`.

### PHASE 3 — Driving feel: physics A/B, inputs, camera *(= Tier A vertical slice)*
**Deliverables:** closed test loop (flat/hairpin/hill/gravel); A/B — enhanced VehicleBody3D+Jolt (torque curve, per-wheel grip, suspension, drift model) vs GEVP raycast (arcade/drift/simcade presets); unified Input (keyboard actions, touch HUD, gamepad); speed-sensitive steering; PhantomCamera chase (lag, FOV kick, look-ahead); visual wheel/suspension animation.
**Tests & acceptance:** same-input table for both systems — braking 100→0 distance, slalom time, hairpin exit speed, drift start/recovery; winner + numbers in `DECISIONS.md`; keyboard-only and touch-only laps completed (gamepad if hardware available, else honestly recorded); camera log error-free; FOV-kick trace. **Tier A exit:** one hero car, one loop, installed APK playable end-to-end (label platform of every result, §7).
**Evidence:** timing tables, input traces, clip. **Checkpoint:** `phase3-driving-v0.5.0`.

### PHASE 4 — Open coastal world + day/night core
**Deliverables:** terrain (engine per Phase-1 decision; heightmap coast/beach/hills/mountains, road corridors); ribbon roads (PBR asphalt 2K ASTC, markings, signs/lights); ProtonScatter nature/rocks/poles (MultiMesh, cull distances); village/buildings with roof/side treatment; **day/night cycle + sun/sky + clear/overcast weather states (§5)**; ocean vertex-wave shader (real displacement, not bobbing); placeholder retirement **after** screenshot proof; LOD policy per prop class.
**Tests & acceptance:** 6 fixed viewpoints incl. same-vista 4×time-of-day set; ≥3 km drivable loop, no fall-through/invisible walls (drive trace); draw-call/tri/particle stats screenshot at MEDIUM; day/night perf delta ≤ budget (§5); weather-state transition log.
**Evidence:** viewpoint pack, stats HUD shots, transition log. **Checkpoint:** `phase4-world-v0.6.0`.

### PHASE 5 — Race systems, traffic & visible AI
**Deliverables:** correct progress maths (checkpoint + segment fraction), lap/best-lap timing, live positions (HUD+minimap), countdown→race→results on world tracks; AI drivers (visible roster cars, wheels spinning, spline following with per-corner speeds, avoidance/overtake; rubber-band only if measured & documented); road traffic; wrong-way + reset; events config (coast circuit laps, beach sprint).
**Tests & acceptance:** 4-car race start→finish (positions change over time in log); AI lap with **zero teleports**, max spline deviation <5 m; wrong-way fires; reset heading correct; results→reward→save verified.
**Evidence:** race logs, minimap screenshots, clip. **Checkpoint:** `phase5-race-v0.7.0`.

### PHASE 6 — Weather completion, audio & feel polish
**Deliverables:** **rain system + wet-road materials + spray (§5 budgets)**, weather event scheduling; real engine loops (idle/low/mid/high xfade by RPM — GEVP sample + license-checked Fab SFX candidates), skid/wind/surface (asphalt/gravel/sand/rain) audio, crashes, nitro, UI; licensed music replacing/documenting `music.wav`; audio manager rebuilt on proper `AudioStream` loading (hand-rolled WAV parser removed); Android haptics; damage visuals (smoke/sparks + handling effects); day/night polish (dawn/dusk grading).
**Tests & acceptance:** asset-ledger audio section complete; ffmpeg `astats` loudness table (−16 LUFS ±2, peaks ≤−1 dBFS); RPM→pitch trace follows throttle; dry/wet corner comparison + rain perf within §5 budget; 60 s mixed-surface+weather drive with zero audio errors.
**Evidence:** audio analysis, wet/dry screenshots, logs/clip. **Checkpoint:** `phase6-audio-v0.8.0`.

### PHASE 7 — Mobile optimisation & Android delivery *(real phone first)*
**Deliverables:** renderer/tier settings mapped to real hardware tiers with auto-detect (first-run FPS probe); texture budgets (ground 2K, props 1K, heroes ≤2K, ASTC per tier, mipmaps); LOD/shadow/MSAA policy per tier; scatter/particle caps; APK size diet (top-20 entries report); **export config pinned** (SDK 36 / build-tools 36.1.0 / JDK 17 / templates 4.8 — from audit-proven values); **signing done correctly**: debug keystore for dev builds; release signing only with a user-provided keystore kept *outside* git (passwords never committed); install verification (`adb install` log).
**Real-device protocol (priority — simulator/headless only as supplements, always labelled):** for the target phone record **device model, chipset/GPU, screen resolution, Android version**, then per tier: **average FPS, frame-time p95, memory (PSS via `dumpsys meminfo`), temperature + throttling behaviour over a 10-min loop, stability/crash results**. Every published number carries its platform label: `[real device: model]` / `[emulator: image]` / `[headless/Xvfb: llvmpipe]`.
**Tests & acceptance:** MEDIUM tier **≥30 FPS avg @720p over a 3-min mixed loop on the real target phone**, p95 frame ≤33 ms target recorded (waivers explicit); no OOM/crash in loop; APK ≤150 MB (or documented waiver); clean-checkout rebuild → signed APK → `apksigner verify` PASS → installs → launches (log).
**Evidence:** device report (§7 table filled), perf overlay screenshots, install/launch logs. **Checkpoint:** `phase7-mobile-v0.9.0`.

### PHASE 8 — Content complete, QA & release candidate *(= Tier B)*
**Deliverables:** all events finished (circuit/sprint/drift with scoring); garage economy fully wired (every upgrade measurably effective or UI removed); settings reachable+persisted, pause with resume, save versioning/migration; credits/licences screen generated from the ledger; automated suite grown (physics sanity, race flow, save, garage) green headless; final evidence pack + 30–60 s gameplay recording **on the real phone**; delivery documentation (`docs/DELIVERY.md`: build recipe, signing custody, known issues, device results).
**Tests & acceptance:** gdUnit4 all-pass headless (count reported); zero ERRORs in boot/race/results on the release build tree; every event completable; every garage/settings control tap-through verified; final APK = **signed + install-verified + device-tested** (an unsigned or untested APK is never called a release); recovery drill from tag (§8) executed once.
**Evidence:** test report, device gameplay clip, delivery doc. **Checkpoint:** `phase8-rc-v1.0.0` + bundle + Drive mirror.

## 7. Testing & evidence standards (all phases)

- Every result is labelled with its platform: `[real device: <model, resolution>]`, `[emulator: <image>]`, `[desktop GPU: <model>]`, `[headless/Xvfb llvmpipe]` — llvmpipe/headless numbers are **never** presented as performance proof.
- Per-phase report (mandatory, `docs/PHASE_REPORT_TEMPLATE.md`): deliverables · tests run · **measured results** · evidence links (screenshots/logs/recordings with git SHA in filenames) · known issues · remaining work · checkpoint tag/SHA.
- Visual workflow: in-engine stills via `user://evidence/` (fixed Phase 1), fixed viewpoint presets for cross-phase comparison, debug perf overlay in performance shots, Movie Maker mode for deterministic clips on workstation, `adb screencap/screenrecord` + ffmpeg contact sheets on device. No evidence file is ever overwritten — new tag, new folder.
- **Phase 7 device record (exact fields):** device model · chipset/GPU · screen resolution · Android version · tier · avg FPS · frame-time p95 · PSS memory · temperature delta + throttling notes · crashes/ANRs · loop route/duration.

## 8. GitHub workflow, checkpoints & backups (binding)

- **Branches:** `main` = last approved checkpoint. Work on `phaseN/<slug>` (docs: `roadmap/revision-*`, `audit/*`). **No merges to `main` without your approval.** Push ≠ merge.
- **Per-phase checkpoint ritual:** tests green → evidence committed (`docs/evidence/phaseN/`, small PNGs/logs only) → `ASSET_LEDGER.md` updated → commit format `phaseN: <summary> | tests: <links> | evidence: <ids>` → tag `phaseN-<slug>-vX.Y.Z` → push branch+tag **and verify remote SHA (policy §7–§8 — never claim saved before verification; stop on any push failure, policy §9)** → `git bundle` backup + SHA256 manifest → Google Drive mirror (standing rules) → `CHANGELOG.md` entry. APKs are **never** committed; they are named `coastal_racer_pN_vX.Y.Z.apk`, stored in gitignored `_builds/`, and mirrored with the bundle.
### 8.1 Mandatory GitHub preservation policy — `GITHUB_SAVE_POLICY.md` (all 8 phases, no exceptions)
The full policy (15 rules + compliance checklist) is **`GITHUB_SAVE_POLICY.md`** and is incorporated into this roadmap by reference. Its non-negotiables, applied in *every* phase:
- **Before any task:** fetch and record the latest stable remote commit; branch from verified state (policy §1).
- **During:** commit every completed meaningful change early, as separate descriptive commits (policy §2/§4); push frequently — including small features/fixes (§3); checkpoint-commit before any stop or task switch (§5).
- **Phase end:** push *all* changes + tests + reports + documentation + evidence; verify against the actual remote branch/SHA; **never claim "saved" before remote verification succeeds** (§6–§8). On push failure: **stop, fix, re-verify** — unresolved failures are reported verbatim, never papered over (§9).
- **Milestones:** semver tags (§10) + independent backups (verified bundle + Drive mirror + SHA256 manifest, §11) — GitHub is never the only backup (§14).
- **Preservation:** originals never deleted without your explicit approval (§12); every ignored/excluded file documented with reason + regeneration (§13 — e.g. `.godot/`, `_builds/` APKs, secrets/keystores); complete commit history preserved, no force-push/history rewrites without approval (§15).
- Each phase report must include the policy's compliance checklist with the verified remote SHA.
- **Recovery:** fresh folder → clone/bundle → checkout tag → `docs/TOOLCHAIN.md` recipe → import → export → verify signature. Target ≤30 min to first playable build on the workstation. Rollback = previous tag; content is additive, so rollback never loses downloads.
- **Cleanup rules:** originals/source files/assets are **never** deleted. Cleanup may remove only verified temporary/generated files (caches, comp/texture intermediates, scratch clones) **after** a verified remote backup exists. `.godot/` untracking (Phase 1) keeps files on disk and needs approval. Repo visibility/permissions are never changed by the agent.
- **Repo hygiene:** hero assets committed normally while <100 MB; evaluate Git LFS before any single file >50 MB enters the game repo. Secrets (signing passwords, API keys incl. Tripo) never enter git.

## 9. Android delivery checklist (final gate — all must be true to call it a release)

- [ ] Export preset complete & pinned (arm64-v8a, ETC2/ASTC on, SDK 36 / build-tools 36.1.0, JDK 17, templates 4.8)
- [ ] Correct signing configured (`apksigner verify` PASS; keystore custody documented, secrets outside git)
- [ ] APK installs and launches on a real phone (`adb install` log attached)
- [ ] Real-device gameplay + performance/stability results recorded per §7 (model/resolution/FPS/p95/memory/thermal/crashes)
- [ ] Delivery documentation complete (`docs/DELIVERY.md`)
- [ ] An **unsigned or untested APK is a development artifact only** — never described as a finished release.

## 10. Scope guards (explicit exclusions unless you approve otherwise)

Steam/multiplayer/ads/IAP/analytics · on-foot character gameplay · snow/storm weather (rain is in; snow is Tier C) · full damage deformation modelling (particles+handling only) · any asset failing the §3 licence gate · low-poly hero cars · changing repository visibility.

---

**Approval gate:** this revision (branch `roadmap/revision-2026-12-18`) awaits your review together with `ROADMAP_CHANGELOG.md` and `APPROVAL_REQUIRED.md`. **No development starts until you explicitly approve Phase 1.**
