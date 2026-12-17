# 🗺️ DEVELOPMENT ROADMAP — Coastal Racer → AAA-style Open-World Mobile Racer

**Companion to `AUDIT_REPORT.md`** (read its §2.4–2.6 defect list D1–D7 and §5 plugin verdicts first).
**Rule for every phase:** independently testable · measurable acceptance criteria · **GitHub checkpoint saved before the next phase starts** · no feature claimed without a test log/screenshot/APK. **Audit ≠ Phase 1: Phase 1 starts only on your approval.**

**Renumbering note:** the old coastal history used "Phase 5/6" for asset-integration pushes. This roadmap **restarts at Phase 1 = baseline**, so future reports never collide with the old numbering. Old claims are re-verified, not inherited.

---

## 1. Target architecture (what "done" looks like)

- **Engine:** Godot **4.8-stable** (pinned), **Mobile renderer** (standing rule 1; Forward+ only if Phase 1 A/B proves otherwise with numbers), Jolt physics (4.8 default / JoltKit ✅ tested).
- **Vehicles:** downloaded GLB bases → Blender pipeline (correct scale, materials, LODs) → Godot scenes with **separate wheel nodes spun/steered by code**, per-car physics profiles that actually change behaviour.
- **Vehicle physics:** winner of a Phase 3 A/B — enhanced `VehicleBody3D`+Jolt **vs** GEVP raycast system (✅ tested loads). No hand-waved "realistic".
- **World:** one coastal region (~1–2 km²): heightmap terrain (Terrain3D if GUI retest passes, else HTerrain), ribbon-mesh road network (not boxes), ProtonScatter ✅ vegetation/rocks/poles (MultiMesh), Poly Haven buildings/rocks (CC0), 2K HDRI sky (wired correctly), animated ocean shader plane, village/cluster + beach + mountain ring.
- **Race systems:** laps/checkpoints with correct progress maths, live positions, AI drivers with visible cars + wheels + path/avoidance, traffic, minimap, reset/wrong-way.
- **Audio:** real looped engine (RPM xfade), skid, wind, surfaces (asphalt/gravel/sand), crashes, licensed music loop.
- **Android:** arm64-v8a APK, minSdk per 4.8 template (24 observed), targetSdk 36, **debug-signed** (standing rules), ETC2/ASTC imports, quality tiers measured on device-class targets.
- **Quality bar:** photoreal-leaning PBR look using CC0 Poly Haven/ambientCG content. Stylized free assets (Kenney/Quaternius) only where they don't break the look (traffic tier, distant props) — **no low-poly hero cars without your explicit approval** (standing rule 9).

---

## 2. The eight phases

### PHASE 1 — Baseline, toolchain & repo hygiene *(fixes the past before building the future)*
**Goal:** a clean, reproducible, error-free baseline of the *existing* game. No new content.
**Work:**
1. Pin & script the toolchain (fresh-machine recipe): Godot 4.8-stable, Temurin JDK 17, Android SDK `platforms;android-36` + `build-tools;36.1.0` + `platform-tools`, export templates 4.8 (flatten `templates/`), Blender 5.3.x (4.5.9 LTS fallback proven), ffmpeg static. Record all versions+URLs in `docs/TOOLCHAIN.md`.
2. Branch `audit/baseline` from `35dcca15`. Add `.gitignore` (`.godot/`, `*.apk`, `_builds/`, `shots/` binaries policy) — **stop committing caches; do not delete files** (untracking already-committed `.godot/` via `git rm --cached` keeps files on disk; needs your sign-off at this checkpoint). Rewrite `export_presets.cfg` from the 4.8 template (arm64-only, ETC2 on, debug signing keystore path documented, **no secrets in repo**).
3. Renderer decision test: same scene on Forward+ vs Mobile → screenshot set + frame-time log (llvmpipe for stills, device/emulator for numbers when available).
4. Fix the "lying baseline" defects that block truthful testing: screenshot path → `user://evidence/` with directory creation; wire the dead HDRI assignment **or** remove the dead code path explicitly; guard every `load()` with existence checks that **log once, loudly**; restore missing companions from TOOLKIT (`island_tree_01.bin` etc.) **or** explicitly disable those spawns — no silent failures; fix audio play-after-`add_child` order; fix countdown parenting; create Terrain3D GUI retest *here* (editor UI + one terrain stamp + export) → keep-or-fallback decision recorded in `DECISIONS.md`.
5. Adopt test framework: enable **gdUnit4** (chosen over GUT — one only) headless; seed with 5 smoke tests (boot, garage scene loads, race scene builds, save/load round-trip, graphics presets apply).
6. Plugin shortlist into project (copies, pinned versions): ProtonScatter ✅, PhantomCamera ✅, JoltKit ✅, GEVP ✅ (as *candidate*, not yet wired), Terrain3D ⚠ only if step 4 passes.
**Acceptance tests (all must pass, logs attached):**
- Fresh clone → `--import` → headless run of title **and** race scenes: **0 ERROR lines** (warnings itemised), `RACE_READY` reached.
- Xvfb screenshot of race start saved via fixed path (PNG >0 bytes, correct 1280×720).
- Debug APK builds from the *real* project preset; `aapt2 dump badging` shows `com.coastal.racer`, arm64; `apksigner verify` **passes** (debug cert).
- gdUnit4 headless run: 5/5 pass.
- `DECISIONS.md` entries: renderer choice, terrain engine choice, test framework choice — each with evidence link.
**Checkpoint:** tag `audit-baseline-v0.3.0` + `phase1-baseline-v0.3.0` (see §4).

### PHASE 2 — Vehicle roster: inspect, license, wire the wheels
**Goal:** 4–6 hero cars you can legally ship, that *look* like cars and whose wheels move.
**Work:** reassemble & Blender-inspect Fab candidates (`ARCADE_Free_Racing_Car`, `Cars_for_Arcade_Demolition_Racing`, `Mobile_Optimize_Free_Low_Poly_Cars`, `Free_Pack_Car`, Velocity Vault…) + current ZF/pickup; per-car sheet: tris, materials/textures, wheel-node names, cockpit?, scale, **license verdict** (incl. resolving pickup/ZF/music provenance — replace anything unverifiable). Pipeline per adopted car: Blender fix (axis/scale ≈4.4 m, origin at ground centre, name wheels `Wheel_FL…`), PBR polish (ambientCG maps ≤2K, clearcoat-style paint via StandardMaterial3D params), export GLB with LODs. Godot: car scenes with body + spinning/steering wheel rigs, brake-light emissive hookup, per-car `CarProfile` resource (mass, dimensions, collider sized per car — no more uniform 2×1.2×4.4/1.2× scale). 3D garage preview (SubViewport) + per-car stats **wired to profiles** (delete fake numbers).
**Acceptance:**
- Inspection sheet per candidate (Blender screenshot + tri/material counts) and a **license line per adopted car** in `docs/ASSET_LEDGER.md`; unverifiable assets quarantined, not shipped.
- In-game: drive each car 5 s → wheel-spin/steer evidence (screenshot sequence or Movie Maker clip, §3).
- 0–100 km/h measured per car (headless physics log or device timer): **spread ≥8% between slowest/fastest** (profiles really differ).
- No car exceeds budget: LOD0 ≤35k tris hero / texture VRAM per car ≤8 MB ASTC (import report attached).
**Checkpoint:** `phase2-vehicles-v0.4.0`.

### PHASE 3 — Driving feel: physics A/B, inputs, camera
**Goal:** handling with numbers, on keyboard **and** touch **and** gamepad.
**Work:** build one closed test loop (flat + hairpin + hill + gravel strip). A/B: (a) enhanced VehicleBody3D+Jolt (torque curve/gears or RPM model, per-wheel grip, suspension/stiffness, drift via handbrake+tire lateral friction) vs (b) GEVP raycast (`arcade_car`/`drift_car` presets). Unify input: read the existing actions properly (`Input.get_axis…`) + touch HUD + gamepad; steering by speed (less lock at high speed), camera = PhantomCamera chase (lag, FOV kick with nitro, look-ahead into corners). Visual wheel/suspension animation from physics state.
**Acceptance (test-loop log table, same driver inputs):**
- 100→0 km/h braking distance, slalom cone time, hairpin exit speed, drift initiation→recovery: recorded for both systems; winner chosen in `DECISIONS.md` with the table.
- Keyboard-only lap completable; touch-only lap completable; gamepad steer axis verified (or "no pad available" honestly recorded).
- Camera: no look_at errors in log; FOV kick measurable (`camera.fov` trace during nitro).
**Checkpoint:** `phase3-driving-v0.5.0`.

### PHASE 4 — Open coastal world (the Horizon part)
**Goal:** replace the box oval with a real coastal region you can roam.
**Work:** terrain engine from P1 decision (Terrain3D/HTerrain): 1–2 km² heightmap (coast shelf, beach, hills, mountain ring), flattened road corridors; **ribbon road mesh** along splines (PBR asphalt 2K ASTC + edge lines/curbs + sign/light props), dirt/gravel branches; ProtonScatter clusters (island trees with restored `.bin`s, Poly Haven rocks, poles, bushes — MultiMesh, distance-culled); village cluster (apartments façade + Kenney commercial billboards-tier buildings placed as *buildings*, roofs treated), petrol/signage props from city kits; correctly-wired **2K HDRI sky** + sun/ACES/fog tuned for Mobile renderer; ocean: large plane + vertex-wave shader (real displacement, shore foam faked by beach geometry); LOD/billboard policy per prop class. **Primitives retired deliberately**: cone mountains/sphere trees/box road removed *only after* their replacements are screenshot-verified (your no-placeholder rule, applied in order).
**Acceptance:**
- 6 fixed viewpoints (beach→mountains vista, village street, hairpin, forest road, harbour/coast, night-dusk same vista) — screenshot set per §3, all with real assets, zero primitive placeholders visible.
- Drivable loop ≥3 km without falling through terrain or hitting invisible walls (drive log / minimap trace).
- Frame stats screenshot (debug HUD: draw calls, tris, VRAM-ish texture memory) at MEDIUM tier recorded; scatter uses MultiMesh (instance count printed).
**Checkpoint:** `phase4-world-v0.6.0`.

### PHASE 5 — Race systems & AI (make it a game again, in the big world)
**Goal:** complete races worth playing, with visible opponents.
**Work:** fix progress maths (checkpoint index + segment fraction — deletes D1–D3 class bugs); lap timing/best-lap; live positions (1 Hz update + HUD + minimap); AI drivers: visible cars (P2 roster/Kenney traffic tier), wheels + spin, spline-following with speed profiles per corner, simple avoidance/overtake, rubber-band *optional & measured*; parked/moving traffic on open roads; wrong-way + reset-to-track; countdown→race→results flow on the new track(s); events config (circuit coast loop, beach sprint checkpoint run).
**Acceptance:**
- 4-car race start→finish headless/device run: positions change over time (log), player finish triggers results, reward/save verified.
- AI completes a lap with **no teleports** (remove `y<-2` hack; log max deviation from spline <5 m), no invisible cars (screenshot pack).
- Wrong-way warning fires; reset puts car on road heading correctly.
**Checkpoint:** `phase5-race-v0.7.0`.

### PHASE 6 — Audio & feel polish
**Goal:** sound like a car, feel like a car.
**Work:** engine loops (GEVP `4000.wav` base + Fab Vehicle SFX candidates — license-checked): idle/low/mid/high crossfade by RPM/throttle, per-profile pitch; skid (lateral-slip driven), wind (speed), surface loops (asphalt/gravel/sand by terrain tag), crash thuds (Kenney impacts), nitro whoosh, UI clicks; licensed music loop (replace undocumented `music.wav` or document it); fix audio manager (real WAV/OGG loading via `AudioStream` resources — delete hand-rolled header parser); Android haptics (rumble on crash/offroad, gated by setting); damage visuals: condition → smoke/sparks particles + handling penalty already stubbed, now visible.
**Acceptance:**
- `docs/ASSET_LEDGER.md` audio section: every file with source+license; ffmpeg `astats` loudness table (integrated target −16 LUFS ±2, true-peak ≤ −1 dBFS) attached.
- RPM→pitch trace during a scripted drive (log) proves crossfade follows throttle, not just speed.
- All sounds start/stop cleanly: zero audio ERRORs in a 60 s mixed-surface drive log.
**Checkpoint:** `phase6-audio-v0.8.0`.

### PHASE 7 — Mobile optimisation & Android release discipline
**Goal:** smooth on a mid-range phone, installable, reproducible.
**Work:** Mobile renderer + per-tier settings actually mapped to hardware tiers (ULTRA/HIGH/MEDIUM/LOW measured, auto-detect by `OS` features + first-run FPS probe); texture budgets (ground 2K, props 1K, heroes ≤2K maps, ASTC levels per tier, mipmaps on); mesh LODs + shadow atlas sizing per tier (kill SSAO/MSAA4X on MEDIUM/LOW); ProtonScatter culling distances; particle caps; APK size diet (report top-20 largest APK entries, strip unused locales/assets); **signed debug APK** from clean checkout (documented keystore generation, secrets out of git); cold-start + 10-minute thermal loop test.
**Acceptance:**
- On target device (or arm64 emulator, device preferred): **MEDIUM tier ≥30 FPS average at 720p over a 3-minute mixed driving loop** (Performance FPS + frame-time p95 logged; device model recorded — llvmpipe numbers explicitly *not* accepted).
- Memory: `adb shell dumpsys meminfo` PSS recorded; no OOM in loop; APK ≤150 MB (or budget waiver in DECISIONS with entry-size table).
- Clean-checkout rebuild: clone tag → documented commands → APK → `apksigner verify` passes → installs (adb install log).
**Checkpoint:** `phase7-mobile-v0.9.0`.

### PHASE 8 — Content complete, QA & release candidate
**Goal:** a finished, tested slice ready to hand over.
**Work:** events: coast circuit (laps), beach checkpoint sprint, drift challenge (score by angle/time — Phase 3 drift model); garage economy fully wired (all upgrades affect profiles measurably — tires/armor included, or removed UI honestly); settings screen reachable + persisted (graphics/audio/input), pause menu with resume; save versioning + migration; credits/licenses screen (ASSET_LEDGER rendered); automated suite grown (physics sanity, race-flow, save, garage purchase) green in headless CI; final visual evidence pack (§3) + 30–60 s Movie Maker/device gameplay clip; known-issues list with severities.
**Acceptance:**
- gdUnit4 suite: **all tests pass headless** (count reported), zero ERRORs in boot/race/results logs on final APK build tree.
- Every event completable start→finish (logs), every garage button functional (tap-through checklist signed).
- Final APK + evidence pack + tag `phase8-rc-v1.0.0`; recovery drill (§4) executed once from the tag on a clean folder.
**Checkpoint:** `phase8-rc-v1.0.0` (+ `git bundle` backup).

---

## 3. Visual testing workflow (screenshots & recordings — implemented Phase 1, used every phase)

**Principle:** if it isn't captured, it didn't happen (standing rule 17). Two capture paths, both honest about their limits:

1. **In-engine stills (Godot):** fixed screenshot helper — writes `user://evidence/` (directory auto-created), PNG named `p{phase}_{scene}_{viewpoint}_{gitSHA8}.png`; refuses silently-null textures (headless dummy) with a loud log. Standard shot list per phase: title, garage (each car ¾-front), race start, chase cam, reverse cam, cockpit (if fitted), drift moment, crash moment, vista points (P4+). Fixed debug viewpoints via an `evidence` scene that teleports camera/car to preset transforms (deterministic comparisons across phases).
2. **Sandbox stills:** Xvfb + llvmpipe (✅ proven renders Forward+/Mobile frames) — good for *composition/asset-load verification*, labelled `llvmpipe` in filenames; **never** used for FPS claims.
3. **Gameplay video:** (a) Godot **Movie Maker** mode (`--write-movie`) on the workstation for deterministic clips; (b) `adb exec-out screencap -p` / `screenrecord` on device for truth; (c) ffmpeg (free static build, Phase 1) for contact sheets/trimming. Clips named like stills + `.mp4`.
4. **Comparison discipline:** each phase's evidence folder gets a one-page `VISUAL_NOTES.md` (what changed vs previous tag, viewpoint-by-viewpoint). Prior-phase PNGs are never overwritten — new tag, new folder.
5. **Performance overlay:** debug HUD toggle (FPS, frame ms, draw calls, tris, physics ticks) forced ON in every performance screenshot — a pretty still without stats proves nothing about optimisation.

*Reality note from the audit:* the current screenshot code (absolute `/home/user/shots`, no mkdir, headless-null) is replaced in Phase 1 step 4; until then, no phase may cite screenshots.

---

## 4. GitHub checkpoint & recovery strategy (used after every phase)

**Branching:** `main` = last checkpointed phase only. Work on `phaseN/<slug>` branches; merge to `main` **only after acceptance tests pass**. Audit baseline branch: `audit/baseline`.

**Per-phase checkpoint ritual (no exceptions):**
1. Tests green (headless logs + evidence pack committed under `docs/evidence/phaseN/` — PNGs small; videos kept out of git, referenced by bundle/Drive link).
2. `docs/ASSET_LEDGER.md` updated (every new asset: source URL/repo path, license, SHA256, tri/texture budget).
3. Commit message format: `phaseN: <summary> | tests: <log links> | evidence: <shot ids>`.
4. Tag: `phaseN-<slug>-vX.Y.Z` (semver: minor per phase) **and** push branch+tag (`git push origin main phaseN/... --tags`).
5. Full backup: `git bundle create backups/coastal_phaseN_vX.Y.Z.bundle --all` + copy to Google Drive (standing rule 13) + SHA256 manifest (`sha256sum` of bundle + APK). APKs named `coastal_racer_pN_vX.Y.Z.apk` stored **outside** the repo (`_builds/` gitignored) and mirrored with the bundle — never committed (size).
6. `CHANGELOG.md` entry: added/fixed/known-issues vs previous tag.

**Recovery (tested once in Phase 8):** fresh folder → `git clone` (or `git bundle verify/open` if offline) → checkout tag → run `docs/TOOLCHAIN.md` recipe (pinned Godot/JDK/SDK/templates/Blender) → `--import` → `--export-release` → verify APK signature. Target: first playable build ≤30 min on the workstation. **Rollback** = checkout previous tag; asset folders are additive (nothing deleted), so rollback never loses downloaded content.

**Repo-size hygiene:** `.godot/` gitignored from Phase 1 (untrack-with-files-kept requires your approval); hero GLBs/textures committed normally while each <100 MB; evaluate **Git LFS** before any single asset >50 MB enters the game repo (the 20 GiB Fab vault stays a *separate* archive repo — and per audit §7, its public/private status is your decision).

**Credentials note:** this sandbox session has no GitHub credentials/`gh`. Checkpoints above are executed either (a) by you from your workstation with the exact commands in `docs/TOOLCHAIN.md`, or (b) here if you grant access. Reports and evidence are generated to be commit-ready either way.

---

## 5. Explicitly NOT in this roadmap (scope guards)

Steam/multiplayer/ads/IAP/analytics (standing rules: debug keystore only, none of these) · character on-foot gameplay · weather/day-night cycle (Phase 4 sky is fixed-time-of-day unless you approve scope) · damage deformation modelling (particles+handling only) · any asset whose license can't be verified · low-poly hero-car style without your explicit approval.

---

**Approval gate:** reply go/no-go (and any reprioritisation — e.g. licence decisions in audit §7, Terrain3D-vs-HTerrain fallback comfort, target device for Phase 7) and Phase 1 begins exactly as written above.
