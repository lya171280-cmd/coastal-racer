# ⚖️ ASSET LICENSE AUDIT — FINAL (2026-12-18, supersedes preliminary audit)

Investigation only — **nothing copied/adopted/redistributed; Phase 1 not started.** Full per-asset evidence in `ASSET_PROVENANCE_FINAL.md`. `FAB_ASSETS_VAULT` visibility untouched (decision G: remains public).

**Official baseline [PROVEN]:** Poly Haven licence page (https://polyhaven.com/license, fetched this audit) — *"All assets … are licensed as CC0 … You can use our assets for any purpose, including commercial work… You can redistribute them… or even in a product you sell."* Catalogue entries carry no per-asset licence field; the site-wide CC0 policy governs. Redistribution in **GitHub repo + Android APK**: permitted, no attribution required (ledger attribution still recorded as good practice).

## Final verdicts

| Asset | Official source | Licence verdict | Redistribution (GitHub + APK) |
|---|---|---|---|
| `boulder_01.bin` | Poly Haven `boulder_01` (https://polyhaven.com/a/boulder_01), 1k glTF edition [PROVEN by texture-size equality]; exact blob `b7e374c6…` in coastal history + MK + shadow-blade | **CLEARED** — CC0 proven officially (not via commit message) | ✔ / ✔ |
| `coast_rocks_01.bin` | Poly Haven `coast_rocks_01` (https://polyhaven.com/a/coast_rocks_01); exact blob `533ec82c…` coastal history | **CLEARED** | ✔ / ✔ |
| `island_tree_01.bin` | Poly Haven `island_tree_01` (https://polyhaven.com/a/island_tree_01), 1k edition [PROVEN]; exact blob `4b893cbe…` coastal history | **CLEARED** | ✔ / ✔ |
| `dead_tree_trunk.bin` | Poly Haven `dead_tree_trunk` (https://polyhaven.com/a/dead_tree_trunk); exact blob `e58cc7e3…` coastal history | **CLEARED** | ✔ / ✔ |
| `dead_tree_trunk_{diff,nor_gl,arm}_1k.jpg` | Same Poly Haven asset, glTF **1k edition still listed/obtainable** (files-endpoint metadata this audit; MD5s in provenance doc) | **CONDITIONAL** — licence CC0 proven; shipping gated on Phase-1 hash match (bin blob SHA-1 + texture MD5s). Not identity-doubted, procedure-gated | ✔ / ✔ after gate |
| `sky.hdr` ← kloofendal 1k (MK) / 4k (toolkit @`e0c7397`) | Poly Haven HDRI `kloofendal_48d_partly_cloudy_puresky` (https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky); sizes exactly match PH 1k (1,435,119 B) / 4k (20,674,857 B) | **CLEARED** (labelled replacement; original provenance unresolved — never committed) | ✔ / ✔ |
| `sand_color/normal.jpg` ← aerial_sand 2k pair | Poly Haven texture `aerial_sand` (https://polyhaven.com/a/aerial_sand); toolkit @`e0c7397` folder files size-identical to PH 2k JPG set (5/5) [PROVEN]. Toolkit `licenses/addon_licenses.md` CC0 statement is **[CLAIM]** corroboration; `UNIVERSAL_GAME_ASSETS/licenses/` holds only KayKit/Quaternius texts (no PH file) — PH official licence controls | **CLEARED** (labelled replacement; MD5 spot-check at adoption) | ✔ / ✔ |
| Any FAB candidate | Fab manifest: **no licence field**; vault README: mixed CC-BY/Fab Standard, NOT FOR REDISTRIBUTION | **BLOCKED** — do not use without per-item licence proof (none exists in manifest); unneeded for recovery | ✘ / ✘ |

## Toolkit note affecting licence sourcing
Toolkit HEAD `428b8e2` tree lost its asset folders (18,931 deletions vs parent `e0c7397` — see provenance forensic section; **recoverable** via parent + tags `all-plugins-v1`, `checkpoints-2026-12`, etc.). Licence terms of the assets are unaffected; sourcing must cite commit `e0c7397`, never HEAD. No toolkit change was made in this audit.

**Standing rule:** ledger entry per asset (source URL/path/commit, licence evidence, hashes, verdict) before APK inclusion — roadmap §3. This final audit supplies that evidence.
