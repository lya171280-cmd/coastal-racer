# 💾 GITHUB SAVE & PRESERVATION POLICY (MANDATORY)

| | |
|---|---|
| **Status** | **Mandatory for all work on `coastal-racer`, in every task and all eight development phases** |
| **Version** | 1.0 — 2026-12-18 (applies from the `roadmap/revision-2026-12-18` branch; becomes binding on `main` once merged) |
| **Rule zero** | **Work is not saved until it is verified on the remote.** A local commit, a local file, or a successful-looking command is *not* a backup. |

This policy is referenced by `DEVELOPMENT_ROADMAP.md` (§8) and applies to code, scenes, assets-info, tests, reports, evidence, and documentation alike. Where this policy and a phase plan ever seem to conflict, this policy wins on preservation; the phase plan wins on scope.

---

## 1. Before starting any task — verify the latest stable remote commit
1. Fetch first, edit second: `git fetch origin` and confirm the branch you will work on (or branch from) is the latest remote state — never work from a stale local copy.
2. Record the base SHA you start from (e.g. `main` @ `4eb097c…`) in your phase/task report. If the remote moved since your last session, rebase/branch from the new head — never overwrite newer work.
3. Confirm you are on the correct branch (`git branch --show-current`) and that the working tree is clean or that existing local changes are understood and intended.

## 2. Commit early — every completed meaningful change
- Commit as soon as a change is *complete and meaningful* (a working feature, a fix, a finished document, a test result) — do not accumulate large uncommitted batches.
- "Meaningful" = reviewable on its own: someone reading the commit alone should understand what changed and why.
- Small, frequent commits are the norm; a phase's work should normally be several commits, not one terminal dump.

## 3. Push frequently — including small features and fixes
- Push completed work to GitHub **the same work session it is finished**, including small features and fixes. Unpushed work that exists only in a sandbox/workspace is treated as *not saved*.
- Push the working branch, not `main` (unless the merge itself is the approved action): `git push origin <branch>`.
- After each push, re-fetch/check the remote (see §7) before starting the next independent change.

## 4. Separate, descriptive commits for independent changes
- One logical change per commit. Do not mix (for example) a physics fix, a UI change, and a documentation rewrite in a single commit.
- Message format: `<area>: <imperative summary>` (e.g. `vehicle: wire wheel spin from VehicleWheel3D rotation`), plus body lines for tests/evidence when relevant: `tests: … · evidence: …`.
- Never commit secrets (tokens, passwords, keystores, API keys) or machine-local scratch. If a secret is ever committed by accident: stop, rotate/revoke it, and purge the history only with explicit user approval.

## 5. Checkpoints before stopping or switching tasks
- Before ending a session, switching tasks, or handing work over: commit everything meaningful, push, and verify (§7). A half-finished task still gets a **checkpoint commit** (clearly labelled WIP in the message) so no work lives only locally.
- Checkpoints are also recovery points: each should ideally build/run, or state precisely what is broken in the commit body / phase report.

## 6. End of every phase — push EVERYTHING
At phase completion the push must include **all** of: project changes (code/scenes/config) · tests (suites + results) · reports (phase report with measured results, known issues, remaining work) · documentation (ledger/decisions/changelog updates) · evidence (small PNGs/logs; large videos referenced by bundle/Drive link, never committed binaries). Then: tag (§10), bundle backup (§11), and the phase report's checkpoint line must cite the *verified* remote SHA.

## 7. Verify every push against the actual remote
A push is verified only when **all** of these agree:
1. Local branch HEAD SHA == remote branch HEAD SHA (`git ls-remote origin <branch>` or GitHub API `GET /repos/:owner/:repo/branches/<branch>`).
2. The expected files/commits exist on the remote (API tree/commit listing).
3. `main` (or any branch you did not intend to move) is unchanged if it should be.
Report the verified SHA in the task/phase report. "The command exited 0" alone is not verification.

## 8. Never claim work is saved until remote verification succeeds
- Wording discipline in every report/chat update: *local* = "prepared/committed locally"; *saved* = only after §7 verification passes. If verification has not run, say so.
- This applies equally to branches, tags, and bundles: a bundle is a backup only after `git bundle verify` passes and the file is stored in its backup location.

## 9. If a push fails — stop and resolve before continuing
1. Stop. Do not stack more work on top of an unsaved state and do not claim progress is preserved.
2. Read the exact error (auth, non-fast-forward, hook rejection, size limit, network) and fix its cause: re-authenticate, fetch + rebase onto the new remote head (never force-push a shared branch without explicit approval), shrink/split oversized files, etc.
3. Re-verify per §7. Only then resume. If it cannot be resolved with available access, report the **exact error verbatim** to the user and the state is "not saved".

## 10. Git tags for major stable milestones
- Tag every phase checkpoint and every release-quality milestone: `phaseN-<slug>-vX.Y.Z` (semver minor per phase), pushed with the branch (`git push origin <branch> --tags`).
- Annotated tags preferred (message states acceptance results + evidence links). Tags are immutable: never move/delete a published tag without explicit user approval; a correction gets a *new* version.

## 11. Independent backups at major milestones (GitHub is never the only backup)
At each phase tag / major milestone, in addition to the GitHub push:
1. **Git bundle:** `git bundle create coastal_phaseN_vX.Y.Z.bundle --all`, then `git bundle verify` it.
2. **Off-GitHub mirror:** copy bundle + SHA256 manifest to Google Drive (standing rules) — and/or another independent location.
3. **APK artifacts** (when built): named `coastal_racer_pN_vX.Y.Z.apk`, kept outside git (gitignored `_builds/`), mirrored alongside the bundle; recorded in the phase report with `apksigner` output.
4. Record backup locations + SHA256s in the phase report. *A milestone with only a GitHub copy is not yet backed up.*

## 12. Never delete original assets or important files without explicit approval
- Original source files, downloaded assets, scenes, and documentation are **preserved by default** — including superseded versions.
- Deletion of anything original requires explicit user approval, recorded in the phase report. "Cleanup" never applies to originals (see §13 for what *may* be excluded/cleaned).
- When a better asset replaces an older one *in the project*, the original download stays in its vault/toolset repository and in the asset ledger (`docs/ASSET_LEDGER.md`) with its state marked (adopted/superseded/quarantined).

## 13. Exclusions & ignored files — documented, with reasons
Ignored/cleaned items must be listed here (and in `.gitignore` comments) with the reason each is safe to exclude **and how it is regenerated**. Current exclusions:

| Excluded pattern | Why safe | How regenerated |
|---|---|---|
| `.godot/` (import/editor cache) | Fully derived from committed sources; large (≈112 MB) and machine-specific | `godot --headless --import` (pinned toolchain, `docs/TOOLCHAIN.md`) |
| `_builds/`, `*.apk` | Build artifacts; reproducible from a tagged source commit | Export steps in `docs/TOOLCHAIN.md` §6 (debug until final signing custody, item J); APKs mirrored with bundles (§11) instead of git |
| `shots/` / large video binaries | Evidence media, not source; size would bloat git | Regenerated by the §7 visual workflow; small PNG evidence *is* committed under `docs/evidence/phaseN/` |
| `.venv/`, `node_modules/`, machine-local tool installs (outside the repo; narrow accidental in-tree dirs like `/android-sdk/` only) | Environment, not project content. `tools/` project source/tooling is **not** ignored | Recreated from pinned versions in `docs/TOOLCHAIN.md` |
| Signing keystores & secrets (`*.keystore`, `*.jks`, env/token files) | Must **never** be in git (security) | User-held custody (§9 roadmap); presence recorded in delivery docs, contents never |
| OS/editor scratch (`*.swp`, `.DS_Store`, IDE dirs) | No project value | Automatic |

Any *new* exclusion pattern must be added to this table (with reason + regeneration) in the same commit that introduces it. Excluding a file from git never means deleting the only copy — if it is the sole copy of anything meaningful, it gets a §11 backup first.

## 14. GitHub is never the only backup
GitHub can be unavailable, accounts can lock, refs can be mistyped. Therefore: milestone = tag **+** verified bundle **+** off-GitHub mirror (§11), and the phase report lists all three locations with SHA256s. Between milestones, frequent pushes (§3) minimise the loss window, but they do not replace milestone backups.

## 15. Preserve the complete commit history
- Never rewrite published history (no force-push, no rebase of shared/published branches, no tag moves) without explicit user approval.
- Fixes land as new commits on top; mistakes stay visible and are corrected forward — the audit trail (including the honest P6 correction history) is part of the project's value.
- Merges into `main` require approval (push ≠ merge). Adoption of bundle-recovered history, if ever needed, is done by fetching the bundle as a *new* ref and verifying SHAs — never by silently replacing remote history.

---

## Per-phase compliance checklist (all 8 phases — copy into every phase report)

- [ ] Started from verified latest remote commit (§1) — base SHA recorded
- [ ] Meaningful changes committed early, separately, descriptively (§2, §4)
- [ ] Pushed frequently during the phase, not only at the end (§3)
- [ ] Checkpoint commit(s) before every stop/switch (§5)
- [ ] Phase-end push includes changes + tests + reports + docs + evidence (§6)
- [ ] Every push verified against remote branch + SHA (§7); nothing called "saved" before that (§8)
- [ ] Any push failure stopped work until resolved, exact error reported if unresolved (§9)
- [ ] Milestone tag created & pushed (§10); bundle + Drive mirror + SHA256 manifest recorded (§11, §14)
- [ ] No original asset/file deleted without explicit approval (§12); exclusions documented (§13)
- [ ] History preserved — no force-push/rewrite; `main` moved only by approved merge (§15)

*End of policy v1.0 — amendments require a new versioned commit on the working branch with the change explained in `ROADMAP_CHANGELOG.md`.*
