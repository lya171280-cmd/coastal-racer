# 🧪 PLUGIN & RENDERER TEST MATRIX — measurable gates, minimum useful set (2026-12-18)

**Planning document only — no plugin was installed, enabled, or tested for this matrix, and no renderer was changed.** It defines *how* every candidate earns adoption during Phases 1–5, implementing roadmap §4/§6 and `TECHNICAL_READINESS_AUDIT.md` §3/§8. Standing rule: **no plugin is chosen merely because it exists** (or because it once passed). Tests run in **isolated test projects** (CI/local scratch, Godot **4.8-stable** pinned build); the coastal repo receives a plugin only at its integration phase, copied in per roadmap Phase 1 ("shortlist copied unenabled until their integration phase"), with a `DECISIONS.md` entry + evidence log. Every adoption requires **current-environment** evidence — prior-session passes (tech audit §2) are entry tickets, not adoptions.

## Minimum useful set (the only adoptions this plan anticipates)

| Decision | Options | Adopt | When |
|---|---|---|---|
| Renderer | Mobile vs Forward+ | **Exactly one** (Mobile expected; evidence rules — decision B) | Phase 1 |
| Terrain engine | Terrain3D 1.1.0 vs HTerrain 1.8.1-dev | **Exactly one** (decision C) | Phase 1 retest → built in Phase 4 |
| Test framework | gdUnit4 7.0.0 vs GUT 9.7.1 | **Exactly one** (gdUnit4 = roadmap default; GUT only on documented gdUnit4 failure) | Phase 1 |
| Vehicle physics | Enhanced VehicleBody3D (+ default Jolt or JoltKit) vs GEVP | **One winning system** by measured A/B; JoltKit only if it proves added value over engine-default Jolt | Phase 3 |
| Chase camera | PhantomCamera 0.12.1.1 | Adopt if it passes (no alternative planned) | Phase 3 |
| Scatter | ProtonScatter 4.2.0 | Adopt if it passes (Phase-4 world scatter is built on it) | Phase 4 |
| Traffic AI logic | Beehave 2.9.4 vs Godot State Charts 0.22.5 | **Exactly one** (LimboAI only if both fail — see its row) | Phase 5 (load/run pre-test Phase 1) |
| LimboAI (GDExtension) | — | **Not in the minimum set.** Blocked as-is (split binaries, version unpinned) | Only if both AI options fail |

Everything else in the toolkit stays out (roadmap §4 exclusions/newscope list stands).

## Test matrix

### R1 — Renderer: Mobile vs Forward+ (Phase 1, decision B)
- **Candidates:** `forward_plus` (current) vs Mobile (`renderer/rendering_method="mobile"`), same disposable project copy, same pinned Godot 4.8.
- **Procedure:** clean import under each → headless title+race runs → Xvfb screenshot set (fixed vista) → debug APK export, record `org.godotengine.rendering.method` metadata.
- **PASS/FAIL (measurable):** PASS requires — import exit 0; **0 ERROR lines** in import+run logs; screenshot sane (sky/terrain visible, no black frames/artifacts); export succeeds. **Decision rule:** Mobile wins by default (Android target); Forward+ wins **only** if Mobile shows blocking errors/artifacts that Forward+ does not. Frame-time proof is deferred to Phase 7 real-device measurement (labelled per roadmap §7) — llvmpipe numbers are never used as perf evidence.
- **Record:** A/B table + decision in `DECISIONS.md`.

### T1 — Terrain engine: Terrain3D 1.1.0 vs HTerrain 1.8.1-dev (Phase 1, decision C; built Phase 4)
- **Environments:** local GUI or Xvfb editor (Terrain3D's known errors are editor-side) + CI headless supplement. Same two prior error signatures are the watch items: `DoubleSlider._ready` Nil→int; export-plugin `get_version` in Nil (`export_plugin.gd:21`).
- **Terrain3D procedure:** load in editor (GUI/Xvfb) → create 512×512 test terrain → headless run 120 s → debug APK export; inspect APK for arm64 `.so`.
- **Terrain3D PASS:** **0 script ERRORs** in GUI editor log **and** 0 ERRORs in 120 s run **and** export completes with 0 export-plugin ERRORs and arm64 `.so` present. (If Xvfb/headless still shows the two errors but a real-GUI run is clean, evidence must include the GUI log — headless-only artifacts don't pass alone.)
- **HTerrain procedure (fallback, same bar):** load → sample heightmap terrain → headless run 120 s (drive-over/camera flight) → debug export. PASS = 0 ERRORs throughout.
- **Decision rule:** Terrain3D adopted only on full PASS; any FAIL → HTerrain (if it passes). Exactly one recorded in `DECISIONS.md`; the loser stays uninstalled.

### P1 — ProtonScatter 4.2.0 (Phase 4 adoption; retest Phase 1)
- **Procedure:** isolated project → enable → test scene scattering ≥500 instances of one rock mesh via MultiMesh → headless run 60 s.
- **PASS:** editor load **0 ERRORs**; classes register; runtime instance count in log == configured (≥500); 0 ERRORs in run. **Adopt** for Phase-4 scatter (rocks/trees/poles) with in-world evidence shot.

### P2 — PhantomCamera 0.12.1.1 (Phase 3 adoption; retest Phase 1)
- **Procedure:** isolated project → chase-rig scene: camera follows a scripted moving target (straight + turn) → headless run 60 s with FOV-kick configured.
- **PASS:** classes register (`PhantomCamera3D/Host/Noise`); 0 ERRORs; camera-position delta log proves tracking; FOV values in trace actually kick (min≠max recorded). **Adopt** for Phase-3 chase cam.

### P3 — JoltKit 1.0.0 (Phase 3; value gate)
- **Procedure:** isolated project → enable → confirm `3d/physics_engine="Jolt Physics"` flips → vehicle test scene runs 60 s.
- **PASS (load):** 0 ERRORs + setting observed. **Adoption gate (stricter):** Phase-3 A/B table must show JoltKit/Jolt pairing beats Godot-default physics on the roadmap metrics (braking distance, slalom, hairpin exit, drift recovery) — "loads fine" alone does **not** earn installation (Godot 4.8 default already reports Jolt RIDs).

### P4 — GEVP (no `plugin.cfg`; scene/script pack) (Phase 3; A/B winner only)
- **Procedure:** `godot --headless --check-only` on `vehicle.gd`/`wheel.gd` → instantiate `arcade_car.tscn` headless → scripted-input drive loop 60 s (accelerate/brake/steer sequence).
- **PASS (load):** parse exit 0; instantiates; loop completes **0 ERRORs** with lap/segment timing logged. **Adoption gate:** wins the Phase-3 same-input A/B vs enhanced VehicleBody3D on roadmap §6 metrics; winner-takes-all, loser removed from project content (toolkit original untouched).

### A1 — Beehave 2.9.4 vs Godot State Charts 0.22.5 (Phase 1 load/run pre-test; selection Phase 5)
- **Procedure (each, isolated):** editor load → minimal tree/statechart driving a stub traffic agent (follow spline → slow for obstacle → resume) → headless run 60 s.
- **PASS (entry):** load **0 ERRORs**; transition log shows >0 state changes including the slow+resume pair; agent completes stub route; 0 ERRORs.
- **Selection (Phase 5, exactly one):** the option that passes the entry test with the clearer transition log and simpler integration in the Phase-5 traffic stub; loser's absence wired explicitly in `DECISIONS.md`. Adopting both is prohibited.

### A2 — LimboAI (entry blocked; not in minimum set)
- **Prerequisites before any test:** reassemble `.part00…` split binaries, verify SHA256s per toolkit reassembly docs, pin exact version + Godot-4.8 compatibility evidence. Only then the A1 procedure. Entered **only** if both Beehave and State Charts fail A1 — otherwise it stays unused.

### Q1 — GUT 9.7.1 vs gdUnit4 7.0.0 (Phase 1; roadmap default gdUnit4)
- **Reconciliation note:** roadmap Phase 1 already specifies "**gdUnit4 wired with 5 smoke tests**" and §4 names gdUnit4 the chosen framework; the tech audit left GUT-vs-gdUnit4 open. This matrix resolves it by evidence order:
- **Procedure (gdUnit4 first):** isolated/CI headless CLI run with the 5 roadmap smoke tests (boot, scene load, input map, save round-trip stub, physics sanity).
- **gdUnit4 PASS:** exit 0, 5/5 green, machine-readable report produced in CI. → gdUnit4 adopted; GUT not installed (absence recorded).
- **GUT tested only if** gdUnit4 fails any criterion (headless exit/report/CI incompatibility) — same 5-test bar. Exactly one framework ships.

## Global rules for every row
- Pinned Godot **4.8-stable** build + recorded version string; test-project logs kept as small excerpts under `docs/evidence/phaseN/`; outcomes recorded in `DECISIONS.md` (renderer/terrain/framework in Phase 1; vehicle/camera/scatter/AI at their phases).
- A FAIL stops that candidate (fix-forward only via a *newer pinned* candidate version with its own full test — never by patching around errors silently).
- "Works" = the row's PASS evidence exists in the current environment. Prior-session results (tech audit §2) satisfy nothing by themselves.
