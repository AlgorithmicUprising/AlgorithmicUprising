# Branching, review and release rules

Current small-team working agreement. This supersedes the prior main-only rule and snapshot of 2026-11-23; historical decisions remain in Git history. Read [CONTRIBUTING.md](../CONTRIBUTING.md) for shared-PC practices and [AGENTS.md](../AGENTS.md) for agent rules.

## Branches and ownership

| Branch | Purpose |
| --- | --- |
| `main` | Production release; never everyday editing. Owner approves releases. |
| `dev` | Shared integration and local dock playtest. Only approved reviewed changes. |
| `<actor>/<issue>-<topic>` | Short-lived isolated worktree. Examples: `chatgpt/107-rendering`, `cursor/104-traffic`, `<developer-handle>/105-damage`. |

The owner assigns work by issue, not rigid permanent turf. Project Zero live game is `open-world/**`; rebuild is `prototypes/project-zero-v2/**`; Arcade is `arcade/**`. Website and Zero Admin are outside this repository. Existing branch names stay unchanged. Do not rename others' branches or open competing edits for the same issue. Both agents previously authenticate as the owner; use branch prefixes for traceability, assign real human account names only after invitation. Shared workflows, CODEOWNERS, rules, pack guard, site/game bridge and save/account contracts require coordination and owner review.

**Protected ongoing work:** PR [#28](https://github.com/AlgorithmicUprising/AlgorithmicUprising/pull/28) (`feat/pz-account-identity-handshake`) and PR [#32](https://github.com/AlgorithmicUprising/AlgorithmicUprising/pull/32) (`feat/bpw-r2-deploy-phase1`) are not to be pushed, rebased, retargeted or closed without owner direction. FR-039 and #28 own the account bridge; no competing edit of `pz:hello` / `pz:account` contract between `open-world/web/zero_x_shell.html` and `arcade/demo/embed-bridge.js`.

## Normal flow

1. Claim issue; agree latest shared `dev` base and scope on board. Use independent linked worktree. If local `dev` contains unpublished commits, do not push them as collateral or branch onto them without agreement.
2. Build and test locally. Keep each feature PR focused. Include exact SHA, actual entry path, tests with results and limitations, risks/rollback and applicable art/export metrics. Move issue to Manual Review only when acceptance criteria are met.
3. Owner playtests/approves exact candidate **before push**. Push only the approved topic revision, using authorized GitHub access. Open a PR into `dev` and request another reviewer; require independent review and resolve changes. No direct pushes to integration or production, no force-push of shared branches, never approve your own work. If owner asks an agent to merge, require explicit approval for that exact reviewed merge.
4. Owner-approved merge to `dev` after applicable checks. Test integrated local dev with the dock or documented actual entry point. Update board **Merge to Development → Done** when verified and ready for its milestone. Do not treat Done as deployed.
5. When all milestone deployment-set items are Done, open release PR `dev` → `main` with release notes, exact tested SHA, CI, QA, dependencies and rollback. Obtain explicit owner approval before merge. Verify Actions publisher success and actual live version. Reconcile main into dev after release as needed; do not silently change outstanding review pins.

Update a topic branch by merging agreed `dev` into it and retesting. Rebase only your private unshared topic branch; coordinate any published branch rewrite first, and use `--force-with-lease` only with explicit owner approval. Never rewrite another branch, main or dev. Stacks are rare; if dependent, child targets parent branch, document dependency, retarget to dev after parent lands and retest. Independent work branches from dev. Delete only your completed, merged worktree/branch after confirming no dependencies, active review or uncommitted changes; shared cleanup needs owner approval.

## Tests and current CI

Check [Punk Arcade CI](../.github/workflows/arcade.yml), [Open World composite (no Pages deploy)](../.github/workflows/open-world-pages-composite.yml) and [CodeQL](../.github/workflows/codeql.yml) path/branch filters. Do not claim skipped checks passed.

| Change | Evidence required |
| --- | --- |
| Root/docs only outside publisher filters | Diff, internal links, rules coherence. Say if game CI doesn't run. |
| `arcade/**` | Applicable Arcade CI, unit/Playwright, mobile/keyboard and game events, bundle size. |
| `open-world/**` | Arcade CI plus composite workflow, Godot native/Web, relevant collision/control/save/pack regressions. |
| `prototypes/project-zero-v2/**` | Exact local Godot native and Web/Chromium regression, relevant route/animation/physics and pack/performance evidence as specified on ticket. Current Pages workflows do not automatically cover all prototype paths; never infer production integration from a prototype pass. |
| Shared contracts, workflows or security | Both affected paths' checks, independent review, verify publisher guard; owner approval. |

The current workflows are path-filtered. Before enforcing required checks, configure an always-running aggregate check for docs-only and prototype PRs; otherwise pending skipped jobs may block merges. The owner's review and matching checks remain mandatory until enforcement is configured. Review CodeQL results when triggered.

## Production is one publisher

The GitHub Pages job **Publish arcade and HQ Pages from main** in `.github/workflows/arcade.yml` runs only on main for matching changes (including arcade/**, open-world/**, or that workflow) or authorized main dispatch. It publishes arcade and /open-world/ together. AlgorithmicUprising.com embeds the Pages game. Docs outside these paths do not themselves trigger a publish; a markdown edit inside arcade/open-world does. Do not move people into a second publisher or use a public Pages environment for previews; the composite workflow uploads only a non-deploying artifact. Preserve `open-world/tools/check-pages-workflow.mjs` and concurrency guard; main deployments must not cancel each other. No second `actions/deploy-pages` job anywhere, including within arcade.yml.

If deployment fails, inspect current-main run and distinguish build failure from artifact/publish failure. Only owner reruns or dispatches the current main release; no dummy commit, stale run rerun, second deploy path or force push. Actual live build is last successful deployment, not necessarily main HEAD. Record verified deployment SHA, run link, player-visible changes and rollback plan in `docs/pages-release-YYYY-MM-DD.md` (outside publisher filters).

For an urgent production break, owner may approve a narrow `<actor>/hotfix-<issue>` branch off current main with review/relevant checks; then reconcile hotfix to dev. Revert a faulty merge with a new reviewed PR; do not rewrite history or deploy unapproved changes.

## Budgets, materials and secrets

- Main Godot game pack ≤50 MiB; each district pack at its declared `budget_bytes` and ≤8 MiB; use `open-world/tools/pack-report.mjs` and composite checks. Engine WASM is separate. Keep Web single-threaded for existing Pages hosting. No unregistered packs or art-src/design/tests inside main pack.
- Arcade cartridge bundle <60 KiB gzip (61,440 bytes); `npm run check` validates. Preserve specific game input/event/accessibility checklist.
- Keep generated `dist/`, `.pages/`, `build/`, `.godot/`, `node_modules/` and local test outputs out of Git. Source assets require documented rights, reproducible export, reasonable size and approved storage strategy; benchmark actual runtime payload/performance.
- No secrets, .env, tokens, service-account files, R2 keys, copyrighted song masters/lyrics or new audio binaries. Existing preview audio is not precedent; R2 playback delivery remains under #32. If a secret leaks, alert owner privately for rotation/revocation; no unilateral history rewrite.
- Preserve AU reserved branding, per-project licensing, and third-party credits. Never change publisher guard or budgets merely to get green checks.

## Enforcement and onward setup

See [owner setup checklist](../CONTRIBUTING.md#7-owner-setup-checklist-before-inviting-collaborator). The written rules do not change actual repo settings. Owner should verify protections for dev/main, one independent approval, no force push or deletion, restricted deployment to main, applicable CI, delete-branch-on-merge after active stacks are checked. Configure CODEOWNERS with actual collaborator accounts only after assignment. Existing legacy branches or PRs are not cleaned up by this documentation change.
