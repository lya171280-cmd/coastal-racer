# 🔍 TECHNICAL READINESS AUDIT — Coastal Racer (2026-12-18, READ-ONLY)

| | |
|---|---|
| **Type** | Read-only technical readiness audit. **Phase 1 NOT started.** No game source, scenes, assets, plugins, or project settings modified; nothing installed, removed, enabled, or disabled. `GODOT_UNIVERSAL_TOOLKIT` and `FAB_ASSETS_VAULT` not touched. Repository visibility unchanged. |
| **Base commit audited** | `eb5a3031775b7f6c90dbefa5e88d69edc44bcaa3` (`main`, verified by fresh clone) |
| **Evidence discipline** | §1 = verified **in this audit, in the current environment**. §2 = **prior-session evidence** (2026-12-17/18 baseline audit) — real test results from that session, but the toolchain used then was deleted with its scratch space, so it is **not** current capability and is never presented as such. |
| **Overall verdict** | **CONDITIONAL** — the workflow is proven feasible when the pinned toolchain is provisioned, but the current environment has no Godot/Blender/Android SDK at all, and the repo itself carries renderer, export-preset, and missing-asset blockers that must be cleared before Phase 1. |

---

## 1. Verified environment inventory (current, this audit)

| Item | Verified state now | Detail / evidence |
|---|---|---|
| OS | Debian GNU/Linux 13 (trixie), kernel 6.1.190, x86_64 | `uname`, `/etc/os-release` |
| CPU | **2 vCPU** (1 core × 2 threads), Intel Xeon @ 2.60 GHz | `nproc` = 2, `lscpu` |
| RAM | **1.9 GiB total** (2,030,376 kB), ~1.4 GiB available, **0 swap** | `free -h`, `/proc/meminfo` |
| Disk | 20 GiB volume, 372 MiB used | `df -h /home/user` |
| GPU | **No hardware GPU**: no `/dev/dri`; no `glxinfo`/`vulkaninfo`. Vulkan ICDs present are software (`lvp` = LLVMpipe) plus virtio/gfxstream stubs | `ls /dev/dri` (absent), `/usr/share/vulkan/icd.d/` |
| Godot | **NOT INSTALLED** — no `godot`/`godot4` binary on PATH or in bounded search of `/home/user`, `/opt`, `/usr/local` | `command -v` = MISSING |
| Export templates | **NOT INSTALLED** — `~/.local/share/godot/export_templates/` exists but is **empty** (config remnants only: `app_userdata/`, editor doc cache) | `ls -la`, `find` |
| Blender | **NOT INSTALLED** (only a stale thumbnail-cache remnant) | `command -v` = MISSING |
| Java/JDK | OpenJDK **21.0.13.1** is default; JVMs present: 21 and **11 only**. **No JDK 17** | `java -version`, `/usr/lib/jvm/`, `update-alternatives` |
| Android SDK | **NOT INSTALLED** — no `sdkmanager`, no `adb`, no `gradle`, no SDK directory found | `command -v` = MISSING |
| ffmpeg | NOT INSTALLED | `command -v` = MISSING |
| Present tools | `python3`, `git`, `node`, `gcc` | `command -v` |

**Consequence:** in the environment *as it currently stands*, the Godot editor cannot be opened, the project cannot be imported or run, Blender cannot process models, and **no Android APK export can complete** (no editor, no templates, no SDK, wrong JDK major). This is a provisioning gap, not a project defect — §2 shows the same class of sandbox ran the full toolchain successfully once provisioned.

## 2. Prior-session evidence (2026-12-17/18 baseline audit — NOT current capability)

From `AUDIT_REPORT.md` (committed to this repo) and `audit_evidence/` logs (also in-repo). The toolchain was installed in disposable scratch space, tested, and deleted; results below are historical facts about that provisioned setup:

- Godot **4.8-stable** ran headless; clean re-import and headless race-scene run executed on a disposable copy.
- Blender **4.5.9** GLB import/export round-trip worked.
- **Temurin JDK 17 + Android SDK (platform 36, build-tools 36.1.0) + Godot 4.8 export templates** were installed and a **real (unsigned) Android APK export completed** (≈53 MB). Export log: `audit_evidence/export5.log` (`[ DONE ]`; two non-fatal issues noted: test-project icon warning, Terrain3D export-plugin error — see §4).
- Xvfb + llvmpipe (software) rendered frames; **headless screenshot capture failed** (no rendering context headless).
- Clean import of `coast_rocks_01` **ran out of memory (exit 137)** at 1.9 GiB RAM; the committed `.godot/` cache masks this in normal clones.
- Plugin smoke tests (minimal project, headless editor): ProtonScatter ✅, PhantomCamera ✅, JoltKit ✅, GEVP ✅ (parse + instantiate), Terrain3D ⚠ partial. Log: `audit_evidence/plug_editor.log`.

## 3. Plugin-by-plugin audit

**Installed in Coastal Racer right now: NONE of them.** Verified: no `addons/` directory in the repo, 0 tracked addon files. Candidates live in the separate `GODOT_UNIVERSAL_TOOLKIT` repository (not touched by this audit). "Loads / minimal test" therefore = prior-session result (§2); **no plugin was loaded or tested in this audit** (read-only constraint + no Godot present).

| Plugin | Version / source | Installed in project? | Loads in Godot 4.8? | Minimal isolated test | Suitability for Coastal Racer | Verdict |
|---|---|---|---|---|---|---|
| **ProtonScatter** | 4.2.0 · toolkit `addons/proton_scatter` | No | **Prior: YES** (editor loads, all `ProtonScatter*` classes register, no errors) | Prior: PASS (headless editor smoke) | Correct tool for rocks/trees/poles scatter via MultiMesh (Phase 4) — GPU-free scatter avoids hundreds of scene nodes | **CONDITIONAL** (re-test on reprovisioned Godot in Phase 1, then adopt) |
| **PhantomCamera** | 0.12.1.1 · toolkit | No | **Prior: YES** (`PhantomCamera3D/Host/Noise` register) | Prior: PASS | Chase-camera system (FOV kick, look-ahead, noise) for Phase 3 driving feel | **CONDITIONAL** (prior pass; re-test then adopt) |
| **JoltKit** | 1.0.0 · toolkit | No | **Prior: YES** (loads; sets `3d/physics_engine="Jolt Physics"` on enable) | Prior: PASS | Physics pairing candidate for vehicles. Note: Godot 4.8 default physics already reports Jolt RIDs — Phase 3 must A/B whether the kit adds anything | **CONDITIONAL** (prior pass; A/B gate in Phase 3) |
| **GEVP** (Godot Easy Vehicle Physics) | No numeric version / no `plugin.cfg` · toolkit `addons/physics/easy-vehicle-physics/gevp` (scene/script pack) | No | **Prior: YES as a system** (`vehicle.gd` + `wheel.gd` parse clean `--check-only` exit 0; `arcade_car.tscn` instantiates: RigidBody3D + 4 raycast wheels, arcade/drift/simcade/monster demos; ships `sounds/4000.wav`) | Prior: PASS (parse + instantiate) | Alternative vehicle model to `VehicleBody3D`; decision must be by measured driving tests (Phase 3), not preference | **CONDITIONAL** (prior pass; Phase 3 driving A/B gate) |
| **Terrain3D** | 1.1.0 · toolkit (GDExtension) | No | **Prior: PARTIAL** — Linux editor `.so` loads and classes register; Android arm64 `.so` bundled into test APK ✅; **but** editor error `DoubleSlider._ready` Nil→int (headless) and export-plugin error `get_version` in Nil at `terrain_3d/src/export_plugin.gd:21` during APK export (`export5.log` lines 141–143, non-fatal there) | Prior: PARTIAL (load + export bundle OK; two script errors) | Intended open-world terrain (Phase 4). Errors may be headless-only illusions or real 4.8 incompatibilities — unresolved | **CONDITIONAL** (hard gate: GUI retest on 4.8 before building any world on it; HTerrain fallback kept warm) |
| **HTerrain** (Heightmap Terrain) | 1.8.1-dev · toolkit (pure GDScript) | No | **Not tested** (absent from `plug_editor.log`) | Not run | Designated fallback if Terrain3D GUI retest fails; pure GDScript = no native-binary risk | **CONDITIONAL** (isolated test required before reliance) |
| **LimboAI** | **Exact version NOT pinned** in available evidence · toolkit (GDExtension) | No | **Not tested** | Not run. Toolkit binaries are **split files (`.part00…`)** requiring reassembly + SHA256 check + version-pin verification before they are even usable | Traffic-AI candidate (Phase 5) — but only **one** AI approach should be adopted (statechart **or** behaviour tree), not all three | **BLOCKED for adoption as-is** (reassemble → pin version → isolated test → then CONDITIONAL) |
| **Beehave** | 2.9.4 · toolkit | No | **Not tested** (absent from `plug_editor.log`) | Not run | Behaviour-tree candidate for Phase 5 traffic AI (alternative to StateCharts, not additive) | **CONDITIONAL** (isolated test + pick-one gate) |
| **Godot State Charts** | 0.22.5 · toolkit | No | **Not tested** (absent from `plug_editor.log`) | Not run | State-machine candidate for traffic/race-state logic (Phase 5). Prior roadmap preference: one approach only | **CONDITIONAL** (isolated test + pick-one gate) |
| **GUT** | 9.7.1 · toolkit (gdUnit4 7.0.0 also present in toolkit) | No | **Not tested** (absent from `plug_editor.log`) | Not run. Coastal currently has **zero automated tests** | Test framework for Phase 1+ regression safety. Prior recommendation was gdUnit4 for headless CI; pick **one**, wire the other's absence explicitly | **CONDITIONAL** (isolated test + pick-one gate) |

## 4. Project compatibility (verified now, base `eb5a303`)

| Area | Finding | Impact |
|---|---|---|
| Engine target | `config/features = PackedStringArray("4.8")`, main scene `scenes/title_screen.tscn` | Matches the 4.8 baseline; plugins/GDExtensions must be 4.8-pinned builds |
| **Renderer** | `renderer/rendering_method="forward_plus"` — **Forward+ is set; the Mobile renderer is not** (`project.godot` lines 27–28, the only rendering lines) | **Android risk:** Forward+ targets desktop GPUs and is unsuitable/heavy for mobile. Must switch to Mobile and validate by measurement (roadmap rule) — a Phase 1 decision, not yet taken |
| VRAM compression | `textures/vram_compression/import_etc2_astc=true` ✅ | Correct direction for Android texture memory |
| Import settings (sample) | `assets/textures/road_normal.jpg` (9.2 MB source) has `compress/mode=0`, `compress/normal_map=0` in its `.import` — effectively uncompressed import | VRAM/RAM risk on device; a full import-settings audit needs Godot (Phase 1) |
| Memory / import | 335 tracked files, 213,635,120 B. `.godot/` import cache is **tracked** (138 files, 111,908,455 B ≈ 106.7 MiB) incl. a stray 15.2 MB temp `.scn-cUmuAo`. Largest source assets: `coast_rocks_01_final.glb` 21.9 MB, apartment/pole `.bin`s 8.2/7.2 MB | Committed cache means clones *appear* importable while hiding clean-import cost; prior clean import OOM'd at 1.9 GiB (exit 137 on `coast_rocks`). Restoring `island_tree_01.bin` (60.7 MB) will raise peak import memory further. Untracking `.godot/` still needs explicit approval (decision D) — **not done here** |
| Missing dependencies/assets | **10 files absent** (re-verified now): `assets/sky/sky.hdr`, `assets/textures/sand_color.jpg`, `assets/textures/sand_normal.jpg`, `assets/vegetation/{boulder_01,coast_rocks_01,island_tree_01,dead_tree_trunk}.bin`, `assets/vegetation/textures/dead_tree_trunk_{diff,nor_gl,arm}_1k.jpg`. Prior headless run log shows the resulting runtime errors (`sky.hdr`/sand not found; `island_tree_01.gltf` failed loading) | Race scene errors on load; two tree models can't fully load. Restoration routes A/B/C + licenses are settled in `ASSET_PROVENANCE_FINAL.md` — execution needs explicit approval |
| **Export preset** | `export_presets.cfg` is **529 bytes and incomplete**: Android preset, `arm64-v8a=true` only, `export_path="../_builds/coastal_racer.apk"`, but **no keystore, no target/min SDK, no Gradle-build options, no permissions** — the file even ends with a duplicated `[preset.0.options]` header | **Repo as-is cannot produce a correct signed release APK.** The prior successful export (§2) came from a scratch test project with a constructed preset — it proved the *workflow*, not this preset |
| Android build risks | Renderer (above) + incomplete preset + missing assets + no JDK 17/SDK/templates in this environment + CPU-only rendering (no perf signal possible here) + 1.9 GiB RAM ceiling for editor/import/export peaks | A reliable Android build needs: toolchain reprovisioned → renderer decision → preset completed → assets restored → unsigned export proven → signing (user-held keystore) + real-device install/perf gates (Phase 7) |

## 5. Android export readiness

- **In the current environment: BLOCKED.** No Godot binary, empty export-templates directory, no Android SDK/platform-tools, no JDK 17 (only 21 + 11 present). Export cannot even start.
- **Workflow feasibility (toolchain provisioned): CONDITIONAL.** Prior session proved end-to-end unsigned APK export headless in this sandbox class (Godot 4.8 + templates + JDK 17 + SDK 36/build-tools 36.1.0), including bundling Terrain3D's arm64 `.so`. Remaining gates are all Phase-7 territory and were **never yet demonstrated**: correct signing, install verification on a real device, FPS/frame-time/memory/thermal measurement on hardware.
- **Repository as-is: BLOCKED** until the §4 items (renderer, preset, assets) are fixed under approval — see §7.

## 6. Build feasibility & recommended workflow (honest limits)

**What this sandbox (2 vCPU / 1.9 GiB RAM / no swap / CPU-only rendering) can and cannot do:**

- **Can (once toolchain reprovisioned in scratch):** git/docs/code work; GDScript parse/check-only validation; light headless logic tests; isolated plugin smoke tests; unsigned APK export smoke (proven); bundle/backup operations; Xvfb+llvmpipe smoke screenshots (**not** performance evidence — headless screenshots fail, llvmpipe frames prove only that things draw).
- **Cannot credibly do:** AAA-quality content authoring or tuning; clean imports of the largest models within RAM (prior OOM); any GPU performance measurement (no GPU — llvmpipe numbers would be fiction); GUI editor work at interactive quality; signed release validation; real-device testing (no device/emulator capability provisioned). **No AAA claim is made or should be inferred from this environment.**

**Recommended workflow:**
1. **This sandbox** = source control, documents, code, headless parse/logic/plugin tests, unsigned-export smoke tests. Toolchain installs go in disposable scratch and are re-verified with `--version` evidence each provisioning.
2. **User's own machine or CI (≥16 GiB RAM, real GPU, JDK 17 + SDK 36)** = GUI editor/plugin retests (Terrain3D gate), clean imports, rendering/video evidence, driving-feel A/Bs, performance budgets, signed builds.
3. **Real Android phone (Phase 7)** = install verification + the full device metrics set (model, resolution, avg FPS, frame-time p95, memory, temperature/throttling, stability). Emulator/headless results must never be reported as device results.
4. Every capability claim follows policy §7/§8: *prepared locally* ≠ *saved*; tool/plugin/APK claims require the actual test output.

## 7. Critical blockers (must clear before Phase 1 can rely on the toolchain)

| # | Blocker | Severity |
|---|---|---|
| B1 | Toolchain absent now: no Godot, no Blender, no Android SDK, no export templates; JDK 17 missing (21 + 11 only) | Blocks all editor/build work in this environment |
| B2 | Renderer = Forward+ (Mobile not set) — wrong target for Android | Blocks credible Android performance work until decided + measured |
| B3 | `export_presets.cfg` incomplete (529 B; no keystore/SDK/Gradle options) | Blocks correct APK production from the repo |
| B4 | 10 missing assets (sky, sand pair, 4 vegetation `.bin`s, 3 dead-tree textures) — runtime load errors already logged | Blocks a clean race-scene run |
| B5 | 1.9 GiB RAM / no swap: clean-import OOM precedent (exit 137); peak grows when `island_tree_01.bin` (60.7 MB) is restored | Blocks reliable in-sandbox imports of the largest assets |
| B6 | CPU-only rendering (llvmpipe, no `/dev/dri`): no GPU perf measurement possible here; headless screenshots fail | Blocks performance evidence in-sandbox (by design → real device/PC) |
| B7 | Terrain3D 1.1.0 partial (2 script errors under 4.8 headless/export); LimboAI split binaries, version unpinned; HTerrain/Beehave/StateCharts/GUT untested | Blocks open-world/AI/test-framework commitments until gates in §3 clear |
| B8 | `.godot/` cache tracked (106.7 MiB) masks clean-import defects; stray 15.2 MB temp file inside it | Hides true import cost/health (untracking needs approval — decision D) |
| B9 | Sample import risk: `road_normal.jpg` (9.2 MB) imports uncompressed (`compress/mode=0`) | Device VRAM pressure; full import audit pending Godot |

## 8. Exact actions required BEFORE Phase 1 (pre-flight; approval-gated, in order)

1. **Reprovision the pinned toolchain** (scratch here, or user's machine/CI): Godot 4.8-stable + matching export templates, Temurin **JDK 17**, Android SDK **platform-36 + build-tools 36.1.0 + platform-tools**, Blender 4.5.x. Capture `--version` + templates-directory evidence for each; JDK 21 must not be silently substituted.
2. **GUI-retest Terrain3D 1.1.0** on Godot 4.8 (Xvfb minimum, real GUI preferred): confirm or clear the `DoubleSlider` + export-plugin errors; record go/no-go vs HTerrain 1.8.1-dev fallback with an isolated HTerrain test.
3. **Isolated minimal tests** for the untested candidates on the reprovisioned editor: HTerrain, Beehave 2.9.4, Godot State Charts 0.22.5, GUT 9.7.1 (vs gdUnit4 7.0.0 — pick one). LimboAI only after reassembly + SHA256 + version pin. Re-run ProtonScatter/PhantomCamera/JoltKit/GEVP smoke tests so all adoptions rest on current-environment evidence.
4. **Renderer decision by measurement:** on a disposable copy, switch to Mobile renderer, re-import, headless-run; record errors/startup. (Repo change only via an approved, checkpointed commit.)
5. **Complete the Android export preset** on a disposable copy (target/min SDK, Gradle mode, permissions, `arm64-v8a`); prove an unsigned export; signing stays user-custody + Phase 7.
6. **Asset-restoration decision** (Route A history-restore / Route B hash-gated Poly Haven re-download / Route C labelled replacements per `ASSET_RECOVERY_PLAN.md`) — explicit user approval required before any restore/download; dead-tree textures remain hash-gated.
7. **Clean-import test in a disposable copy only** (`.godot/` removed there, never in the repo without decision-D approval). If OOM recurs at 1.9 GiB, provision the bigger machine/CI for imports and record that constraint.
8. **Record the pre-flight evidence** (versions, test logs, decisions) and only then request Phase 1 approval. Phase 1 itself remains **NOT STARTED** until that approval is given.

## 9. Verdict summary

| Area | Verdict |
|---|---|
| Environment as-is (editor/build capability) | **BLOCKED** — no Godot/Blender/SDK/templates/JDK 17 present |
| Environment capability when toolchain provisioned (prior evidence) | **CONDITIONAL PASS** — headless import/export/plugin smoke proven; RAM ceiling + CPU-only rendering are hard limits |
| Hardware adequacy for AAA authoring/perf claims | **BLOCKED** — 2 vCPU / 1.9 GiB / no GPU cannot support such claims; real machine + device required |
| ProtonScatter 4.2.0 / PhantomCamera 0.12.1.1 / JoltKit 1.0.0 / GEVP | **CONDITIONAL** (prior isolated tests passed; re-test + phase gates remain) |
| Terrain3D 1.1.0 | **CONDITIONAL** (load + Android bundling proven; GUI retest gate before any reliance) |
| HTerrain 1.8.1-dev / Beehave 2.9.4 / StateCharts 0.22.5 / GUT 9.7.1 | **CONDITIONAL** (present in toolkit, untested — isolated tests + pick-one gates) |
| LimboAI | **BLOCKED** for adoption as-is (split binaries, version unpinned, untested) |
| Project Android compatibility (repo as-is) | **BLOCKED** — Forward+ renderer, 529 B incomplete preset, 10 missing assets |
| Android APK export — workflow feasibility | **CONDITIONAL** — unsigned export proven previously; signing/install/device gates (Phase 7) unproven |
| **Overall technical readiness for Phase 1** | **CONDITIONAL** — proceed only after §8 pre-flight clears; Phase 1 itself awaits explicit approval |

*End of audit. Read-only: nothing was installed, enabled, or modified; scratch clones used for inspection were removed after the report was pushed.*
