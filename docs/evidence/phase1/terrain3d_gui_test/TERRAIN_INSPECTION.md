# Terrain plugin inspection — Terrain3D 1.1.0 / HTerrain 1.8.1-dev (2026-12-18)

Inspected during Phase 1 Task 9 (T1.9) in a disposable copy of the project.
**Neither plugin is installed in the production repo.** File presence was
never treated as proof of function; behaviour evidence is in `README.md`
(labelled diagnostics) and prior Phase-0 evidence is labelled as such.

## Terrain3D — exact artifact inspected

| Item | Value |
|---|---|
| Product | Terrain3D (TokisanGames/Terrain3D) |
| Release | `v1.1.0-stable`, published 2026-10-30 (GitHub release API) |
| Artifact | `Terrain3D_v1.1.0-stable.zip`, 45,665,295 bytes, downloaded 2026-12-18 from `https://github.com/TokisanGames/Terrain3D/releases/download/v1.1.0-stable/Terrain3D_v1.1.0-stable.zip` |
| SHA-256 | `51b78bc758f5759cbc8eaaab14e5cf4e8661717e265fdd760f5abf945f15b243` (recorded at download; the release publishes no separate checksum asset) |
| `plugin.cfg` | name `Terrain3D`, version `1.1.0`, author "Cory Petkovsek & Roope Palmroos", script `src/editor_plugin.gd` |
| Licence | **MIT** — `addons/terrain_3d/LICENSE.txt`: "MIT License, Copyright (c) 2023-2026 Cory Petkovsek, Roope Palmroos, and Contributors." Permissive; redistribution with notice is allowed. |
| Godot compatibility (vendor-stated) | Godot **4.5–4.8+** (v1.1.0 release notes: "This release brings support for Godot 4.8… Supports Godot 4.5-4.8+"; Asset Library entry: "This build works on Godot 4.5-4.8+"). Windows/Linux/macOS supported; mobile/web marked experimental with platform notes. Vendor-stated, not yet workflow-verified in this project. |
| Type / dependencies | C++ **GDExtension** (`bin/*.so`) + GDScript editor UI (`src/`). Self-contained addon folder; no external runtime dependencies beyond Godot itself. |
| Binaries in zip | `libterrain.linux.debug.x86_64.so`, `libterrain.linux.release.x86_64.so`, `libterrain.android.debug.arm32.so`, `libterrain.android.debug.arm64.so`, `libterrain.android.release.arm32.so`, `libterrain.android.release.arm64.so` |
| Import status (disposable copy) | Headless editor import with plugin enabled: exit 0, classes registered (`Terrain3DListContainer`, `DoubleSlider`, `Terrain3DLiveInfoPanel`, … in `logs/headless_diag_plugin_enabled.log`), with the one DoubleSlider script error analysed in README D-a. |

### Code points for the two known signatures (re-inspected 2026-12-18)

- `src/editor_plugin.gd`: line 9 preloads `export_plugin.gd`; line 25
  instantiates it; `_enter_tree()` adds the UI (`add_child(ui)` ~line 73),
  then `export_plugin.plugin = self` (line 83) and
  `add_export_plugin(export_plugin)` (line 84).
- `src/export_plugin.gd`: `_begin_customize_resources()` computes
  `_hash = plugin.terrain.get_version()` — the Phase-0 audit recorded the
  resulting error as "`get_version` in Nil" at line 21. If the editor
  plugin instance/`terrain` reference is Nil in an export context, this
  raises. The export plugin's own header comment states it currently
  "essentially does nothing so is disabled" (colour-map stripping not
  functional) — i.e. the error path is in cache-hash computation, not in
  resource customisation.
- `src/double_slider.gd:25`: `var ds: int = es.get_setting("interface/editor/display_scale")`
  — Nil under the headless dummy display (see README D-a/D-b). Callers:
  `tool_settings.gd:570` (`add_setting`), `:104` (`_ready`), `ui.gd:106`.

### Prior evidence (Phase 0, labelled — not re-verified in T1.9)

From `AUDIT_REPORT.md` (plugin table, Terrain3D 1.1.0 = PARTIAL):
Linux editor `.so` loads and classes register; Android arm64 `.so` was
bundled into a test APK; the headless `DoubleSlider._ready` Nil→int editor
error occurred; the export-plugin `get_version` in Nil error occurred
during APK export (non-fatal there). GUI criteria (0 GUI ERRORs, workflow,
persistence, 120 s run) were never tested — that is the T1.9 gap this
task attempted and found BLOCKED in this environment.

## HTerrain — identified, licence unverified, untested

| Item | Value |
|---|---|
| Product | HTerrain / "Heightmap Terrain" — Zylann/godot_heightmap_plugin |
| Addon folder | `addons/zylann.hterrain` |
| `plugin.cfg` (upstream master, fetched 2026-12-18) | name `Heightmap Terrain`, version **`1.8.1 dev`**, author "Marc Gilleron", script `tools/plugin.gd` |
| Type | Editor plugin implemented in **GDScript** (repo description: "HeightMap terrain for Godot implemented in GDScript"); chunked heightmap terrain with LOD, texture painting, holes. Pure GDScript = no native `.so` bundling risk on Android, in principle. |
| Licence | ⚠️ **NOT VERIFIED.** GitHub API reports `license: NOASSERTION`; raw fetches of `LICENSE`, `LICENSE.txt`, and `COPYING` at repo root all returned HTTP 404 on 2026-12-18. No licence text was located. **HTerrain must not be adopted into production or a distributable APK until its licence is verified from the author/repo.** |
| Godot compatibility | Upstream targets Godot 4.x (master branch; exact 4.8 support unverified by test). |
| Status in this project | Not installed, not tested. The same GUI-environment limitation that blocked the Terrain3D workflow test blocks an HTerrain GUI test here; additionally the unverified licence bars adoption regardless of test outcome until resolved. |

## Bottom line for the decision (DECISIONS.md D2)

- Terrain3D 1.1.0: exact official artifact identified (MIT, Godot 4.5–4.8+,
  Android arm64 binaries present); headless signature root-caused to a
  dummy-display setting; no GUI workflow verdict possible in this sandbox.
- HTerrain 1.8.1-dev: pure-GDScript fallback candidate identified, but
  licence unverified and untested.
- **Decision: BLOCKED pending a genuine GUI test on a GUI-capable
  machine** (protocol in `README.md`). Neither plugin is in production.
