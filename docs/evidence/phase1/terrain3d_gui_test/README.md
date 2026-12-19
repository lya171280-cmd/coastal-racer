# T1.9 — Terrain3D GUI retest attempt: **BLOCKED — GUI-capable environment required**

Phase 1 Task 9 (T1.9), worked on branch `phase1/baseline` only, starting from
`912c0b26a8d8ea44b857f8315e2150edf9616f19`. Date: 2026-12-18.

> **Verdict: BLOCKED. T1.9 is NOT done.** No terrain engine is selected.
> Terrain3D is neither kept nor rejected; HTerrain is neither adopted nor
> rejected. A genuine GUI/editor workflow test could not be performed
> reliably in this sandbox (see attempt log). Per task rule 6, this outcome
> is recorded as **BLOCKED — GUI-capable environment required**, with a
> rerun protocol below. Nothing in this folder may be cited as a GUI pass
> or a GUI fail for either plugin.

Decision record: `docs/DECISIONS.md` **D2 = BLOCKED**, with the rerun
protocol. Inspection details: `TERRAIN_INSPECTION.md` in this folder.

## What the task required (acceptance bar, `PLUGIN_AND_RENDERER_TEST_MATRIX.md` T1)

Genuine GUI editor test of Terrain3D: launch the actual Godot GUI editor,
activate the plugin in Project Settings, create/import a small (512×512)
test terrain through the editor workflow, save the scene, reopen and verify
persistence, then headless run 120 s and debug APK export. PASS requires
**0 script ERRORs in the GUI editor log AND 0 ERRORs in the 120 s run AND
export completes with 0 export-plugin ERRORs and the arm64 `.so` present**.
Watch signatures: `DoubleSlider._ready` Nil→int; export-plugin `get_version`
in Nil (`export_plugin.gd:21`). If Terrain3D fails any essential criterion,
disable it cleanly and test HTerrain under the same bar. Never both active.
Disposable test scene only; production race terrain must not be touched.

## Test environment (exact)

| Component | Value |
|---|---|
| Host | Sandbox VM (Asia/Baghdad cloud env); Linux `6.1.190+` x86_64 (e2b), **2 CPUs** (Xeon 2.60 GHz vCPU) |
| RAM | 1,982 MB total |
| GPU | **None.** No `/dev/dri`. Mesa **llvmpipe** (LLVM 19.1.7) software rendering |
| Display | **Xvfb** virtual display only, 1280×720×24 (`xvfb-run`) |
| Window manager | **None installed** (checked: openbox, fluxbox, icewm, mutter, metacity, xfwm4 — all absent) |
| GUI automation | `xdotool`, `scrot`, ImageMagick `import` present |
| Audio | Dummy driver (sandbox has no sound card) |
| Engine | Godot `4.8.stable.official.6b1d9928d`, SHA-256 re-verified `df6cc1aa…8893` |
| Work copy | Disposable copy of the project under scratch (`_p1i/testproj`), seeded with the verified `.godot` cache (138 files). **All plugin work happened only in this copy; it was deleted after evidence was recorded and is not in git.** |

Remote HEAD verification at task start: local clone HEAD =
`912c0b26…` (clean tree), `ls-remote` agreed for `phase1/baseline` and
`main` = `a17b3f47073ce9e177cbf82baa5b55273230eb7b` (unchanged).

## GUI attempt log (what actually happened)

1. **Baseline Xvfb editor, plugin disabled** — editor window mapped and
   rendered; screenshot at ~40 s captures the editor mid filesystem-scan
   ("Scanning actions… 71%"): `gui_01_editor_open_plugin_disabled.png`
   (SHA-256 `951237c7db612f0f1356d60c7a2bdc1e7facc79c98a903e78eeb85210d6e4018`).
   Stdout log (`logs/editor_baseline_xvfb_plugin_disabled.log`): banner +
   V-Sync warning + llvmpipe banner, **0 ERRORs**.
   ⚠️ In this only valid frame, the editor's **main menu bar row
   (Scene / Project / Debug / Editor) is not visible** — window content
   begins directly with the dock headers ("Filter Nodes", "Create Root
   Node:"). Pixel-row scan confirms rows 0–35 are pure black and the first
   content row is the dock toolbar. The Project menu needed to reach
   Project Settings → Plugins therefore cannot be located or verified from
   captured frames in this environment.
2. **Menu-click session** (`windowmove`/`windowactivate` + click attempt):
   captures returned **pure black**; the editor did not die on SIGTERM and
   the session hung past its 300 s bash timeout. (No window manager exists
   to manage activation/occlusion.)
3. **Further capture sessions**: editor window geometry verified via
   xdotool in one session (position 64,36, size 1152×648), but root-window
   captures (`scrot` and `import`) were **pure black in 4 of 5 later
   sessions** (one committed as `capture_failure_black_scrot_diag4.png`,
   pixel extrema all zero). One `scrot` attempt **hung** and produced no
   file (session hit its internal 170 s timeout). Window-name searches
   (`xdotool search --name …`) were intermittently empty even while the
   editor was running; a later all-windows listing (`search .`) found the
   window reliably — i.e. the interaction/capture tooling itself is
   unreliable here, independent of the editor.
4. **Poll with plugin pre-enabled** (diagnostic D-b below): `xdotool search .`
   listed `title_screen.tscn - Coastal Racer - Godot Engine` at every poll
   (t = 20…140 s). The GUI editor itself runs under Xvfb; what is
   unreliable is **visually verified interaction** (menus, dialogs,
   screenshots) — exactly what a genuine GUI workflow test depends on.

**Why this is BLOCKED and not a test result:** the essential GUI workflow
(enable plugin via Project Settings GUI → add Terrain3D node → set Data
Directory via folder picker → save scene via file dialog → reopen) consists
entirely of dialog interactions that must be seen and verified step by step.
With no window manager, the menu bar absent from the sole valid capture,
root captures black in most sessions, and one capture tool hanging, any
click sequence would be blind and unverifiable. Blind clicking is not a
genuine GUI test, so per task rule 6 the task stops at **BLOCKED** instead
of claiming a result. HTerrain is subject to the identical limitation in
this environment (also BLOCKED, not tested).

## Labelled diagnostics (NOT a GUI workflow test — do not cite as pass/fail)

These were run only in the disposable copy, with the plugin pre-enabled by
editing the copy's `project.godot` (not via GUI clicks). They inspect
plugin *loading*, not the editor *workflow*.

- **D-a — Headless (dummy display) editor, plugin enabled:**
  exit 0 (`--quit-after 180`), but the known signature reproduced exactly
  (`logs/headless_diag_plugin_enabled.log`):
  `SCRIPT ERROR: Trying to assign value of type 'Nil' to a variable of type 'int'.`
  at `DoubleSlider._ready (res://addons/terrain_3d/src/double_slider.gd:25)`,
  via `tool_settings.gd:570` (`add_setting`) → `tool_settings.gd:104`
  (`_ready`) → `ui.gd:106` (`_enter_tree`) → `editor_plugin.gd:73`.
  Root cause by code inspection: `double_slider.gd:25` is
  `var ds: int = es.get_setting("interface/editor/display_scale")` — under
  the headless dummy display this EditorSettings key returns **Nil**, and
  assigning Nil to a typed `int` raises the script error. Classes otherwise
  registered (import progress lines for `Terrain3DListContainer`,
  `DoubleSlider`, etc. in the same log).
- **D-b — Xvfb GUI editor, plugin pre-enabled, 140 s poll:** window mapped
  by ≤20 s and present at every poll; stdout
  (`logs/xvfb_diag2_plugin_enabled.log`, also `xvfb_diag_plugin_enabled.log`
  from a 75 s run) contains **0 ERRORs and no DoubleSlider signature**.
  Interpretation: with a real (virtual) display present, the
  `display_scale` setting exists, so the headless error is most likely a
  **dummy-display artifact, not proof of GUI incompatibility**. Equally,
  plugin *loading* cleanly is not a workflow pass: activation via GUI,
  terrain creation/import, save/reopen persistence, 120 s run, and export
  were **not** performed.
- **D-c — Export:** not re-run in this task (the disposable HOME had no
  Android SDK path configured; a muddy env failure would prove nothing).
  Prior Phase-0 evidence stands as prior evidence (see
  `TERRAIN_INSPECTION.md`): during a test APK export the export plugin
  raised `get_version` in Nil at `export_plugin.gd:21`
  (`_hash = plugin.terrain.get_version()` in
  `_begin_customize_resources`), non-fatally, and the Android arm64 `.so`
  **was** bundled into the test APK. Whether that error also occurs under a
  genuine GUI-driven export remains untested.

## Production state after this task

- Production repo (`phase1/baseline`): **no Terrain3D or HTerrain files**,
  no `editor_plugins` enablement, `project.godot` unchanged by this task,
  renderer still `forward_plus`. Production race terrain untouched (never
  opened for editing; all work in the disposable copy, since deleted).
- Disposable copies and scratch (including the downloaded plugin zip and
  test project) were removed after this evidence was committed and
  remote-verified. The plugin zip SHA-256 is recorded in
  `TERRAIN_INSPECTION.md` so the exact artifact can be re-obtained.

## Rerun protocol (GUI-capable workstation — completes T1.9)

On a machine with a real display/GPU and a window manager:

1. Clone `phase1/baseline` @ latest; record HEAD.
2. Download `Terrain3D_v1.1.0-stable.zip` from the official
   TokisanGames/Terrain3D v1.1.0-stable release; verify SHA-256
   `51b78bc758f5759cbc8eaaab14e5cf4e8661717e265fdd760f5abf945f15b243`.
   Copy `addons/terrain_3d` into a **disposable copy** of the project.
3. Launch the Godot 4.8 GUI editor; enable Terrain3D via
   Project → Project Settings → Plugins (GUI). Record editor log:
   PASS needs 0 script ERRORs (watch the DoubleSlider signature).
4. Create a disposable scene: new 3D scene → add Terrain3D node → set Data
   Directory to a fresh folder → create a 512×512 region terrain (flat or
   imported heightmap). Screenshot the viewport + inspector.
5. Save the scene (Ctrl+S), close the editor, reopen project + scene:
   verify the terrain and region data persist unchanged.
6. Headless-run the disposable scene 120 s: 0 ERRORs required.
7. Export the Android Debug preset from the disposable copy: export must
   complete with 0 export-plugin ERRORs (watch `get_version`); unzip the
   APK and confirm `lib/arm64-v8a/libterrain.*.so` (or the GDExtension
   `.so` path) is present.
8. Only on full PASS: record **Terrain3D KEEP** in `docs/DECISIONS.md`
   (superseding D2) and decide separately when/if to integrate into
   production. On **any** essential failure: disable/remove Terrain3D from
   the disposable copy cleanly, then repeat steps 3–7 for HTerrain
   (`Zylann/godot_heightmap_plugin`, addon `addons/zylann.hterrain`) —
   after first verifying its licence (unverified at task time, see
   inspection) — and record **HTerrain FALLBACK** only on its full PASS.
   Never enable both as production terrain systems.

---

## Addendum 2026-12-19 — Task 9 retry on a virtual desktop (GitHub Actions): BLOCKED

A retry was performed on GitHub Actions runners with a real virtual-desktop
stack (Xvfb + Openbox window manager + xdotool + tesseract OCR-guided clicks,
Godot 4.8 editor, disposable project copy only). Four disposable harness runs
(50434527147 → 50434636361 → 50435590714 → 50439834755): the editor, scene/node
creation, save/reopen, an F6 120 s run and a 135 s headless run were genuinely
exercised, but OCR/automation flaws (modal-dialog timing token, tab-vs-tree
click, multiword query splitting, `scrot` no-overwrite, `bash -e` on timeout
124) prevented GUI plugin activation, the heightmap import, Data Directory
assignment and the Android export. No Terrain3D defect was reproduced.

**Verdict: BLOCKED** (not PASS — workflow incomplete; not FAIL — no Terrain3D
defect). Full report, transcripts, logs and screenshots:
`retry_2026-12-19/RETRY_REPORT.md`. D2 remains BLOCKED; install neither engine
in production. Any future attempt must first apply the automation fixes listed
in the retry report.
