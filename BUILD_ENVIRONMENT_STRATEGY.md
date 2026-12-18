# 🏭 BUILD ENVIRONMENT STRATEGY — Coastal Racer (2026-12-18, Phase 0 plan)

**Planning document only. No workflow was created, no CI was triggered, no paid service was used, no account was created or changed.** This strategy decides *where* Godot 4.8 development, Blender processing, Android ARM64 export, large imports, automated tests, and artifact storage will run during Phases 1–8. It implements `TECHNICAL_READINESS_AUDIT.md` §6/§8 (pre-flight #1/#7) and `GITHUB_SAVE_POLICY.md` §§11/13/14. Repository visibility is **unchanged** (decision G preserved); nothing here requires changing it.

## 1. Options compared (specs verified 2026-12-18 against GitHub official docs)

| Environment | CPU / RAM / disk | GPU | Godot 4.8 + Blender + Android export | Cost / limits | Verdict |
|---|---|---|---|---|---|
| **Arena sandbox (this environment)** | 2 vCPU / **1.9 GiB RAM** / 20 GB, **no swap** | None (llvmpipe CPU rendering only) | Nothing installed right now (verified in tech audit). When reprovisioned in scratch: headless import/run, parse checks, plugin smoke tests, unsigned APK export **proven**; clean import of large models **OOM-killed (exit 137)** | Free per session; scratch installs are disposable and must be re-provisioned + re-verified each time | **Light duties only** (docs/code/git, smoke tests). Never the import/render/perf authority |
| **GitHub Actions — standard runners on this PUBLIC repo** | Label `ubuntu-24.04`: **4 CPU / 16 GiB RAM / 14 GB SSD**, x64, fresh VM per job | None (CPU render; Xvfb for editor steps) | Fully capable by setup steps: pinned Godot 4.8 + templates, Temurin JDK 17 (`actions/setup-java`), Android cmdline-tools → `platforms;android-36` + `build-tools;36.1.0` + `platform-tools`, pinned Blender tarball for batch work | **Free and unlimited standard-runner minutes on public repositories** (official billing docs). Larger runners are billed even on public repos → **prohibited by this strategy**. Artifact/cache storage has plan allowances (Free: 500 MB artifacts shared with Packages, 10 GB cache/repo) → keep retention short (§4) | **PRIMARY** for verification builds (see §3) |
| GitHub Actions — larger runners | Up to 96 vCPU / GPU sizes | Optional GPU | Capable | Team/Enterprise plans, billed per minute, payment method required | **Rejected** — paid; violates Phase-0 constraints |
| **User's local workstation** (decision K — to be confirmed) | Assumed ≥16 GiB RAM + real GPU (roadmap assumption, not yet confirmed) | Yes | Native GUI editor, Blender GUI, signed exports, device-adjacent work | User's hardware; no metered cost | **Required complement**: GUI retests, interactive authoring, release signing, final evidence |
| Connected apps (Drive, Dropbox, Figma, Sheets, Linear, Notion, Supabase) | — | — | No build compute of any kind | — | Drive = backup mirror only (existing practice). Others: no build role |

Sources (accessed 2026-12-18): GitHub-hosted runners reference (public-repo standard specs 4 CPU/16 GB/14 GB for `ubuntu-latest`/`ubuntu-24.04`; private repos get 2 CPU/8 GB; larger runners billed) — https://docs.github.com/en/actions/reference/runners/github-hosted-runners · Actions billing (standard runners free in public repositories; included-amount/storage rules) — https://docs.github.com/en/billing/concepts/product-billing/github-actions

**Why pin `ubuntu-24.04`, never `ubuntu-latest`:** `-latest` floats (GitHub is moving it 24.04 → 26.04 during Oct–Nov 2026, so identical workflows can change OS mid-flight), and `ubuntu-22.04` is deprecated (unsupported from Apr 2027). `ubuntu-24.04` is the reproducible pin; the runner *image* version is recorded in every job summary.

## 2. DECISION

- **PRIMARY WORKFLOW — GitHub Actions standard runners (`ubuntu-24.04`) on the public `coastal-racer` repo** for: clean-import verification, GDScript/test-suite runs, plugin smoke tests, Blender **batch** processing (headless `--background`), and **debug-signed ARM64 APK export + verification**, with logs/APKs as short-retention artifacts. Rationale: 16 GiB RAM removes the sandbox OOM ceiling (≈8× the Arena sandbox), minutes are genuinely free on a public repo, jobs are reproducible from pinned versions, and every result is logged evidence.
- **FALLBACK WORKFLOW — user local workstation + Arena sandbox:** identical pinned toolchain recipe (`docs/TOOLCHAIN.md`, created in Phase 1) run locally for GUI/interactive work and signing; Arena for docs/code/light headless checks. If Actions is ever unavailable, quota-limited, or its free terms change, the *same commands* run locally — portability is by design (CI steps mirror local commands 1:1), so no workflow knowledge is lost.
- **Never:** larger/paid runners, macOS runners (10× minute cost, unnecessary), self-hosted runners on personal infrastructure (not provisioned; also unnecessary), or any account/plan change.

## 3. Primary workflow design (to be created in Phase 1 under approval — NOT created now)

One workflow file (`.github/workflows/ci.yml`, added by its own reviewed commit in Phase 1), standard `ubuntu-24.04` only, first-party actions only (`actions/checkout`, `actions/setup-java`, `actions/cache`, `actions/upload-artifact`), each pinned. Triggers: push to branches matching `'phase*/**'` (every planned `phaseN/<slug>` branch, e.g. `phase1/baseline`) + PRs targeting `main` — **corrected 2026-12-18**: in GitHub filter patterns `*` matches any characters *except* `/`, so the originally proposed `phase*` would never have matched our slash-based phase branches; `phase*/**` does (verified against all eight planned branch names; see `ROADMAP_CHANGELOG.md`, "Phase 0 correction"); path filters (skip doc-only pushes for heavy jobs; docs jobs never run export). `concurrency: cancel-in-progress` per branch. Explicit `timeout-minutes` per job (import ≤20, tests ≤15, export ≤30).

| Job | Steps (sketch) | Pass gate | Artifacts (retention 7–14 d) |
|---|---|---|---|
| `import-and-run` | checkout → cache Godot 4.8 binary+templates (key = version+SHA256) → `xvfb-run godot --headless --import` → headless title+race run → fail on any `ERROR:` line (allowlist only via reviewed config) | Import exit 0 **and** 0 ERROR lines **and** no missing-resource errors | Import/run logs |
| `tests` | checkout → Godot 4.8 → run chosen framework headless (gdUnit4 default per roadmap; see test matrix) | Exit 0, ≥5 smoke tests pass (Phase 1), report file produced | Test report XML/log |
| `android-debug-export` | checkout → `setup-java` Temurin 17 → sdkmanager pin `platforms;android-36`, `build-tools;36.1.0`, `platform-tools` → Godot+templates → **ephemeral debug keystore generated in-runner** (throwaway, never uploaded/committed) → `godot --headless --export-debug "Android Debug"` → `apksigner verify` + `aapt2 dump badging` | Export exit 0, `apksigner verify` PASS (debug cert), badging shows `arm64-v8a`, package `com.coastal.racer` | `coastal_racer_<branch>_<short-sha>.apk` + badging/signature logs |
| `blender-batch` (Phase 2+) | checkout → download pinned Blender tarball (version + SHA256 verified in-job) → `blender --background --python <batch script>` inspect/optimise/export | Script exit 0, tri/material report emitted, GLB reopens headless in Godot import job | Processed GLBs + inspection reports |

Notes: (a) CI performs **no commits/pushes** — it verifies and emits artifacts; all repo writes go through the normal checkpoint flow. (b) The tracked `.godot/` cache is *not* restored from cache in the import job (a clean import is the evidence being tested); cache use for the Godot binary/templates/SDK only. (c) Blender **GUI** work (sculpting, manual polish) is local-only; CI does deterministic batch processing of already-authored assets.

## 4. Cost & safety guardrails (binding)

1. Standard runners only, public repo only — if the repo ever becomes private, this workflow's cost basis changes (private Free = 2,000 included minutes/mo, then billed): **re-verify cost before running CI after any visibility change** (visibility changes themselves require explicit user permission and none is planned).
2. No payment method is added; no spending limit is raised; larger runners are never selected.
3. Job timeouts + concurrency cancellation + path filters prevent runaway queues.
4. Artifact hygiene: retention 7–14 days, APKs/logs only, no `.godot/` dumps; artifact storage stays far under the plan allowance (a ~50–150 MB debug APK per run is the largest item).
5. **Secrets: none in CI.** Debug signing uses an ephemeral in-runner keystore. Release signing keys/passwords never enter GitHub, CI, git, or chat (policy §13; decision J) — release builds happen locally by the user in Phase 7/8.
6. Logs/artifacts on a public repo are public → no credentials, tokens, or private paths in job output (redact machine paths in evidence excerpts, as in prior audits).

## 5. Revisit triggers

Re-run this comparison before Phase 1 workflow creation and whenever: GitHub changes public-repo runner terms/specs; the repo's visibility changes; runner image drift breaks a pinned step (recorded image version makes this diagnosable); or the local workstation (decision K) turns out stronger/different than assumed. Until then: **GitHub Actions standard `ubuntu-24.04` (primary) + local workstation/Arena (fallback)** is the strongest genuinely-free workflow available for this project.
