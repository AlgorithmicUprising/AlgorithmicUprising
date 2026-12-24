# Developer working agreement

For a small team sharing one PC. Humans and AI agents follow the same checks, traceability, and release boundaries. Keep this lean; the goal is a playable build, not paperwork. The owner remains product and release decision-maker.

## 1. First day

- Use your own GitHub account/identity if available; never share tokens, passwords, SSH private keys or browser sessions. Ask the owner for least-privilege repo access, not administrator access by default. AI agents may use existing authorized credentials; never impersonate a human reviewer.
- Read [AGENTS.md](AGENTS.md), [branching/release rules](docs/BRANCHING.md), the relevant project guide and the [Project Zero board](https://github.com/users/AlgorithmicUprising/projects/1/views/1). For rebuild work use [Glitchport's guide](prototypes/project-zero-v2/glitchport/README.md). Existing production game and Arcade are separate from the rebuild.
- Verify installed Git, Godot 4.7.2 and matching export templates, Blender and applicable project-level dependencies; use the existing repo tooling and documented versions. New dependencies or upgrades must be proposed on an issue, reviewed for license/compatibility and reproducibility, and approved before modifying shared installation. Do not install packages simply to make a test green.
- Check shared `dev` against its remote before branching. Local unpublished commits are not automatically approved or available to a collaborator. Confirm the agreed base with the owner if the trees differ. Never use a stale local-only base unknowingly.
- Reproduce a known build and one applicable smoke test before picking up a feature. Record tool versions, exact commit, platform and any locally staged assets; no machine-specific absolute path belongs in tracked runtime code.

## 2. Shared PC: isolation is mandatory

Use separate worktrees, not two editors in one checkout. The canonical checkout stays on `dev` for integration and the dock launcher. Each developer has a named worktree under an owner-approved worktree folder, e.g. `../AlgorithmicUprising-worktrees/<actor>/<issue>`. Example after agreeing the base:

```sh
git worktree list
git status --short --branch
git worktree add -b <actor>/<issue>-<short-topic> <new-worktree> <agreed-base-sha>
```

Replace placeholders before running. Do not switch the shared checkout, reset a dirty branch, or delete another worktree. Do not use a shared stash, broad cleanup, or force push. Inspect status and paths before git commands. Pick issue-specific build/export folders, Godot import caches, log directories, test browser profiles, and free local ports. Never write generated outputs into another checkout. Do not modify another person's config, local launcher or test save.

**Resource coordination:** note the active worktree, current issue, GPU-heavy operation and expected end on the board or issue. Coordinate a single heavy Godot/Blender/GPU performance run at a time; light editing and tests may coexist. Benchmark with other heavy jobs paused by their owner. Do not kill unrelated processes, assume a GPU is idle, or claim a performance comparison while workloads differ. Use dedicated ports; inspect and stop only processes you started. Discuss global installs, driver changes, system settings and shared credentials with the owner first.

A pinned review launcher points to a known revision and asset hashes; preserve it until the owner approves retiring it. A new review build uses a distinct launcher. The dock remains the latest approved local integration copy, not a feature sandbox.

## 3. Plan and communicate

- GitHub issues/milestones are the shared source of truth. One accountable owner per issue, one substantial active implementation per developer, and one integration/review change at a time when work overlaps. Split independent tasks; explicitly mark dependencies. Do not take another contributor's claimed work without agreement.
- Before work: record the problem, acceptance criteria, scope/non-goals, base SHA, target branch, estimates and dependencies. For AI-assisted work, record requested model/effort if exposed, why it fits, and actual usage limits without inventing token counts. Count a five-hour usage block as a workday and a usage week as a sprint for AI work; plan capacity, not calendar hours. Human capacity may differ. Add estimated completion date, milestone and assignee to project items where available.
- Keep Kanban honest: **Todo → In Progress → Manual Review → Merge to Development → Done**. A blocked issue stays explicitly blocked in its current status with next action. Manual Review means exact candidate is ready, owner playtest/approval pending. Merge to Development means approved integration/checks underway. Done means milestone-ready, not deployed.
- Record meaningful checkpoints and test failures on the ticket; if interrupted write branch, SHA, uncommitted paths, artifact/log/launcher and exact next step. Tag changes that need coordination. At the end of a sprint, demonstrate a playable slice and reforecast remaining scope from evidence.
- When review is pending, take independent ready tasks unless blocked by a real dependency. Never silently mark unfinished or untested work complete.

## 4. Engineering and art

- Read existing code and reuse the stable architecture. Prefer small focused changes with clear names, consistent project conventions and concise comments for non-obvious decisions. Avoid unrelated formatting, speculative dependencies, generated dumps and sweeping refactors. Keep gameplay simulation separate from rendering, UI, input and assets. Document interface, save/schema, dependency or architectural changes with rationale and migration/rollback.
- One issue per reviewable PR; commits explain intent (e.g. `fix(pz): preserve curb support (#103)`). Coordinate edits to the same scene/resource, generated importer files, global settings, shared web contracts and workflows. Keep binary asset source and runtime exports traceable: source, license, attribution, tool version, units/orientation, material/texture/rig convention, export settings, size/hash. Use agreed shared asset library/LFS policy; don't add huge binaries or re-export other work gratuitously.
- Preserve approved hero art, route geometry, input and saves unless the issue specifically changes them. No unauthorized copyrighted assets, secrets, personal data, song masters/lyrics or new audio binaries. Never commit generated caches/build outputs. Review asset pack and licensing constraints in [release rules](docs/BRANCHING.md).
- Security: least privilege, local secrets outside Git, use test accounts/saves rather than real player data. If a secret leaks, stop, notify owner privately and rotate/revoke it; history rewrite requires owner decision. No logging credentials or copying private work into a public issue.

## 5. Definition of ready and done

Before Manual Review, author verifies the actual entry point the player uses, not only an isolated test scene. Include baseline and exact candidate revision, clear reproduction/launcher, automated regression results appropriate to diff, manual behavior checks, screenshots or 1× footage for art/animation, performance/size impact, and open limitations. Separate native, Web/browser, keyboard, controller and mobile results. For visual/performance work match camera, scene, internal resolution/output, driver and workload; measure frame-time tails as well as averages. Test recovery and save isolation. No fabricated pass, hidden debug-only feature or unverified claim of quality.

A reviewer independently checks diff, acceptance, test/log evidence, compatibility, licensing, security and actual launch path as applicable. Ask for changes if an acceptance gate fails; no self-approval. Offer constructive specific fixes, not personal criticism. Record reviewer and approved SHA; changes to candidate after approval require review of the changed scope. If reviewer is unavailable, wait for owner, not fake approval.

Owner approves exact local candidate before any remote push. Open PR into `dev`, check CI and resolve review comments. Owner approves integration, and the integrated `dev` build must be tested again before moving Done. Release only after milestone readiness and explicit owner release approval. See [branching guide](docs/BRANCHING.md).

## 6. Collaboration etiquette

Be kind, direct, and accountable. Raise blockers or conflicting goals early. Discuss changes to another contributor's claimed area on the issue/PR before touching it. Disagreements: describe evidence and tradeoffs, propose a reversible test, then let the owner make creative/product decisions. Keep reviews technical; harassment, discrimination and hostile behavior are not acceptable.

## 7. Owner setup checklist before inviting collaborator

- [ ] Confirm separate account/permissions and developer handle; do not grant admin or share credentials.
- [ ] Agree the shared base and document who owns active issues. Reconcile unpublished local work with remote `dev` through approved reviews, never a bulk push.
- [ ] Check branch protection/rulesets on `dev` and `main`: PR-only, no force pushes/deletions, independent approval, resolve conversations, owner release gate. See [GitHub protected branches](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches). Enable required status checks only after an always-running gate exists; current path filters can skip docs-only and prototype changes. Initially require the applicable checks by written review.
- [ ] Confirm Pages environment restricts publishing to `main`; preserve one publisher and owner approval. Verify Codeowners after actual collaborator handle is known.
- [ ] Assign distinct worktrees and agree local GPU/ports/build coordination; run a small docs PR together to practice review, then independent gameplay tasks.

This checklist documents proposed settings; it does not claim they are already enabled.
