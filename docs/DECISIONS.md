# 📋 DECISIONS — recorded decisions with evidence

## D1 — Renderer: Forward+ vs Mobile (Godot 4.8)

| | |
|---|---|
| **Status** | 🔴 **NO DECISION — requires real GPU / device benchmark** (2026-12-18, Phase 1 Task 8 / T1.8) |
| **Current project setting** | `forward_plus` — **unchanged** by this task |
| **Decision rule** | Approval B: renderer chosen by measurement (same-scene A/B), never pre-selected, never by guesswork |
| **Evidence collected** | `docs/evidence/phase1/renderer_ab/` (harness + raw results/logs) — this document summarizes it |

### Test environment (exact — read before trusting any number)

| Component | Value |
|---|---|
| Host | Sandbox VM in `Asia/Baghdad` cloud env; Linux `6.1.190+` x86_64 (e2b), **2 CPUs** |
| CPU | Intel(R) Xeon(R) Processor @ 2.60 GHz (VM vCPU) |
| RAM | 1,982 MB total (≈1.3 GB available) |
| GPU | **None.** No `/dev/dri` device exists. All rendering is **software**: Mesa **llvmpipe** (LLVM 19.1.7, 256 bits) |
| Vulkan | 1.4.305 via lavapipe/llvmpipe (windowed runs) |
| Display | Headless dummy driver (headless runs) / Xvfb 640×360 or 320×180 (windowed runs) |
| Audio | Dummy driver (sandbox has no sound card; unrelated to rendering) |
| Engine | Godot `4.8.stable.official.6b1d9928d` (pinned; SHA-256 verified) |
| Scene | Unmodified `res://scenes/race.tscn` (race_builder HIGH quality preset via GraphicsManager) |
| Controls | Identical scene/assets/camera/quality/duration both configs; RNG seeded (`seed(20261218)`) so procedural placement matches; only `rendering/renderer/rendering_method` toggled between runs (reverted after) |
| Protocol | Wall-clock warmup 10 s discarded, then 20 s of per-frame interval samples (`benchmark_harness.gd`, committed); frame = full main-loop iteration |

> ⚠️ **Classification: DIAGNOSTIC ONLY.** llvmpipe is CPU software rasterization. These numbers measure engine CPU-loop behaviour on a 2-core VM — they are **not** GPU performance evidence for any desktop GPU and **not** Android performance evidence for any phone GPU. No Android device was available; nothing here may be quoted as device FPS.

### Results — headless (dummy rendering driver)

Dummy rendering performs no rasterization; frame intervals are paced by the dummy display (~6.9 ms) and identical CPU scene-update work. The renderer method cannot influence these numbers — a control experiment demonstrating the null case:

| Metric | Forward+ | Mobile |
|---|---|---|
| Frames in 20 s window | 2,899 | 2,899 |
| Median frame | 6.900 ms | 6.899 ms |
| p95 frame | 7.265 ms | 7.232 ms |
| Variance (ms²) | 0.078 | 0.064 |
| Median FPS-equivalent | 144.93 | 144.95 |
| Frames >25 ms / >50 ms | 0 / 0 | 0 / 0 |
| Static memory (max) | 411,223,222 B | 411,223,150 B |
| Primitives/draw calls | 0 (dummy driver) | 0 (dummy driver) |
| ERRORs | 0 | 0 |

Interpretation: **no measurable difference** — expected, because no rendering occurs and scene CPU work is method-independent. This validates the harness (identical scene ⇒ identical CPU loop) but says nothing about GPUs.

### Results — windowed Vulkan (lavapipe llvmpipe): both configs OOM-killed in this sandbox

| Config | Resolution | Outcome | Engine banner (proof method was active) | Warnings |
|---|---|---|---|---|
| Forward+ | 640×360 | Killed (exit 137, sandbox OOM) ~70 s in, twice | `Vulkan 1.4.305 - Forward+ - llvmpipe` | 0 |
| Mobile | 640×360 | Killed (137) after ~215 s, during measure window | `Vulkan 1.4.305 - Forward Mobile - llvmpipe` | 1 (below) |
| Mobile | 320×180, `LP_NUM_THREADS=1` | Killed (137) after ~225 s | Forward Mobile (as above) | 1 (SSAO, below) |

- No frame-time samples, memory figures or screenshots could be completed for either method — lavapipe shader compilation + rendering of the full race scene exceeds the sandbox's ~2 GB RAM. **No numbers are invented for these configs; the OOM logs are the evidence** (`results/forward_plus_xvfb.log`, `results/mobile_xvfb.log`, `results/mobile_xvfb_small.log`).
- **Feature evidence (real):** under Mobile, the engine warned — `WARNING: Screen-space ambient occlusion (SSAO) is only available when using the Forward+ or Compatibility renderers` — triggered by the project's HIGH quality preset (`scripts/graphics_manager.gd:30`). Under Mobile the HIGH preset's SSAO is therefore silently unavailable (warning only). Forward+ produced no such warning.
- **Screenshots:** none could be captured for either method (processes died before/at capture). `renderer_ab/scene_reference_opengl3_compat_task7.png` is included **only** as a scene-content reference from Task 7 (OpenGL3 Compatibility fallback at 640×360) — it is **not** a Forward+ or Mobile method screenshot and must not be cited as one.

### Android compatibility implications (what is and isn't known)

- The renderer method is a project setting (`project.godot`), not an export-preset blocker: the existing secret-free "Android Debug" preset exports successfully with the current `forward_plus` setting (CI-proven, Tasks 5–7). Exporting with `mobile` was **not** tested on a device in this environment (no JDK/SDK/device run for the toggled setting) — flagged as untested, not assumed.
- Observed limitation: **SSAO is unavailable under Mobile** (engine warning above) — relevant because the project HIGH preset enables it; a Mobile choice would need a preset/quality adjustment for that feature.
- General engine guidance (labelled expectation, **not** measured here): Forward+ suits desktop-class GPUs and offers the full post-processing set; Mobile targets tile-based mobile GPUs with a reduced feature set and typically lower GPU cost. Which one wins on the *actual target phone* for *this* scene cannot be derived from llvmpipe.
- No Android runtime failures were observed because no Android runtime was executed in Task 8. No claim is made.

### Limitations of this benchmark

1. Software rendering only (llvmpipe) — CPU rasterization costs dominate and invert real GPU trade-offs.
2. Headless dummy-driver runs measure no rendering at all (null control, above).
3. Windowed Vulkan runs OOM-killed in the 2 GB sandbox before producing samples/screenshots.
4. Single scene (race), single quality preset (HIGH), short windows; sandbox CPU (2 vCPU) is shared/virtualized.

### Recommendation

**NO DECISION.** Keep `rendering_method="forward_plus"` unchanged. The renderer decision (approval B) remains open and **requires a real-GPU benchmark**:

1. Re-run the committed harness (`docs/evidence/phase1/renderer_ab/benchmark_harness.gd`) on the workstation GPU (Vulkan, Forward+ vs Mobile, 1280×720, same seeded protocol), recording median/p95/variance + screenshots from both methods.
2. Build the Android Debug preset twice (one per method, debug-signed) and run the same harness/scene on the physical test phone, recording device model/resolution/GPU/Android version with the numbers.
3. Decide from those two datasets (desktop + device), including the SSAO-under-Mobile preset adjustment if Mobile wins.

*Recorded 2026-12-18 during Phase 1 Task 8 (T1.8). Supersede only with a new dated entry citing real-GPU/device evidence.*

## D2 — Terrain engine: Terrain3D vs HTerrain (Godot 4.8)

| | |
|---|---|
| **Status** | ⛔ **BLOCKED — GUI-capable environment required** (2026-12-18, Phase 1 Task 9 / T1.9); **retry 2026-12-19 on a GitHub Actions virtual desktop also BLOCKED** (GUI automation unreliable — see addendum below). **No terrain engine selected. T1.9 remains OPEN, not DONE.** |
| **Current production state** | **No terrain plugin installed or enabled.** Production `project.godot` unchanged by this task; renderer still `forward_plus` (D1); production race terrain untouched. All T1.9 plugin work was done in a disposable copy, deleted after evidence was recorded. |
| **Decision rule** | Approval C + `PLUGIN_AND_RENDERER_TEST_MATRIX.md` T1: Terrain3D is kept only on a full genuine-GUI PASS (0 GUI script ERRORs; create/import + save + reopen persistence verified; 120 s run 0 ERRORs; debug export 0 export-plugin ERRORs with arm64 `.so` present). On any essential failure, HTerrain is tested under the same bar. Never both as active production terrain systems. |
| **Evidence collected** | `docs/evidence/phase1/terrain3d_gui_test/` (`README.md` attempt log + diagnostics + rerun protocol; `TERRAIN_INSPECTION.md`; editor logs; one valid editor frame; one labelled capture-failure frame) |

### What was inspected (exact artifacts)

- **Terrain3D v1.1.0-stable** (official TokisanGames release zip, 45,665,295 B, SHA-256 `51b78bc758f5759cbc8eaaab14e5cf4e8661717e265fdd760f5abf945f15b243`), MIT licence, vendor-stated Godot 4.5–4.8+ support, GDExtension with Linux x86_64 and Android arm32/arm64 binaries in the zip. Full detail in `TERRAIN_INSPECTION.md`.
- **HTerrain 1.8.1-dev** (`Zylann/godot_heightmap_plugin`, addon `addons/zylann.hterrain`, pure GDScript): identified as the fallback candidate; **licence NOT verified** (no LICENSE file at repo root; GitHub API `NOASSERTION`) — adoption is barred until the author licence is confirmed, independent of any test result.

### Why BLOCKED (attempt summary — details in the evidence README)

The sandbox offers only an Xvfb virtual display with **no window manager**. The GUI editor launches and renders (one valid captured frame; window listing confirmed the editor running with the plugin pre-enabled for 140 s). However, reliable *visually verified interaction* — the substance of a GUI workflow test — was not achievable: the editor main menu bar is absent from the sole valid capture (content begins at the dock headers, so Project Settings → Plugins cannot be located/verified), root-window captures returned pure black in 4 of 5 later sessions, one screenshot attempt hung, and SIGTERM/window-manipulation sessions behaved inconsistently. The essential workflow steps (Plugins-tab toggle, Create Node search, Data Directory folder picker, Save/Open dialogs) cannot be performed verifiably under blind clicking, and blind clicking is not a genuine GUI test. Per the task rule, the correct outcome is BLOCKED, not a guessed pass/fail. HTerrain is equally untestable in this environment.

Labelled diagnostics (disposable copy, plugin pre-enabled by file edit — **not** a GUI workflow test): headless dummy-display editor reproduces the known `DoubleSlider._ready` Nil→int script error, root-caused to `interface/editor/display_scale` returning Nil under the dummy display (`double_slider.gd:25`); under the Xvfb GUI editor the same plugin load produced **0 ERRORs over 140 s** with the window mapped — consistent with a headless-only artifact. Workflow, persistence, 120 s run, and export criteria were **not** performed; the Phase-0 export-plugin `get_version` error and arm64 `.so` bundling remain prior evidence, not re-verified here.

### Limitations

1. No physical display, GPU, or window manager in the sandbox (llvmpipe software rendering, 2 vCPU / 2 GB RAM).
2. Screenshot capture of the GL editor window unreliable (black frames / hang); menu bar not visible in the one valid frame.
3. GUI workflow, save/reopen persistence, 120 s run, and GUI-driven export all unperformed — for both candidate plugins.
4. HTerrain licence unverified; Terrain3D export-plugin error behaviour under a genuine GUI export unknown.

### Recommendation

**Keep D2 BLOCKED. Install neither plugin in production.** Complete T1.9 on a GUI-capable workstation by following the rerun protocol in `docs/evidence/phase1/terrain3d_gui_test/README.md` (official zip + hash, GUI activation, 512×512 disposable terrain, save/reopen, 120 s run, debug export with arm64 `.so` + 0 export-plugin ERRORs). Record Terrain3D KEEP only on full PASS; otherwise cleanly disable it and repeat for HTerrain (licence verified first) for FALLBACK. Supersede this entry only with a new dated entry citing genuine GUI evidence.

*Recorded 2026-12-18 during Phase 1 Task 9 (T1.9). T1.9 remains OPEN/BLOCKED — this entry intentionally does not close it.*

### Addendum 2026-12-19 — Task 9 retry (virtual desktop): still BLOCKED

A retry was run on GitHub Actions `ubuntu-24.04` runners with a genuine virtual-desktop stack (Xvfb + **Openbox** window manager + xdotool, tesseract OCR-guided clicks, genuine screenshots), Godot `4.8.stable.official.6b1d9928d`, Terrain3D `v1.1.0-stable` (SHA-256 verified) installed **only in a disposable copy** (`/tmp/t3dtest`), with a deterministic 512×512 `.r16` heightmap. Four disposable harness iterations were executed (runs 50434527147, 50434636361, 50435590714, 50439834755; harness commits `617ddbb…`, `16456de…`, `d83452d…`, `61aae29…`; the temporary workflow was removed in the evidence commit). Full evidence: `docs/evidence/phase1/terrain3d_gui_test/retry_2026-12-19/RETRY_REPORT.md`.

**Genuinely exercised (best run):** editor launch/window/menus verified; `importer.tscn` opened via FileSystem GUI; new scene created via GUI with `Terrain3D` + `DirectionalLight3D` + `Camera3D` nodes (Inspector functional, v1.1.0); scene saved via GUI (`terrain_test.tscn`); editor closed and reopened with the scene/tree persisting; F6 run 120 s with 0 SCRIPT ERRORs (empty-data scene); headless run of the scene for the full 135 s timeout window with only the benign `free_editor_textures` WARNING (0 SCRIPT ERRORs).

**Not accomplished (automation-side causes, each root-caused in the report):** Terrain3D *editor plugin* never enabled via GUI (fresh-import modal dialog still active swallowed the menu click — OCR token `(Re)Importing` mismatch); heightmap import never ran (automation clicked the scene tab instead of the tree node → empty Inspector; multiword OCR queries split by argv) so no `terrain_data/` was produced and Data Directory was never assigned (hence the node's expected "Data directory is empty" error); Android Debug export **not attempted** (headless step's expected timeout-124 exit failed the harness step under `bash -e`, skipping export).

**Disposition:** BLOCKED per the task rules — PASS requires the complete workflow; FAIL requires a reproducible Terrain3D defect, and none was observed (everything Terrain3D-related that was actually exercised worked). GUI automation on the virtual desktop proved unreliable across four iterations. **Keep D2 BLOCKED; install neither Terrain3D nor HTerrain in production.** HTerrain remains excluded (licence still unverified; fallback consideration requires a Terrain3D FAIL plus independently verified licence + compatibility, neither of which occurred). Any future attempt must first apply the automation fixes enumerated in the retry report (modal-token/substring wait, tree-node clicks, single-token OCR queries, timeout-124 handling) and then execute the README protocol end-to-end (GUI activation → 512×512 import → save/reopen → 120 s run → debug export with arm64 `.so` + 0 export-plugin ERRORs).

*Addendum recorded 2026-12-19 during the T1.9 retry. T1.9 remains OPEN/BLOCKED — this addendum intentionally does not close it.*

## D3 — Test framework: gdUnit4 (exactly one)

| | |
|---|---|
| **Status** | 🟢 **DECIDED — gdUnit4** (2026-12-18, Phase 1 Task 10 / T1.10). It is the project's **only** test framework. |
| **Pin** | gdUnit4 `7.0.0` (`plugin.cfg`) at upstream master commit `8b89208a1be482848be3296e4bf70d43f1d5a530` (2026-12-15), official source `godot-gdunit-labs/gdUnit4`, **MIT** licence (`addons/gdUnit4/LICENSE`). Tarball SHA-256 `2ed2579be3ad12fd70d9e54310fb67a8a0d78dc70c658bcbbf9fd05ffd2a2cd0`. Installed as `addons/gdUnit4` (sources + committed `.uid`/`.import` sidecars). |
| **Why this pin** | The latest numbered release (v6.2.3, 2026-11-01) supports only up to Godot 4.7.1 per the upstream compatibility table, while this project is pinned to Godot `4.8.stable.official.6b1d9928d`. The v7.0.0-line master pin lists Godot 4.7 / 4.7.1 / 4.8.dev7. It was therefore verified **empirically on the exact pinned engine build** (local + CI runs below) rather than assumed compatible. Re-pin to the first v7.0.0 release tag when published, and re-verify. |
| **Evidence collected** | `tests/` (4 suites, 5 tests); CI run **50285390959** on commit `f553fb1c96370fd9de8055be00843a9cde3fb9f1` — both jobs SUCCESS, import-job log shows `Overall Summary: 5 test cases \| 0 errors \| 0 failures \| 0 flaky \| 0 skipped \| 0 orphans`, exit 0. Full pin/command record: `docs/TOOLCHAIN.md` §1 + §5. |

### The five smoke tests (all against real project behaviour)

1. `tests/test_autoloads.gd` — GameState/GraphicsManager autoloads present at boot; GameState defaults and car-catalogue table alignment (files/names/prices all length 4), upgrade keys, valid graphics preset.
2. `tests/test_title_screen.gd` — title scene `_ready()` builds the real menu (DRIVE!/GARAGE/QUIT buttons, "COASTAL RACER" label).
3. `tests/test_race_scene.gd` — race scene builds Player vehicle, exactly 8 checkpoints, HUD Countdown+Info labels, race-flow node with countdown 3.0 (2.5 s simulated).
4. `tests/test_race_flow.gd::test_countdown_and_checkpoint_state_machine` — ordered checkpoints only (out-of-order ignored), lap wrap, best-lap 25.0 s, finish exactly at lap 3.
5. `tests/test_race_flow.gd::test_reward_payout_once_only` — rewards 500/250/100/0 by position and the pay-once guard.

Runner command (local and CI identical in form): `"$GODOT_BIN" --headless --audio-driver Dummy --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests`. Local recorded result: exit 0, 5/5 PASSED, 0 script ERRORs. CI integration: `import` job step after the clean-import gate; fails on runner exit ≠ 0 (100 = errors/failures, 101 = orphans) or any `SCRIPT ERROR` line; `gdunit.log` uploaded as artifact. Reports directory `reports/` is gitignored.

### Defect fixes made necessary by testing (separate commit `915885f398b2ecf6039df0ecfd90853d4539c3b2`)

1. `scripts/hud.gd` `_process` and `scripts/audio_manager.gd` `_process` dereferenced `get_tree().current_scene` unguarded — script error whenever the scene runs embedded (tests) or during transitions. Now null-guarded; behaviour identical when a current scene exists.
2. `scripts/race_builder.gd` created the `world_geometry` builder node `wg`, used its three build methods, but never freed it — one leaked orphan Node3D per race build (found by gdUnit's orphan monitor). Now `wg.free()` after the guardrail build.

No gameplay behaviour, renderer (`forward_plus`, D1), or terrain-engine state (D2 BLOCKED) was changed by this task. Title/race headless runs after the fixes: exit 0, 0 ERROR lines.

### Limitations

1. Pin is a v7-line master commit (pre-release line), empirically verified on Godot 4.8-stable official here; upstream may still adjust 4.8-stable support — re-pin/re-verify at the v7.0.0 release.
2. Tests run headless with the dummy rendering driver: no visual/rendering assertions are possible in this environment (by design — T1.9-style GUI/visual testing remains blocked per D2).
3. The race-scene test simulates 2.5 s; it does not drive a full race to the results scene.

### Recommendation

**Keep gdUnit4 as the sole test framework.** Add future tests as `res://tests/test_*.gd` suites extending `GdUnitTestSuite` with `test_*` functions and run the recorded command locally + via CI before merging. Do not add a second framework.

*Recorded 2026-12-18 during Phase 1 Task 10 (T1.10). T1.9 (terrain GUI test) remains BLOCKED and open per D2 — unaffected by this decision.*

## D4 — Plugin shortlist staging: copied **disabled**, none adopted (Task 11)

| | |
|---|---|
| **Status** | 🟡 **STAGED — DISABLED** (2026-12-18, Phase 1 Task 11 / T1.11). Four candidate plugins are copied into `addons/` but **none is enabled or integrated**. This is staging for later isolated gates, not adoption or compatibility proof. |
| **Staged (verified pins)** | ProtonScatter `4.2.0` @`7198cc0…` (MIT), PhantomCamera `0.12.1.1` @`eca3b05…` (MIT), JoltKit `1.0.0` (release zip, upstream-SHA-verified, MIT), GEVP pack @`c392257…` (MIT, no `plugin.cfg` by design). Full inventory, artefact SHA-256s, exclusions, and per-plugin gates: `docs/PLUGIN_SHORTLIST.md`. |
| **Excluded** | Terrain3D (T1.9 BLOCKED — D2 unchanged) and HTerrain (licence unverified — D2 unchanged) were **not** copied. LimboAI/Beehave/State Charts not in this task. |
| **Production state** | `project.godot` unchanged by this task (no enablement); renderer `forward_plus` (D1); gdUnit4 remains the only test framework (D3, still 5/5 green with the staged folders present). |
| **Evidence collected** | Local: clean import 0 ERRORs, gdUnit 5/5 exit 0, title/race runs 0 ERRORs — all with plugins disabled. CI run **50293305930** on `5556562841d2d6910a09dca38deff3d2d0a5af52`: both jobs SUCCESS (import gate + gdUnit step + Android Debug export). |

Adoption rule unchanged: a plugin may be enabled only after passing its
isolated matrix gate (P1 ProtonScatter ≥500-instance scatter, Phase 4; P2
PhantomCamera chase-rig tracking/FOV, Phase 3; P3 JoltKit must *beat*
engine-default Jolt in the Phase-3 A/B — loading alone earns nothing; P4 GEVP
winner-takes-all vehicle A/B vs `VehicleBody3D`, loser removed). Record any
adoption as a new dated entry superseding the relevant part of D4.

*Recorded 2026-12-18 during Phase 1 Task 11 (T1.11). T1.9 remains BLOCKED (D2); T1.10 remains DONE (D3) — both unaffected.*
