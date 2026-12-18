# 🔧 PHASE 0 TOOLCHAIN REPORT — provisioning & verification (2026-12-18)

| | |
|---|---|
| **Type** | Toolchain provisioning in **isolated scratch** (`/home/user/_tc/` + the standard Godot templates directory). **The coastal-racer repository was not modified** (fresh clone verified clean before/after; the only repo writes are this report set). **Phase 1 NOT started.** No game assets downloaded/restored, no project imports attempted (only an empty minimal test project), no CI workflow created, nothing pre-existing deleted. |
| **Base commit** | `9a4d841df2b5f3b3997b3c33c46544a3b71b589e` (`main`, verified by fresh clone) |
| **Environment** | Arena sandbox: Debian 13, 2 vCPU Xeon @2.60 GHz, **1.9 GiB RAM / 0 swap**, no GPU (llvmpipe only), 20 GB disk (19.6 GB free at start → 11 GB free at end). Installs were incremental with per-step version verification; when the Gradle-path export threatened RAM (see §3), that attempt was stopped per the resource rule instead of destabilizing the session. |
| **Overall** | **PASS for all 7 required components** (exact versions verified by executing each tool). One PARTIAL: the Gradle-path export *first build* inside this sandbox (timed out during dependency resolution; templates were located and the build started — see §3 + `PHASE0_TOOLCHAIN_BLOCKERS.md`). |

Machine-readable companion: `PHASE0_TOOLCHAIN_VERSIONS.txt`. Limitations/next routes: `PHASE0_TOOLCHAIN_BLOCKERS.md`.

## 1. Godot 4.8-stable — ✅ PASS
- Source (official, free): `https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip` (HTTP 200 HEAD-checked first; 64 MB)
- Artifact SHA256: `df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893`
- Executable: `/home/user/_tc/godot/Godot_v4.8-stable_linux.x86_64`
- Verification: `Godot_v4.8-stable_linux.x86_64 --version` → **`4.8.stable.official.6b1d9928d`** (exit 0)

## 2. Export templates 4.8.stable — ✅ PASS (installed + located by Godot, §3)
- Source: `https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz` (1.3 GB)
- Artifact SHA256: `b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78`
- Installed to the standard location Godot searches: `~/.local/share/godot/export_templates/4.8.stable/` — 36 files incl. `android_debug.apk` (116 MB), `android_release.apk` (99 MB), `android_source.zip`
- Version verification: installed `version.txt` = **`4.8.stable`** (matches the 4.8.stable binary)

## 3. Template-location / export-chain smoke test (minimal scratch project, outside the repo)
Empty project (`Node3D` scene only, Mobile renderer, ETC2/ASTC on), `JAVA_HOME`=Temurin 17, `ANDROID_HOME`=_tc/android-sdk:
1. **Attempt 1 (config gate):** failed on Godot's own validation — *"ETC2/ASTC texture compression is required for Android export"* — fixed in the scratch preset (the real repo's `project.godot` already has this enabled; the repo preset completion remains Phase-1 work).
2. **Attempt 2 (Gradle path, `use_gradle_build=true`):** passed validation, **located and unpacked the templates, and reached `[0%] export | Starting gradle build...`** — then stopped at the self-imposed 1500 s timeout during first-time Gradle dependency resolution (available RAM fell to ~620 MB). Per the resource rule the attempt was abandoned rather than risking the session. **Templates-located: proven. Gradle first-build in-sandbox: PARTIAL** (route: CI 16 GiB runner / local workstation — see blockers doc). Template-pinned Gradle wrapper recorded from the generated build: **Gradle 8.14.5**.
3. **Attempt 3 (template-APK path, unsigned by design):** **exit 0, `out.apk` produced (27 MB), `[ DONE ] export`**. `aapt2 dump badging`: `package: name='com.coastal.phase0min' versionCode='1' versionName='0.1.0' … compileSdkVersion='36'`, `targetSdkVersion:'36'`, `native-code: 'arm64-v8a'`. `apksigner verify` → `DOES NOT VERIFY (Missing META-INF/MANIFEST.MF)` — **expected**: this smoke preset is unsigned (`package/signed=false`); debug-signing configuration is Phase-1 preset work (plan §4), not a provisioning failure.

## 4. Eclipse Temurin JDK 17 LTS — ✅ PASS
- Source (official Adoptium API): `https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse` (185 MB)
- Artifact SHA256: `0b0ac5eab6db6abaec68c9913bcddb31321e5da411c45073d520d9c125e6f7b4`
- Executable: `/home/user/_tc/jdk/jdk-17.0.21.1+2/bin/java`
- Verification: `java -version` → **`openjdk version "17.0.21.1" 2026-11-17 / OpenJDK Runtime Environment Temurin-17.0.21.1+2`**; `javac 17.0.21.1` (exit 0). (The sandbox's pre-existing JDKs were 21 + 11; 17 was absent before this provisioning.)

## 5. Android SDK (platform 36 / build-tools 36.1.0 / platform-tools) — ✅ PASS
- cmdline-tools source: `https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip` (147 MB; SHA256 `2d2d50857e4eb553af5a6dc3ad507a17adf43d115264b1afc116f95c92e5e258`) → `sdkmanager --version` = **12.0**, run under Temurin 17 (`JAVA_HOME` set)
- Licenses accepted non-interactively (exit 0); installed via `sdkmanager "platforms;android-36" "build-tools;36.1.0" "platform-tools"` to `/home/user/_tc/android-sdk`
- Verification (`sdkmanager --list_installed`): **`platforms;android-36` rev 2**, **`build-tools;36.1.0` (36.1.0)**, **`platform-tools` 37.0.3**; `adb --version` → `Android Debug Bridge version 1.0.41 / Version 37.0.3-16887417`

## 6. Blender 4.5.9 — ✅ PASS (background-mode startup verified)
- Source (official): `https://download.blender.org/release/Blender4.5/blender-4.5.9-linux-x64.tar.xz` (361 MB; HTTP 200 HEAD-checked)
- Artifact SHA256: `dcdc3eca6c9825bb35a8033b689c053f3cb5a9b0cd2a61b2eac2a49436b4ad3d`
- Executable: `/home/user/_tc/blender/blender-4.5.9-linux-x64/blender`
- Verification: `ldd` → **0 unresolved libraries**; `blender --background --version` → **`Blender 4.5.9 LTS (hash 8bf95cbd38d1 built 2026-04-21)`** (exit 0); background Python test → `BPY_OK 4.5.9 LTS` + clean `Blender quit`

## 7. Resource & scope compliance
- Disk checked before downloading (19.6 GB free); peak usage ≈9.4 GB (templates zip+extract, SDK, Blender, Gradle cache in `~/.gradle`), ending ≈11 GB free. RAM monitored per step; the one RAM-risking operation (first Gradle build) was stopped by timeout and re-routed to the template-APK path — the environment was never destabilized (no OOM kill of the session; post-run available RAM ≈1.3 GB).
- **No large project imports were attempted** — the only Godot project touched was an empty scratch scene. The coastal repo clone stayed byte-clean (`git status` empty) until these three report files were added.
- Installs live in scratch (`/home/user/_tc/…`, the standard templates dir, `~/.gradle` cache). After this report set is pushed and verified, the scratch tree is removed as generated temporary material; re-provisioning is fully reproducible from `PHASE0_TOOLCHAIN_VERSIONS.txt` (exact URLs + artifact SHA256s above). The templates remain installed at the standard path from this session.

## 8. Verdict table

| Component | Verdict |
|---|---|
| Godot 4.8-stable (4.8.stable.official.6b1d9928d) | ✅ PASS |
| Export templates 4.8.stable (located by Godot; template-path export completed) | ✅ PASS |
| Temurin JDK 17.0.21.1+2 | ✅ PASS |
| Android SDK platform 36 (rev 2) | ✅ PASS |
| Android build-tools 36.1.0 | ✅ PASS |
| Android platform-tools 37.0.3 (adb 1.0.41) | ✅ PASS |
| Blender 4.5.9 LTS (background mode) | ✅ PASS |
| Gradle-path export first build (in-sandbox) | ⚠️ PARTIAL — templates located + build started; first dependency resolution exceeded the sandbox-safe timebox (next free route in blockers doc) |
| Debug-signing configuration | ⏳ Phase-1 preset work by design (smoke APK intentionally unsigned) |

*End of report. Phase 1 remains NOT STARTED.*
