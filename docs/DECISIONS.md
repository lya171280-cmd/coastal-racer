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
