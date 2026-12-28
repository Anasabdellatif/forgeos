# Current State

**The session starts here.** Refresh at every close, handoff, and final report. Rules: `.ai/contract/economy.md`.

## Position

- Now: unreleased work on top of v1.20.1, no version bump. Merged to `main`: the POSIX half runs
  on stock macOS (bash 3.2, BSD userland) through `scripts/lib/compat.sh`, proven by a `macos` CI
  job, and the two gates resolve symlinks and doubled slashes before deciding whether a file is
  inside the project. This change: `project-status --json` is valid in a repository with no commit
  (Q-014), pinned by one case per shell — 252 cases, CI nine of nine green on the pushed branch.
- Next: M-23 row 8 — a second adopted project resuming from `forgeos brief` and files alone.
- Blocked by: none
- Watch: Q-015 (installer on macOS) gates Homebrew; Q-003 (npm name); Q-006 protocol unmeasured.
  The `macos` job was once cancelled for lack of a hosted runner; that is capacity, not the code.

## Last known good

- Commit: the v1.20.1 release commit — this history begins at the public launch.
- Validation: check-all 12 rows green; selftest 251/251 both shells, case lists identical.

## Gates

- Discovery: **closed** — blocking markers present; code writes refused.
- Governance: `.ai/context/governance.json` — codeAuthorized true.

## Rules for this file

- Under 30 lines, loaded every session. Point, never narrate — link instead of restating.
- Trigger-only file list: `.ai/contract/economy.md` §1. Unknowns: `.ai/memory/open-questions.md`.
