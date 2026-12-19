# Task 9 Retry — Terrain3D genuine-GUI validation on a virtual desktop

**Date:** 2026-12-19 · **Task:** Phase 1 / T1.9 retry · **Branch:** `phase1/baseline` only (production untouched, `main` unchanged)

## Verdict: **BLOCKED**

GUI automation unreliable. The virtual desktop itself worked (Xvfb + Openbox + real Godot editor windows, genuine screenshots, real mouse/keyboard events via xdotool), and every Terrain3D behaviour that actually got exercised worked — but OCR-guided automation flaws prevented completing the required workflow (editor-plugin activation via GUI, heightmap import, Data Directory assignment, Android export). Per the task decision rules this is neither PASS (workflow incomplete) nor FAIL (no reproducible Terrain3D defect; all blockers are automation-side).

## Environment (every run)

- GitHub Actions `ubuntu-24.04` runner, kernel `7.0.0-1018-aws` (see `logs_run4/versions.txt`).
- Godot **`4.8.stable.official.6b1d9928d`** (official zip SHA-256 `df6cc1aa…8893` verified in-job).
- Virtual desktop: **Xvfb :99, 1920×1080×24 + Openbox** (window manager — unlike the original attempt), driven by `xdotool`/`wmctrl`; screenshots via `scrot`; OCR clicking via tesseract TSV helper (`/tmp/ocr_find.py`).
- Disposable project copy at `/tmp/t3dtest` (`cp -a` of the repo, `.godot/` and `.git/` removed so the first editor launch performs a genuine fresh (Re)Import). **Terrain3D was never installed into or enabled in the production project.**
- Terrain3D **v1.1.0-stable** official zip (SHA-256 `51b78bc758f5759cbc8eaaab14e5cf4e8661717e265fdd760f5abf945f15b243` verified in-job), copied only into the disposable copy's `addons/terrain_3d/`.
- Test heightmap: deterministic 512×512 `.r16` (uint16 LE, smooth sine/cosine hills, generated in-job by a fixed Python snippet).
- Editor launched with `--rendering-driver opengl3 --audio-driver Dummy` (llvmpipe software GL; Vulkan surface extension unavailable on the runner — falls back to OpenGL 3, Compatibility renderer in-editor; project renderer setting untouched).
- The CI harness workflow (`.github/workflows/terrain3d-gui-test.yml`) was **temporary/disposable and is removed in the evidence commit** that adds this report. Evidence artifacts: `terrain3d-gui-evidence-<sha>` per run.

## Runs (4 harness iterations, all in the disposable copy)

| Run | Harness commit | Actions run | Outcome | Root cause |
|---|---|---|---|---|
| C1 | `617ddbbf48a088eff91f2f5542fb4477bbb67c16` | 50434527147 | Job failed in ~1 min at apt step | `Xvfb -version` exits 1 ("Unrecognized option") under `set -e`. No GUI work attempted. Log: `joblogs/run1_…` |
| C2 | `16456de81b0eefd07b61167f45483f16e18d97a0` | 50434636361 | GUI step failed ~8 min in | GHA default shell is `bash -e`; `wait_scan` returned 1 → step aborted before any click. `SUMMARY_run2_…` |
| C3 | `d83452d268875795c996efbda6274b72a20f7762` | 50435590714 | Job "success" (hollow — `set +e`) | `scrot` does not overwrite existing files → OCR kept reading the first stale frame; nearly every click missed; no `terrain_data/`, no scene; headless/export skipped. `SUMMARY_run3_…` |
| C4 | `61aae29496f251c20679c49e6a85f6a492363168` | 50439834755 | GUI step exit 0; headless step failed (exit 124, see below); export skipped | Partial genuine success — see step table. `SUMMARY_run4_…` |

## Required workflow — what genuinely happened (best run C4, unless noted)

| # | Required step | Result | Evidence |
|---|---|---|---|
| 1 | Launch editor GUI, verify window/menus | ✅ Window mapped (id 4194307 after 20 s); menubar/docks/viewport all genuinely rendered and captured | `screenshots_run4/01_editor_open.png` |
| 2 | Activate Terrain3D via editor UI | ❌ **Not accomplished.** Project-menu click landed, but the fresh-import modal dialog ("(Re)Importing Assets … 99%") was still active, so the menu interaction was swallowed; Settings/Plugins/Terrain3D-row OCR all missed. The `project.godot` enable-verification never fired. (The Terrain3D *node class* was nevertheless available in the Create dialog after the project scan — class registration is not editor-plugin activation; editor menus/tools remain unverified.) | `screenshots_run4/02_project_menu.png` (modal at 99%); `SUMMARY_run4_…` |
| 3 | Create disposable 512×512 terrain | ⚠️ Partial: new scene + `Terrain3D` node + `DirectionalLight3D` + `Camera3D` created **via GUI** (Ctrl+N → 3D Scene → dock `+` Create dialog). No imported data (see #4). | `screenshots_run4/16_terrain_node.png` (Terrain3D Inspector, v1.1.0) |
| 4 | Import/assign test heightmap | ❌ **Not accomplished.** `importer.tscn` was genuinely opened via the FileSystem GUI, but the automation clicked the scene *tab* instead of the tree node, leaving the Inspector empty; every importer field/button search then missed. `terrain_data/` was never created. Data Directory assignment on the new node also missed (multiword OCR query bug, below). | `screenshots_run4/09_importer_selected.png` (empty Inspector); SUMMARY "terrain_data MISSING" |
| 5 | Save, close, reopen, verify persistence | ✅ Scene saved via GUI to `terrain_test.tscn` (1637 B, in disposable copy); editor closed via window close; reopened editor shows `terrain_test.tscn` open with the full node tree intact (Terrain3D warning persists, as expected with no data directory). | `screenshots_run4/21_reopened_scene.png` |
| 6 | Run test scene ≥120 s | ⚠️ Ran, but of an **empty-data** scene: F6 in-editor run 120 s with **0 SCRIPT ERRORs** (gray viewport — no terrain data, default camera transform); headless run of the same scene ran until the 135 s `timeout` kill (exit 124 = still running, the expected outcome) with only the benign `free_editor_textures` WARNING. The headless *step* was marked failed because exit 124 hit GHA `bash -e` (harness bug), which then skipped the export step. | `screenshots_run4/23_game_running_120s.png`; `logs_run4/headless120.log`; `SUMMARY_run4_…` |
| 7 | Test editor plugin after reopening | ⚠️ Editor reopened cleanly (0 SCRIPT ERRORs in session 2); Terrain3D node/inspector functional. The *editor plugin* itself was never GUI-enabled (see #2), so plugin menus/tools were not validated. | `logs_run4/editor2.log` |
| 8 | Android Debug export from disposable copy; inspect plugin errors/arm64 | ❌ **Not attempted** — export step skipped in C4 (headless-step 124 failure propagated) and skipped in C3 (scene missing). Terrain3D Android `.so` bundling / export-plugin behaviour remains verified only by prior Phase-0 evidence, not by this retry. | SUMMARY files; job logs |

Session script-error counts (C4): editor session 1 = 1 (pre-existing staged-GEVP global-class conflict, `VehicleController hides a global script class` — unrelated to Terrain3D, present because the disposable copy contains the disabled staged GEVP folder); editor session 2 = **0**. The only Terrain3D error anywhere is the expected `Data directory is empty. Set it to save regions to disk.` (`logs_run4/editor1.log:89`), i.e. a direct consequence of automation never assigning the directory.

## Automation flaws found (all harness-side; fixes for any future attempt)

1. **Modal-dialog token mismatch:** OCR exact-token match missed `(Re)Importing` (parentheses not stripped), so `wait_scan` exited while the modal import dialog was still up → subsequent menu clicks swallowed (C4 step 2). Fix: strip `()` or substring-match; also wait for dock content, not just menubar.
2. **Tab-vs-tree click:** "Importer" OCR matched the scene tab title (479,76) before the tree node → empty Inspector → all importer fields missed (C4 step 4). Fix: click tree coordinates / restrict crop to the Scene dock.
3. **Multiword OCR queries split by argv:** `"Data Directory"`, `"Height Scale"`, `"Run Import"`, `"Save to Disk"` reached the OCR helper as separate args, searching the wrong word/full frame. Fix: single-token queries (`Directory`, `Scale`, `Run`, `Disk`) or proper quoting.
4. **`scrot` no-overwrite** (C3): stale `_cur.png` poisoned every OCR search until `rm -f` was added.
5. **GHA `bash -e` interactions** (C2 abort; C4 headless-step 124): `timeout … 135` returning 124 under `-e` fails the step; the intended "still running at 135 s" outcome must be captured (`ec=0; timeout … || ec=$?`) instead.
6. **Gray placeholder text** ("Filter Files") is unreadable to tesseract; worked around with fixed dock coordinates (C4, successful).
7. Collapsed Inspector sections hide labels (`Position`/`Rotation` missed in C4).

Positive automation results worth keeping: coordinate fallbacks for dock fields, plugin-checkbox offset search with `project.godot` verification (implemented, never reached), Create-dialog node creation via the dock `+` button (worked 3/3 in C4), and FileSystem-filter double-click opening (worked in C4 session 1 and for `terrain_test` filtering in session 2).

## Decision

- **Not PASS:** plugin activation via GUI, heightmap import, data-directory assignment, imported-terrain persistence/visual run, and Android export were not completed/verified.
- **Not FAIL:** no reproducible Terrain3D defect was observed. Everything Terrain3D-related that the automation managed to exercise — editor class load, importer scene open, node creation, Inspector (v1.1.0), scene save/reopen, F6 run (120 s, 0 SCRIPT ERRORs), headless run (135 s, warning only) — worked. The single Terrain3D ERROR (empty data directory) is the documented, expected consequence of the missing assignment step.
- **BLOCKED:** the genuine-GUI workflow could not be driven reliably by OCR-guided xdotool automation on the virtual desktop across four harness iterations; each iteration surfaced distinct automation-side failure modes (above). Terrain3D is therefore **not validated and not adopted**; production remains plugin-free (D2 stays BLOCKED). HTerrain remains excluded (licence still unverified; per instructions it may only be considered after an independently verified licence + compatibility, following a Terrain3D fail — which did not occur).

## Production impact

None. No production files were modified by this retry (only the temporary harness workflow, now removed, and this evidence/docs update). `project.godot` unchanged; renderer still `forward_plus`; no terrain plugin installed or enabled in the repo; `main` unchanged (`a17b3f47073ce9e177cbf82baa5b55273230eb7b`). Because no production files changed, the clean-import gate / gdUnit4 rerun condition does not trigger.

## Contents of this evidence directory

- `SUMMARY_run2_C2_50434636361.txt`, `SUMMARY_run3_C3_50435590714.txt`, `SUMMARY_run4_C4_50439834755.txt` — automation transcripts (clicks, OCR misses, file checks).
- `logs_run3/`, `logs_run4/` — editor stdout logs, versions, Xvfb/Openbox logs, headless log.
- `joblogs/` — full GitHub Actions job logs for runs C1–C4 (C1 failed before the GUI step; its artifact was empty).
- `screenshots_run4/` — genuine editor captures: import modal (01/02), importer scene with empty Inspector (09), Terrain3D node Inspector (16), reopened scene (21), F6 run (23).
- `screenshots_run3/` — C3 captures: (Re)Importing modal (01), F6 run of the wrong scene (title screen) (23).

*Retry recorded 2026-12-19 (T1.9). Verdict BLOCKED — T1.9 remains OPEN, not DONE. See `docs/DECISIONS.md` D2 addendum and the rerun protocol in `../README.md` (apply the automation fixes listed above first).*
