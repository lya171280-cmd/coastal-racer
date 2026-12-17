# 🛟 ASSET RECOVERY PLAN — Coastal Racer missing files (Phase 1 execution plan)

**Status: PLAN ONLY.** This investigation copied/restored **nothing**. Every step below executes in Phase 1 (or Phase 4 where noted) **after your explicit approval**, on a Phase-1 branch, with per-policy commits (separate descriptive commits, push + remote verify, ledger update). Originals and all existing project files are preserved; restorations are additive (paths are currently absent) or clearly-labelled replacements.

## Route A — Exact originals from coastal's own git history (4 `.bin` files) — do first

Sources: present @`3171917` (boulder/coast also @`913dd19`), deleted in `3f5c819`. Restore whole files from that commit in Phase 1, e.g.:

```
git restore --source=3171917 -- assets/vegetation/island_tree_01.bin assets/vegetation/dead_tree_trunk.bin
git restore --source=3171917 -- assets/vegetation/boulder_01.bin assets/vegetation/coast_rocks_01.bin
```

| File | Expected blob SHA-1 (verify after restore) | Size |
|---|---|---|
| `assets/vegetation/boulder_01.bin` | `b7e374c653f5a87c36570a75f854f62e077974e4` | 2,938,808 B |
| `assets/vegetation/coast_rocks_01.bin` | `533ec82c2b3077cd7900d5fa7e57057cbe4a7264` | 19,320,352 B |
| `assets/vegetation/island_tree_01.bin` | `4b893cbe21dc07589346b285bcf80347d9901dc0` | 60,709,812 B |
| `assets/vegetation/dead_tree_trunk.bin` | `e58cc7e3acf9f71b72c108e29025124e494cd226` | 2,293,788 B |

Acceptance: `git ls-tree HEAD -- <path>` blob SHA equals table (byte-identical proof); Godot headless import of the four glTFs shows no missing-buffer errors; ledger entries (CC0-claimed Poly Haven, source commit) added. Commit split: rocks (`boulder+coast`) and trees (`island+dead bin`) as separate descriptive commits. **Do not** substitute MK's different `island_tree_01.bin` (2,351,328 B) or toolkit's `island_tree_02` — different versions.

## Route B — Dead-tree textures (3 JPGs) — same-source re-download, hash-gated

1. In Phase 1, re-download Poly Haven `dead_tree_trunk` glTF (1k) set from polyhaven.com (CC0 expected — record licence page/verdict in ledger).
2. **Hash gate:** if downloaded `dead_tree_trunk.bin` blob SHA-1 == `e58cc7e3…` above, the download is the same source edition → its `dead_tree_trunk_{diff,arm,nor_gl}_1k.jpg` textures are same-source originals; adopt at `assets/vegetation/textures/`.
3. If the bin differs (newer edition), keep the Route-A history bin and adopt its textures only as a **labelled replacement set** (note in ledger; check material look vs trunk in Blender/Godot screenshot).
4. Fallback if the model id is unavailable: replacement textures from a CC0 trunk set (e.g. toolkit `island_tree_02` bark/trunk textures @`e0c7397`) — labelled replacement, visual check required. FAB "Dead Tree" (Quixel) is **not** a fallback (licence unverified).

## Route C — Sky + sand (no originals exist on GitHub) — labelled CC0 replacements

1. **Sky:** copy (Phase 1, with approval) MK's `assets/external/hdri/kloofendal_48d_partly_cloudy_puresky.hdr` (1,435,119 B, CC0) to `assets/sky/sky.hdr`. Alternative: toolkit @`e0c7397` 4k version (20,674,857 B) downscaled to 2k in the Blender/Godot import step — decide by mobile texture budget (prefer MK 1k). Ledger: **REPLACEMENT (not original)**, Poly Haven CC0, source path + blob `cb2eb465…` (MK) / `25d99348…` (toolkit 4k).
2. **Sand pair:** from toolkit @`e0c7397` `UNIVERSAL_GAME_ASSETS/textures_2k/aerial_sand/` copy `Diffuse.jpg` → `assets/textures/sand_color.jpg`, `nor_gl.jpg` → `assets/textures/sand_normal.jpg` (plus `AO/Rough/Displacement` optionally as Route-C extras if Phase-4 wants full PBR). Ledger: **REPLACEMENT**, CC0-claimed (toolkit `licenses/addon_licenses.md`), blob SHAs `110cae9a…` / `46f57562…`; confirm folder-level licence file before inclusion (licence audit gate). Visual check vs beach in Phase 4 screenshots; do not claim the original sand look is restored.
3. Toolkit access note: these paths exist @`e0c7397`, **not** at toolkit HEAD `428b8e2` (tree regression documented in investigation). Phase-1 copy must source from commit `e0c7397` (`git restore --source=<toolkit e0c7397> …` in a toolkit clone, or GitHub raw at that commit) — after your separate decision on toolkit repo state; **this investigation changed nothing in toolkit**.

## Verification & commits (per `GITHUB_SAVE_POLICY.md`)

- After each route: blob/tree SHA check vs tables above → Godot `--headless --import` log with **zero missing-resource errors** for restored glTFs and zero `load()` errors for sky/sand paths → screenshot evidence (Phase-4 viewpoints for sand/sky look) → `docs/ASSET_LEDGER.md` entries → separate descriptive commit → push → remote SHA verification → phase checkpoint bundle at phase end.
- **Risks/watchpoints:** `island_tree_01.bin` 60.7 MB (repo + mobile memory — Phase 4: generate LOD/decimated `_final` GLB in Blender, keep exact original in history/vault); dead-texture edition mismatch (Route B gate); aerial-sand visual fit (beach vs desert tint — adjust material tint, not the asset, if needed); toolkit HEAD regression (user decision, separate from coastal recovery).

## Explicit non-actions in this investigation

No files were copied into `coastal-racer`, no history was rewritten, no toolkit/FAB/other repo was modified, and no visibility changed. Recovery happens only in Phase 1+ with your approval, exactly as routed above.
