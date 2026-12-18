# 📦 PLUGIN SHORTLIST — approved candidates staged **disabled** (Phase 1 Task 11 / T1.11)

Recorded 2026-12-18 on `phase1/baseline`. **Copying is not compatibility proof.**
Every plugin below is present in `addons/` but **not enabled**
(`project.godot` has no `editor_plugins` enablement from this task; no plugin
nodes were added to any scene). Nothing was integrated into gameplay, physics,
camera, terrain, input, or UI. Each candidate still has to pass its isolated
test gate (matrix P1–P4) in its adoption phase before any enablement.

**Excluded from this task (not copied):**

- **Terrain3D** — T1.9 GUI retest is **BLOCKED** (see `DECISIONS.md` D2); excluded until a genuine GUI test passes.
- **HTerrain** — licence unverified (no LICENSE at upstream repo root); excluded until the author licence is confirmed (see D2).
- LimboAI, Beehave, Godot State Charts and all other plugins — not in this task's shortlist (matrix A1/A2 gates are later work).

## Inventory

| # | Candidate | Exact version / commit pin | Official source | Artefact SHA-256 (downloaded 2026-12-18) | Licence (evidence in artefact) | Dependencies / binaries | Status |
|---|---|---|---|---|---|---|---|
| 1 | **ProtonScatter** | `4.2.0` (`plugin.cfg`); commit `7198cc00078ebde61307578137c3f35223c6e438` (main HEAD 2026-09-27; no 4.2.0 tag exists — tags end at 4.0, `plugin.cfg` at this commit reads 4.2.0, matching the audit pin) | `github.com/HungryProton/scatter` (author HungryProton) | tarball `db0f3e12a2596105e0e560ed9c15dd4055c2633d13e153344ec9ee9063df894c` (9,962,343 B) | **MIT** — `addons/proton_scatter/LICENSE`, © 2019 HungryProton | Pure GDScript; no native binaries; no external deps | **COPIED — DISABLED** (`addons/proton_scatter`, 332 files ≈802K) |
| 2 | **PhantomCamera** | `0.12.1.1`; tag `v0.12.1.1` → commit `eca3b05b2124e6936b284b170eacd981b57da414` (2026-12-02) | `github.com/ramokz/phantom-camera` (author Marcus Skov) | tarball `b32b09bfb93e95b11c833f3be19c419fbc227207ade81b538f86cd1aed7a65b0` (739,244 B) | **MIT** — `addons/phantom_camera/LICENSE`, © 2022 Marcus Skov | Pure GDScript; no native binaries; no external deps | **COPIED — DISABLED** (`addons/phantom_camera`, 143 files ≈1.1M) |
| 3 | **JoltKit** | `1.0.0`; release tag `v1.0.0` → commit `f9e789836c85466bb2b6c412e0c35d2185d988ec` | `github.com/cytsts/godot-jolt-kit` (author Clayton) | release zip `163311162934b84fea10b026501a2eda4c536d2c3d71a03897210485bee82240` (9,027 B) — **verified equal to upstream's published `.sha256` asset** | **MIT** — `LICENSE` (repo root) + `addons/jolt_kit/LICENSE`, © 2026 Clayton | **No binaries, no downloads in kit code**: activates/configures the engine's *native* Jolt Physics (Godot ≥ 4.4 built-in; 4.8 default is already Jolt) + status dock + runtime check API. ⚠️ On enable it writes `3d/physics_engine` project settings (and auto-activates when run headless) — another reason it stays disabled until its gate. | **COPIED — DISABLED** (`addons/jolt_kit`, 13 files ≈28K — the complete release-zip content) |
| 4 | **GEVP** (Godot Easy Vehicle Physics) | No numeric version, no `plugin.cfg` (by design — scene/script pack); commit `c392257f54f6ca537dc10bc5badad0c060f18982` (main HEAD 2025-08-17; no releases/tags) | `github.com/DAShoe1/Godot-Easy-Vehicle-Physics` | tarball `12fd9acfe17c1ed834de806d409ad9ee5531cc99091c157a53bebfb15cb78a64` (406,360 B) | **MIT** — `addons/gevp/LICENSE`, © 2024 David Shoemaker, © 2021 Dechode (both notices preserved in-tree) | Pure GDScript (`RigidBody3D` + raycast wheels); no native binaries; no editor plugin to enable. Ships `sounds/4000.wav` + arcade/drift/simcade/monster vehicle scenes | **COPIED — DISABLED** (`addons/gevp`, 36 files ≈2.4M — nothing to enable; present as inert pack content) |

Pins were verified 2026-12-18 via the GitHub API (repo, tags/releases, licence
fields) **and** from the `LICENSE`/`plugin.cfg` files inside the downloaded
artefacts themselves — no licence was inferred from a README claim. Version
numbers match the Phase-0 audit pins (`AUDIT_REPORT.md` §5: ProtonScatter
4.2.0, PhantomCamera 0.12.1.1, JoltKit 1.0.0, GEVP pack; GEVP identification
cross-checked by tree contents: `vehicle.gd` 45,652 B, `sounds/4000.wav`,
arcade/drift/simcade/monster demos — exactly as audited). No candidate had to
be quarantined: all four sources, versions, and licences verified cleanly.
Nothing was silently substituted or upgraded.

### Copy exclusions (documented deviations from upstream folders)

- **ProtonScatter**: upstream `demos/` (≈12 MB example assets/scenes), `tests/`,
  and `presets/grass.tscn` + `presets/scatter_default.tscn` (which reference
  `demos/assets/…`) were **not copied** — example bloat that would otherwise
  dominate the addon (≈802K core kept: `src/`, `plugin.gd`, icons, masks,
  LICENSE). No plugin code references `demos/`/`tests/` (verified by grep);
  restore from the pinned tarball at integration time if preset examples are wanted.
- **PhantomCamera**: upstream `examples/` (712K) **not copied** — no code
  references it (verified by grep); the addon core is complete.
- **JoltKit**: copied complete (the release zip contains only `addons/jolt_kit/`).
- **GEVP**: copied complete (`scenes/`, `scripts/`, `sounds/`, LICENSE, README,
  icon). The demo vehicle scenes are candidate systems for the Phase-3 A/B, not bloat.
- Repo-level content of all four upstreams (demo projects, docs sites, `.github/`)
  was not copied — only the installable `addons/` folders.

### Platform limitations

All four are pure GDScript with **no native binaries** — no per-platform `.so`
bundling risk and no Android ABI concerns at the copy level. Runtime behaviour
on Android remains entirely untested for each (that is what their adoption
gates are for). JoltKit additionally depends on the engine build shipping
native Jolt (true for the pinned Godot 4.8; the kit warns and no-ops on
older engines). GEVP has no editor integration at all — using it means
instancing its vehicle scenes/scripts, a Phase-3 decision.

## Verification performed in this task (staging only — not integration proof)

With all four folders present and **disabled**, on the pinned Godot
`4.8.stable.official.6b1d9928d`:

- Clean headless import: exit 0, **0 `ERROR:` lines** (addon scripts parse/register without errors).
- gdUnit4 suite: **5/5 PASSED, exit 0, 0 SCRIPT ERRORs** (local and CI).
- Title scene headless run: exit 0, 0 ERRORs. Race scene headless run: exit 0, 0 ERRORs.
- `project.godot`: **no `editor_plugins` section** added by this task (diff vs task start = 0 lines); renderer unchanged (`forward_plus`).
- CI run **50293305930** on commit `5556562841d2d6910a09dca38deff3d2d0a5af52`
  (final plugin commit): **both jobs SUCCESS** — clean-import gate, gdUnit4
  step (job log: `Overall Summary: 5 test cases | 0 errors | 0 failures | 0 orphans`, exit 0),
  and Android Debug APK export.

This proves only that staging inert addon files does not disturb the current
build. It does **not** prove any plugin enables, runs, or helps in this
project — Phase-0's isolated smoke evidence plus the per-plugin gates below
are the path to adoption.

## Future test / integration gates (per `PLUGIN_AND_RENDERER_TEST_MATRIX.md`)

| Plugin | Tested + potentially integrated in | Gate (summary) |
|---|---|---|
| ProtonScatter 4.2.0 | **Phase 4** world scatter (retest begins Phase 1 on a workstation) | Isolated project: enable, scatter ≥500 instances of one rock mesh via MultiMesh, 60 s headless run; PASS = 0 ERRORs + logged instance count == configured. Adopt for rocks/trees/poles scatter only on PASS. |
| PhantomCamera 0.12.1.1 | **Phase 3** chase camera | Isolated chase-rig scene with scripted moving/turning target + FOV kick, 60 s run; PASS = classes register, 0 ERRORs, camera-delta + FOV traces prove tracking/kick. Adopt for chase cam only on PASS. |
| JoltKit 1.0.0 | **Phase 3** physics value gate | Load PASS (0 ERRORs + `physics_engine` flip observed) is **not** adoption: must beat engine-default Jolt on the Phase-3 A/B metrics (braking, slalom, hairpin exit, drift recovery). Default outcome if no measured gain: do not enable. |
| GEVP (pack @c392257) | **Phase 3** vehicle A/B, winner-takes-all | Parse/instantiate + scripted-input 60 s drive loop 0 ERRORs, then same-input A/B vs enhanced `VehicleBody3D` on roadmap §6 metrics; winner adopted, loser removed from project content. |

Until a gate passes and a dated `DECISIONS.md` entry records adoption, every
plugin above stays exactly as staged here: copied, licensed, and **disabled**.
