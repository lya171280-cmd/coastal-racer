# 🛟 ASSET RECOVERY PLAN — FINAL (Phase 1 execution, post-provenance-audit)

**PLAN ONLY — this audit downloaded/copied/restored nothing. Phase 1 NOT started.** Execute after your explicit approval, on a Phase-1 branch, separate descriptive commits + push/remote-verify + ledger entries per `GITHUB_SAVE_POLICY.md`. Full evidence: `ASSET_PROVENANCE_FINAL.md` / `ASSET_LICENSE_AUDIT.md`. All official sources below are **Poly Haven CC0** (https://polyhaven.com/license) unless marked own-history exact.

## Route A — Restore 4 exact `.bin` originals from coastal history (do first)
`git restore --source=3171917 -- <paths>` (boulder/coast also @`913dd19`; all deleted in `3f5c819`). Verify `git ls-tree HEAD` blob SHA-1 after restore:
- `boulder_01.bin` → `b7e374c653f5a87c36570a75f854f62e077974e4` (2,938,808 B)
- `coast_rocks_01.bin` → `533ec82c2b3077cd7900d5fa7e57057cbe4a7264` (19,320,352 B)
- `island_tree_01.bin` → `4b893cbe21dc07589346b285bcf80347d9901dc0` (60,709,812 B)
- `dead_tree_trunk.bin` → `e58cc7e3acf9f71b72c108e29025124e494cd226` (2,293,788 B)

Commits: rocks (boulder+coast) and trees (island+dead) separately. Acceptance: blob SHAs equal table; headless import logs show zero missing-buffer errors.

## Route B — Dead-tree textures: official re-download + hash gate (edition obtainable [PROVEN])
Official asset: https://polyhaven.com/a/dead_tree_trunk — glTF **1k** edition (files-endpoint metadata verified this audit; coastal glTF URIs require exactly the 1k JPG names). **Procedure (Phase 1, after approval — not done now):**
1. Download glTF 1k package from the official asset page/API (`https://api.polyhaven.com/files/dead_tree_trunk` → `gltf.1k`).
2. `md5sum` extracted textures vs PH MD5s: Diffuse `fe92c64532d4684d3239f6edc7733192`, nor_gl `28992c1123371ae1899e49360953c846`, arm `548a72849ce709a9f38fa06776732a07`.
3. `git hash-object dead_tree_trunk.bin` must equal `e58cc7e3acf9f71b72c108e29025124e494cd226` (Route-A blob). **Match →** textures are same-source originals; adopt at `assets/vegetation/textures/`, verdict CLEARED. **Mismatch →** keep Route-A history bin; adopt textures only as labelled replacements w/ visual check (do not ship silently).
4. Record PH licence (CC0, licence page) + hashes in ledger.

## Route C — Labelled CC0 replacements (sky + sand; originals never existed in GitHub)
1. **Sky:** adopt kloofendal 1k (MK copy, blob `cb2eb465…`, PH MD5 `c69498687e876bf68d2a8b8a62234eb9`) as `assets/sky/sky.hdr` — or toolkit @`e0c7397` 4k (blob `25d99348…`, MD5 `816340c969d2e60d659051d13ac3c4dc`) downscaled per mobile budget. Ledger: REPLACEMENT, Poly Haven CC0, https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky.
2. **Sand:** from toolkit @`e0c7397` `UNIVERSAL_GAME_ASSETS/textures_2k/aerial_sand/` (identical sizes to official PH `aerial_sand` 2k set): `Diffuse.jpg` (blob `110cae9a…`, PH MD5 `5071857be3645fec2f85b49e4112199f`) → `sand_color.jpg`; `nor_gl.jpg` (blob `46f57562…`, PH MD5 `3e1b2d9ef1628fb5e0db05c69147cd06`) → `sand_normal.jpg`. Ledger: REPLACEMENT, PH CC0 (https://polyhaven.com/a/aerial_sand). MD5 spot-check at adoption.
3. **Toolkit sourcing warning:** paths exist @`e0c7397` (also tagged `all-plugins-v1`/`checkpoints-2026-12`), **not** at toolkit HEAD `428b8e2` whose tree lost 18,931 files (commit forensics in provenance doc). Source from `e0c7397` explicitly. Toolkit restoration itself is your separate decision — nothing modified there.

## Verification (each route)
Blob/tree SHA vs tables → Godot headless import: zero missing-resource/`load()` errors (sky/sand paths in `race_builder.gd` L40/L135/L140) → screenshots (Phase-4 viewpoints) → ledger → separate commits → push + remote verify. Watchpoints: island 60.7 MB perf (Phase-4 LOD/Blender `_final` derivation, exact original retained in history); sand visual tint (material adjustment, not asset edits, if needed).

**Non-actions this audit:** no downloads, copies, restores, replacements, deletions, history rewrites, or visibility changes anywhere. Execution awaits your Phase-1 approval.
