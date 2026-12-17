# 🔍 AUDIT REPORT — Coastal Racer (AAA-style Open-World Mobile Racing)

| | |
|---|---|
| **Audit date** | 2026-12-17 |
| **Audit type** | Read-only audit & preparation only — **no game building started, no project files deleted/overwritten/cleaned** |
| **Project identified** | [`lya171280-cmd/coastal-racer`](https://github.com/lya171280-cmd/coastal-racer) — "AAA Coastal Racing Game — Godot 4.8 Android!" (see §1.1 for how it was identified) |
| **Asset repos audited** | [`FAB_ASSETS_VAULT`](https://github.com/lya171280-cmd/FAB_ASSETS_VAULT) · [`GODOT_UNIVERSAL_TOOLKIT`](https://github.com/lya171280-cmd/GODOT_UNIVERSAL_TOOLKIT) |
| **Standing rules applied** | `GAME-RULES` repo (Godot 4.8+ **Mobile renderer**, plugins always, Blender pipeline, own GitHub assets first, Android arm64 APK, test everything, report after every task, GitHub checkpoint + backup, no completion without verification) |
| **Status legend** | ✅ TESTED (actually run in this audit) · ⚠ PARTIAL (tested, with failures) · ◐ PRESENT–UNTESTED (exists, not run — **not** claimed working) · ❌ MISSING · ⛔ BLOCKER/RISK |

> **Stop point:** This report + `DEVELOPMENT_ROADMAP.md` are the deliverables. **Waiting for approval before Phase 1.** Nothing in any repository was modified during this audit (all tests ran on disposable copies under a scratch folder, since removed).

---

## 0. Executive summary

1. **A real, runnable foundation exists** (`coastal-racer`, Godot 4.8): title/garage/results flow, one coastal circuit, 4 drivable cars, touch HUD, economy/save, graphics presets, procedural audio. It is a **working prototype, not yet an open-world AAA racer**: one ~300 m oval track, arcade code-built world, primitive+real assets mixed.
2. **Several prior "Phase 6 complete" claims do not hold at HEAD** — verified by running the game: the HDRI sky file and sand textures referenced in code **do not exist in the repo**, the "real trees" `.gltf` **cannot load** (its `.bin` is missing), and the headless run prints **16+ ERRORs** despite printing `RACE_READY!`. Evidence screenshots/APKs described in the old reports are **not in the repo**. Details §2.4–2.6. No blame — the repo's own `PHASE6_FINAL_AUDIT.md` honestly documented part of this; later reports then over-claimed. The roadmap's Phase 1 fixes the baseline before anything new is built on it.
3. **The toolchain is proven**: Godot 4.8, Blender, JDK 17 and the full Android APK pipeline were **installed free and actually tested in this sandbox**, including a real APK export (unsigned test preset — signing config still to be done properly in Phase 1/7). See §4.
4. **Plugin shortlist tested**: ProtonScatter ✅, PhantomCamera ✅, JoltKit ✅, GEVP vehicle physics ✅ (parse + scene instantiate), Terrain3D ⚠ (loads + bundles into APK, but two editor/export script errors). Everything else is ◐ present–untested. See §5.
5. **Asset reality check**: the two vaults are huge (Toolkit 18,932 files / 7.4 GB tree; Fab vault 894 blobs / 20.1 GiB, ~397 item folders on disk, 2,898 items in the library manifest) but overwhelmingly **low-poly/stylized** (Kenney/Quaternius/KayKit) or **Unreal/Unity-format**. Photoreal Poly-Haven/ambientCG content exists and is the right quality direction — but a **photoreal modern car roster with separate spinning wheels, LODs and cockpits is the single biggest missing asset class** (§6–7).
6. **This sandbox is not the production workstation**: 2 vCPU, **1.9 GB RAM**, no GPU, 992 MB `/tmp`. Clean import of the large `coast_rocks_01_final.glb` was **OOM-killed (137)** here. Small-project work, code, imports of small assets, Xvfb screenshots and APK builds are proven possible; final-scale work needs the ≥16 GB RAM + GPU machine specified in §4.6.

---

## 1. Scope & method

### 1.1 Which GitHub project? (identification)
There is **no GitHub connector app enabled in this session** (connected: Dropbox, Figma, Drive, Sheets, Linear, Notion, Supabase), and the Arena workspace (`/home/user`) was **completely empty** at audit start (no project, no `tools/`, no `shots/`). The account `lya171280-cmd` has 12 public repos; the only racing project is **`coastal-racer`** (GDScript, 279,716 KB, pushed 2026-12-16, branch `main`, 0 tags, 13 commits). The `arena` repo contains only a 7-byte README. **Assumption stated:** `coastal-racer` is the project under audit. If you meant a different repo, the method below repeats unchanged.

### 1.2 Method (read-only)
- GitHub REST API trees/commits/languages for all three repos (no multi-GB clones; FAB vault = 20 GiB).
- Raw file reads: all 13 coastal GDScripts, 5 scenes, `project.godot`, `export_presets.cfg`, 8 prior PHASE reports, toolkit `plugin.cfg`s and reports, FAB manifests (`inventory.jsonl` 2,898 records, `godot_ranked.json` 1,260 items).
- Binary GLB parsing (nodes/meshes/triangles/materials/textures) for all 5 coastal cars + samples from toolkit `car_kit`.
- **Live tests on disposable copies** in scratch space (repo untouched): Godot 4.8 headless clean re-import, headless race-scene run, editor-plugin smoke test (4 plugins + GEVP), Blender GLB import/export round-trip, JDK17 + Android SDK + export-template install, **real Android APK export**, Xvfb/llvmpipe render test. Evidence logs kept in `audit_evidence/` (small excerpts).

---

## 2. Project state — `coastal-racer` @ `35dcca15` (2026-12-16)

### 2.1 Structure (320 files, 213.5 MB tree)
| Area | Content |
|---|---|
| Code | 13 GDScripts. The entire race (track, world, player, AI, checkpoints, camera) is built in **one file**: `scripts/race_builder.gd` (448 lines). Others: `vehicle_controller.gd` (1.4 KB), `ai_racer.gd` (0.6 KB), `world_geometry.gd`, `hud.gd`, `garage.gd`, `game_state.gd`, `graphics_manager.gd`, `audio_manager.gd`, `race_flow.gd`, `results/title/graphics_settings`. Autoloads: `GraphicsManager`, `GameState`. |
| Scenes | 5 stub `.tscn` (180–303 bytes each: root node + script; all UI/world is code-built at runtime). |
| Cars | 5 GLBs in `assets/cars/` (4 wired into `game_state.car_files`; `car_oga_sports.glb` present but **unused**). See §2.3. |
| World assets | Poly Haven CC0: `boulder_01_final.glb`, `coast_rocks_01_final.glb` (21.9 MB), `island_tree_01.gltf` (+1K textures), jacaranda textures only, buildings `modular_urban_apartments_facade.gltf`+`.bin`, `modular_electricity_poles.gltf`+`.bin`. Textures: `road_color/normal.jpg`, `rock_color.jpg` — all **2048×2048**. Audio: **`music.wav` (353 KB) is the only audio file in the project.** |
| `.godot/` | **Committed to git: 138 files / 111.9 MB**, including a stray interrupted-import temp file (`.scn-cUmuAo`, 15.2 MB). There is **no `.gitignore`** in the repo — this is why the cache got committed. |
| Docs | `PHASE5_REPORT.md`, 6× `PHASE6_*.md`, `MANIFEST_SHA256.txt` (covers reports only). **No LICENSE file, no README.** |
| Export | `export_presets.cfg` is **529 bytes — truncated/broken**: duplicated `[preset.0.options]` header, no signing/Gradle options, `export_path="../_builds/coastal_racer.apk"` (outside repo). **No APK is in the repo.** |

Commits (main, newest first): `35dcca15` SHA256 manifest → `0666dcf9` "PHASE 6 FINAL…APK!" → `3f5c8199`/`3171917d`/`913dd199` P6 continuation → `392f76ea` "PHASE 6 AUDIT: honest completion audit (Phase 6 was NEVER executed)" → `a0e51d65` PHASE 5 → `6ccbe040` PHASE 4 → `657484d1` PHASE 3 → `77072174` PHASE 2 → `b7d6b232` v0.1. **The commit history is honest and traceable — a good foundation to checkpoint from.**

### 2.2 Settings that contradict the standing rules / mobile goals
- `renderer/rendering_method="forward_plus"` — standing rule 1 requires the **Mobile renderer**. Forward+ + SSAO/glow/MSAA-4X presets (`graphics_manager.gd`) will crush low-end Android GPUs. (Fix is a Phase 1 decision with a measured A/B, not a silent flip.)
- `textures/vram_compression/import_etc2_astc=true` ✅ correct for Android.
- Input actions defined (WASD/space/nitro/pause) but **`Input.` is never called anywhere** — keyboard driving is dead; only touch HUD feeds the car. Desktop testing therefore can't drive properly today.
- HUD/UI positions are absolute pixels for 1280×720 (stretch = canvas_items): brittle on other aspect ratios.

### 2.3 The 5 cars — actually inspected (GLB parse, triangles counted)
| Car | Size | Tris | Textures | Wheel nodes | Notes |
|---|---|---|---|---|---|
| `ZF_Car_07_Ravelle_Tempest.glb` | 311 KB | ~6,516 | **0** (flat materials) | ✅ `Wheel_FL/FR/RL/RR` + calipers + `Collider` | Best rig structure. Stylized, untextured. Source/license **undocumented in repo**. |
| `ZF_Car_36_Kaiden_Yukon.glb` | 307 KB | ~6,336 | **0** | ✅ same scheme | Same as above. |
| `car_01_pickup.glb` | 854 KB | ~12,596 | 1 PNG | ✅ FL/FR/RL/RR + Seat/Steering nodes | Sketchfab model ("Mini Pickup Truck 2"). **License unverified** ⛔ (see §7). |
| `car_oga_sedan.glb` | 92 KB | ~1,472 | 0 | ✅ 4 separate | Ultra-low-poly (OpenGameArt style). |
| `car_oga_sports.glb` | 93 KB | ~1,378 | 0 | ✅ 4 separate | Same; **not in the garage list**. |

**No car has any animation** (expected — wheels must be spun by code, see defect D5). None is photoreal/PBR-scanned. All are placed with uniform `scale=1.2` and a generic 2.0×1.2×4.4 m collision box regardless of type (pickup = sports car footprint).

### 2.4 Verified runtime defects (headless run of `res://scenes/race.tscn`, Godot 4.8 — log in `audit_evidence/coastal_headless_run.log`)
The game **starts and reaches `RACE_READY!`**, but "clean" claims are false at HEAD:
- `ERROR Resource file not found: res://assets/sky/sky.hdr` (race_builder.gd:40) — **file does not exist in repo**; HDRI code is also dead (builds `sky2` but never assigns it; procedural sky always wins).
- `ERROR … sand_color.jpg / sand_normal.jpg not found` — **both missing**; beach is flat colour only.
- `island_tree_01.gltf` **fails to load**: it references `island_tree_01.bin`, which is **not in the repo** (same for the unused `boulder_01.gltf`/`coast_rocks_01.gltf` non-final variants). The "14 real trees" therefore never appear; the 40 sphere-trees do.
- Clean-copy import-cache failures for buildings/poles/`coast_rocks_01_final`/`car_01_pickup` until import completes; OOM-killed at `coast_rocks_01_final` in this sandbox (§4.5).
- Audio: 2× `Playback can only happen when a node is inside the scene tree` (play-before-`add_child` ordering); manual WAV parsing hard-codes a 44-byte header offset.
- `Can't add child 'Countdown' to 'HUD', already has a parent` · camera `look_at` before entering tree · screenshot code targets absolute `/home/user/shots/…` (dir never created; fails on Android/other machines; null texture on headless dummy renderer).

### 2.5 Verified logic defects (source read)
- **D1 AI cars are invisible and wheel-less**: `_build_ai()` adds only a collision box + script — no mesh, no `VehicleWheel3D`s — so AI `VehicleBody3D`s have no traction and no visuals. They also teleport-rescue (`y<-2 → y=2`) and their `progress` units don't match the player's (§2.5 D3).
- **D2 `race_started` is never set `true`** → `_update_positions()` never runs; HUD "LAP/POS" label is static text; builder race timer dead (`race_flow.gd` keeps its own).
- **D3 `_player_progress()` adds `distance_to(next_checkpoint)`** — progress *decreases* as you approach the checkpoint (inverted term); positions ranking is wrong even if D2 were fixed.
- **D4 Visual wheels never spin or steer**: physics `VehicleWheel3D`s exist, but nobody rotates the GLB wheel nodes (ZF/Kenney rigs already provide them — unwired win waiting).
- **D5 World is primitive+real mixed**: road = 48 `BoxMesh` segments; mountains = 16 `CylinderMesh` cones (rock texture); 40 sphere+cylinder trees **coexist** with real trees; ground = 600×1×600 box **overlapping** the heightmap terrain (two grounds); terrain normals all `Vector3.UP` (wrong lighting); "animated ocean" only bobs the whole plane (`build_waves` never displaces vertices). *Per your rule, real assets must win and primitives must be retired deliberately in later phases — not silently deleted now.*
- **D6 Fake stats**: garage SPEED/ACCEL/GRIP numbers are display strings (`60+i*12…`); only engine & nitro upgrades affect physics (`tires`/`armor` effects are empty). Per-car performance differences don't exist.
- **D7** Pause button pauses with no resume UI. Graphics-settings scene is **unreachable** (no button on title). `apply_quality()` on LOW disables shadows but ULTRA enables SSAO+MSAA4X — no device-tier auto-detect beyond "Android→MEDIUM".

### 2.6 Prior reports vs reality
`PHASE6_FINAL_AUDIT.md` (honest) said Phase 6 had never been executed; the three later P6 reports then claim buildings/trees/HDRI/beach "✅✅✅✅". At HEAD: buildings/poles `.bin`s **are** present (would load after a completed import), but trees **cannot** load (missing `.bin`), HDRI/sand **files are absent**, and the cited evidence (`shots/racer_01_start.png`, `audit_vehicle_*.png`, APKs, `.bundle` backups) is **not in the repo tree**. Conclusion: treat all pre-audit completion claims as unverified; the roadmap re-baselines every claim with a test.

---

## 3. Asset inventory

### 3.1 `GODOT_UNIVERSAL_TOOLKIT` — 18,932 files, 7,419 MB tree (repo ≈4.9 GiB compressed), HEAD `e0c7397`, 59 commits, 14 tags
| Folder | Files / size | Racing relevance |
|---|---|---|
| `UNIVERSAL_GAME_ASSETS/environments/` | 8,227 / 155 MB | **Kenney kits**: `city_kit_roads` (487 files: roads, bridges, barriers, cones, poles…), `city_kit_commercial` (219: buildings a–l…), `nature_kit`, `space_kit`, KayKit medieval hex. Multi-format FBX/GLB/OBJ/DAE. Stylized CC0. |
| `…/vegetation/` | 1,056 / 222 MB | Quaternius nature (372+194 files) — stylized low-poly. |
| `…/vehicles/car_kit` | 259 / 14.5 MB | **50 GLBs** Kenney CC0: sedan/sports/suv-luxury/race/taxi/police/truck/van/ambulance/firetruck/karts/tractors + separate wheels. Sampled: ~2,000 tris each, wheel nodes separate ✅, external `colormap` texture. Stylized — traffic/props tier, not hero cars. |
| `…/textures_2k|4k|8k/` | 279 / 1.24 GB | ambientCG-style PBR sets (asphalt, rock, ground, wood…). **8K singles up to 84–94 MB — must downscale + ASTC for mobile**, never ship as-is. |
| `…/hdri/` | 14 / 183 MB | Poly Haven 2K (≈6–7 MB — mobile-usable) + 4K daylight/sunset sets. ✅ the sky fix already exists here. |
| `…/audio/` | 447 / 5.5 MB | Kenney CC0 OGG packs (digital, jingles, rpg, impact). **No engine loops, no racing music.** |
| `…/animations/` | 9 / 63.6 MB | Quaternius UAL character animations (pedestrians only). CMU mocap in PHOTOREALISTIC (8.9 MB) — off-theme. |
| `…/characters|props|weapons|ui|vfx` | ~3,000 files | Off-theme for a racer except props/UI icons/fonts. |
| `PHOTOREALISTIC_ASSETS/` | 382 / **3,305 MB** | The quality tier: Poly Haven props (`island_tree_02`, `jacaranda_tree` — `.bin` **split `.part00/.part01` 95 MB each, reassembly required**, `tree_small_02.bin` 95 MB, rock moss sets), 22 ambientCG material sets at 4K/8K (Wood098_8K alone 326 MB), 15 HDRI folders (20–29 MB each). Preview sheets included. |
| `addons/` | 4,412 / 1,857 MB | §5. Note: 873 MB is GodotSteam **templates** (desktop/Steam — irrelevant to mobile, don't import). |
| `games/` | 74 / 48.8 MB | `dragon_slayer` (unrelated) + **`KayKit_Dash_v1.1.0.apk` (36.8 MB) — structurally valid arm64 Godot APK ✅** (dex + `libgodot_android.so` verified). Proves your pipeline has produced installable APKs before (on your machine). |
| `documentation/`, `licenses/`, `tests/` | 987 / 7.7 MB docs | Library reports, split-file reassembly + SHA256 lists, license files (KayKit/Quaternius/ambientCG). FINAL report numbers (Dec 11) predate PHOTOREALISTIC wave — treat sizes as stale. |

Split files (`.part00…`) exist for >100 MiB binaries (limboai editor/templates, godotsteam exes, jacaranda bin). Reassembly = `cat part0* > file` + SHA256 check per `documentation/SPLIT_FILES_REASSEMBLY.md` (user-tested previously; not redone here ◐).

### 3.2 `FAB_ASSETS_VAULT` — 894 blobs, 21,619 MB (20.1 GiB), HEAD `29eb8e8`, **public repo** ⛔ (§7)
- **Manifest truth vs disk truth:** `MANIFEST/inventory.jsonl` = **2,898** claimed Fab library items (formats: unreal-engine 1,362 · fbx 1,232 · unity 851 · gltf 781 · glb 147 · blender 240 · obj 167…). `godot_ranked.json` = **1,260** Godot-usable items (3,019 gltf + 3,497 fbx + 9,555 converted-files entries). **Actually on disk:** `T1_characters` 151 item folders (10.1 GB), `T2_assets` 156 (9.9 GB), `T3_misc` 66 (59 MB), `FAB_FREE_local` ~24 items (1.5 GB) — mostly **split ZIP parts** (`.zip.001–.0xx`, ~36.7 MB cuts in FAB_FREE_local) needing reassembly before use. Loose models on disk: only ~16 files (characters/weapons). `test/probe*` junk files present.
- **Racing-relevant, on disk (T2/FAB_FREE_local, quality ⚠ unverified until reassembled+inspected):** `ARCADE_Free_Racing_Car`, `Cars_for_Arcade_Demolition_Racing_Games`, `5_Free_Low_Poly_Toy_Cars…Wheels_Separate`, `Drivable_Free_Low_Poly_Cars`, `Low_Poly_Cars_Drivable`, `Mobile_Optimize_Free_Low_Poly_Cars`, `Free_Pack_Car`, `Mini_Pickup_Truck_2` (= current pickup source), `Velocity_Vault` 2 cars (FBX/OBJ zips), `Doomsday_Pickup_Truck`, `Free_RC_Monster_Truck…Track_Builder` (T1), `Old_Abandoned_Rusty_Cars`, RTS combat vehicles/tanks (off-theme), `Free_Street_Lights_Pack_01`, `Roadside_Construction`, `Modern_Street_Props_01`, `Japan_Street_Modular_Pack_Lite`, `Cartoon_City`/`AccuCities sample`/`Lumen_City_Sampler` (city samples — formats UE-heavy ⚠).
- **In manifest/ranked (downloadable from Fab account `ActiveShovel9896`, not on disk):** `Road Markings | Streets | Game Ready | PBR` (glTF zip 120 MB), `Vehicle SFX Free — Car Engine, Crash & Horn Sampler`, `Drive & Destroy SFX Lite` (27 vehicle sounds), Nordic Forest coastal/cliff/beach/rock sets (FBX+glTF), `Realistic Asphalt Material PBR` (UE-only ⚠), `Tileable Pine Forest Road` (UE-only ⚠).
- **Quality verdict:** titles are overwhelmingly *free low-poly/stylized* tier. That collides with standing rule 9 ("no low-poly/cartoon unless explicitly requested") — the honest resolution is in Phase 2: reassemble the ~10 car candidates, inspect in Blender, and either (a) promote the best as hero cars with PBR/material polish, or (b) accept a stylized-realistic look **only with your explicit approval**. Photoreal hero cars are ❌ missing today (§7).

### 3.3 Sounds & animations (all repos)
- Coastal: 1 music WAV (provenance undocumented) + code-synthesized engine hum/noise. ❌ No real engine/skid/crash/wind loops.
- Toolkit: Kenney impact/UI/music-jingle OGGs; **GEVP ships `sounds/4000.wav`** engine sample ✅ (in-tree). Fab manifest: Vehicle SFX sampler + Drive&Destroy (Unity/additional formats — audio files extractable ◐).
- Animations: character mocap/UAL only. Vehicles need **no** skeletal animation (wheel spin/steer/door is code) — but suspension/damage feedback animation is ❌ not built yet.

---

## 4. Development environment — tested, not assumed

### 4.1 This sandbox as found (2026-12-17 session)
Debian 13 (trixie), KVM x86_64, **2× Xeon vCPU, 1.9 GiB RAM, 0 swap**, workspace 20 GB JuiceFS, **`/tmp` = 992 MB tmpfs**, **no GPU** (`/dev/dri` absent), no display, no audio device. Preinstalled: git 2.47, Python 3.13, Node 20, gcc/g++, make/cmake, **Java 21 JRE-only (no `javac`)**, **JDK 11 (`javac 11`)**, Xvfb. **Absent:** Godot, Blender, Android SDK/`adb`, Gradle, `gh`, ffmpeg — i.e. the standing-rules paths (`/home/user/tools/godot48`, Blender 5.3.1…) **do not exist in this workspace** (fresh workspace; previous sessions' installs didn't persist here).

### 4.2 Installed free (user-space, no sudo) and ✅ TESTED
| Tool | Source (all free) | Version proven | Test result |
|---|---|---|---|
| Godot | github.com/godotengine releases | **4.8-stable** `6b1d9928d` (matches project `config/features="4.8"`) | ✅ `--version`, headless editor import of coastal clean copy (most assets; OOM on biggest GLB, §4.5), headless run, Xvfb render |
| Blender | download.blender.org | **4.5.9 LTS** (standing rules say 5.3.1 — `Blender5.3` folder exists upstream; either is free, Phase 1 picks one and pins it) | ✅ headless GLB import (11 objects, 6,516 tris — matches parser) + GLB export round-trip (305 KB) |
| JDK | Adoptium Temurin | **17.0.21.1** | ✅ required: system JDK 11 is too old for Godot Android; JRE 21 lacks `javac`; `sdkmanager` accepted **all licenses** |
| Android SDK | dl.google.com cmdline-tools 11076708 | **platforms android-36 + android-35, build-tools 36.1.0 + 35.0.0, platform-tools** (427 MB+) | ✅ Godot 4.8 **requires** `platforms/android-36` + `build-tools/36.1.0` exactly (exporter told us, twice) |
| Export templates | Godot 4.8 release `.tpz` (1.3 GB) | 4.8.stable | ✅ gotcha found: unzip `templates/` then **flatten** into `4.8.stable/`; set Blender path in editor settings for `.blend` import |
| **Android APK export** | above, on minimal test project | — | ✅ **EXIT 0, 53 MB APK**; `aapt2` badging: `com.audit.plugtest`, minSdk 24, target/compileSdk 36, arm64 `libgodot_android.so` + `libterrain…so` present. ⚠ `apksigner`: **DOES NOT VERIFY** — test preset had `package/signed=false` and no keystore configured. **Signing is configured-but-untested for the real project** (debug keystore per standing rules) → Phase 1/7 acceptance item. ETC2/ASTC project setting is mandatory for export (exporter enforces). |
| GPU/render | Xvfb + Mesa llvmpipe | Vulkan 1.4 Forward+ software | ✅ renders (slow, stills OK; **not** a perf proxy). Headless dummy renderer **cannot** screenshot (`get_texture().get_image()` = null) — visual workflow §9 of roadmap handles this. |
| ffmpeg | — | — | ❌ not installed (free via download/apt on workstation; needed for video evidence — Phase 1) |
| Emulator/device | — | — | ❌ no device, no `/dev/kvm` accel test possible here; `adb` now installed but nothing to talk to. **On-device confirmation is still outstanding for everything.** |

### 4.3 Resource limits hit during testing (real, measured)
- Clean import of `coast_rocks_01_final.glb` (21.9 MB source, LOD+shadow generation) → **process killed, exit 137 (OOM)**, leaving a temp `.scn-*` file — exactly the pattern already committed in the repo (`.scn-cUmuAo`). On a ≥8 GB machine this import is routine; here it is not.
- `/tmp` (992 MB) filled by scratch copies → moved work to workspace disk. Future sandboxes: keep scratch on the 20 GB volume.
- Total scratch consumed ≈ **8.9 GB** (templates 1.3 GB, Blender 1.5 GB, SDK 692 MB, Godot 571 MB, copies…) — all **deleted after the audit**; reinstall commands+versions are recorded in the roadmap Phase 1 so nothing is lost.

### 4.4 Verdict: Android build feasibility
**FEASIBLE and demonstrated** for building arm64 APKs with Godot 4.8 + JDK 17 + SDK 36 in a headless Linux sandbox. **Not yet demonstrated:** signed APK from `coastal-racer` itself (its committed preset is broken/truncated), and any on-device install/run. Both are explicit Phase 1/7 acceptance tests — no claim made today.

### 4.5 Missing workstation resources (to procure/confirm before Phase 4 scale-up)
GPU workstation (≥6 GB VRAM class), ≥16 GB RAM, ≥100 GB free SSD (Toolkit 7.4 GB + Fab reassembly working set + caches), a physical mid-range Android phone for device tests, and a Blender 5.3.x GUI seat (rules) — headless 4.5.9 proved the pipeline, GUI ergonomics differ.

---

## 5. Plugins — what can actually be used (tested ≠ installed)

Test: minimal project, plugins copied in standing-rules layout, enabled in `project.godot`, `godot --headless --editor --quit` + runtime smoke instantiations. Log: `audit_evidence/plug_editor.log`.

| Plugin (toolkit path) | Verdict | Evidence / notes |
|---|---|---|
| **ProtonScatter 4.2.0** (`addons/proton_scatter`) | ✅ **WORKS** | Editor loads, all `ProtonScatter*` classes register, no errors. GPU-free scatter + MultiMesh = correct tool for rocks/trees/poles in Phase 4. |
| **PhantomCamera 0.12.1.1** | ✅ **WORKS** | Editor loads, `PhantomCamera3D/Host/Noise…` classes register. Use for chase cam (FOV kick, look-ahead) in Phase 3. |
| **JoltKit 1.0.0** | ✅ **WORKS** | Loads; on enable it sets `3d/physics_engine="Jolt Physics"` (observed in test project). Note Godot 4.8's default physics already reports Jolt RIDs — Phase 3 A/B will confirm the right vehicle-physics pairing. |
| **GEVP — Godot Easy Vehicle Physics** (`addons/physics/easy-vehicle-physics/gevp`, no `plugin.cfg` — scene/script pack) | ✅ **WORKS (as a vehicle system candidate)** | `vehicle.gd` (45 KB) + `wheel.gd` parse clean under 4.8 (`--check-only` exit 0); `arcade_car.tscn` loads & instantiates (`RigidBody3D` + 4 raycast wheels + demos: arcade/drift/simcade/monster). Includes `sounds/4000.wav`. This is a **different model** from `VehicleBody3D` — Phase 3 decides by measured driving tests, not preference. |
| **Terrain3D 1.1.0** (GDExtension) | ⚠ **PARTIAL** | Linux editor `.so` loads, classes register, **Android arm64 `.so` bundled into test APK ✅**. But: editor script error `DoubleSlider._ready` Nil→int (headless) and export-plugin error `get_version in Nil` at `terrain_3d/src/export_plugin.gd:21` during APK export (non-fatal there). **Do not build the open world on it until Phase 1 GUI-retests it** — HTerrain (below) is the fallback. |
| LimboAI (GDExtension) · Beehave 2.9.4 · Godot State Charts 0.22.5 | ◐ present, untested | AI-traffic candidates for Phase 5. LimboAI binaries in toolkit include **split** (`.part00`) editor/template builds — reassembly + version-pin check needed first. Prefer **one** approach (statecharts or behaviour tree), not all three. |
| Heightmap Terrain (HTerrain) 1.8.1-dev | ◐ present, untested | Pure-GDScript fallback if Terrain3D GUI retest fails. |
| gdUnit4 7.0.0 **and** GUT 9.7.1 (both in toolkit) | ◐ present, untested | Pick **one** in Phase 1 (recommend gdUnit4 for headless CI), wire the other's absence explicitly. Coastal currently has **zero automated tests**. |
| Cyclops Level Builder 1.5.4-dev · WiggleBone 3.0.1 | ◐ present, untested | Optional blockout/jiggle tools; not on the critical path. |
| DebugDraw3D (GDExtension) | ◐ present, untested | Dev-only overlays; must be stripped from release exports. |
| GodotSQLite 4.9, Dialogue Manager 4.2, Inventory&Save Kit, QuestSystem, Anima, FPS/TPS controllers, HitboxHurtbox, Reeboo VFX, Shaders showcase, Aseprite Wizard, Tiled importer, GodotGit plugin, GodotSteam | ◐ present, untested | **Out of scope for this racer** (Steam = desktop-only; dialogue/quests = scope creep; SQLite = ConfigFile suffices). Installing ≠ using (standing rule 8 applies in reverse: don't enable what the game doesn't need). |
| Dialogic (`documentation/incompatible_addons/`) | ⛔ **INCOMPATIBLE** (folder says so) | Keep quarantined; Dialogue Manager is the vetted alternative if ever needed. |

**Current coastal project uses zero plugins** (`addons/` absent) — every plugin above is green-field integration, scheduled per-phase in the roadmap, each with its own load+runtime test before use.

---

## 6. Asset quality, compatibility & mobile performance

| Class | Best available today | Compatibility | Mobile perf notes |
|---|---|---|---|
| Hero cars | ZF pair (6.4k tris, untextured, rigged wheels ✅) · pickup (12.6k, 1 tex) | GLB → Godot native ✅ (Blender round-trip ✅) | Triangle budgets are fine; problem is **looks**: flat materials, no PBR maps, no LODs generated (`generate_lods=true` in `.import` params currently), no brake-light/emissive logic. |
| Traffic/props cars | Kenney `car_kit` 50× ~2k tris CC0 ✅ | GLB + external colormap (keep PNG beside GLB on import) | Perfect MultiMesh/traffic tier. |
| Roads | Coastal: 48 boxes + 2K asphalt (9.2 MB JPG normal alone). Toolkit: Kenney road kit pieces. Fab ranked: Road Markings PBR 120 MB glTF ◐ | Ribbon-mesh road builder needed (Phase 4) — kit pieces are for city grids, boxes are wrong for curves | 2K textures × tiling: ASTC-compress, cap anisotropy by quality tier; markings as decals/texture, not 48 separate meshes. |
| Buildings | Poly Haven apartments facade (1K PBR ✅ in coastal, loads after import) · Kenney commercial a–l · Fab Arabic Neoclassical/Japan Street (uninspected) | glTF+bin ✅ / FBX via Blender ✅ | 1K sets OK; façade-only buildings need roof/side treatment or distance placement. No interiors ❌ (cockpit views of hero cars are the only interiors that matter). |
| Nature | Poly Haven rocks/trees (1K PBR, CC0 ✅) — trees **broken in coastal** (missing `.bin`), fixed copies in TOOLKIT PHOTOREALISTIC (split bins ◐) · Nordic sets in Fab ranked ◐ · Quaternius/Kenney stylized | glTF ✅ after `.bin` restored | **Scatter via ProtonScatter + MultiMesh**, never 40 individual scenes; leaf alpha + shadow casting tuned per tier. |
| Materials/textures | ambientCG 2K in coastal ✅; toolkit 2K/4K/8K library ◐ | JPG→ASTC import ✅ (`import_etc2_astc`) | Ship **2K max** for ground/road, 1K props, 512 interiors. 4K/8K sources must be downscaled in Blender/pipeline — budget in Phase 7 (VRAM table). |
| Sky/light | ProceduralSky today (HDRI unwired ❌) · toolkit HDRI 2K ✅ | `.hdr` PanoramaSkyMaterial (fix the dead `sky2` assignment) | 2K HDRI ≈6 MB fine; 4K ≈30 MB avoid on mobile. |
| Audio | Synth hum + 1 WAV ❌→ GEVP engine sample ✅ · Kenney impacts ✅ · Fab SFX sampler ◐ | OGG/WAV ✅ | Stream loops, cap simultaneous skid/wind voices; loudness-normalise in Phase 6. |
| Animation | UAL/mocap character packs (off-theme) | GLB/FBX ✅ | Vehicles: code-driven wheels/suspension; no skeletal vehicle animation needed. |

**Format compatibility rule for all phases:** Godot-direct = GLB/glTF (+PNG/JPG/OGG/WAV/HDR). FBX/OBJ/DAE/Blend go **through Blender** (proven ✅) with the pipeline: import → fix scale/normals → decimate/LOD plan → export GLB → Godot import with LODs. Unreal/Unity packages (majority of Fab inventory) are **not usable directly** ❌.

---

## 7. Licensing (audited, not legal advice — verify before shipping anything)

| Source | Stated license | Audit note |
|---|---|---|
| Poly Haven (rocks/trees/buildings/HDRI) | CC0 | ✅ Ship-safe. Coastal already uses it. |
| ambientCG (road/rock 2K, toolkit materials) | CC0 | ✅ Ship-safe (`PHOTOREALISTIC_ASSETS/licenses/ambientCG_LICENSE.txt` present). |
| Kenney / Quaternius / KayKit (toolkit UNIVERSAL) | CC0 (per-pack license files present in `UNIVERSAL_GAME_ASSETS/licenses/`) | ✅ Mostly; check per-pack file when importing (license txt sits beside packs). |
| GEVP, ProtonScatter, PhantomCamera, Terrain3D, gdUnit4… | MIT-ish (LICENSE files in-tree) | ✅ Check each `LICENSE` on adoption (Phase 1 checklist). |
| ZF_Car_07 / ZF_Car_36 (_current hero cars) | **Undocumented in coastal repo** | ⛔ Provenance unknown. Phase 2 must identify source or replace. |
| `car_01_pickup` ("Mini Pickup Truck 2", Sketchfab node tree) | **Unverified** | ⛔ Sketchfab downloads range CC-BY → NC. Must verify author's terms or replace before any public build. |
| `car_oga_*` (OpenGameArt-style) | Unverified per-asset | ⛔ Identify exact OGA page/license in Phase 2. |
| `music.wav` (coastal), Kenney audio | Kenney = CC0 ✅; `music.wav` = **undocumented** | ⛔ Replace or document in Phase 6. |
| **FAB_ASSETS_VAULT contents** | README: *"mixed (CC-BY some, Fab Standard Personal/Professional most). NOT FOR REDISTRIBUTION."* | ⛔⛔ **The vault repo is PUBLIC** (API `private:false`) while holding 20 GiB of not-for-redistribution assets. **Highest-priority decision for you** (make private / restructure) — this audit changes nothing, but flagging is mandatory. Fab Standard also restricts engine/media uses per asset — every Fab asset needs a per-item license check before it ships in a game. |

---

## 8. Missing resources & free-install plan

| Missing | Impact | Free remedy (all proven downloadable) |
|---|---|---|
| Godot/Blender/SDK/JDK/templates in workspace | Can't build at all | ✅ Done in audit (versions+URLs in roadmap P1; reinstall ~10 min, ~3.5 GB). Pin: Godot **4.8-stable**, JDK **17** (Temurin/Adoptium), SDK **platform-36 + build-tools 36.1.0**, Blender **5.3.x** per standing rules (4.5.9 LTS proven fallback). |
| `gh` CLI / GitHub credentials | Can't push checkpoints from sandbox | ⚠ Provide token/SSH in your environment, or push from your workstation using the exact commands in roadmap §10. This session **cannot** push — reports are delivered in-workspace for you to commit (or grant access). |
| Complete signed export preset + debug keystore | Coastal preset broken; APK signing unproven for real project | ✅ Godot's auto-generated debug keystore (standing rules: debug only) + rewrite preset from the 4.8 template (Phase 1 test: `apksigner verify` must pass). |
| Photoreal hero-car roster (PBR, LODs, cockpit, lights) | AAA look impossible with current 5 | ◐ Evaluate Fab candidates (Phase 2 reassembly+Blender inspection). Free photoreal car sources are thin (Poly Haven/ambientCG have none) — plan B: polish ZF/pickup in Blender (PBR materials from ambientCG car-paint-adjacent sets + detail kits) **only** over downloaded bases, per standing rules. Plan C needs your explicit style approval if stylized Kenney tier is promoted. |
| Engine/skid/crash loop library | Audio feels synthetic | ◐ GEVP sample ✅ + Kenney impacts ✅ + Fab Vehicle SFX (extract audio from Unity/additional ZIPs, verify license). |
| Open-world terrain/road streaming | Current world = 300 m oval of boxes | ✅ Terrain3D ⚠/HTerrain ◐ + ProtonScatter ✅ — decision in Phase 1 GUI retest, built in Phase 4. |
| `.gitignore` + LFS policy + CI | `.godot` (112 MB) keeps polluting repo; 20 GiB vault strains normal git | ✅ Phase 1: add `.gitignore` (stop tracking *new* caches — untracking committed `.godot` needs your approval since it touches history; files stay on disk). Evaluate Git LFS for hero assets; keep vault strategy separate. |
| Physical Android device + GPU workstation | No on-device/perf truth | ⛔ Procurement/decision for you (§4.5). Emulator (arm64 image + KVM) is the interim free option on the workstation. |
| ffmpeg | Video evidence | ✅ Free download (static build) Phase 1. |

---

## 9. Technical risks (ranked)

1. ⛔ **Public Fab vault** — license/ToS exposure (§7). Decision needed before any public release; consider private repo + per-asset license ledger.
2. ⛔ **Unlicensed hero cars** (pickup Sketchfab, ZF undocumented, music.wav) inside the current build.
3. **Import fragility**: big scans OOM small machines; interrupted imports leave temp files that already got committed once. Mitigation: import on workstation, commit only sources (`.gitignore` `.godot/`) after Phase 1 approval, CI import on ≥8 GB runner.
4. **Renderer mismatch**: Forward+ ≠ Mobile; current quality presets (SSAO, MSAA4X, 4096 atlas) are desktop-class. Mitigation: Phase 1 A/B + Phase 7 budgets with *measured* FPS on device/emulator.
5. **Split-archive integrity**: Fab ZIP parts + toolkit `.part00` bins — any missing part = corrupt asset. Mitigation: SHA256 manifest per reassembly (pattern already in toolkit docs), Blender open-test before adoption.
6. **GDExtension version pins**: Terrain3D already errors under 4.8 headless/export-plugin; LimboAI splits are for specific builds. Mitigation: pin to Godot 4.8-stable tested binaries only; retest in GUI Phase 1; keep HTerrain fallback warm.
7. **Code debt concentration**: one 448-line builder constructs everything; defects D1–D7 (§2.5) interlock. Mitigation: roadmap phases fix by system (vehicles → physics → world → race logic) with tests per phase, no big-bang rewrite.
8. **Sandbox ≠ target**: llvmpipe FPS numbers would be meaningless; all perf acceptance is defined on device/emulator tiers in Phase 7, screenshots only from Xvfb.
9. **Save/settings fragility**: plain `ConfigFile` saves, no versioning/migration; audio manager's hand-rolled WAV parser breaks on non-44-byte headers. Small fixes scheduled P1/P6.
10. **Scope**: open-world + AAA + mobile is a large program. The 8-phase roadmap sequences the *minimum playable loop first* (P1–P3) so each checkpoint is independently shippable/testable even if later phases pause.

---

## 10. What was NOT done (per instructions)

No game features built · no project files deleted/overwritten/cleaned (tests ran on copies; scratch installs removed) · no primitive placeholders introduced · no tool/plugin claimed working without a test (§5 distinguishes) · no APK-support claim without a build (§4.4: build ✅, real-project signing + device run **pending**) · no GitHub pushes (no credentials in session).

**→ Stopping here for approval. `DEVELOPMENT_ROADMAP.md` defines Phases 1–8 with measurable acceptance tests, the visual-testing workflow, and the GitHub checkpoint/recovery strategy.**
