# 🛟 ASSET RECOVERY CHECKLIST — exact ordered execution (Phase 1, after approval)

**Checklist only — nothing in this document has been downloaded, copied, restored, or replaced.** Execute only after explicit Phase-1 approval (see `PHASE0_FINAL_EXECUTION_PLAN.md` §7), on branch `phase1/baseline`, with separate descriptive commits + push + remote verification per `GITHUB_SAVE_POLICY.md`, and a ledger entry per file (`docs/ASSET_LEDGER.md`, created in Phase 1) **before** any file is considered adopted. Evidence base: `ASSET_PROVENANCE_FINAL.md` + `ASSET_LICENSE_AUDIT.md` (final audit, 2026-12-18). Official licence for every Poly Haven item: **CC0** — https://polyhaven.com/license (commercial use, redistribution in GitHub + APK, no attribution required) **[PROVEN]**.

## Master table (10 files)

| # | Coastal destination | Source (exact) | Licence | Expected hash | Verification method | Verdict |
|---|---|---|---|---|---|---|
| 1 | `assets/vegetation/boulder_01.bin` | Own history @`3171917` (also @`913dd19`); deleted in `3f5c819`. Official: Poly Haven `boulder_01` 1k glTF — https://polyhaven.com/a/boulder_01 | CC0 (PH) | Git blob SHA-1 `b7e374c653f5a87c36570a75f854f62e077974e4`, 2,938,808 B | `git ls-tree` blob after restore == expected; size == `boulder_01.gltf` declared byteLength | CLEARED |
| 2 | `assets/vegetation/coast_rocks_01.bin` | Own history @`3171917`/`913dd19`; deleted `3f5c819`. Official: PH `coast_rocks_01` — https://polyhaven.com/a/coast_rocks_01 | CC0 (PH) | Blob `533ec82c2b3077cd7900d5fa7e57057cbe4a7264`, 19,320,352 B | Blob equality + size == glTF byteLength | CLEARED |
| 3 | `assets/vegetation/island_tree_01.bin` | Own history @`3171917`; deleted `3f5c819`. Official: PH `island_tree_01` 1k — https://polyhaven.com/a/island_tree_01 | CC0 (PH) | Blob `4b893cbe21dc07589346b285bcf80347d9901dc0`, 60,709,812 B | Blob equality + size == glTF byteLength (8,576 B JSON) | CLEARED |
| 4 | `assets/vegetation/dead_tree_trunk.bin` | Own history @`3171917`; deleted `3f5c819`. Official: PH `dead_tree_trunk` — https://polyhaven.com/a/dead_tree_trunk | CC0 (PH) | Blob `e58cc7e3acf9f71b72c108e29025124e494cd226`, 2,293,788 B | Blob equality + size == glTF byteLength | CLEARED |
| 5 | `assets/vegetation/textures/dead_tree_trunk_diff_1k.jpg` | Official PH `dead_tree_trunk` **glTF 1k** package — https://polyhaven.com/a/dead_tree_trunk (files endpoint → `gltf.1k`) | CC0 (PH) | MD5 `fe92c64532d4684d3239f6edc7733192`, 713,480 B | `md5sum` == PH MD5 **and** hash-gate (#8) | CONDITIONAL → CLEARED on gate pass |
| 6 | `assets/vegetation/textures/dead_tree_trunk_nor_gl_1k.jpg` | Same official 1k package | CC0 (PH) | MD5 `28992c1123371ae1899e49360953c846`, 1,053,075 B | Same gate | CONDITIONAL → CLEARED |
| 7 | `assets/vegetation/textures/dead_tree_trunk_arm_1k.jpg` | Same official 1k package | CC0 (PH) | MD5 `548a72849ce709a9f38fa06776732a07`, 724,384 B | Same gate | CONDITIONAL → CLEARED |
| 8 | *(gate, not a file)* `dead_tree_trunk.bin` from PH package | Official PH 1k package companion | CC0 (PH) | `git hash-object` must == `e58cc7e3acf9f71b72c108e29025124e494cd226` | Hash-gate in Step 3 | — |
| 9 | `assets/sky/sky.hdr` *(labelled REPLACEMENT — original never existed in Git)* | Official PH HDRI `kloofendal_48d_partly_cloudy_puresky` **1k** — https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky (corroborated copy: mountain-kingdom blob `cb2eb465…`, same size) | CC0 (PH) | MD5 `c69498687e876bf68d2a8b8a62234eb9`, 1,435,119 B (2k alt MD5 `2eba3a4d…`, 4k alt `816340c9…` 20,674,857 B) | `md5sum` + size; Godot loads as sky (no missing-resource error) | CLEARED (replacement) |
| 10 | `assets/textures/sand_color.jpg` + `assets/textures/sand_normal.jpg` *(labelled REPLACEMENTS — originals never existed in Git)* | Official PH texture `aerial_sand` **2k** — https://polyhaven.com/a/aerial_sand (corroborated copies: toolkit @`e0c7397` `UNIVERSAL_GAME_ASSETS/textures_2k/aerial_sand/{Diffuse,nor_gl}.jpg`, blobs `110cae9a…`/`46f57562…`, sizes identical 5/5) | CC0 (PH official page controls; toolkit folder holds no PH licence file) | Diffuse MD5 `5071857be3645fec2f85b49e4112199f`, 1,790,070 B · nor_gl MD5 `3e1b2d9ef1628fb5e0db05c69147cd06`, 2,679,057 B | `md5sum` + size; terrain material loads, no missing-resource errors | CLEARED (replacement) |

**Excluded permanently from this recovery:** every `FAB_ASSETS_VAULT` candidate — **BLOCKED** (manifest has no licence field; vault terms NOT FOR REDISTRIBUTION; no per-item proof exists). Also **not used**: mountain-kingdom's `island_tree_01.bin` variant (2,351,328 B, blob `bbe24435…`) — a different simplified edition, **not** coastal's 1k original.

## Ordered execution steps

**Step 0 — Preconditions.** Phase-1 approval given; branch `phase1/baseline` cut from verified `main`; `docs/ASSET_LEDGER.md` created with one row per file above (source URL/path/commit, licence evidence URL, expected hashes, verdict). Toolchain provisioned per `BUILD_ENVIRONMENT_STRATEGY.md` (git-only steps need no Godot; download step needs network).

**Step 1 — Route A, rocks (commit 1).** Restore exact originals from own history:
`git restore --source=3171917 -- assets/vegetation/boulder_01.bin assets/vegetation/coast_rocks_01.bin`
Verify: `git ls-tree HEAD -- <paths>` blob SHA-1s == table (#1/#2); `stat` sizes == 2,938,808 / 19,320,352 B (== glTF byteLengths). Ledger rows completed (CLEARED, CC0, PH URLs). Commit: `assets: restore exact boulder/coast .bin companions from history (Poly Haven CC0)` → push → remote-verify (policy §7).

**Step 2 — Route A, trees (commit 2).** Same restore for `island_tree_01.bin` + `dead_tree_trunk.bin` from `@3171917`; verify blobs/sizes per table (#3/#4). Note: the 60.7 MB island bin enters the repo — that is the **exact original** and history already contains its blob; Phase-4 Blender optimisation (LOD/`_final` GLB) is separate later work and never replaces the original in history. Commit separately → push → verify.

**Step 3 — Route B, dead-tree textures behind the hash gate (commit 3, only on gate pass).**
1. Download the official glTF **1k** package for `dead_tree_trunk` into scratch (never directly into the repo): resolve via `https://api.polyhaven.com/files/dead_tree_trunk` → `gltf.1k` download URL from https://polyhaven.com/a/dead_tree_trunk.
2. `md5sum` the three extracted JPGs → must equal table (#5–#7); record sizes.
3. **Gate:** `git hash-object <downloaded dead_tree_trunk.bin>` must equal `e58cc7e3acf9f71b72c108e29025124e494cd226` (the Route-A blob from Step 2).
   - **MATCH →** textures are same-source originals: copy the 3 JPGs (only) to `assets/vegetation/textures/dead_tree_trunk_{diff,nor_gl,arm}_1k.jpg` (names must match coastal glTF URIs exactly), discard the downloaded duplicate `.bin` from scratch (the history bin ships), ledger verdict → CLEARED, commit, push, verify.
   - **MISMATCH → STOP.** Ship the Route-A history bin; treat textures as labelled replacements only after a visual check and an explicit report to the user — never silently. Reassess before any commit.
4. No other files from the PH package enter the repo in this step (2k/4k editions are not used).

**Step 4 — Route C, sky replacement (commit 4).** Obtain PH kloofendal **1k** `.hdr` (official download preferred; mountain-kingdom copy blob `cb2eb465…` acceptable with identical MD5). Verify MD5 `c6949868…` + 1,435,119 B. Place at `assets/sky/sky.hdr` (create dir). Ledger: `REPLACEMENT (original never committed; provenance unresolved)`, PH CC0, source URL. Commit `assets: add labelled Poly Haven kloofendal 1k sky replacement (CC0)` → push → verify. (4k toolkit copy stays in toolkit @`e0c7397` as a Phase-4 option if budget allows — not adopted now.)

**Step 5 — Route C, sand replacements (commit 5).** Obtain `aerial_sand` 2k Diffuse+nor_gl (official PH download, or toolkit @`e0c7397` folder copies — cite commit `e0c7397`, **never toolkit HEAD** `428b8e2`, whose tree lost the folders). Verify MD5s/sizes per table (#10). Place as `assets/textures/sand_color.jpg` + `sand_normal.jpg`. Ledger: REPLACEMENT, PH CC0, source URL (+toolkit path/commit if that copy is used). Commit separately → push → verify. (AO/Rough/Displacement remain toolkit-side knowledge; only the pair enters project paths now. Any tint mismatch is fixed via terrain material settings, never by editing the source images.)

**Step 6 — Verification gate (no commit; evidence only).** On a disposable copy with the pinned toolchain (CI import job per strategy doc): clean import → headless title+race runs → **0 missing-resource/`load()` errors** for all 10 paths (sky/sand referenced in `scripts/race_builder.gd`; glTF buffers/images resolve) → Xvfb smoke screenshot. Record log excerpts as Phase-1 evidence. Any failure → fix forward in a new commit; never delete/replace a Step-1–5 file to make the error vanish.

## Standing rules for this recovery
- One logical commit per step above; push + remote-verify each (policy §§2–8) — never batch all 10 files into one opaque commit.
- Originals preserved: restores are exact-byte history recoveries (no history rewrite); downloaded originals' provenance is ledger-recorded; nothing from `FAB_ASSETS_VAULT` is touched (excluded until licensing is proven — currently BLOCKED).
- If any hash differs from the table: stop that step, report the exact mismatch, and do not improvise a substitute.
