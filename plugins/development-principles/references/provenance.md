# Development Principles — Provenance & Context

Companion to the `development-principles` plugin. The principles are split across
the 13 skills in `../skills/`; this document records **where they came from, how
they were collected, and what was deliberately left out** — so they are
auditable, re-derivable, and honest about their own coverage.

**Compiled:** 2026-07-24 (working session begun 2026-07-23).
**Scope of the compilation:** every source available at the time — a persistent
memory store plus the author's own git repositories.

---

## 1. Why this exists

The author (Rocne) holds a consistent, strongly-felt set of development
principles that he applies and re-states across every project — single
ownership, intentional placement, principled decisions, leaning on established
tools, proving work through CI, and so on. Before this compilation they were
**never written down in one place**: they lived as behavioral memory and were
diffused, project-specifically, through the docs of several repos.

The goal was to **distill the portable core into project- and language-agnostic
principles** (now packaged as this cross-agent plugin of modular skills). This
provenance file exists because a distilled doc hides its sources by design, and
that trail is worth keeping.

## 2. How it was collected

1. **Started from the observation that no single canonical doc existed** — the
   closest artifact was one memory entry (`design-philosophy`), which held ~5 of
   the principles; the rest were scattered.
2. **Swept the persistent memory store** — the full principle-cluster (11
   entries; see §3).
3. **Swept the author's own git repositories** under `~/git/rocne/` — read the
   principle-bearing docs in full, grepped the rest for principle language, and
   read anything that surfaced.
4. **Distilled** into a first draft (rev 1), organized by theme rather than by
   source.
5. **Iterated under the author's line-by-line review** (revs 2–3; see §6).

The compilation is *distillation*, not transcription: overlapping statements
from different sources were merged into one principle, and each principle was
rewritten to be portable (see §5).

## 3. Sources

### Persistent memory store
Claude's file-based memory for this author — `feedback`-type entries capturing
corrections and confirmed working preferences accumulated over prior real
sessions. The principle-cluster, and what each contributed:

| Memory entry | Contributed |
|---|---|
| `design-philosophy` | The core five: single ownership, unified I/O, code-smell vigilance, libraries-over-hand-rolling, follow-conventions |
| `pull-requests-always` | Trunk-based, PR-always, Conventional-Commit titles |
| `develop-with-cicd` | CI-green-on-PR as the done-gate; wire early; edges gate what they claim |
| `tests-verify-intent` | Assertions from design/requirements, never contrived-green; suite evolves |
| `deletion-is-the-last-step` | Migration ordering: delete only after the replacement is live+green |
| `prerelease-no-backwards-compat` | Pre-1.0 breaks land clean; crossing to 1.0 is deliberate |
| `dont-manufacture-forks` | Decide what a principle already settles; surface only genuine forks |
| `record-retractable-rulings` | Record a reversible call as a ruling, counter preserved; additivity = "safe" |
| `scoped-principles` | Scope a principle to its subject; content-not-mechanism; the "gospel reflex" |
| `state-novelty-precisely` | Name commodity as commodity; locate the real value exactly |
| `wrapper-is-not-evidence` | Evidence discipline — a throwaway prototype is not authority |

### Git repositories

| Repo | Coverage | What it contributed |
|---|---|---|
| **dot-dagger** | Read in full (`CLAUDE.md`, `CONTRIBUTING.md`) | "Engineer above scale" philosophy; canonical value resolution; trunk/PR/Conventional-Commit contract |
| **gostow** | Read in full (`CLAUDE.md`) | Deep-module design; the testing-hazard vein (vacuous pass, coverage≠inputs, vacuous fixture, oracle-wins); Rule of Three; single-source-of-truth with both-directions assertion |
| **sorta** | Read in full (`CLAUDE.md`, `docs/PHILOSOPHY.md`) | Scope discipline (build only what's needed, leave-open-open); three-kinds-of-not-now; don't-silently-resolve (surface conflicts/gaps); inference-vs-invention; don't silently comply/override |
| **release-ci** | Swept (`docs/DESIGN.md` + reference docs) | "State each contract once, assert in CI"; real-artifact-over-placeholder; "ergonomically consistent, not minimal"; separation-of-concerns |
| **time-cost** | Swept (`README`, `NOTES`) | Confirmed: derived-not-hardcoded; surface-all-errors-at-once; single-owner placement |
| **hud** | Swept (`README`, `SPEC`, `STATE`) | Confirmed only: follow CLI conventions, color-on-TTY-only, cross-platform, single binary — no *new* principle |
| **fable-surprise** | Swept (`README`, `NOTES`) | Confirmed only: fit the solution to real scale/context; follow familiar conventions |
| **dstow** | Via memory + prior reads | Intentional-placement/naming (DESIGN "C1": a name carries whatever context its location doesn't); the spin-out concept behind the 4th "not now" |
| **dotfiles** | **Surface-swept only** | Not deep-read; surface looked project-specific (stow scaffolding). See §7 open items. |

### Excluded sources
Third-party clones under `~/git/` that are **not the author's projects** —
`matpocock/skills`, `gitleaks`, `agent-extensions` — were treated as out of
scope and not mined.

## 4. Source map (principle → origin)

Where each skill traces back to. Most principles are **convergent** —
independently re-stated across several sources, which is the main evidence
they're genuinely core rather than incidental.

- **single-ownership** — `design-philosophy` + dot-dagger (canonical resolution)
  + gostow (single source of truth) + sorta §6 (same shape once) + time-cost
  (derived-not-hardcoded); *contracts-once-assert-in-CI* from release-ci.
- **intentional-placement** — dstow DESIGN "C1"; general practice.
- **unified-io** — `design-philosophy` (unified I/O) + gostow/dstow (one stream
  owner); *ergonomic consistency* from release-ci; *surface-all-errors* from
  time-cost + gostow.
- **deep-modules** — gostow (explicit "design as a deep module").
- **leverage-what-exists** — `design-philosophy` (libraries, conventions) +
  gostow (Rule of Three).
- **engineer-above-scale** — dot-dagger + gostow ("higher standard than scale
  demands"); *new-era framing* is the author's direction this session;
  *real-over-placeholder* from release-ci.
- **scope-discipline** — sorta (`CLAUDE.md` + PHILOSOPHY §7); *door-opening bias*
  is the author's direction (+ `record-retractable-rulings` additivity); *4th
  "not now" = spun out* is the author's direction (dstow spin-out concept).
- **principled-decisions** — `dont-manufacture-forks`, `scoped-principles`,
  `record-retractable-rulings`, `state-novelty-precisely`.
- **no-silent-ambiguity** — sorta PHILOSOPHY §3/§7 (never decides what's true;
  inference vs invention) + sorta `CLAUDE.md` (don't silently comply/override).
- **branch-and-pr-hygiene** — `pull-requests-always` + dot-dagger
  `CONTRIBUTING.md` (stable main, branch/PR flow, scoped merges).
- **release-and-versioning** — `pull-requests-always` (title format feeding
  automation) + `prerelease-no-backwards-compat` + dot-dagger `CONTRIBUTING.md` +
  gostow versioning guards. (Split out from the original combined
  version-control-discipline: branch hygiene and release/versioning are distinct
  concerns.)
- **ci-is-the-gate** — `develop-with-cicd` + `deletion-is-the-last-step` +
  dot-dagger/gostow CI setup.
- **tests-verify-intent** — `tests-verify-intent` + gostow's testing hazards.
- **evidence-discipline** — `wrapper-is-not-evidence`.

## 5. Editorial rules applied

The principles are not a quote collection; every line was transformed to be
portable. The rules:

- **Project-agnostic.** Project names, repo-specific mandates, and concrete
  file/flag references were removed. Where a specific instance sharpened a
  principle it was kept only as an *illustration*, never as the rule.
- **Language-agnostic.** Language- and tool-specific detail was generalized —
  e.g. "follow Go's conventions" became "follow the language's established
  conventions"; specific test-runner behavior became the underlying hazard.
- **Convergence over citation.** When several sources said the same thing, they
  were merged into one principle rather than listed separately. (This file holds
  the attribution the distilled skills drop.)
- **Stated once.** A principle that could sit in two skills was placed in one
  home — obeying the single-ownership principle itself.

## 6. The author's live editorial direction

Beyond source material, several principles and phrasings were shaped directly by
the author during review — recorded here because they are *decisions*, not
found text:

- **De-emphasized "teaching/learning" framing in engineer-above-scale.** The
  original anti-cargo-cult litmus was cast in terms of "teaching a transferable
  pattern." The author ruled that framing out, replacing it with: excellence as
  what a real org would do, plus the **new-era rationale** — AI-agent assistance
  makes over-excellence cheap, so take the trade when a modest amount of extra
  wall-clock turns a hobby-grade solution into an enterprise-grade one —
  **guarded** by "only when it's actually better and fits the broader goals," and
  named as a fine line requiring judgment.
- **Strengthened the duplication line** from "a smell, not a crime" to a
  **noxious** smell that is never waved through, with the not-a-crime verdict
  *earned by examination*.
- **Added the door-opening bias to scope-discipline** — on a genuine either-or,
  lean hard toward the option that keeps doors open; reversibility usually
  decides.
- **Added the 4th "not now" — spun out** (belongs, but as its own project).
- **Approved four late additions** from the wider repo sweep (single-ownership
  contracts, unified-io ergonomic-consistency, unified-io surface-all-errors,
  engineer-above-scale real-over-placeholder).

## 7. Status & open items

- **`dotfiles` was only surface-swept**, not deep-read — the one gap in
  otherwise-complete coverage of the author's repos. Its surface looked
  project-specific; a deep read is offered but not yet done.
- **Placement — implemented.** The principles ship as the `development-principles`
  plugin: modular cross-agent skills. Most are event-anchored (they trigger on
  their own descriptions); six are pervasive and load every session via a generic
  hook dispatcher that injects a directive to load skills tagged
  `metadata.agent-extensions.hook: session-start`. Standalone availability (via
  `npx skills` / `~/.agents/skills`) is **deferred, not excluded**; automatic
  Codex hook wiring is tracked in issue #1.
- **De-duplication against dstow is explicitly parked.** The author set aside,
  for now, the question of whether dstow's own copies of these principles get
  reconciled against the canonical skills once they exist.
