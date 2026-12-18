# 🏭 PHASE 0 GITHUB ACTIONS READINESS AUDIT — can standard public runners build Coastal Racer APKs for free? (2026-12-18)

| | |
|---|---|
| **Type** | Read-only/planning audit. **No workflow file created, no Actions run triggered, nothing installed or downloaded, no settings changed. Phase 1 NOT started.** Sources: `PHASE0_FINAL_EXECUTION_PLAN.md`, `BUILD_ENVIRONMENT_STRATEGY.md` (as corrected), `PHASE0_TOOLCHAIN_REPORT.md`, `PHASE0_TOOLCHAIN_VERSIONS.txt`, `PHASE0_TOOLCHAIN_BLOCKERS.md`, `GITHUB_SAVE_POLICY.md`, plus official GitHub documentation fetched for this audit (links in §7). Sandbox evidence is quoted from the executed toolchain provisioning (base `4e18f32…`). |
| **Question** | Can GitHub Actions **standard** runners on this **public** repository reliably (a) import/validate the project headlessly, (b) run a Godot-managed Gradle Android build, and (c) export a debug ARM64 APK — for **free**, within runner limits? |
| **Overall verdict** | **PARTIAL — design PASS, proof pending first run.** Capacity, cost, and security analysis all pass with wide margins; the remaining evidence gap is exactly one thing: no CI run has executed yet, so the Gradle first-build time on a runner is an evidence-bounded estimate, not a guarantee (§4). No BLOCKED items. Implementing the workflow is a Phase-1 action; this audit creates nothing. |

---

## 1. Runner facts (official docs, fetched this audit)

**Standard public ubuntu-24.04 runner** (`runs-on: ubuntu-24.04`): **4 CPU / 16 GB RAM / 14 GB SSD**, x64, fresh VM per job. Official statement: *"Use of the standard GitHub-hosted runners is free and unlimited on public repositories."* (Private repos get a smaller 2 CPU / 8 GB variant and metered minutes — irrelevant here while the repo stays public; visibility is **not** being changed, decision G.) Larger runners are billed even on public repos and are **prohibited** by `BUILD_ENVIRONMENT_STRATEGY.md`. Free-plan concurrency ceiling is 20 simultaneous jobs — our planned ≤4 jobs are far below it.

**Job/run limits:** job execution ceiling 360 min on GitHub-hosted runners (default `timeout-minutes` also 360 — we will set far tighter per-job values); workflow run ceiling 35 days. Nothing in this pipeline approaches either.

**Artifacts:** retention is configurable per artifact (`retention-days`, 1–90 days on public repos; repo default 90). Artifact+Packages storage has a plan allowance (Free: 500 MB included, shared) with overage billing beyond it — so artifacts must be *small and short-lived by design* (§2 budget: 14-day retention), not a permanent APK archive. The milestone APKs that matter live in the §11 bundle/Drive mirror, never only as CI artifacts.

**Cache:** default **10 GB per repository**, entries not accessed for >7 days evicted, LRU eviction beyond the cap; exceeding 10 GB is possible only as a paid increase — **not used**. Our cache budget (§2) targets ≤4 GB.

**Preinstalled image (ubuntu-24.04):** the image ships an Android SDK location (`ANDROID_HOME`, `/usr/local/lib/android/sdk`) with cmdline-tools **12.0** and multiple JDKs available, but (a) `cmdline-tools/latest/bin` is not necessarily on `PATH`, and (b) exact preinstalled platform/build-tools versions **drift with image updates**. Conclusion: don't trust image versions — resolve `ANDROID_HOME`, prepend sdkmanager to `PATH`, and **pin-install the exact packages in-job** (`platforms;android-36`, `build-tools;36.1.0`, `platform-tools`) every run or via cache. Image version is recorded from the job environment each run for reproducibility.

## 2. Resource calculations (does everything fit?)

Measured anchors from the executed sandbox provisioning (same toolchain versions): Godot zip 64 MB; templates .tpz 1.3 GB (android_debug.apk 116 MB); Temurin 17 tarball 185 MB; SDK additions (platform-36 + build-tools 36.1.0 + platform-tools) ≈ +0.6 GB on disk; Gradle cold resolution grew `~/.gradle` by ≈0.6 GB in 25 min *without finishing*; smoke APK 27 MB (empty project — the real game APK budget is ≤150 MB per roadmap Phase 7).

| Budget item (per job VM, 14 GB SSD) | Estimate | Notes |
|---|---|---|
| Checkout (repo incl. `.git`; grows by island 60.7 MB bin after recovery) | 0.4–0.8 GB | Later phases add content; revisit if repo >2 GB |
| Godot binary (extracted) | ~0.13 GB | Cached (§3) |
| Export templates (full install) | ~1.4 GB extracted | Could trim to Android files only — *only* as a Phase-1 experiment with a proving export; default = full install |
| JDK 17 (setup-java) | ~0.3 GB | Pinned Temurin via `actions/setup-java` (exact version recorded in job summary) |
| Android SDK pinned packages | ~0.6 GB | On top of image SDK; installed in-job each run (or cached, §3) |
| Gradle user home (wrapper dist 8.14.5 + caches/deps) | 0.6–1.5 GB cold | Cached after first run (§3) |
| Build intermediates + outputs | 0.5–1.5 GB | `android/build/` + `.godot/` import cache |
| **Total worst case** | **≈4–6.5 GB of 14 GB** | ✅ Headroom ≥2× even before trimming; cache restores don't add beyond these dirs |

**RAM budget (16 GB vs sandbox 1.9 GB — an 8.4× increase):** Godot import peak is the known unknown (coast_rocks OOM-killed at 1.9 GiB in-sandbox); even a 4–6 GB import peak fits comfortably. Gradle: run with daemon on, workers = 4, org.gradle.jvmargs ≈ `-Xmx4g` (vs `-Xmx768m` + daemon-off in the sandbox attempt) — total job footprint stays ≪16 GB. **CPU:** 4 cores vs 2 in-sandbox, and unlike the shared sandbox these are dedicated runner VMs.

**Fit verdict: Android SDK + Godot + JDK 17 + Gradle fit safely on the standard public runner, with ≥2× disk headroom and ~8× RAM headroom over the proven-failing sandbox configuration.**

## 3. Proposed pipeline design (Phase-1 implementation; NOT created here)

Single workflow (`.github/workflows/ci.yml`, added by its own Phase-1 commit — pinned first-party action SHAs only: `actions/checkout`, `actions/setup-java`, `actions/cache`, `actions/upload-artifact`). Triggers: push to **`'phase*/**'`** branches + PRs targeting `main` (corrected glob, `ROADMAP_CHANGELOG.md`); path filters skip heavy jobs on docs-only changes; `concurrency: cancel-in-progress` per ref; `permissions: contents: read` (least privilege); explicit `timeout-minutes` per job. No `pull_request_target`, no secrets, no releases, no commits from CI.

| Job | Runner | Steps (pinned, SHA256-verified where manual) | Gate | Artifacts |
|---|---|---|---|---|
| `import-and-run` | ubuntu-24.04 | checkout → restore Godot+templates cache → `xvfb-run godot --headless --import` → headless title+race run (timeboxed) → **ERROR-grep gate** (Godot often exits 0 despite ERRORs — fail on any `ERROR:` line outside a reviewed allowlist) | Import exit 0 **and** 0 ERROR lines **and** output artifacts exist | Logs (always-upload, 14 d) |
| `tests` | ubuntu-24.04 | checkout → Godot (cached) → framework CLI headless (gdUnit4 default per matrix) | Exit 0 + report file present | Test report (14 d) |
| `android-debug-export` | ubuntu-24.04 | checkout → setup-java Temurin 17 → resolve `ANDROID_HOME` + PATH-fix sdkmanager → pin-install SDK packages → restore Gradle cache → restore Godot+templates cache → **generate ephemeral debug keystore in-job** (throwaway; never uploaded/committed) → `godot --headless --export-debug` → `apksigner verify` + `aapt2 dump badging` | Export exit 0 **and** `apksigner verify` PASS **and** badging shows `arm64-v8a` + `com.coastal.racer` | `coastal_racer_<branch>_<short-sha>-debug.apk` + signing/badging logs (14 d) |
| `blender-batch` | ubuntu-24.04 (**separate job**) | path-filtered to Blender scripts/asset inputs (or manual dispatch) → restore Blender cache (SHA256-verified tarball **dcdc3eca…** per `PHASE0_TOOLCHAIN_VERSIONS.txt`) → `blender --background --python …` batch inspect/optimise/export | Script exit 0 + report emitted | GLBs + inspection reports (14 d) |

**Blender as a separate job — yes.** Different toolchain/download, independent cache key, failure isolation, parallel wall-clock, and only runs when its inputs change. The sandbox proved Blender 4.5.9 runs with 0 unresolved libraries on Debian; the ubuntu image is expected similar, but the first CI run must confirm `ldd` cleanliness (fallback: apt-install the missing runtime libs in-job — a documented Phase-1 first-run check, not a design blocker).

**Download integrity (SHA256):** manual downloads (Godot zip `df6cc1aa…`, templates .tpz `b8469c09…`, Blender tarball `dcdc3eca…`) are verified with `sha256sum -c` against `PHASE0_TOOLCHAIN_VERSIONS.txt` values before use; JDK comes via `actions/setup-java` (records exact version); SDK packages via sdkmanager from Google's repository (package checksums enforced by sdkmanager). Any mismatch fails the job closed.

**Cache strategy (≤4 GB target of the 10 GB cap):** (1) Godot binary + templates — key includes Godot version + tpz SHA256; (2) Gradle user home (`~/.gradle/wrapper` + `caches`) — key includes template version + wrapper-properties hash + build-file hashes, `restore-keys` prefix fallback; (3) Android SDK additions — initially *not* cached (sdkmanager install is ~1–2 min); cache only if first-run timings demand it. The `.godot/` import cache is **never** restored in the import job (a clean import is the evidence). Caches save only on job success (action default post-job behavior).

**Failure handling & logs:** every job uploads logs with `if: always()`; a **versions block** is printed to the job summary each run (runner image version, `godot --version`, template `version.txt`, `java -version`, `sdkmanager --list_installed`, cache-hit/miss) — reproducibility evidence by construction. Per-job `timeout-minutes`: import 20, tests 15, export 45 (first-build allowance; tighten after measurement), blender 20. Failures are red builds with full logs — never retried-with-masking, never auto-merged anywhere.

## 4. The sandbox Gradle timeout — cause analysis & CI outlook

**What happened (evidence):** in-sandbox (`PHASE0_TOOLCHAIN_REPORT.md` §3): validation passed, templates located/unpacked, `Starting gradle build...` reached, then the self-imposed 1500 s timeout expired during first-time dependency resolution; available RAM had fallen to ~620 MB. The same machine completed the template-APK path in ~18 s.

**Likely causes, ranked:**
1. **Cold-cache download volume** — first build must fetch the Gradle 8.14.5 distribution plus AGP/AndroidX/Kotlin-stdlib artifacts (hundreds of MB). This dominates wall-clock when cold; the sandbox run died *during* resolution, never reaching compile/dex.
2. **CPU-starved, shared 2 vCPU** sandbox vs dedicated 4-core runner VMs.
3. **Heap-starved Gradle** — my sandbox settings (`-Xmx768m`, daemon off) in 1.9 GiB total RAM forced GC thrash and repurchased JVM/daemon startup; a 16 GB runner can sustain `-Xmx4g` + 4 workers + daemon.
4. Sandbox network throughput variance (unmeasured; downloads elsewhere in provisioning were fast, so this is a secondary factor).

**Can standard runners overcome the 1.9 GiB limitation?** On RAM/CPU: **yes by construction** (16 GB vs 1.9 GB; 4 dedicated cores vs 2 shared; proper heap/worker settings). On cold-download time: runners have fast networking and the download is a fixed cost paid **once**, then cached — the structural fix the sandbox couldn't apply across its disposable-caches model.

**First-build time estimate (planning-grade, NOT a guarantee):** cold Gradle resolution + template build on ubuntu-24.04 is estimated **~5–15 min** (download-bound), warm-cache reruns **~2–5 min**, with the export job timeout set to 45 min for first runs. Basis: download volumes above, 4-core execution, and the small size of Godot's Android template project. **No success is guaranteed without an actual run** — the first CI execution in Phase 1 is the proof, and its measured timing replaces this estimate in `docs/TOOLCHAIN.md`.

## 5. Security (binding constraints, all satisfied by the §3 design)

- **No secrets in GitHub:** no repository secrets are created or needed; jobs run with `permissions: contents: read`; the ephemeral `GITHUB_TOKEN` is used for nothing but checkout.
- **No release keystore anywhere near GitHub:** debug signing uses a throwaway keystore generated inside the job (publicly-known debug alias/password pattern, discarded with the VM, never uploaded as an artifact, never committed). Release signing remains **user-local only** at Phase 7/8 (decision J; policy §13) — the workflow contains no release-signing path at all.
- **No paid anything:** standard public runners only; cache stays under the free 10 GB cap (no increase purchase); artifact retention 14 days keeps storage inside allowances; no payment method involved or required for standard public-repo usage.
- **Supply-chain hygiene:** first-party actions only, pinned to full SHAs at creation; all manual downloads SHA256-verified; public-repo logs/artifacts are public by nature — no credential material, tokens, or private paths are ever printed (job outputs limited to versions/logs/APK).
- **Abuse guardrails:** path filters + concurrency cancellation + tight timeouts prevent runaway or looping runs; a misconfigured trigger fails safe (red build), never silently spends.

## 6. Verdicts & exact prerequisites before Phase 1

| Area | Verdict |
|---|---|
| Runner capacity (4 CPU / 16 GB / 14 GB vs measured needs) | ✅ **PASS** |
| Cost (publicrepo standard runners free + unlimited; storage guardrails designed-in) | ✅ **PASS** |
| Pipeline design (jobs, pinning, SHA256, caches, gates, logs) | ✅ **PASS** — ready to implement verbatim in Phase 1 |
| Gradle first-build evidence | ⚠️ **PARTIAL** — sandbox timeout explained and structurally addressed; CI timing unproven until first run (est. 5–15 min cold, not guaranteed) |
| Security design | ✅ **PASS** |
| **Overall** | **PARTIAL** (design PASS; first green CI run is the remaining proof) — **no BLOCKED items** |

**Exact prerequisites before Phase 1 executes this:**
1. User approval: decisions **B/C/D** outstanding items + explicit **"start Phase 1"** (per `APPROVAL_REQUIRED.md` flow; this audit changes none of them).
2. Re-confirm at implementation time: repo still **public** (cost basis) and the runner/billing facts in §1 still hold (docs drift check — 5 minutes, recorded in the Phase-1 report).
3. Create `.github/workflows/ci.yml` on `phase1/baseline` in its own reviewed commit: `ubuntu-24.04` pin, `'phase*/**'` + PR→`main` triggers, `contents: read`, per-job timeouts, first-party actions SHA-pinned, caches/logs/artifacts exactly per §3. **No GitHub secrets configured.**
4. First-run acceptance (the proof that converts PARTIAL → PASS): import job green with 0 ERRORs on clean checkout; export job completes debug APK ≤45 min with `apksigner verify` PASS and arm64 badging; second run demonstrates cache hit + timing; versions block present in job summaries. Record actuals (image version, resolved Gradle/AGP versions, timings, Blender `ldd` result) in `docs/TOOLCHAIN.md`.
5. Artifact retention set to 14 days in-workflow; cache size left at the free 10 GB default (no paid increase).

## 7. Official documentation (accessed 2026-12-18)
- GitHub-hosted runners reference (public specs 4 CPU/16 GB/14 GB + free/unlimited statement): https://docs.github.com/en/actions/reference/runners/github-hosted-runners
- Actions billing (standard runners free in public repos; storage allowances): https://docs.github.com/en/billing/concepts/product-billing/github-actions
- Dependency caching reference (10 GB cap, 7-day eviction): https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching
- Actions settings/retention (default 90 days; public-repo artifact retention 1–90 days): https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-github-actions-settings-for-a-repository
- Actions limits (job/run ceilings): https://docs.github.com/en/actions/reference/limits
- Runner images (ubuntu-24.04 preinstalled software incl. Android SDK/cmdline-tools): https://github.com/actions/runner-images

*End of audit. Read-only: no workflow exists, no run was triggered, nothing was installed or downloaded, and Phase 1 remains NOT STARTED.*
