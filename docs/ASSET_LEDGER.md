# 📒 ASSET LEDGER — provenance, licence & verification record (v1)

| | |
|---|---|
| **Created** | 2026-12-18, Phase 1 Task 6 (T1.6 asset recovery), on `phase1/baseline` |
| **Start commit** | `9294b7bd3fbcef429be98275673a135757b7826b` |
| **Base `main`** | `a17b3f47073ce9e177cbf82baa5b55273230eb7b` (unchanged by this task) |
| **Governing docs** | `ASSET_RECOVERY_CHECKLIST.md` (ordered steps) · `ASSET_PROVENANCE_FINAL.md` · `ASSET_LICENSE_AUDIT.md` · `GITHUB_SAVE_POLICY.md` |
| **Rule** | No file is adopted without its row below completed (source, licence, expected hash, actual verified hash/size, step commit). Hash/size mismatch ⇒ STOP that step, report exactly, never improvise a substitute. Originals are never overwritten/deleted. Downloaded files stay in scratch until every gate passes. |

## Licence baseline (all Poly Haven items)

Official Poly Haven licence page — **https://polyhaven.com/license**: all assets are **CC0**; commercial use, redistribution, inclusion in products sold, no attribution required. **[PROVEN]** in `ASSET_PROVENANCE_FINAL.md` / `ASSET_LICENSE_AUDIT.md` (page fetched during the final audit). Catalogue entries carry no per-asset licence field; the site-wide CC0 policy governs. Redistribution in this GitHub repository **and** in the Android APK is permitted for every item below.

## Entries (checklist #1–#10)

### #1 — `assets/vegetation/boulder_01.bin` · ORIGINAL (history restore) · Step 1
- **Source:** own Git history @ `3171917d8e5eb5f44dec914b57331aefc0189777` (also @ `913dd19…`), deleted in `3f5c819`. Official origin: Poly Haven model **boulder_01** (1k glTF edition) — https://polyhaven.com/a/boulder_01
- **Licence evidence:** PH CC0 — https://polyhaven.com/license
- **Expected hash:** git blob SHA-1 `b7e374c653f5a87c36570a75f854f62e077974e4` · **Expected size:** 2,938,808 B (= `boulder_01.gltf` declared buffer byteLength, re-verified 2026-12-18)
- **Verdict:** CLEARED
- **Actual verified:** RESTORED 2026-12-18 (Step 1): `git hash-object` = `b7e374c653f5a87c36570a75f854f62e077974e4` == expected; size 2,938,808 B == glTF byteLength. **VERIFIED original.**

### #2 — `assets/vegetation/coast_rocks_01.bin` · ORIGINAL (history restore) · Step 1
- **Source:** own Git history @ `3171917…` / `913dd19…`, deleted in `3f5c819`. Official origin: Poly Haven **coast_rocks_01** — https://polyhaven.com/a/coast_rocks_01
- **Licence evidence:** PH CC0 — https://polyhaven.com/license
- **Expected hash:** git blob SHA-1 `533ec82c2b3077cd7900d5fa7e57057cbe4a7264` · **Expected size:** 19,320,352 B (= glTF byteLength)
- **Verdict:** CLEARED
- **Actual verified:** RESTORED 2026-12-18 (Step 1): `git hash-object` = `533ec82c2b3077cd7900d5fa7e57057cbe4a7264` == expected; size 19,320,352 B == glTF byteLength. **VERIFIED original.**

### #3 — `assets/vegetation/island_tree_01.bin` · ORIGINAL (history restore) · Step 2
- **Source:** own Git history @ `3171917…`, deleted in `3f5c819`. Official origin: Poly Haven **island_tree_01** (1k glTF edition) — https://polyhaven.com/a/island_tree_01
- **Licence evidence:** PH CC0 — https://polyhaven.com/license
- **Expected hash:** git blob SHA-1 `4b893cbe21dc07589346b285bcf80347d9901dc0` · **Expected size:** 60,709,812 B (= glTF byteLength)
- **Verdict:** CLEARED (the exact 1k original; Phase-4 optimisation is separate later work)
- **Actual verified:** RESTORED 2026-12-18 (Step 2): `git hash-object` = `4b893cbe21dc07589346b285bcf80347d9901dc0` == expected; size 60,709,812 B == glTF byteLength. **VERIFIED original** (exact 1k edition; MK variant excluded).
- **Excluded look-alike:** mountain-kingdom's simplified `island_tree_01.bin` variant (2,351,328 B, blob `bbe24435…`) is a *different edition* and must **not** be used.

### #4 — `assets/vegetation/dead_tree_trunk.bin` · ORIGINAL (history restore) · Step 2
- **Source:** own Git history @ `3171917…`, deleted in `3f5c819`. Official origin: Poly Haven **dead_tree_trunk** — https://polyhaven.com/a/dead_tree_trunk
- **Licence evidence:** PH CC0 — https://polyhaven.com/license
- **Expected hash:** git blob SHA-1 `e58cc7e3acf9f71b72c108e29025124e494cd226` · **Expected size:** 2,293,788 B (= glTF byteLength)
- **Verdict:** CLEARED
- **Actual verified:** RESTORED 2026-12-18 (Step 2): `git hash-object` = `e58cc7e3acf9f71b72c108e29025124e494cd226` == expected; size 2,293,788 B == glTF byteLength. **VERIFIED original** — this blob is also the Step-3 hash-gate reference (#8).

### #5 — `assets/vegetation/textures/dead_tree_trunk_diff_1k.jpg` · ORIGINAL (gated download) · Step 3
- **Source:** official Poly Haven `dead_tree_trunk` **glTF 1k** files — https://polyhaven.com/a/dead_tree_trunk · files endpoint https://api.polyhaven.com/files/dead_tree_trunk → `gltf/1k` include texture `dead_tree_trunk_diff_1k.jpg` (https://dl.polyhaven.org/file/ph-assets/Models/jpg/1k/dead_tree_trunk/dead_tree_trunk_diff_1k.jpg)
- **Licence evidence:** PH CC0 — https://polyhaven.com/license
- **Expected MD5:** `fe92c64532d4684d3239f6edc7733192` · **Expected size:** 713,480 B
- **Verdict:** CLEARED (2026-12-18, Step 3 gate MATCH — see #8)
- **Actual verified:** DOWNLOADED 2026-12-18 (Step 3) from official PH 1k set into scratch; MD5 `fe92c64532d4684d3239f6edc7733192` + size 713,480 B verified; shipped only after #8 gate MATCH. **VERIFIED original.**

### #6 — `assets/vegetation/textures/dead_tree_trunk_nor_gl_1k.jpg` · ORIGINAL (gated download) · Step 3
- **Source:** same official 1k set — https://dl.polyhaven.org/file/ph-assets/Models/jpg/1k/dead_tree_trunk/dead_tree_trunk_nor_gl_1k.jpg
- **Licence evidence:** PH CC0 — https://polyhaven.com/license
- **Expected MD5:** `28992c1123371ae1899e49360953c846` · **Expected size:** 1,053,075 B
- **Verdict:** CLEARED (2026-12-18, Step 3 gate MATCH — see #8)
- **Actual verified:** DOWNLOADED 2026-12-18 (Step 3); MD5 `28992c1123371ae1899e49360953c846` + size 1,053,075 B verified; shipped after #8 gate MATCH. **VERIFIED original.**

### #7 — `assets/vegetation/textures/dead_tree_trunk_arm_1k.jpg` · ORIGINAL (gated download) · Step 3
- **Source:** same official 1k set — https://dl.polyhaven.org/file/ph-assets/Models/jpg/1k/dead_tree_trunk/dead_tree_trunk_arm_1k.jpg
- **Licence evidence:** PH CC0 — https://polyhaven.com/license
- **Expected MD5:** `548a72849ce709a9f38fa06776732a07` · **Expected size:** 724,384 B
- **Verdict:** CLEARED (2026-12-18, Step 3 gate MATCH — see #8)
- **Actual verified:** DOWNLOADED 2026-12-18 (Step 3); MD5 `548a72849ce709a9f38fa06776732a07` + size 724,384 B verified; shipped after #8 gate MATCH. **VERIFIED original.**

### #8 — GATE (not a shipped file): downloaded `dead_tree_trunk.bin` identity · Step 3
- **Source:** official PH 1k set companion — https://dl.polyhaven.org/file/ph-assets/Models/gltf/8k/dead_tree_trunk/dead_tree_trunk.bin (the `.bin` is shared across glTF editions; PH API lists MD5 `2a2b05e67a5c51fba5fc7591a7857957`, 2,293,788 B, identical for 1k/2k/4k/8k entries)
- **Gate:** `git hash-object <downloaded bin>` **must equal** `e58cc7e3acf9f71b72c108e29025124e494cd226` (the #4 Route-A blob). Corroboration: MD5 `2a2b05e67a5c51fba5fc7591a7857957`. Companion glTF JSON (1k) PH MD5 `7bbf9fc9fdf61b50ed0495a29c03ecab`, 2,812 B.
- **On MATCH:** #5–#7 are same-source originals — copy only the three JPGs into the repo; the downloaded duplicate `.bin` is discarded (the history bin from Step 2 ships).
- **On MISMATCH:** STOP Step 3 and report the exact mismatch. No textures ship; no substitute is improvised.
- **Actual verified:** GATE PASS 2026-12-18 (Step 3): downloaded bin MD5 `2a2b05e67a5c51fba5fc7591a7857957` (2,293,788 B) and `git hash-object` = `e58cc7e3acf9f71b72c108e29025124e494cd226` == #4 Route-A blob **EXACT MATCH**. Downloaded gltf (MD5 `7bbf9fc9…`, 2,812 B) buffers/images identical to coastal glTF. Duplicate downloaded bin discarded from scratch; history bin ships. **GATE CLEARED.**

### #9 — `assets/sky/sky.hdr` · ⚠️ LABELLED REPLACEMENT (original never existed in Git) · Step 4
- **Source:** official Poly Haven HDRI **kloofendal_48d_partly_cloudy_puresky**, **1k** `.hdr` — https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky · https://dl.polyhaven.org/file/ph-assets/HDRIs/hdr/1k/kloofendal_48d_partly_cloudy_puresky_1k.hdr (files endpoint: https://api.polyhaven.com/files/kloofendal_48d_partly_cloudy_puresky). Referenced by `scripts/race_builder.gd` (`res://assets/sky/sky.hdr`).
- **Licence evidence:** PH CC0 — https://polyhaven.com/license
- **Expected MD5:** `c69498687e876bf68d2a8b8a62234eb9` · **Expected size:** 1,435,119 B
- **Verdict:** CLEARED **as a replacement** (original `sky.hdr` provenance **[UNRESOLVED]** — never committed anywhere)
- **Actual verified:** DOWNLOADED 2026-12-18 (Step 4) from official PH 1k HDR; MD5 `c69498687e876bf68d2a8b8a62234eb9` + size 1,435,119 B verified in scratch and at destination `assets/sky/sky.hdr`. **ADOPTED AS LABELLED REPLACEMENT** (original `sky.hdr` provenance unresolved — never committed; this file must always be described as a replacement, never as the original).

### #10 — `assets/textures/sand_color.jpg` + `assets/textures/sand_normal.jpg` · ⚠️ LABELLED REPLACEMENTS (originals never existed in Git) · Step 5
- **Source:** official Poly Haven texture **aerial_sand**, **2k** JPG pair — https://polyhaven.com/a/aerial_sand · Diffuse: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/aerial_sand/aerial_sand_diff_2k.jpg · nor_gl: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/aerial_sand/aerial_sand_nor_gl_2k.jpg (files endpoint: https://api.polyhaven.com/files/aerial_sand). Referenced by `scripts/race_builder.gd` (`res://assets/textures/sand_color.jpg`, `sand_normal.jpg`).
- **Licence evidence:** PH CC0 — https://polyhaven.com/license (official PH source controls; corroborating toolkit copies @ `e0c7397` are **not** the source used here)
- **Expected MD5/size:** Diffuse (= `sand_color.jpg`) `5071857be3645fec2f85b49e4112199f`, 1,790,070 B · nor_gl (= `sand_normal.jpg`) `3e1b2d9ef1628fb5e0db05c69147cd06`, 2,679,057 B
- **Verdict:** CLEARED **as labelled replacements** (original provenance **[UNRESOLVED]** — never committed)
- **Actual verified:** DOWNLOADED 2026-12-18 (Step 5) from official PH aerial_sand 2k JPG set; Diffuse MD5 `5071857be3645fec2f85b49e4112199f` + 1,790,070 B and nor_gl MD5 `3e1b2d9ef1628fb5e0db05c69147cd06` + 2,679,057 B verified in scratch and at destinations. Git blobs `110cae9ae91f15514e042716c72e164018b90cfe` / `46f575623d93e95054ee1972d0bde29c16eabfbf` exactly equal the toolkit @`e0c7397` corroborating blobs. **ADOPTED AS LABELLED REPLACEMENTS** (originals never committed, provenance unresolved; tint/material adjustments only via terrain material settings, never by editing these images).

## Quarantine / exclusions (binding)

- **Every `FAB_ASSETS_VAULT` candidate — BLOCKED, excluded from this recovery.** Fab manifest has no licence field; vault terms are NOT FOR REDISTRIBUTION; no per-item licence proof exists. Nothing is copied from the vault. (Vault visibility: public per user decision G — unchanged.)
- **Mountain-kingdom `island_tree_01.bin` variant** (2,351,328 B, blob `bbe24435…`) — excluded: a different simplified edition, not coastal's 1k original (#3).
- No other stand-in/substitute files may be introduced under these paths. Any future addition gets its own ledger row **before** adoption.

## Verification log

| Step | Date (UTC) | Action | Result (hashes/sizes) | Commit |
|---|---|---|---|---|
| 0 | 2026-12-18 | Ledger created (this file) before any recovery; preflight: start SHA `9294b7b…` verified; historical blobs @`3171917` read via `git ls-tree` — all four match expected SHA-1s; glTF byteLengths match expected sizes; destinations confirmed absent; PH files-API metadata re-fetched live (dead_tree 1k / kloofendal 1k / aerial_sand 2k MD5s+sizes all match this ledger) | PRECONDITIONS PASS | _this commit_ |
| 1 | 2026-12-18 | Route A rocks restored from @`3171917d…`: boulder_01.bin + coast_rocks_01.bin; hash-object + size + glTF byteLength all verified | PASS (see #1/#2) | _this commit_ |
| 2 | 2026-12-18 | Route A trees restored from @`3171917d…`: island_tree_01.bin + dead_tree_trunk.bin; hash-object + size + glTF byteLength verified | PASS (see #3/#4) | _this commit_ |
| 3 | 2026-12-18 | Route B gated download: PH dead_tree_trunk 1k set to scratch; 3 texture MD5s PASS; bin gate hash-object == `e58cc7e3…` MATCH; only 3 JPGs copied; duplicate bin discarded | PASS (see #5–#8) | _this commit_ |
| 4 | 2026-12-18 | Route C sky: PH kloofendal 1k HDR downloaded; MD5+size verified; placed at assets/sky/sky.hdr as LABELLED REPLACEMENT | PASS (see #9) | _this commit_ |
| 5 | 2026-12-18 | Route C sand: PH aerial_sand 2k pair downloaded; MD5+size verified; blobs match toolkit corroboration; placed as sand_color.jpg/sand_normal.jpg LABELLED REPLACEMENTS | PASS (see #10) | _this commit_ |
| 6 | — | pending (clean-import verification; see below) | — | — |

*Ledger v1 created in Phase 1 Task 6. Rows are completed step-by-step with actual verified hashes; the step commit SHAs are recorded in `docs/PHASE1_PROGRESS.md` (T1.6 row) after each verified push.*
