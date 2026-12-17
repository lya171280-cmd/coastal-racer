# 🛑 APPROVAL REQUIRED — Unresolved decisions (2026-12-18)

**Status update (2026-12-18): Rev 2.1 is already merged into `main`** — normal merge commit `96885d4b2fa7e9753eefa5cd84390812719c2d83` (branch `roadmap/revision-2026-12-18` → `main`; parents `4eb097c…` + `46bb83c…`). Decisions A–L below are preserved: item A is completed by that merge, and item G records the user's decision that `FAB_ASSETS_VAULT` remains public (no visibility change made). Each remaining item blocks or shapes a specific phase. **No development starts until you approve Phase 1**; items marked ◆ are needed *at* Phase 1, the rest by their phase. My recommendation is given for each — your word overrides it.

---

## ◆ A. Approve this roadmap revision itself — ✅ COMPLETED (merged 2026-12-18)
- **Status:** approved and merged. The user instructed the merge of branch `roadmap/revision-2026-12-18` into `main`; it was completed as normal merge commit `96885d4b2fa7e9753eefa5cd84390812719c2d83`. Rev 2.1 (incl. restored weather/day-night scope) is therefore already on `main`. This item is closed and no longer pending.
- **Note:** closing item A does **not** start Phase 1. Phase 1 still requires its own explicit approval (items B–D are needed at Phase 1).

## ◆ B. Renderer: Mobile vs Forward+
- **Context:** standing rules say Mobile; current project uses Forward+. Rev 2 gates this on a Phase-1 measured A/B (labelled platforms).
- **Recommendation:** approve the A/B-then-decide process (evidence over preference). *(Needed: Phase 1.)*

## ◆ C. Terrain engine gate (Terrain3D vs HTerrain)
- **Context:** Terrain3D tested ⚠️ partial (headless editor + export-plugin script errors under Godot 4.8; Android lib bundles fine). HTerrain is the pure-GDScript fallback.
- **Recommendation:** Phase 1 GUI retest decides; fallback pre-approved so work never stalls. *(Needed: Phase 1 decision recorded.)*

## ◆ D. `.godot/` untracking in git
- **Context:** 111.9 MB of import cache is committed (no `.gitignore` existed). Phase 1 adds `.gitignore` and proposes `git rm --cached -r .godot` — files **stay on disk**, history keeps the old blobs; only future commits stop including cache.
- **Recommendation:** approve untracking at the Phase 1 checkpoint. *(Needed: Phase 1.)*

## E. Hero-car licence resolution (pickup / ZF cars / music)
- **Context:** `car_01_pickup` (Sketchfab), both ZF cars, and `music.wav` have unverified licences → quarantined in Rev 2 §3 until provenance is found or they are replaced.
- **Decision needed:** (1) you confirm sources/licences if you know them, or (2) approve replacing them in Phase 2 from inspected alternatives.
- **Recommendation:** replace-over-assume; nothing unverified ships. *(Needed: Phase 2, earlier is better.)*

## F. Hero-car visual direction (photoreal ambition vs available assets)
- **Context:** no photoreal hero roster exists today (best: 6.5k-tri untextured ZF pair; 12.6k pickup). Options: Blender PBR-polish of downloaded bases (recommended path), Fab candidates after reassembly+inspection, Tripo-generated bases (needs your Tripo API key + Blender addon — server itself is saved & handshake-tested), or — only with your explicit approval — a stylised look.
- **Recommendation:** polish downloaded bases to PBR standard; keep low-poly heroes out unless you explicitly approve. *(Needed: Phase 2 selection.)*

## G. `FAB_ASSETS_VAULT` is currently PUBLIC — remains public (user decision)
- **Context:** the vault repo (20 GiB, "NOT FOR REDISTRIBUTION" mixed licences) is public. Rev 2 forbids the agent from changing visibility — this is solely your decision.
- **User decision (2026-12-18): leave as-is — `FAB_ASSETS_VAULT` remains public.** No repository visibility or permission change has been made, and none is to be made by the agent without explicit user permission. This decision is preserved as approved.
- **Recommendation (superseded by user decision):** the earlier recommendation was to make it private; recorded for history only and not actioned.

## H. Phase 7 target Android device
- **Context:** Rev 2 requires real-phone results (model/resolution/FPS/p95/memory/thermal/crashes). No device is available in the sandbox; emulator/headless results will be labelled and cannot substitute.
- **Decision needed:** which physical phone (model/Android version) will be the Phase 7 target, and when it will be available (or approve emulator-first with device confirmation later).
- **Recommendation:** name the device now so Phase 1–6 budgets can target it. *(Needed: Phase 7 gate; naming it at Phase 1 is ideal.)*

## I. Weather/day-night scope & budgets confirmation
- **Context:** restored per your instruction (Phase 4 core cycle + transitions; Phase 6 rain/wet-road). Budgets: day/night ≤+1 ms, transitions ≤+0.5 ms, rain ≤+2 ms GPU on MEDIUM real device.
- **Decision needed:** confirm budgets/scope, or adjust (e.g. rain also in Phase 4, or night headlights scope).
- **Recommendation:** accept as written; revisit after Phase 4 measurements. *(Needed: Phase 4.)*

## J. Signing custody
- **Context:** dev builds use the debug keystore (standing rules). A *release* signature needs your keystore + password stored **outside** git (never committed, never shared in chat).
- **Decision needed:** confirm debug-only until final delivery, and who holds the release key at Phase 8.
- **Recommendation:** debug through Phase 7; release key created/handed over at Phase 8. *(Needed: Phase 7/8.)*

## K. Workstation resources
- **Context:** audit sandbox (2 vCPU / 1.9 GB RAM, no GPU) OOM-killed big imports. Rev 2 assumes a ≥16 GB RAM + GPU workstation for Phases 2/4/7 at scale (small tasks proven possible here).
- **Decision needed:** confirm the workstation (or accept sandbox limits + slower imports).
- **Recommendation:** confirm hardware before Phase 2. *(Needed: Phase 2.)*

## L. Tripo MCP activation (optional)
- **Context:** server saved & tested (handshake + 16 tools). Generation needs your Tripo API key and the Blender addon.
- **Decision needed:** provide API-key route later if you want Tripo-generated candidates in Phase 2 — or skip entirely (roadmap does not depend on it).
- **Recommendation:** optional; decide at Phase 2. *(Needed: only if pursuing option F-Tripo.)*

---

**To proceed:** reply with approvals/edits for the remaining items B–L (e.g. "B approve A/B process, H = <phone model>, rest as recommended") and the words **"start Phase 1"** when ready. Until then: Rev 2.1 is already on `main` (merge commit `96885d4b2fa7e9753eefa5cd84390812719c2d83`), item G stands as decided (`FAB_ASSETS_VAULT` remains public), and there is no development — **Phase 1 remains NOT STARTED**.
