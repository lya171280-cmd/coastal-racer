# 💾 BACKUP VERIFICATION — Coastal Racer complete project backup (2026-12-18)

| | |
|---|---|
| **Type** | Documentation + backup verification only. **Phase 1 NOT started.** No game source, scenes, or original assets modified/deleted. **An APK alone is never treated as a complete backup** (`GITHUB_SAVE_POLICY.md` §11/§14). |
| **Base `main` verified before this report** | `7be830baef6c30ade2030c24870ddf796e40c06a` (2026-12-17, "docs: complete post-merge correction") |
| **GitHub branches (`git ls-remote --heads`)** | `main` → `7be830b…` · `audit/baseline-2026-12-17` → `95b3f68…` · `roadmap/revision-2026-12-18` → `46bb83c…` |
| **Tags** | **None exist yet** (`git ls-remote --tags` empty). First milestone tag is planned at the Phase 1 checkpoint (policy §10); history is meanwhile preserved by branches + this bundle. |
| **History integrity** | 20 commits on `main`; `git fsck --no-dangling` clean; 701 objects in-pack, 0 garbage. |

## 1. Tracked inventory at base commit `7be830b` (330 files, 213,595,162 tracked bytes ≈ 203.7 MiB)

| Category | Count | Detail |
|---|---|---|
| Scripts | 13 `.gd` (+13 `.uid`) in `scripts/` | `ai_racer, audio_manager, game_state, garage, graphics_manager, graphics_settings, hud, race_builder, race_flow, results, title, vehicle_controller, world_geometry` |
| Scenes | 5 `.tscn` in `scenes/` | `title_screen, race, garage, results, graphics_settings` |
| Configuration | `project.godot`, `export_presets.cfg`, 69 `.import`, 11 `.cfg`, `icon.svg`(+import) | Export preset is present but truncated/incomplete per audit — completed in Phase 1/7, not a backup gap |
| 3D models | 15 (9 `.glb` + 6 `.gltf`, +2 `.bin` companions) | Cars: `ZF_Car_07_Ravelle_Tempest, ZF_Car_36_Kaiden_Yukon, car_01_pickup, car_oga_sedan, car_oga_sports` · Vegetation: `boulder_01(+_final), coast_rocks_01(+_final), coast_line_01, coastal_cliff_01, dead_tree_trunk, island_tree_01` · Buildings: `modular_electricity_poles, modular_urban_apartments_facade` (+their `.bin`) |
| Textures/images | 52 source (49 `.jpg` + 3 `.png`) under `assets/textures, assets/buildings/textures, assets/vegetation/textures` | Plus 53 derived `.ctex` inside `.godot/imported/` |
| Audio | 1 (`assets/audio/music.wav` + `.import`) | No engine loops/SFX yet — audio content is a Phase 6 deliverable, documented in roadmap |
| Documentation/reports | 14 root `.md` + `MANIFEST_SHA256.txt` + `audit_evidence/` (4 logs) | Audit, roadmap Rev 2.1, changelog, approval list, save policy, access verification, PHASE5/6 reports — **all tracked** |
| `.godot/` import cache | 138 files, 111,908,455 B (106.7 MiB) — **tracked** | Includes imported `.scn`/`.ctex`/`.md5` derivatives and one stray temp `coast_rocks_01_final…scn-cUmuAo` (14.48 MiB, preserved untouched). Regenerable via `--import`, but currently committed, so restore works even before re-import |
| Plugins / `addons/` | **NONE in this repo** | Coastal currently uses zero plugins. Intended plugins live in the separate `GODOT_UNIVERSAL_TOOLKIT` repo and are copied in only at their integration phases (roadmap §4) — an external-dependency note, not lost data |
| APK | **None in repo** | Derived build artifact, reproducible from a tagged source via the pinned toolchain (`AUDIT_REPORT.md` §4.2 / roadmap Phase 1). No signed release APK exists yet (Phase 7/8). Per policy, APKs are stored outside git with bundle mirrors — never as the sole backup |

**Conclusion:** every source file, scene, script, configuration, texture, 3D model, audio file, report, and the full Git history present in the project **is tracked in GitHub**. Working tree of a fresh clone is clean (no untracked project files in the clone).

## 2. Missing or ignored required files (nothing deleted/overwritten to investigate this)

- **Ignored by Git: none.** There is **no `.gitignore`** in the repo and `git check-ignore` matches nothing — so no required file is being ignored. (The policy §13 exclusion table is prospective: `.godot/` untracking still needs Phase-1 approval and has **not** been done.)
- **Referenced at runtime but absent from the repo — 3 files** (referenced in `scripts/race_builder.gd`): `assets/sky/sky.hdr`, `assets/textures/sand_color.jpg`, `assets/textures/sand_normal.jpg`. (A fourth scan hit, `res://assets/cars/`, is a directory listing prefix in code, not a file.) These files do not exist anywhere in the repo to back up; they are recorded here and in the audit (defect D1) for Phase 1/4 restoration — **not fabricated for this backup**.
- **glTF external companions absent — 7 files:** `assets/vegetation/boulder_01.bin`, `assets/vegetation/coast_rocks_01.bin`, `assets/vegetation/island_tree_01.bin`, `assets/vegetation/dead_tree_trunk.bin`, `assets/vegetation/textures/dead_tree_trunk_{nor_gl,diff,arm}_1k.jpg`. Tracked `*_final.glb` counterparts exist for boulder/coast_rocks geometry; `island_tree_01` and `dead_tree_trunk` have no GLB counterpart, so the `.gltf` versions cannot fully load until companions are restored (Phase 1/4). All other glTF buffer/image URIs (buildings etc.) verified present.
- **External tooling (not project files, by design):** Godot 4.8-stable, export templates, Temurin JDK 17, Android SDK (platform-36 / build-tools 36.1.0), Blender, ffmpeg — pinned versions + reinstall commands in `AUDIT_REPORT.md` §4.2 and roadmap Phase 1/`TOOLCHAIN.md` plan. Companion repos on GitHub (their own backups): `GODOT_UNIVERSAL_TOOLKIT`, `TRIPO_3D_MCP`, `FAB_ASSETS_VAULT` (**visibility unchanged — remains public per user decision G**).

## 3. Full bundle + Drive backup set

- **Bundle:** `git bundle create coastal_racer_full_<short-sha>_2026-12-18.bundle --all` at this report's commit (all branches + complete history), `git bundle verify` + SHA256 manifest (`SHA256_MANIFEST_coastal_racer_full_<short-sha>_2026-12-18.txt`) with bundle SHA256/MD5/size/refs.
- **Drive folder:** *Coastal Racer Backups* — https://drive.google.com/drive/folders/1UPskMxB2SlAaj7hhrGqfEbbI4-REqp2q (also holds the previous 2026-12-17 bundle at `7be830b…`, SHA256 `b1a9601e…`, retained).
- **Restore:** download bundle + manifest → `sha256sum -c` → `git bundle verify <bundle>` → `git clone <bundle> <clean-dir>` → checkout the bundle's `main` SHA → compare `git ls-files` against §1 inventory (+ this report).

## 4. Results addendum (2026-12-18 — bundle, Drive checksums, restoration test)

- **Bundle commit:** `73b14032a3608746b3fdd79f4a2bb2b967a24ff4` (this report's first commit; tracked files at bundle = **331**).
- **Bundle file:** `coastal_racer_full_73b1403_2026-12-18.bundle` — **289,768,970 bytes** (277 MiB).
  - SHA256: `342b6ad19534aed2abc03447e9b6d29e63954d8c56fe5ddeffeb7edc50e097e0`
  - MD5: `08cf2194ab3561b3aedac4f97a043353`
  - `git bundle verify`: **"is okay — The bundle records a complete history"** (6 refs: `main`/`origin/main`/`origin/HEAD` @ `73b1403…`, `origin/audit/baseline-2026-12-17` @ `95b3f68…`, `origin/roadmap/revision-2026-12-18` @ `46bb83c…`; no tags exist in the repository).
- **Manifest:** `SHA256_MANIFEST_coastal_racer_full_73b1403_2026-12-18.txt` — 2,049 bytes, SHA256 `bc0299404c901d271d2c6f8dbaab9762561d09c7fc516184c6c0c1d10dc18bdb` (`sha256sum -c` against the bundle: OK).
- **Google Drive** (folder *Coastal Racer Backups*, https://drive.google.com/drive/folders/1UPskMxB2SlAaj7hhrGqfEbbI4-REqp2q): bundle id `1wYeDqd1B9nvIFEduaxEuFiw9HrNPAH9l`, manifest id `1YOIprXIIIv1t8PzTp26trd_A8tsY7gxL`. **Drive `sha256Checksum` and `md5Checksum` and size match the local files exactly for both files**; folder listing verified (previous bundle pair from 2026-12-17 also retained, 4 files total).
- **Restoration test — PASSED (actually executed, not assumed):** clean-directory `git clone <bundle>` → HEAD `73b14032…` (matches), 21 commits, `git ls-files` **identical to origin at the same commit (331 files)**, spot SHA256 identical (`project.godot`, `scripts/race_builder.gd`, `assets/vegetation/coast_rocks_01_final.glb`), `git fsck` clean, and the audit/roadmap branch-tip commits fetchable/present from the bundle. Restoring other branch tips: `git fetch <bundle> refs/remotes/origin/audit/baseline-2026-12-17` (objects also reachable from merged `main` history).
- **Completeness note:** this addendum commit is documentation-only and sits on top of the bundle commit; the bundle contains the complete project at `73b1403…`, while this addendum is preserved on GitHub `main`. The 10 missing files listed in §2 remain absent from the repository (documented above, not fabricated); no APK is stored in this backup (derived artifact — an APK alone is never a complete backup).

## 5. Final pre-Phase-1 backup refresh (2026-12-18 — bundle @ `7c922c6`)

Executed after the final asset provenance/license audit, before any Phase 1 work. Package policy (`GITHUB_SAVE_POLICY.md`) followed throughout; nothing below is claimed without the stated evidence.

- **Base commit:** `7c922c6f59a01f04861a9fa161bb5c457e5dac4d` (`main` HEAD — verified by fresh full clone and remote read before bundling; exactly the expected final-audit commit, no newer commits existed). **26 commits** on `main`; branches: `audit/baseline-2026-12-17` → `95b3f68b9ef12e0bb4c577a3c55f972eb0f2423c`, `roadmap/revision-2026-12-18` → `46bb83c7992f2f4327bdb7a7653dbe6c0a1b14ce`. **Tags: none** (none exist in the repository). `git fsck --strict` clean.
- **Inventory @ `7c922c6`:** **335 tracked files, 213,631,230 tracked bytes** (331 files @ `73b1403` + 4 audit documents: `MISSING_ASSETS_INVESTIGATION.md`, `ASSET_PROVENANCE_FINAL.md` added; `ASSET_LICENSE_AUDIT.md`, `ASSET_RECOVERY_PLAN.md` revised). No `.gitignore`; nothing ignored.
- **Bundle:** `coastal_racer_full_7c922c6_2026-12-18.bundle` — **286,128,587 bytes**
  - SHA256: `b22b404d24b88499d4ce19df243caa16a4612b9987491b17ec1a5036848248ce`
  - MD5: `9b4619b2a9bfe558f135324ec43819e6`
  - `git bundle verify`: **"The bundle records a complete history"** (6 refs: `main`/`origin/main`/`origin/HEAD`/`HEAD` @ `7c922c6…`, `origin/audit/baseline-2026-12-17` @ `95b3f68…`, `origin/roadmap/revision-2026-12-18` @ `46bb83c…`; no tag refs, matching the tagless repo).
- **Manifest:** `SHA256_MANIFEST_coastal_racer_full_7c922c6_2026-12-18.txt` — **44,297 bytes, 336 lines** (bundle entry + SHA256 for all 335 tracked files).
  - SHA256: `1b3bd606a7ed9708f4370ef7aa91e5ddd61eff0a4ee5f2a12fecd97fabf3f946`
  - MD5: `30034f290c54677cc8d416cbfc26d316`
  - `sha256sum -c`: bundle line OK; **335/335 tracked-file lines OK**.
- **Google Drive** (folder *Coastal Racer Backups*, https://drive.google.com/drive/folders/1UPskMxB2SlAaj7hhrGqfEbbI4-REqp2q):
  - Bundle: id `1wi6FEy_7F1p-II-R6V0Kr-NAvC2SeHrM` — https://drive.google.com/file/d/1wi6FEy_7F1p-II-R6V0Kr-NAvC2SeHrM/view?usp=drivesdk
  - Manifest: id `1KtjgHf_w-RbaBYJt4YgZeITPrQVA6Vns` — https://drive.google.com/file/d/1KtjgHf_w-RbaBYJt4YgZeITPrQVA6Vns/view?usp=drivesdk
  - **Verified after upload** (`get_file`): Drive size, `md5Checksum` and `sha256Checksum` match the local files **exactly for both files**. Folder listing verified: **6 files** — the 4 previous backups (2026-12-17 bundle pair, `73b1403` bundle pair) retained untouched; nothing overwritten or deleted.
- **Restoration test — PASSED (actually executed):** clean-directory `git clone <bundle>` → HEAD `7c922c6f59a01f04861a9fa161bb5c457e5dac4d` (matches), **26 commits**, **335 tracked files**, `git ls-files` **identical to a fresh GitHub clone at the same commit (diff empty)**; full manifest `sha256sum -c` inside the restored tree: **335/335 OK**; spot SHA256 identical (`project.godot`, `scripts/race_builder.gd`, `assets/cars/car_01_pickup.glb`, `ASSET_PROVENANCE_FINAL.md`, `ASSET_LICENSE_AUDIT.md`, `ASSET_RECOVERY_PLAN.md`); `git fsck --strict` clean; branch tips `audit/baseline-2026-12-17` (`95b3f68…`) and `roadmap/revision-2026-12-18` (`46bb83c…`) fetched from the bundle and matching exactly.
- **Completeness note:** this §5 addendum commit is documentation-only and sits on top of the bundle commit; the bundle contains the complete project at `7c922c6…` including all final audit documents, while this addendum is preserved on GitHub `main`. The 10 missing files listed in §2 remain absent from the repository (documented, not fabricated); no APK is stored in this backup; **no game assets were restored, downloaded, copied, or replaced during this refresh**; `GODOT_UNIVERSAL_TOOLKIT` and `FAB_ASSETS_VAULT` untouched; repository visibility unchanged; Phase 1 not started.

## 6. Final Phase 0 backup refresh (2026-12-18 — bundle @ `e451524` + final refreshed bundle @ this documentation commit)

Executed as the final independent backup of Phase 0, before any Phase 1 work (Phase 1 **not started**; no `phase1/baseline` branch, no CI workflow, no asset recovery, no `.godot/` untracking, visibility unchanged). Nothing below is claimed without the stated evidence.

- **Source:** fresh full clone of `main`, **HEAD `e4515242e657578b450aeb32ddeaa05ac4b895de`**, working tree clean, no uncommitted changes. **35 commits** on `main`; branches: `audit/baseline-2026-12-17` → `95b3f68b9ef12e0bb4c577a3c55f972eb0f2423c`, `roadmap/revision-2026-12-18` → `46bb83c7992f2f4327bdb7a7653dbe6c0a1b14ce`. **Tags: none.** Tracked inventory @ HEAD: **345 files, 213,753,329 tracked bytes**.
- **Bundle (cycle A):** `coastal_racer_full_e451524_2026-12-18.bundle` (`git bundle create ... --all`) — **286,201,029 bytes**
  - SHA256: `d78ecfb908aa67d59a53e52a792d2bc75cdfc7fffcbb033aea4a9d5bba92464c`
  - MD5: `2162fc70a1299b653fdc03e7e4d60792`
  - `git bundle verify`: **"The bundle records a complete history"** (6 refs: `refs/heads/main`, `refs/remotes/origin/main`, `refs/remotes/origin/HEAD`, `HEAD` @ `e451524…`; `refs/remotes/origin/audit/baseline-2026-12-17` @ `95b3f68…`; `refs/remotes/origin/roadmap/revision-2026-12-18` @ `46bb83c…`; no tag refs, matching the tagless repo).
- **Manifest (cycle A):** `SHA256_MANIFEST_coastal_racer_full_e451524_2026-12-18.txt` — **45,259 bytes, 346 lines** (bundle entry + SHA256 for all 345 tracked files at HEAD).
  - SHA256: `a70ae834ceaa47928889bb1f7920e99b8c30972902eadd3c6774bc83ac44af62`
  - MD5: `95e410057880e59cee1b9663c1ce97ab`
  - Tracked lines verified against the source clone: **345/345 OK**.
- **Google Drive (cycle A)** (folder *Coastal Racer Backups*, https://drive.google.com/drive/folders/1UPskMxB2SlAaj7hhrGqfEbbI4-REqp2q):
  - Bundle: id `1GVFMD7EQyim957QtoeZkH0bzy6J_LT7M`
  - Manifest: id `1xeuf4CYNq1bICz97L9R0kKooWdehyA0Z`
  - **Verified after upload** (Drive `get_file` size/`md5Checksum`/`sha256Checksum`): **exact match with the local files for both**. The folder held the 6 previous backup files before this upload; all are retained untouched (nothing overwritten or deleted).
- **Restoration test (cycle A) — PASSED (actually executed):** clean-directory `git clone <bundle>` → HEAD **`e4515242…`** (matches), **35 commits**, **345 tracked files**, `git ls-files` **identical** to the source clone; full manifest tracked-file check inside the restored tree: **345/345 OK**; **`git fsck --full` exit 0 (silent/clean)**; all bundle refs fetched into the restored clone and matching exactly (main/origin `e451524…`, audit `95b3f68…`, roadmap `46bb83c…`).
- **Final refreshed bundle (cycle B):** immediately after this §6 documentation commit is pushed, a second final bundle is created at that exact documentation commit — the final remote `main` HEAD — with its own SHA256 manifest (bundle + all tracked files at that HEAD), uploaded to the same Drive folder (previous backups kept), verified by Drive size/MD5/SHA256 checksums, and restore-tested in a clean directory (HEAD, refs, manifest inventory, `git fsck --full`). Its literal filename (`coastal_racer_full_<docs-commit-short>_2026-12-18.bundle`), byte size, SHA256/MD5, manifest name/hash, Drive IDs, checksum results and restore results are recorded in **`FINAL_PHASE0_BACKUP_RECORD_2026-12-18.txt`** in the same Drive folder and in the session completion report. (A bundle cannot contain its own SHA256, so the final bundle's hashes are recorded in that independent Drive record rather than in a further tracked commit — this keeps the final bundle's HEAD **exactly equal** to remote `main` HEAD, with no commit left behind the backup.)
- **Limitations / failed checks:** none — no step failed. Drive-side checksum verification used Drive's `sha256Checksum`/`md5Checksum`/size metadata (`get_file`) for the 286 MB bundle (independent verification; the connector download path is capped at 100 MB). The 10 missing assets listed in §2 remain absent from the repository (documented, not fabricated); no APK is stored in this backup; **no game assets were restored, downloaded, copied, or replaced during this backup**; game source, scenes, plugins, renderer, project settings and export presets untouched; repository visibility unchanged; Phase 1 not started.
