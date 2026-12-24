# Repository rules for human and AI contributors

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/BRANCHING.md](docs/BRANCHING.md) before editing. Those are the current working agreement for both developers and their agents. The owner-approved `dev` → `main` workflow supersedes the old main-only instructions.

1. Claim a GitHub issue, read its latest comments and acceptance criteria, declare the scope and branch, and avoid duplicate work.
2. Work in your own linked Git worktree based on the latest agreed `dev` revision. Never edit another person's checkout, pinned review build, uncommitted files, or branch. Keep the canonical `dev` checkout for owner-approved integration and dock playtesting.
3. Keep one reviewable change per issue/PR. Coordinate overlapping files, shared contracts, asset imports and toolchain changes before editing. No destructive Git or cleanup operations on shared work.
4. On the shared PC, use independent build/export/cache locations, ports and browser profiles. Reserve the GPU for demanding renders/benchmarks; do not stop unrelated processes or change shared tools without approval.
5. Test the exact candidate through its actual local launch path, record revision, checks and limitations, and move to Manual Review only when acceptance is met. Do not push before explicit owner approval of the candidate. PRs target `dev`, except owner-approved main hotfixes.
6. Owner-approved integration to `dev` is not deployment. Done means ready for the milestone release. Only the owner approves the release PR `dev` → `main`. Do not bypass checks, self-approve, or create another Pages publisher.
7. Preserve existing PRs #28 and #32: no push, rebase, retarget or close without owner direction. Do not create a competing account-handshake or audio-deployment change.
8. No secrets, credentials, personal data, song masters/lyrics, new audio binaries, generated caches, or unauthorized art. Respect licenses, pack budgets and protected AU branding.

For release details, paths, review criteria and hotfixes see [docs/BRANCHING.md](docs/BRANCHING.md). For Project Zero, see the [Glitchport guide](prototypes/project-zero-v2/glitchport/README.md); for arcade, follow its game-specific checklist but use the current branching workflow here.
