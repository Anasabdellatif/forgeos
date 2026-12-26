# Roadmap

ForgeOS is in **public preview**. This page says what is being worked on, what is deliberately not
being built, and what would have to be true before anything on the "later" list starts.

It is a direction, not a set of dates. Nothing here is a commitment, and nothing here is for sale.

## Where the project actually is

The engineering core is the mature part: governed write permissions, narrow implementation windows,
cross-shell parity enforced by CI, a self-test suite whose two halves must run the same cases in the
same order, evidence-based validation, and a distribution model that has survived real adoptions
without overwriting a project's own work. That part is done, released, and green.

The younger part is the product surface. The command layer now answers the question a person asks
at the start of a session — *where is this project, and what is the next safe thing to do?* — and
two installer channels are Proven. What remains younger than the engineering is everything built on
top: package-manager channels, a dashboard, the website, and the proof that comes from driving many
projects rather than a few.

**The gap is the product, not the engineering.** That is what this roadmap is about.

## The bar for going public

The technical readiness review passed every criterion the launch contract names; the maturity bar
set after it is recorded in the project decision log.

**The visibility switch has been taken**, by an explicit owner decision: launch as a clean snapshot.
Development continues in a private repository, and the public repository carries a verified snapshot
with a fresh history. The switch changed where the code is visible, not what is proven — the three
capability tracks below are still tracked against their declared criteria:

| Track | Today | Phase that raises it |
| --- | --- | --- |
| Installability | ~85% | M-21, M-22 — installers Proven; package managers deferred with blockers named |
| Project Command Center | **~100%** | M-20 — complete, 16 of 16 declared criteria met |
| Driving a real project end to end | ~60% | M-23 |

The percentages above are the **live** figures, updated as criteria are met; the decision record that set the bar defines the method and is dated history, not a tracker.

**How a percentage is computed, so it cannot become a mood:** each track below declares a fixed list
of criteria before its work starts. The percentage is **criteria met ÷ criteria declared**. 95% means
at most one declared criterion outstanding, and the roadmap must name which one.

## Done

- **Public preview surface.** Trust files, an audited front page, an upgrade guide, an anonymized
  field-reports index, and a public-surface checker promoted from advisory to gating.
- **Release packaging.** A source-only workflow that builds from a tag and publishes a checksummed
  artifact; exercised on real releases. The same tag builds byte-identical archives on Windows and
  POSIX, so a published checksum is reproducible rather than merely recorded.
- **Cross-platform consistency.** The discovery gate and the placeholder checker share one detector,
  and both shells report undeclared files.
- **The brief pays its own budget.** `forgeos brief` measures what it is about to print and
  drops optional content whole, in a fixed order, naming what it dropped. Mandatory content is
  never touched, and a mandatory-only overflow is reported rather than truncated. The figure is
  UTF-8 bytes over four, labelled an estimate everywhere it appears.
- **One mandatory-rule contract in both shells.** The prohibition list handed to a session was
  parsed differently on PowerShell and POSIX: a tab-indented rule was dropped on one shell,
  `when-not` matched case-sensitively on one and not the other, and a padded separator sent a
  well-formed rule down the malformed path. All three were reproduced on a shared fixture before
  being changed, and output parity is now asserted case by case rather than by matching test names.
- **The install matrix is adopter-safe.** Its two jobs skip where the source-only release builder is
  absent, so an adopted project no longer inherits two jobs it could never pass. Reported green on
  one adopted project after its update, by its owner.

Still outstanding from that work: a documented compatibility matrix — which adopted versions can
upgrade to which.

## M-20 — Project Command Center: contract and read-only status engine

**All sixteen declared criteria are met.** `scripts/command/README.md` is the contract.
`project-status` reports where the project is — the ten-section `map`, now with slice ages — and
what to do next: the recommendation, a governance-window draft, a validation plan, and a copy-paste
implementation prompt assembled from those three, all in both shells.

**16 of 16 is the declared list, not the finished product.** The percentage is criteria met ÷
criteria declared, against a list fixed before the work started; it says this phase delivered what
it promised, not that a command centre could not be better. What is honestly unproven here is the
same thing unproven everywhere else on this page: it has been exercised on this repository and on
one adoption, not on many projects with many shapes of roadmap.

Read-only throughout, including the drafts: it writes nothing, and it never authorizes code. Opening
a governance window stays a human act; the engine *drafts* the window a slice needs, and a person
opens it. That is asserted rather than promised — the JSON carries `canModifyFiles`,
`canAuthorizeCode` and `canOpenGovernanceWindow`, all `false`, plus `canApplyAutomatically` on the
draft itself, and a self-test case fails if any is not.

Machine-readable first — the status contract is the foundation every later surface reads, so it
stabilizes before anything is built on top of it.

Declared criteria:

| # | Criterion | Met when | Status |
| --- | --- | --- | --- |
| 1 | `status` command | Runs in both shells, reads project state without writing | **done** |
| 2 | JSON output contract | Versioned schema; `--json` puts JSON on stdout **alone**, human text to stderr | **done** |
| 3 | Human-readable output | The same facts, legible without a parser | **done** |
| 4 | Repository state summary | Branch, version, validation verdict, ledger freshness, drift | **done** |
| 5 | Project map | Directories and ownership as they actually are | **done** — ten sections |
| 6 | Architecture map | Read from `docs/architecture/` and the decision records | **done** |
| 7 | Data model map | Read from `docs/domains/`, reported as unknown when absent | **done** |
| 8 | Requirements map | Read from `docs/product/`, with unfilled markers counted | **done** |
| 9 | Task map | `inbox → active → completed`, with blocked work named | **done** — counts, active names, most recent completed |
| 10 | Active/completed slice map | Which slices are open, which closed, and since when | **done** — `activeAge`, `mostRecentCompletedAge` and `ageSource`, read from git and reported `unknown` when git cannot answer |
| 11 | Next-slice recommendation | The smallest slice whose preconditions are already met | **done** — partial rows before unstarted ones, lowest number within a status, rows with an unmet declared prerequisite skipped and each skip reported |
| 12 | Governance window recommendation | The narrow window that slice needs, drafted not opened | **done** — `governanceDraft`, with `canApplyAutomatically` false and every drafted path proven to exist |
| 13 | Validation plan | What must pass before that slice can be called done | **done** — narrow and full, each entry naming a script that exists |
| 14 | Copy-paste prompt | An implementation prompt generated from repository state | **done** — `generatedPrompt`, deterministic, with the prohibitions that never drop |
| 15 | Progress percentages | Computed from files, never typed by hand | **done** — read from the decision, never computed |
| 16 | No automatic code authorization | A self-test case proves the engine cannot open a window | **done** — asserted by a self-test case |

## M-21 — CLI and local command surface

**All eleven declared criteria are met.** A `forgeos` command wrapping the engine that already
exists, with dry-run as the default on everything that writes and JSON where a caller needs to parse.

The CLI wraps the sync engine, it does not replace it. That engine carries fifteen versions of
proven behaviour and the self-test cases that pin it; ergonomics are not a reason to discard that.
`status` and `next` route to `project-status` and are asserted byte-identical to it, which is what
keeps one answer in one place.

The declared criteria below were written as prose before the work started and are unchanged in
substance; they are a table now so the command centre can read their status the way it reads M-20's.

`status`, `next`, `doctor` and `version` read. **`adopt` and `update` are the two commands that can
write, and only when asked**: both delegate to `sync-blueprint`, whose own default has always been to
report rather than write, so a bare invocation of either is a dry run and `--apply` is the writing
mode. `--force` is never passed and never exposed — it is the flag that would overwrite a file the
adopting project had customized, and a wrapper quietly offering it would undo the guarantee the sync
engine exists for.

`adopt` brings ForgeOS into a project that does not have it; `update` refreshes one that does, and
**refuses a target that has never adopted** rather than quietly performing a first-time seeding under
a word that promises only a refresh. The two share one delegation block, so they cannot drift apart.

**11 of 11 is the declared list, not a finished CLI.** It is a local command surface that lives beside
what it wraps; putting a `forgeos` executable on a PATH is M-22's problem, not this one's.

| # | Criterion | Met when | Status |
| --- | --- | --- | --- |
| 1 | `status` command | Exists in both shells, wrapping the engine | **done** |
| 2 | `doctor` command | Exists in both shells | **done** |
| 3 | `version` command | Exists in both shells | **done** — reads blueprint.version, and reports the release as unknown rather than inferring it from a tag |
| 4 | `adopt` command | Exists in both shells, wrapping the sync engine | **done** — delegates to sync-blueprint, never passes `--force`, and copies none of its logic |
| 5 | `update` command | Exists in both shells, wrapping the sync engine | **done** — the same delegation as `adopt`, with a precondition: it refuses a target that has never adopted |
| 6 | Dry-run is the default | Every writing command reports before it writes | **done** — `adopt` is the only writing command and a dry run is what it does unasked; a case pins it, and `update` must inherit the same default |
| 7 | `--json` for `status` and `doctor` | Machine-parsable, on stdout alone | **done** — plus `next`, which the same wrapper exposes |
| 8 | House exit codes | `0` reported, `1` could not run, `2` refused by a gate | **done** — `2` is never emitted, and the contract says so |
| 9 | `doctor` reports its prerequisites | Shell version, JSON reader capability, git presence, hook wiring, line-ending policy | **done** — nine rows, five of them required |
| 10 | Clear first-run diagnostics | A failed prerequisite names itself and what to do about it | **done** — proven by a fixture with the engine removed |
| 11 | Self-test parity | Identical case labels and order on both shells | **done** |

## M-22 — Installability channels

**The architecture is decided; five channels are Proven, the rest deferred or declared.**
The architecture contract is recorded in the project decision log.

**Installable means verifiable, not convenient:** a user can obtain a specific version, confirm it is
the one published, and run `forgeos` against their own project — without executing anything they have
not had the chance to read. Convenience is not on that list; a channel that is convenient and
unverifiable is a liability with good ergonomics.

Each channel sits on one rung, and **the rung is a claim about evidence**: *Proven* (a job or case
fails if it breaks) · *Working* (done by hand, written down) · *Declared* (contracted, not built) ·
*Deferred* (not built, blocker named) · *Refused* (would break a rule).

| Channel | Rung | Blocker |
| --- | --- | --- |
| Release artifact — download, verify checksum, extract, sync | **Proven** | — |
| Source clone — clone, discard history, init | **Proven** | — |
| Local `forgeos` command | **Proven** | — |
| PowerShell installer — downloaded, **read**, then run | **Proven** | — |
| POSIX installer — downloaded, **read**, then run | **Proven** (Linux) | macOS still unclaimed — no macOS job in the install matrix (015) |
| Docker or devcontainer — pinned digest | Declared | none; low priority |
| npm / npx | **Deferred** | question 003 — the name is unchecked |
| Homebrew | **Deferred** | question 015 — the platform is proven, the installer on it is not |
| Scoop · Winget | **Deferred** | no demand yet; Winget also needs a public release cadence |
| GitHub template · GUI installer | **Refused** | a template forks a repository, not a version; a dashboard is already declined below |

**The first public version needs the three Proven channels plus one documented, checksum-verifying
installer.** Everything else ships as *deferred with its blocker named*, because a channel silently
missing reads as an oversight while a channel named as deferred reads as a decision.

Declared criteria — the list the paragraph above fixes, in the table shape the command centre reads.
Each row restates a rung already earned in the channel table; the ladder, not this table, is the
evidence:

| # | Criterion | Met when | Status |
| --- | --- | --- | --- |
| 1 | Release artifact channel | Download, verify checksum, extract, sync — a job fails if it breaks | **done** — Proven |
| 2 | Source clone channel | Clone, discard history, init | **done** — Proven |
| 3 | Local `forgeos` command | Wraps the engine in both shells | **done** — Proven, M-21 |
| 4 | One checksum-verifying installer per claimed platform | Downloaded, read, then run; fails closed on a mismatch; exercised by the install matrix | **done** — PowerShell and POSIX (Linux) Proven |
| 5 | Every other channel deferred with its blocker named, declared, or refused | No channel is silently missing from the table above | **done** |
| 6 | Safety criteria pinned by tests | The seven criteria below each carry a case | **done** |

macOS stays outside this list on purpose: the POSIX installer claims Linux, and a criterion for a
platform no install job runs would be a criterion nothing can fail.

**Both installers exist and are Proven.** `scripts/install/install-forgeos.ps1` writes two shims on
Windows; `scripts/install/install-forgeos.sh` writes one executable launcher on Linux. Same contract
either way: they fetch nothing, never change PATH — the line is printed for you to add — verify a
`.sha256` when one sits beside the source and **fail closed on a mismatch**, refuse `--force` by
name, and remove only the file they wrote. Dry run is the default for both.

**The install matrix runs, and both channels are Proven.** `validate.yml` carries two jobs —
`install-windows` and `install-posix` — that build a release artifact, refuse a corrupted one,
install from the good one, answer `version` and `doctor` through the shim or launcher, adopt a
fresh project through it, run `check-all` inside that project, and require a customized file to
survive an update. That is all five conditions the ladder names, and the full matrix ran green on
all eight CI jobs.

**In an adopting project the matrix skips instead of failing.** `validate.yml` is portable, but the
builder those two jobs start from is source-only, so adopted projects inherited two red jobs they
could never turn green. Each job now records whether its builder is present, right after checkout,
and every later step runs only when it is; elsewhere the job ends green with a notice. Here the
matrix runs exactly as before, and the release self-test fails if a step escapes the guard.

The promotion was earned by that run rather than by writing the tests, which is the distinction the
ladder exists to keep. The matrix earned it the hard way too: it failed three times first, and each
failure was real — a POSIX builder invoked on a Windows runner producing a three-file artifact, a
quoting rule applied to the wrong invocation style, and finally a genuine product defect where the
installer's `Get-FileHash` is unavailable to a PowerShell 5.1 child launched from pwsh 7.

**macOS remains unclaimed by the installer**, because no install job runs there. Condition 5 is
*every platform the channel claims*, and the POSIX installer claims Linux and says so in its own
usage text. Open question 015.

**The POSIX installer claims Linux and does not claim macOS.** The validation suite now runs on
stock macOS in CI (question 002, answered), but the install matrix has no macOS job (question 015).
The installer very probably works there; "probably" is not a rung, and the installer says so in its
own usage text rather than leaving the reader to assume.

Safety criteria, non-negotiable and each pinned by a test:

- **No unsafe remote script pipe.** No `curl \| bash`, no `iwr \| iex`, at any layer. The project's
  own hook refuses that command shape and a product may not ask users to do what its hook refuses.
- **No silent overwrite of project-owned files.** The existing guarantee, extended to every channel.
- **Dry-run mode** on every channel that writes.
- **Rollback and backup**: adoption and upgrade land as one revertible commit, and the path back is
  documented rather than implied.
- **Checksum verification** available and documented for every downloadable channel.
- **No hidden telemetry.** Nothing is collected, so there is nothing to disclose or opt out of.
- **Upgrade flow for adopted projects** works from every channel, not only from a clone.

## M-23 — End-to-end field adoption

The proof that ForgeOS drives a project rather than only protecting one. A real project, adopted and
driven through the full loop, with the findings written up under the existing anonymization rule.

Declared criteria:

| # | Criterion | Met when | Status |
| --- | --- | --- | --- |
| 1 | Project discovery from existing files, not from an interview alone | The context files are filled from the codebase, with evidence | not built |
| 2 | Requirements reconstructed into `docs/product/` from what the code and the owner actually say | The product docs match what the owner confirms | not built |
| 3 | Architecture documented in `docs/architecture/` and matching the code | A reviewer finds no contradiction between the two | not built |
| 4 | A programmer specification a new contributor can implement from | A slice is implemented from the spec alone | not built |
| 5 | Data model documented in `docs/domains/` | The documented model matches the schema | not built |
| 6 | Work delivered as small implementation slices, each with acceptance criteria | Three slices closed with criteria checked individually | not built |
| 7 | Completion recorded per slice, with evidence, in the task record | The closure gate passes on real records | not built |
| 8 | **No context loss between sessions** — a new session resumes from files alone | A cold session continues correctly without recollection | partial — three consecutive cold sessions on one adopted project each resumed from `forgeos brief` and the repository files alone, selected one unblocked slice, and closed it with local validation; a second adopted project has not yet done the same |
| 9 | The next prompt generated from repository state, not composed by hand | `forgeos prompt` produces the session package that starts a real slice | done — the brief form (`forgeos prompt --brief`) started three real slices on one adopted project; the full `prompt` form was not used in the field |
| 10 | The full loop `/start-task → /implement → /review → /finish-task` run end to end on a real slice | Every stage leaves its record | not built |
| 11 | The three never-dispatched roles exercised: `product-analyst`, `data-reviewer`, `release-manager` | Each produces its artifact on a real slice | not built |

**Definition of done for the field adoption:** three consecutive real slices are opened, planned,
implemented, reviewed and closed through the loop, in separate sessions, with every session
resuming from the repository rather than from recollection — and the defects that surfaced are
closed and pinned by permanent cases, as every previous field finding has been.

**Field evidence so far (2026-09-11).** One adopted project ran three consecutive cold-session trials of
`forgeos brief`, each with the verdict `BRIEF_TRIAL_SUCCESS`. Every session was cold,
started from `forgeos brief` and never from `forgeos prompt`, resumed from repository files alone,
selected and completed one small unblocked slice, validated locally, and committed locally only; no
push, deploy, tag, or visibility change happened. What that proves is cold-session resume on one real
adopted project — not broad adoption, and not this phase's definition of done. Measured on that
project: the brief is ~650 tokens, about 1.5x smaller than the `prompt` paste block it replaced;
the whole-session token comparison remains unmeasured (open question 006), and one later large
implementation session on a second adopted project (2026-09-12) reached its usage limit despite
starting from a brief within budget — the launcher cut does not bound the session, so `economy.md`
§4 now states a large-session protocol, itself unmeasured. The one repeated
friction: when the roadmap's next capability was blocked by an owner-side decision — visibility,
DNS, hosting, secrets, push or deploy authorization — the brief named the capability and not the
blocker, and each session spent 6–9 targeted reads finding out. The brief now prints the blocker
and either names a task record already waiting in `.ai/tasks/inbox/` or says that no safe unblocked
alternative was found; it still invents nothing. What remains for this phase: a second adopted
project resuming the same way, the three never-dispatched roles, and the slices that the owner-side
blockers on that project currently prevent.

## M-24 — Public launch hardening

The visibility switch was taken by an explicit, separately authorized owner decision — a clean
public snapshot with a fresh history, while development continues privately. Hardening continues
after it, not instead of it:

- Re-run the readiness review against the raised bar, not the original one.
- Re-check every public numeric claim: the checker already does this on every run.
- Confirm the three tracks' percentages from their declared criteria lists, naming any outstanding
  criterion.

## M-25 — Project Ingestion Layer

ForgeOS governs how agents work; it did not yet say how a project's own documents become something an
agent can use cheaply. Where a project already carries governing documents — a client specification,
developer documents, a data model — an agent must not ask the owner for values those documents
already state, and must not re-read whole specifications every session to find them. This phase turns
governing documents into compact, cited maps under `.ai/product/`, read first; a project with no
governing documents prepares discovery records there instead, before implementation.

Two modes, decided by what the repository holds: **with governing documents** (seven product
intelligence maps) and **discovery required** (six discovery records). The procedure is
`.ai/workflows/ingest-project.md`; the templates are in `templates/project-intelligence/`.

| # | Criterion | Met when | Status |
| --- | --- | --- | --- |
| 1 | Slice 1 — workflow, templates, and an informational check | The workflow and thirteen templates ship, and the ingestion check reports the mode and map coverage on both shells without gating | done — 2026-09-14, selftest 216 of 216 on both shells |
| 2 | Slice 2 — command automation | `forgeos ingest`, or `status` and `brief`, surface ingestion state, and a slash command routes to the workflow; requires #1 | not built |
| 3 | Slice 3 — gating, once proven on adopters | The check can fail validation for a documented project with no maps, after at least one adopter built its maps through the workflow; requires #2 | not built |

## M-26 — Project Intake, Forecast, and Next Prompt

The ingestion layer detects whether a project has governing documents or needs discovery. The next
product layer must turn that signal into an owner-friendly forecast and a paste-ready next prompt.
The direction is recorded in `docs/product/project-intake-and-forecast.md`.

This phase is explicitly for programmers and non-programmers: it should help a project owner with a
business file bundle, a founder with only an idea, a developer with a codebase, and an AI agent that
needs the smallest sufficient context. It must not become a hosted service, telemetry layer, or
automatic authorization engine.

Declared criteria:

| # | Criterion | Met when | Status |
| --- | --- | --- | --- |
| 1 | Project mode taxonomy | The command layer distinguishes governing-docs, discovery-required, codebase-reconstruction, website, and enterprise-system modes with confidence and evidence | done — 2026-09-15, `forgeos intake`, from names and sizes only, pinned by self-test fixtures on both shells |
| 2 | Forecast report | A read-only command reports product, architecture, data, governance, implementation, and token-economy readiness without writing files | done — 2026-09-15, the forecast block of `forgeos intake`, human and JSON |
| 3 | Next prompt generator | The generated prompt changes by mode and blocker, and names exact read targets, prohibitions, validation, and commit/push policy | not built |
| 4 | Token-risk routing | The forecast warns when docs, briefs, always-loaded files, or large sessions threaten context budget; no fixed token-saving multiplier is claimed | partial — the intake token-risk line weighs always-loaded bytes, governing documents over 200 KB, and unmapped governing documents; briefs and large sessions are not yet weighed |
| 5 | Non-programmer path | A project with only an idea receives a discovery prompt and minimum context-file plan instead of implementation instructions | not built |
| 6 | Governed-docs path | A project with specifications receives a map-building prompt and does not ask the owner for values already in source documents | not built |
| 7 | Field proof | At least three adopters exercise the report: one website, one governed enterprise project, and one weak-doc/codebase case | not built |

## Not being built

Each of these was considered and declined; the reasoning is recorded in the project decision log
(records predating the public launch live in the development line):

- **Telemetry or analytics of any kind.** Nothing is collected, so there is nothing to opt out of.
- **An installer that executes remote code.** The project's own hook refuses that command shape.
- **A hosted service, paid tier, or team governance product.** Not while the open core is still
  proving itself in public.
- **Agent orchestration, app templates, or an integration marketplace.** Adjacent, and not this.
- **Renaming the paths.** The repository is now `forgeos`, decided before public visibility rather
  than after — a rename costs a redirect while a project is private and costs every adopter's URL
  once it is not. The paths inside it keep the engineering name: `blueprint.version`,
  `sync-blueprint`, `blueprint-manifest.json`. Adopting projects invoke those by path and record
  that filename, so renaming them is a breaking change that renaming the page never was.
- **Any public claim without an artifact behind it.** Including on this page.

## What is honestly unproven

- **The installer on macOS.** The POSIX half did not run on stock macOS and now does, proven by a CI
  job on bash 3.2. The install matrix has no macOS job, so the installer still does not claim the
  platform (question 015).
- **The full work loop on a second project.** It has run end to end on this repository's own
  slices, and three cold sessions on one adopted project started from the generated brief and each
  closed a slice; no second adopted project has done the same, and three roles are still undispatched.
- **Whole-session token economy.** Only the session launcher is measured: the brief is 4.3x smaller
  than the full package here and about 1.5x smaller on the one adopted project that measured it.
  Nothing says what a whole managed session costs against an unmanaged one.
- **Scale.** This has been proven on real projects, not on many projects at once.

That list is kept current on purpose. A roadmap that only lists strengths is marketing.
