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
- **PENDING** — designed/documented but **not yet executed** for this project (Gradle-builder preset path, per-asset Blender round-trips — CI first run and real-preset export were completed at T1.13, see §6). Nothing PENDING is claimed as working.

## 1. Pinned components

| Component | Exact version | Official source | Artifact SHA256 | Evidence |
|---|---|---|---|---|
| Godot | `4.8.stable.official.6b1d9928d` | `https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip` | `df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893` | **VERIFIED** `--version` exit 0 |
| Godot export templates | `4.8.stable` (`version.txt`), 36 files | `https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz` | `b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78` | **VERIFIED** installed to `~/.local/share/godot/export_templates/4.8.stable/`, located by Godot in export smoke |
| gdUnit4 (test framework — exactly one) | `7.0.0` (`plugin.cfg`) at master commit `8b89208a1be482848be3296e4bf70d43f1d5a530` (2026-12-15) | `https://github.com/godot-gdunit-labs/gdUnit4` (official source; MIT licence in `addons/gdUnit4/LICENSE`); tarball `https://codeload.github.com/godot-gdunit-labs/gdUnit4/tar.gz/8b89208a1be482848be3296e4bf70d43f1d5a530`. Latest release v6.2.3 supports ≤ Godot 4.7.1 per upstream compat table, so this v7-line master pin (table: Godot 4.7/4.7.1/4.8.dev7) is used and verified empirically on the exact pinned Godot build | `2ed2579be3ad12fd70d9e54310fb67a8a0d78dc70c658bcbbf9fd05ffd2a2cd0` (tarball SHA256) | **VERIFIED local** (Task 10, 2026-12-18): `addons/gdUnit4` copied in; headless runner 5/5 PASSED exit 0, 0 script ERRORs (§5). CI run `50285390959` on `f553fb1c96370fd9de8055be00843a9cde3fb9f1` SUCCESS (import-job gdUnit step; job log Overall 5/5, exit 0) |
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

Exact headless run invocations (executed and output-checked in Task 10, 2026-12-18, after the three
defect fixes recorded in `PHASE1_PROGRESS.md` T1.10; both exit 0 with **0 `ERROR` lines**):

```bash
"$GODOT_BIN" --headless --audio-driver Dummy --path . --quit-after 600                       # title (main scene)
"$GODOT_BIN" --headless --audio-driver Dummy --path . res://scenes/race.tscn --quit-after 900 # race scene
# gdUnit4 smoke tests — exactly ONE framework (Task 10; suites in res://tests):
"$GODOT_BIN" --headless --audio-driver Dummy --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests
# Recorded local result: exit 0 — "5 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped |
# 0 orphans", 0 SCRIPT ERROR lines. Reports go to reports/ (gitignored; CI uploads the log).
# CI run 50285390959 (both jobs SUCCESS): import-job log shows the same 5/5 exit-0 summary.
# CI runs the same command in the `import` job right after the clean-import gate (Task 10 CI commit).
```

## 6. Android ARM64 debug export (preset committed Task 5; CI run record appended after first green run)

Committed preset `export_presets.cfg` → **"Android Debug"**: template-APK path
(`gradle_build/use_gradle_build=false`, `gradle_build/export_format=0` = APK), `arm64-v8a` only,
ETC2/ASTC via project setting `textures/vram_compression/import_etc2_astc=true` (already on),
`package/unique_name="com.coastal.racer"`, name "Coastal Racer", `version/code=1`, `version/name="0.3.0"`,
`package/signed=true`, `screen/orientation=0` (preserved), export path `_builds/coastal_racer_phase1_debug.apk`.
**All `keystore/*` fields are EMPTY in git.** At export time the debug keystore is supplied only via
`GODOT_ANDROID_KEYSTORE_DEBUG_PATH` / `_USER` / `_PASSWORD` env vars pointing at an **ephemeral debug-only
keystore generated outside the repo** (local scratch / CI runner temp, random in-process password, never
printed, committed, or uploaded). No release signing anywhere (approved item J).

Actual template SDK/tool versions (recorded, not guessed): template `config.gradle` →
compileSdk **36**, minSdk **24**, targetSdk **36**; AGP **8.13.2**; Gradle wrapper **8.14.5**.
Gradle-build path is **not enabled in this preset yet** (explicit deferral, not silent): the template's
`org.gradle.jvmargs=-Xmx4536m` exceeds the 1.9 GiB sandbox, and the template-APK path already satisfies the
Phase-1 acceptance (debug-signed APK + badging + `apksigner`). Enabling Gradle is a follow-up preset change.

**Local verification (2026-12-18, sandbox; incremental import over the Phase-0 cached `.godot/` restored
locally from the verified backup bundle — clean-import evidence remains the CI run `50263876763`):**
import exit 0 (13 local ERROR lines incl. the sandbox `~/.config` file quirk + known missing
`dead_tree_trunk.bin`); export exit **0** (`Signing debug APK… Signed`, `[ DONE ] export`).
APK `_builds/coastal_racer_phase1_debug.apk`: **142,823,123 bytes**, SHA256
`b04dd080a3fbb99a76bb8b3fdbefd35dc219d8634ae84245a0ec57d0fec6a572`.
`aapt2 dump badging`: `package: name='com.coastal.racer' versionCode='1' versionName='0.3.0'`
compileSdkVersion='36', minSdkVersion='24', targetSdkVersion='36', `native-code: 'arm64-v8a'` (only ABI;
`lib/arm64-v8a/` present, no armeabi/x86 libs). `apksigner verify --print-certs` → **exit 0**, Signer #1
DN `CN=Coastal Racer Debug`, cert SHA-256 `0b663cc12f775052f7feb16f9e5584f7b89ef2b5f21e5cd34ff2a9c8836c9f8f`
(ephemeral local cert — the CI cert will differ). One cosmetic `aapt2` warn: missing
`mipmap/themed_icon` resource reference in the template (noted, non-fatal).
CI debug-export job (same Task-5 workflow): first green run **50267277978**
https://github.com/lya171280-cmd/coastal-racer/actions/runs/50267277978 (2026-12-18T09:33:15Z→09:34:31Z;
android job 73 s, import job 62 s, both **success**; image ubuntu24 `20261129.29.1`; Godot
`4.8.stable.official.6b1d9928d`; Temurin 17.0.21.1+2). Two diagnosed failures preceded it:
`50266749552` (sdkmanager `--licenses` SIGPIPE under `pipefail` → fixed `10c8139…`) and
`50267063339` (keytool `:env` KP not exported → fixed `5f81f17…`). CI APK: **142,823,123 bytes**,
SHA256 `7bbf632c8045e88d660f49cc89cb2dd24c48c943513b4315b6eaa499775de4c3` (differs from local only by
the ephemeral cert/timestamps); badging identical (package/minSdk 24/target 36/compile 36/arm64-v8a);
`apksigner` PASS, cert SHA-256 `5454973c17824e213dab30b95e060022d538a5f4ca056a2f1c989ab9ea998399`.
Artifact `debug-apk-5f81f170…` id **17211594725** (142,003,212 B zip, 14-day retention), containing the
APK + verification-report/badging/apksigner/export/import logs. Cache: downloads cache-hit demonstrated
(download step skipped on later runs; ~1.35 GB cache).

## 7. Evidence status roll-up

- **VERIFIED:** Godot binary; templates installed + located; Temurin JDK 17.0.21.1+2; cmdline-tools 12.0;
  platform-36 rev2; build-tools 36.1.0; platform-tools 37.0.3; Blender 4.5.9 background/`bpy`/`ldd`;
  template wrapper Gradle 8.14.5 reached; template-APK smoke badging (arm64-v8a, compile/target SDK 36);
  real-preset debug-signed APK local verification 2026-12-18 (§6) incl. minSdk 24 from the APK itself +
  template config.gradle (compile/target 36, AGP 8.13.2, wrapper 8.14.5).
- **HISTORICAL:** Blender GLB round-trip triangle match (prior audit session); prior headless/llvmpipe smoke renders.
- **PENDING:** ffmpeg (unpinned, absent in sandbox); Gradle-path preset enablement + first Gradle build
  (versions recorded in §6; template path used meanwhile); per-asset Blender round-trip records;
  workstation confirmation detail (Phase-2 gate). CI debug-export + cache-hit demonstrated (run 50267277978, §6).
