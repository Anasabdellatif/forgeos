# Open Questions and Assumptions

**The single register of what this project does not yet know.**

Before this file existed, assumptions and open questions were recorded in six different section
types across five file classes — `docs/product/vision.md`, `docs/domains/domain-map.md`,
`.ai/context/constraints.md`, every task, and every plan — with no index. Nothing could answer
*"what are we still unsure about?"*, and `.ai/contract/discovery.md` §4.3 mandates recording
`undecided: <question>` with an owner while giving it nowhere to land.

That is what this file is for.

## What belongs here

| Kind | Meaning |
| --- | --- |
| `assumption` | Something being treated as true without proof. If it is wrong, work has to change. |
| `question` | Something nobody has decided yet, blocking or not. |

Anything that must be true for the current plan to hold, and that nobody has verified, is an
assumption — whether or not someone wrote it down as one.

## What does not belong here

- A decided matter. That is a decision — `.ai/memory/decisions/`.
- A task. If the answer is "someone must do work", open a task.
- A risk with a known cause and mitigation. That belongs in the plan's `Risks` section.
- A `TBD` in a template. That is an unfilled field, not an open question.

## Rules

1. **Never resolve an entry silently.** Closing one means linking the decision, the task, or the
   answer that closed it, and dating it.
2. **Every entry has an owner.** "The team" is not an owner. An entry with no owner is an entry
   nobody will answer.
3. **State what it blocks.** An open question that blocks nothing is a note; say so, and keep it
   short.
4. **A task or plan may state an assumption locally, but anything that outlives the task belongs
   here.** When a task closes, promote its surviving assumptions into this register.
5. Closed entries stay, with their outcome. The record of what we were once unsure about is the
   most useful part of this file.

## Register

Newest first. Status: `open` · `answered` · `superseded` · `dropped`.

| # | Kind | Question or assumption | Owner | Status | Raised | Source | Blocks | Closed by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 015 | question | Does the POSIX installer work end to end on stock macOS? The validation suite is proven there (002), but the install matrix has no macOS job, so obtain, verify, install, and `check-all` inside the installed project have never run on it | blueprint maintainer | open | 2026-12-26 | closing question 002 | the installer claiming macOS, and **M-22** Homebrew | — |
| 013 | question | `guard-discovery` counts only word markers, so a project whose context is written in bracket style (`[the project name]`) opens the gate while `check-placeholders` still reports it blocking — reproduced in a sandbox: hook exit 0, checker 3 blocking. The hook documents the tradeoff deliberately, to avoid a second home for the bracket regex | blueprint maintainer | answered | 2026-08-28 | M-19.14 pre-public audit | any adopter who fills context in bracket style rather than `TBD` | v1.15.10, 2026-08-28 — one detector, not two: the hook now runs the project's `check-placeholders --fail-on-blocking` and takes its verdict, failing closed when that checker is missing or answers without a count. Bracket-style context went from exit 0 to exit 2 while docs stay permitted; two cases per shell pin both |
| 012 | question | Five paths carried no `.gitattributes` rule — `LICENSE`, `.editorconfig`, `.gitattributes`, `.gitignore`, `*.example` — so their bytes followed each platform's default: adopters received CRLF on Windows and LF on Linux, and the same tag built different artifacts | blueprint maintainer | answered | 2026-08-27 | M-19.7 artifact proof | byte-reproducible releases, and adopter consistency | v1.15.7, 2026-08-27 — `.gitattributes` pins all five to `eol=lf`, which is what `.editorconfig` `[*]` already required; 0 of 215 tracked paths now inherit the platform, and a release self-test case per shell fails by name if one ever does again |
| 011 | question | Which field discoveries from adopted projects are approved for publication, and by whom — the anonymization rule is written but no report is cleared yet | blueprint maintainer | answered | 2026-08-26 | M-19.1 launch contract | the field-reports index (M-19.5) | v1.15.9, 2026-08-28 — `docs/field-reports.md` **is** the cleared set: ten entries, published since v1.15.5, each describing what broke in ForgeOS and naming no project, client, repository, route or person. The maintainer clears an entry by writing it there under that rule |
| 010 | question | Does the repository go public under its current name, accepting a later rename and redirect, or does the rename precede publication? | blueprint maintainer | answered | 2026-08-26 | M-19.1 launch contract | the publication step after M-19.6 | v1.15.8, 2026-08-28 — the rename precedes it: renamed to `Anasabdellatif/forgeos` while private, tag and release intact, visibility unchanged |
| 009 | question | `check-state-freshness` reported OK under CI's shallow checkout, so the state line proved nothing on every push — measure it, or say it cannot be measured? | blueprint maintainer | answered | 2026-08-25 | M-18.1, found while fixing the ShellCheck failure | the persistence gate's only mechanical signal | v1.15.1 — the checker refuses to guess and the check-all jobs fetch full history |
| 008 | question | `check-structure.ps1` detects undeclared files and `check-structure.sh` does not — a POSIX-only run never sees an orphan. Fix the gap or drop the feature? | blueprint maintainer | answered | 2026-08-25 | M-18, found when two new scripts were reported on Windows only | validation parity, and anyone maintaining from Linux | v1.15.10, 2026-08-28 — the POSIX half scans the same roots, extensions and exclusions, prints the same block and carries the count in the same summary line. Reported, not gating, on both: Windows never failed on one either. One case per shell creates an undeclared file and asserts it is named, counted, and still exit 0 |
| 007 | assumption | A seed file is safe only while it is empty — any seed file this repository will ever fill needs a template override BEFORE it is filled | blueprint maintainer | open | 2026-08-25 | M-18 artifact boundary | the next seed file someone fills | — |
| 006 | assumption | Managed context keeps a real task at or under 50% of an unmanaged run's tokens — claimed, never measured. First data point, M-23 Slice 1 (2026-09-11), covers the session launcher alone: `forgeos brief` 566 tokens against `forgeos prompt` 2,429 (UTF-8 bytes / 4), a 4.3x cut on that one input. Second data point, same day, from one adopted project (three cold-session brief trials): the brief measured ~650 tokens and the fair cut against the `prompt` paste block was about 1.5x — smaller than here, because that project's `Do not` list and paths are longer. Both measure the launcher only. Third data point, 2026-09-12, is whole-session and negative: one large database-implementation session on an adopted project started from a brief within budget and still reached its usage limit — broad specification reads, four migrations, a rehearsal run twice, full validation run more than once. The launcher cut does not bound the session; `.ai/contract/economy.md` §4 (the large-session protocol) is the response and is itself unmeasured. The whole-session comparison is still unmeasured, and no 10x or whole-session figure may be claimed | blueprint maintainer | open | 2026-08-25 | M-17 packaging decision | the efficiency claim on the public README (M-20) | — |
| 005 | question | `.ai/memory/open-questions.md` seeds from this filled file (no `seedTemplates` override), so these rows travel into a fresh adoption's register — add an override? | blueprint maintainer | answered | 2026-08-25 | M-17 persistence step | register hygiene of any adoption seeded after 2026-08-25 | seedTemplates override, v1.15.0 — the source-only distribution decision |
| 004 | question | Where does the release workflow live so it does not travel to adopters — a portable-set exclusion, or outside `.github/workflows/`? | blueprint maintainer | answered | 2026-08-25 | M-17 packaging decision | M-18 release artifacts | `distribution.sourceOnly`, v1.15.0 — same decision |
| 003 | question | Is the ForgeOS name available where it matters — GitHub repository and organization, npm, domain? The GitHub half is settled (the repository is `Anasabdellatif/forgeos`); npm and the domain are unchecked | blueprint maintainer | open | 2026-08-25 | M-17 packaging decision | **M-22 installability**: the npm/npx channel cannot ship until the name resolves. Raised from a branding preference to a shipping gate by the 2026-08-28 maturity-bar decision | — |
| 002 | assumption | The POSIX half runs on macOS (bash 3.2, BSD userland) without changes — never exercised there. **Exercised 2026-12-26 and false as stated:** on stock macOS `check-all` aborted before running a check and the self-test passed 182 of 251 (no `mapfile`, no `declare -A`, no `${var,,}`, empty arrays unbound under `set -u`, GNU-only `date -d` and `find -printf`). `scripts/lib/compat.sh` and guarded expansions close it: 251 of 251 and 12 rows green by hand on one machine (bash 3.2.57, arm64), and unchanged on Ubuntu 24.04 bash 5.2. | blueprint maintainer | answered | 2026-08-25 | M-17 packaging decision | **M-22 installability**: no Homebrew formula before a macOS CI job proves the platform, and the support matrix ForgeOS may publicly claim | 2026-12-26 — false as stated, then made true: the `macos` job ran `/bin/bash` 3.2 green on the pushed branch (Validate Blueprint run 51984565883, nine of nine jobs). The installer on macOS is a separate question: 015 |
| 014 | question | In a git repository that has been initialised but carries no commit, `project-status --json` embeds a two-line branch value and the JSON it prints is invalid. Present in v1.20.0 as well, so v1.20.1 did not introduce it. Found while verifying a release on a disposable copy | blueprint maintainer | answered | 2026-09-30 | release verification | `scripts/command/project-status`, both shells | 2026-12-26 — `rev-parse HEAD` echoes the word HEAD in such a repository and then fails, and the POSIX engine appended its fallback as a second line; the PowerShell engine printed valid JSON but reported a commit named "HEAD". Both now read the commit with `rev-parse --verify --quiet` and the branch with `symbolic-ref`, so the branch is reported and the commit is `unknown`; `forgeos version` read the commit the same way and is corrected too. One case per shell pins it, and fails against the unfixed POSIX engine. The PowerShell half is exercised by CI only |
| 001 | question | Does the CLI earn npm distribution, or do checksummed artifacts plus the scripts suffice? | blueprint maintainer | answered | 2026-08-25 | M-17 packaging decision | M-21 and M-22 | 2026-08-28, owner decision — it earns it: npm/npx is a declared installability channel in M-22, alongside the CLI in M-21. Artifacts plus scripts are no longer judged sufficient for a public launch. Shipping it still waits on question 003 |
| TBD: 001 | TBD: `assumption` or `question` | TBD: state it so it can be answered yes or no | TBD: a person | TBD: `open` | TBD: YYYY-MM-DD | TBD: task, plan, discovery phase, or review | TBD: what waits on it, or `nothing` | TBD: decision path, or `—` |

## Example of a filled row

Not project data — a shape reference. See `examples/discovery-example.md` for two in context.

| # | Kind | Question or assumption | Owner | Status | Raised | Source | Blocks | Closed by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 004 | question | Which payment provider, given the region? | product owner | open | 2026-08-03 | discovery phase 3 | subscription billing task | — |
| 003 | assumption | No downstream consumer reads the per-line refund amounts | implementer | answered | 2026-08-01 | plan step 4 | schema change | verified in review, 2026-08-02 |
