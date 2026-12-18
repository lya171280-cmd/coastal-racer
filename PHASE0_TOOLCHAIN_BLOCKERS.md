# 🚧 PHASE 0 TOOLCHAIN — BLOCKERS, PARTIALS & NEXT FREE ROUTES (2026-12-18)

**Scope:** provisioning of the pinned toolchain in scratch (see `PHASE0_TOOLCHAIN_REPORT.md`). **Phase 1 NOT started**; nothing here modifies the game repo. Summary: **no component is BLOCKED** — all 7 required components were provisioned from free official sources and version-verified. One PARTIAL and three standing limitations are documented below with their next free route.

## Summary

| Item | Status |
|---|---|
| Godot 4.8-stable + templates 4.8.stable | ✅ PASS (templates located by Godot; export completed on template-APK path) |
| Temurin JDK 17.0.21.1+2 | ✅ PASS |
| Android SDK platform-36 / build-tools 36.1.0 / platform-tools 37.0.3 | ✅ PASS |
| Blender 4.5.9 LTS (background mode) | ✅ PASS |
| Gradle-path export **first build inside this sandbox** | ⚠️ **PARTIAL** — see B-1 |
| Debug-signing configuration | ⏳ By design Phase-1 preset work (smoke APK unsigned); not a provisioning blocker |

## B-1 — PARTIAL: Gradle-path first build exceeds sandbox-safe timebox
- **Evidence:** minimal-project export with `use_gradle_build=true` passed Godot validation, located/unpacked the templates, and reached `[0%] export | Starting gradle build...` (template Gradle wrapper 8.14.5). It was then stopped by a self-imposed 1500 s timeout during first-time dependency resolution; available RAM had fallen to ~620 MB (1.9 GiB total, no swap). Per the resource rule, the attempt was abandoned instead of risking an OOM kill of the session. The template-APK path (same templates/JDK/SDK) completed in ~18 s, proving the toolchain chain itself.
- **Impact:** none on provisioning verdicts. The Gradle path is the *project* configuration per `PHASE0_FINAL_EXECUTION_PLAN.md` §4, so its first full build still needs one proven run — but not in this sandbox.
- **Next free route:** GitHub Actions standard `ubuntu-24.04` runner (4 CPU / **16 GiB RAM**, free on this public repo — `BUILD_ENVIRONMENT_STRATEGY.md` primary) for the Phase-1 preset's first Gradle build; or the user's local workstation (decision K). The sandbox Gradle cache (`~/.gradle`) already holds partial dependencies from this attempt, which may shorten a retry, but no retry is planned in-sandbox.

## B-2 — LIMITATION (environment quirk): `~/.config` is a regular file in this sandbox
- **Evidence:** `mkdir: cannot create directory '/home/user/.config': Not a directory`; Godot logs `Could not create editor config directory: /home/user/.config/godot` and editor-settings save errors. Export itself was unaffected (SDK/JDK were supplied via `ANDROID_HOME`/`JAVA_HOME` environment variables, which Godot honors).
- **Impact:** cosmetic log noise in-sandbox only; editor settings cannot persist between runs here. **Route:** none needed — CI runners and local workstations have normal home directories. Noted so Phase-1 heads-up logs aren't misread as toolchain faults.

## B-3 — LIMITATION (standing): no GPU / no GUI in sandbox
- CPU-only rendering (llvmpipe; no `/dev/dri`) and headless-only operation mean: no editor-GUI evidence, no screenshot-based verification, and **no performance measurement** of any kind from this environment (carried over from `TECHNICAL_READINESS_AUDIT.md` — examples: the Terrain3D GUI retest gate and all Phase-7 device metrics remain local/Xvfb-on-workstation or real-device duties). Blender was therefore verified in `--background` mode only, exactly as specified for this task.
- **Route:** unchanged from the strategy — local workstation (≥16 GiB + GPU, decision K) for GUI/authoring/signing; real Android phone for Phase-7 metrics. Xvfb smoke renders may supplement, always platform-labelled, never as perf proof.

## Explicitly NOT blockers
- **Templates:** installed at the standard path, `version.txt` matches the binary (`4.8.stable`), and Godot demonstrably located them twice (Gradle build start + completed template-APK export with correct badging: arm64-v8a, compile/target SDK 36).
- **SDK/JDK chain:** sdkmanager 12.0 ran under Temurin 17; licenses accepted; all three pinned packages installed and listed; `adb`/`aapt2`/`apksigner` executed.
- **Disk:** peaked at 9.4 GB used of 20 GB; no component was stopped for disk reasons.
- **Accounts/cost:** every download was a free official direct link (Godot GitHub release, Adoptium API, Google repository, blender.org); no accounts created, nothing paid, no CI triggered.

*End of blockers doc. Scratch toolchain copies are removed after the verified push of this report set; re-provisioning uses the exact URLs + SHA256s in `PHASE0_TOOLCHAIN_VERSIONS.txt` (templates additionally remain installed at the standard path from this session).*
