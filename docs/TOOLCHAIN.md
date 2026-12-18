# 🔧 TOOLCHAIN — Coastal Racer pinned build environment

Created in Phase 1 Task 2 (2026-12-18) on branch `phase1/baseline` from `907874f11cc20fff4a9d56e4355d490fba470ce8`.
Sources (read, not invented): `PHASE0_TOOLCHAIN_VERSIONS.txt` (exact versions/URLs/SHA256s + verification outputs, Phase 0),
`PHASE0_TOOLCHAIN_REPORT.md`, `TECHNICAL_READINESS_AUDIT.md`, `BUILD_ENVIRONMENT_STRATEGY.md`,
`PHASE0_GITHUB_ACTIONS_READINESS.md`, `GITHUB_SAVE_POLICY.md` §13, `DEVELOPMENT_ROADMAP.md` §4/§6–§8.
**Rule:** changing any pin requires updating this doc (and recording the new executed verification) in the same commit.
A SHA256 mismatch on any download = stop; never proceed on a mismatched artifact.

**Evidence labels used throughout (do not blur these):**
- **VERIFIED** — executed and output-checked in Phase 0 provisioning (2026-12-18, sandbox scratch; see `PHASE0_TOOLCHAIN_VERSIONS.txt`).
- **HISTORICAL** — executed in an earlier audit session and recorded in `AUDIT_REPORT.md` / roadmap §4 / tech-audit §2; not re-executed in Phase 0 provisioning.
- **PENDING** — designed/documented but **not yet executed** for this project (CI first run, real-preset export, per-asset Blender round-trips). Nothing PENDING is claimed as working.

## 1. Pinned components

| Component | Exact version | Official source | Artifact SHA256 | Evidence |
|---|---|---|---|---|
| Godot | `4.8.stable.official.6b1d9928d` | `https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip` | `df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893` | **VERIFIED** `--version` exit 0 |
| Godot export templates | `4.8.stable` (`version.txt`), 36 files | `https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz` | `b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78` | **VERIFIED** installed to `~/.local/share/godot/export_templates/4.8.stable/`, located by Godot in export smoke |
| Temurin JDK | `17.0.21.1+2` (openjdk 17.0.21.1 LTS) | Adoptium `https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse` — **floating URL: pin is the SHA256**; if Adoptium serves a newer point release the SHA will differ → stop and re-pin deliberately | `0b0ac5eab6db6abaec68c9913bcddb31321e5da411c45073d520d9c125e6f7b4` | **VERIFIED** `java -version`/`javac` under Temurin 17 |
| Android cmdline-tools | `12.0` (build `11076708`) | `https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip` | `2d2d50857e4eb553af5a6dc3ad507a17adf43d115264b1afc116f95c92e5e258` | **VERIFIED** `sdkmanager --version` → 12.0 (under Temurin 17); `--licenses` exit 0 |
| Android SDK platform | `platforms;android-36` rev 2 | sdkmanager (Google repository, package-managed) | n/a (sdkmanager-enforced) | **VERIFIED** `--list_installed` |
| Android build-tools | `36.1.0` (`aapt2`, `apksigner`, `zipalign`) | sdkmanager (package-managed) | n/a | **VERIFIED** `--list_installed`; `aapt2`/`apksigner` executed in smoke |
| Android platform-tools | `37.0.3` (adb 1.0.41) | sdkmanager (package-managed) | n/a | **VERIFIED** `adb --version` |
| Blender | `4.5.9 LTS` (hash `8bf95cbd38d1`) — **current default** | `https://download.blender.org/release/Blender4.5/blender-4.5.9-linux-x64.tar.xz` | `dcdc3eca6c9825bb35a8033b689c053f3cb5a9b0cd2a61b2eac2a49436b4ad3d` | **VERIFIED** background startup + `bpy` version + `ldd` 0 unresolved. GLB round-trip triangle-match = **HISTORICAL** (prior audit); per-asset round-trip records = **PENDING** (Phase 1/2 asset tasks — Blender stays default only while each asset passes its documented round-trip) |
| Gradle (template-pinned) | wrapper `8.14.5` | ships inside Godot 4.8 templates (`android_source.zip`) | n/a (template-internal) | **VERIFIED** wrapper reached in smoke; AGP exact version **PENDING** record at first real-preset export |
| Template Android targets | compileSdk 36 / targetSdk 36 | Godot 4.8 template default | n/a | **VERIFIED** smoke-APK badging (`native-code 'arm64-v8a'`); template **minSdk PENDING** record at preset creation |
| ffmpeg | — | — | — | **PENDING**: not found in the Phase-0/Phase-1 sandbox (`which ffmpeg` → not found, checked 2026-12-18) and never version-pinned for this project. Pin exact version + SHA256 here at first need (audio loudness/device recordings); until then no command in this project may assume ffmpeg |

## 2. Provisioning — Ubuntu 24.04 (GitHub Actions, primary verification environment)

Per `BUILD_ENVIRONMENT_STRATEGY.md`/`PHASE0_GITHUB_ACTIONS_READINESS.md`: standard `ubuntu-24.04` runner only on this
public repo (free minutes; larger/paid runners prohibited). The workflow file itself is created in Task T1.13 — this
section is the procedure it must implement. The runner image pre-installs an Android SDK (`ANDROID_HOME` set,
cmdline-tools 12.0) but its package versions drift and `cmdline-tools/latest/bin` may not be on `PATH` — **never trust
image versions**: resolve `ANDROID_HOME`, prepend sdkmanager, pin-install exact packages every run.

```bash
# 1. JDK 17 (first-party action; exact resolved version recorded in the job summary)
#    actions/setup-java with distribution: temurin, java-version: 17   -> sets JAVA_HOME

# 2. Android SDK: resolve + pin-install exact packages
echo "ANDROID_HOME=$ANDROID_HOME"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
yes | sdkmanager --licenses >/dev/null
sdkmanager "platforms;android-36" "build-tools;36.1.0" "platform-tools"
sdkmanager --list_installed   # evidence: must show the three pins above

# 3. Godot + templates (manual downloads: SHA256-verify before use, fail closed on mismatch)
#    curl -LO <Godot zip URL> ; curl -LO <templates .tpz URL>   (URLs in §1)
sha256sum -c <<EOF
df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893  Godot_v4.8-stable_linux.x86_64.zip
b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78  Godot_v4.8-stable_export_templates.tpz
EOF
#    unzip Godot zip -> binary; unzip .tpz and copy its templates/ CONTENTS (flattened)
#    into ~/.local/share/godot/export_templates/4.8.stable/  (36 files; Phase-0 verified layout)

# 4. Blender (batch jobs only): download tarball, verify
#    dcdc3eca6c9825bb35a8033b689c053f3cb5a9b0cd2a61b2eac2a49436b4ad3d  blender-4.5.9-linux-x64.tar.xz
#    ldd blender | grep "not found" must be empty on first run (record result here then)

# 5. Versions block (every run, job summary): runner image version, godot --version,
#    cat ~/.local/share/godot/export_templates/4.8.stable/version.txt, java -version,
#    sdkmanager --list_installed, cache hit/miss.  (Readiness audit §3.)
```

## 3. Provisioning — local workstation (interactive/GUI/signing complement)

Decision K (≥16 GiB RAM + GPU workstation) is approved as framework; confirmation detail executes at the Phase-2 gate.
Same pins, same commands (§2 steps 2–4 manually), installed under a machine-local root **outside the repo**.
Prescribed layout defined by this doc (Phase-0 sandbox used a since-deleted scratch dir — do not reuse those paths):

```bash
export COASTAL_TOOLS="$HOME/coastal-tools"   # prescribed default; machine-local, never in git
# $COASTAL_TOOLS/godot/Godot_v4.8-stable_linux.x86_64
# $COASTAL_TOOLS/jdk/jdk-17.0.21.1+2/        (Temurin tarball extracted; SHA256-verify first, §1)
# $COASTAL_TOOLS/android-sdk/                (cmdline-tools unpacked to cmdline-tools/latest/;
#                                             then sdkmanager pin-install as in §2 step 2)
# $COASTAL_TOOLS/blender/blender-4.5.9-linux-x64/blender
# templates -> ~/.local/share/godot/export_templates/4.8.stable/  (flattened, §2 step 3)
```

## 4. Environment variables & paths (no secrets anywhere in git)

| Variable / path | Meaning |
|---|---|
| `JAVA_HOME` | Temurin 17 root (`$COASTAL_TOOLS/jdk/jdk-17.0.21.1+2` locally; `setup-java` in CI) |
| `ANDROID_HOME` | Android SDK root (locally `$COASTAL_TOOLS/android-sdk`; CI runner image value, resolved at runtime) |
| `PATH` additions | `$JAVA_HOME/bin`, `$ANDROID_HOME/cmdline-tools/latest/bin` (sdkmanager), `$ANDROID_HOME/platform-tools` (adb), `$ANDROID_HOME/build-tools/36.1.0` (aapt2/apksigner) |
| `GODOT_BIN` | Godot binary path (convention of this doc; e.g. `$COASTAL_TOOLS/godot/Godot_v4.8-stable_linux.x86_64`) |
| `BLENDER_BIN` | Blender binary path (e.g. `$COASTAL_TOOLS/blender/blender-4.5.9-linux-x64/blender`) |
| `~/.local/share/godot/export_templates/4.8.stable/` | Where Godot expects the matching templates (36 files) |
| `_builds/` (repo-local, gitignored) | Export output dir; APK naming `coastal_racer_pN_vX.Y.Z.apk` (roadmap §8), mirrored with bundles, never committed |
| Debug keystore | **Outside the repo** (local workstation: user profile dir; CI: ephemeral key generated in-job, never uploaded/committed). Passwords are never written in this repo. Release signing keys are user-held outside git entirely (approved item J; Phase 7/8) |

## 5. Import, headless validation & tests

```bash
# Clean-import evidence (CI form; workstation may drop xvfb-run when a display exists):
xvfb-run "$GODOT_BIN" --headless --import
# Gate: exit 0 AND zero "ERROR:" lines in the log outside a reviewed allowlist
# (Godot often exits 0 despite errors — the grep gate is the evidence, readiness audit §3).
# The committed .godot/ cache is NEVER restored for this job: a clean import is the evidence.
```

Exact headless title/race run invocations and the gdUnit4 command are **PENDING wiring** (Tasks T1.7/T1.10/T1.13);
record the exact commands + outputs here when first executed. Until then, no run command beyond `--import` above is
claimed as verified for this project.

## 6. Android ARM64 debug export (procedure — first real-preset run PENDING)

Current `export_presets.cfg` (529 B) is an incomplete skeleton and must **not** be used; the complete preset is
Task T1.5 (arm64-only, ETC2/ASTC on, package `com.coastal.racer`, preset name "Android Debug" per strategy §3).
Procedure once T1.5 lands (CI form; workstation uses its local debug keystore instead of the ephemeral one):

```bash
# 0. Toolchain per §2/§3. Debug keystore exists OUTSIDE the repo (CI: generated in-job, throwaway).
keytool -genkeypair -keystore "$DEBUG_KEYSTORE" -alias debug -keyalg RSA -keysize 2048 \
        -validity 10000 -storepass:env DEBUG_STORE_PASSWORD -keypass:env DEBUG_KEY_PASSWORD -dname "CN=Coastal Racer Debug"
# 1. Export (editor settings point at $DEBUG_KEYSTORE in-job / local config; nothing secret in git):
"$GODOT_BIN" --headless --export-debug "Android Debug" _builds/coastal_racer_phase1_debug.apk
# 2. Verify — both must pass; record outputs as Phase-1 evidence:
"$ANDROID_HOME/build-tools/36.1.0/aapt2" dump badging _builds/coastal_racer_phase1_debug.apk \
  | grep -E "package:|compileSdkVersion|targetSdkVersion|native-code"   # expect arm64-v8a, SDK 36
"$ANDROID_HOME/build-tools/36.1.0/apksigner" verify --print-certs _builds/coastal_racer_phase1_debug.apk  # expect PASS (debug cert)
# 3. At this first real export, record here: template minSdk (badging/generated preset),
#    resolved AGP version (generated build files), export duration. (Phase-0 open items.)
```

Phase-0 smoke notes (HISTORY, not a substitute): the **template-APK** path of a minimal scratch project completed
exit 0 with arm64/SDK-36 badging but was **unsigned** (`apksigner` correctly fails it); the **Gradle-path** first
build reached `Starting gradle build…` then hit the sandbox-safe timebox during cold dependency resolution
(root-caused in `PHASE0_TOOLCHAIN_BLOCKERS.md`). A debug-**signed** APK from the real preset has **not yet** been
produced — that is exactly acceptance item T1.5/T1.13. Release signing never happens in CI or git.

## 7. Evidence status roll-up

- **VERIFIED:** Godot binary; templates installed + located; Temurin JDK 17.0.21.1+2; cmdline-tools 12.0;
  platform-36 rev2; build-tools 36.1.0; platform-tools 37.0.3; Blender 4.5.9 background/`bpy`/`ldd`;
  template wrapper Gradle 8.14.5 reached; template-APK smoke badging (arm64-v8a, compile/target SDK 36).
- **HISTORICAL:** Blender GLB round-trip triangle match (prior audit session); prior headless/llvmpipe smoke renders.
- **PENDING:** ffmpeg (unpinned, absent in sandbox); Gradle-path first build completion; debug-signed real-preset APK;
  CI workflow + first-run timings; template minSdk + AGP exact versions; per-asset Blender round-trip records;
  workstation confirmation detail (Phase-2 gate).
