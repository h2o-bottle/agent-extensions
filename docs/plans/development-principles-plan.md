# Plan — `development-principles` plugin

> ## ✅ Built and shipped — this document is history
>
> **This is all built.** The plugin ships from `plugins/development-principles/`
> and is published through this repo's marketplace. This plan is **superseded**:
> it is kept as a record of the reasoning, not as a description of what exists.
> Where the two disagree, **the code is right**. Verified against the built
> plugin on 2026-07-26.
>
> **Shipped as designed:** one skill per principle; the event-anchored vs
> pervasive split; a generic dispatcher (`hooks/dispatch.sh`) with no hardcoded
> list, enumerating skills by frontmatter each run; the vendor-namespaced
> `metadata.agent-extensions.hook: session-start` marker (open item 2, resolved
> exactly as proposed); POSIX `sh`; `hooks.json` wiring via
> `${CLAUDE_PLUGIN_ROOT}`; `references/provenance.md` moved into the plugin, and
> the earlier monolithic skill retired (open item 5).
>
> **Where the build diverged from this text:**
>
> - **14 skills, not 13.** `version-control-discipline` split into
>   `branch-and-pr-hygiene` and `release-and-versioning`, making it 8 event
>   skills rather than 7.
> - **`no-silent-ambiguity` shipped as `surface-ambiguity`.** The pervasive set
>   is otherwise exactly the six listed here.
> - **The hook script is `hooks/dispatch.sh`**, not the proposed
>   `hooks/session-start.sh` — renamed to match what it actually is.
> - **The draft trigger descriptions below were tightened** before shipping and
>   are no longer the live wording. Read the skills for that.
>
> **Proposed but never built:** the named fallback — a mode in which the hook
> emits the concatenated *text* of the pervasive skills if agents don't reliably
> act on a load directive. `dispatch.sh` has no such mode. It remains the
> fallback if the directive approach proves unreliable.
>
> The remaining open items are unchanged in status: standalone `npx skills`
> availability is still deferred, and directive wording is still an open
> experiment.

The original proposal follows, unedited.

---

A reviewable design for turning the 13 development principles into a modular,
cross-agent plugin. **Nothing here is built yet.** React to it; then we build.

## Goal

One version-controlled, shareable source for the principles, applied
**granularly at the right time** — each principle its own independent skill —
and available across Claude Code and Codex (and any tool that reads the Agent
Skills standard).

## Shape at a glance

- **13 principles → 13 independent skills.** Every principle is its own
  `SKILL.md`. Fully modular.
- **7 are event-anchored** — they carry a bespoke triggering description and load
  when their moment arrives.
- **6 are pervasive posture** — no natural event. A `SessionStart` hook injects a
  **directive to load them**, not their text. The words live only in the skill
  files; the hook points.
- **One plugin** (`development-principles`) bundles all 13 skills + the hook,
  published through this repo's marketplace.

---

## The two groups

### Event-anchored skills (7) — loaded by their own trigger

| Skill (`name`) | Principle | Fires when… |
|---|---|---|
| `intentional-placement` | §2 Placement & naming | creating a file/module/package; deciding where code lives; naming a type, function, variable, or symbol |
| `unified-io` | §3 Unified/ergonomic I/O | designing input/output surfaces — CLI flags, stdout/stderr, logging, diagnostics, errors, machine-readable/quiet/color modes |
| `deep-modules` | §4 Deep modules | designing a module, class, interface, API, or any public surface — deciding what to expose vs hide |
| `leverage-what-exists` | §5 Leverage what exists | about to add a dependency, hand-roll something a library provides, break a language/ecosystem convention, or extract a shared abstraction |
| `version-control-discipline` | §10 VC & delivery | committing, branching, opening/titling a PR, squash-merging, versioning, cutting a release |
| `ci-is-the-gate` | §11 CI/CD is the gate | setting up/changing CI/CD, release pipelines, build/publish automation; migrating or deleting anything |
| `tests-verify-intent` | §12 Tests verify intent | writing, editing, or reviewing tests, fixtures, or harnesses |

### Pervasive skills (6) — loaded by the session-start directive

| Skill (`name`) | Principle |
|---|---|
| `single-ownership` | §1 One source of truth |
| `engineer-above-scale` | §6 Engineer deliberately above scale |
| `scope-discipline` | §7 Build only what the task needs |
| `principled-decisions` | §8 Every decision principled, never arbitrary |
| `no-silent-ambiguity` | §9 Don't silently resolve ambiguity |
| `evidence-discipline` | §13 Evidence discipline |

Borderline calls, flagged honestly: **§2 placement** and **§7 scope** both have a
pervasive streak. §2 has a crisp enough moment (creating/naming) to be a trigger;
§7 is posture, so it goes pervasive. Easy to move either if the split feels wrong
in practice.

---

## Draft trigger descriptions (the 7 event skills)

These are the actual `description:` fields — the load-decision surface for both
Claude Code and Codex. Draft, for your edit:

- **intentional-placement** — "Use when creating a new file, module, package, or
  directory, deciding where a piece of code belongs, or naming a file, type,
  function, variable, or symbol. Ensures placement is a deliberate decision and
  names are honest and unambiguous given where they live."
- **unified-io** — "Use when designing or building a program's input/output
  surface — CLI flags, stdout/stderr, logging, diagnostics, error reporting,
  machine-readable output, quiet or color modes. Keeps one input interface, one
  output owner, and consistent ergonomics, and surfaces all input errors at once."
- **deep-modules** — "Use when designing a module, class, interface, API, or
  public surface and deciding what to expose versus hide. Favors a narrow
  interface over substantial hidden complexity; flags interfaces that leak
  internals."
- **leverage-what-exists** — "Use when about to add a dependency, hand-roll
  something a maintained library already does, deviate from a language or
  ecosystem convention, or extract a shared abstraction. Prefers tried-and-true
  libraries, house conventions, and the Rule of Three."
- **version-control-discipline** — "Use when committing, branching, opening or
  titling a pull request, squash-merging, versioning, or cutting a release.
  Keeps main stable, work on scoped branch PRs, Conventional-Commit titles, and
  versions derived rather than chosen."
- **ci-is-the-gate** — "Use when setting up or changing CI/CD, release pipelines,
  or build/publish automation, or when migrating or deleting anything. Treats
  green CI on real runners as the done-gate, wires pipelines early, and orders
  migrations build → wire → verify → delete."
- **tests-verify-intent** — "Use when writing, editing, or reviewing tests,
  fixtures, or test harnesses. Asserts from design and requirements — never the
  current code — evolves the suite with each change, and guards against vacuous
  passes (skips, coverage ≠ inputs, non-biting fixtures)."

The 6 pervasive skills still each get a short honest `description` (skills require
one), but their primary load path is the directive below — so their descriptions
don't have to be contorted into triggers.

---

## The hook — a generic event dispatcher

**What it does:** one script, not hardcoded to session-start. When invoked it (a)
reads *which event it is running as* from the stdin payload, (b) enumerates skills
whose `metadata.agent-extensions.hook` value equals that event, and (c) emits
`additionalContext` that names those skills and tells the agent to load and apply
them. Session-start is simply the first value in use.

**Bounds on the generality (§8 — stated precisely):**
- It generalizes over the **context-injecting** events — `session-start` and
  `user-prompt-submit` share identical dispatch logic, only the value differs. It
  does *not* meaningfully extend to `PreToolUse`/`PostToolUse`/`Stop`, whose
  semantics are block/replace/feedback, not "inject these skills."
- The script must know its current event. Claude Code supplies `hook_event_name`
  in the payload; **Codex carrying the event name in its payload is to be
  verified, not assumed.**
- **§1 contract:** the set of `hook:` values used across skills must be a subset
  of the events the script is actually wired to (`hooks.json` / `config.toml`), or
  a skill declares an event nobody invokes and silently never loads.

**Implementation constraint: POSIX `sh`.** The script targets POSIX shell — no
bashisms, no non-portable utilities. That rules out assuming `yq`/`python` for
YAML parsing, so it reads `metadata.agent-extensions.hook` with a targeted
`grep`/`sed` over each `SKILL.md` — safe here because the marker is a flat, fixed
key we own, not arbitrary YAML.

**Experiment vs fallback (§7, speculative-with-fallback):**
- **Primary (what we're trying):** inject a *load directive* — "for this session,
  load and apply these principle skills: …". Keeps single ownership: no principle
  text is duplicated into the hook.
- **Fallback (named, not chosen):** if agents don't reliably act on the directive,
  the hook instead emits the concatenated *text* of the 6 pervasive skills. Same
  enumeration, different emit mode — ideally a mode flag so the experiment is one
  switch, not a rewrite.

**The §1 contract — the pervasive list is derived, not hand-copied.** The hook
must not hardcode the six names, or adding a 7th pervasive principle silently
fails to load. Mechanism (settled): mark each pervasive skill with the Agent
Skills spec's `metadata` map —

```yaml
metadata:
  agent-extensions.hook: session-start
```

— and have the hook enumerate by scanning `${CLAUDE_PLUGIN_ROOT}/skills/*/SKILL.md`
for `metadata.agent-extensions.hook: session-start`. The key is vendor-namespaced
(not a generic `load`) because `metadata` is a shared freeform map — a bare key
would risk colliding with other tools' conventions. The exact string is private
to our own hook + skills, so it's cheap to rename. The set of marked skills *is*
the list, derived
every session. `metadata` is a standard spec field (freeform, app-specific, no
mandated keys) that both Claude Code and Codex accept — unlike a bare top-level
`tags:`/`always_load:` key, which fails validation because the top-level key set
is closed (`name`, `description`, `license`, `allowed-tools`, `metadata`,
`compatibility`). Custom `metadata` is stripped before the *model* sees it, which
is fine — the *hook* parses the file, not the model.

**Cross-agent wiring** — one canonical script, thin per-agent hookup:

| | Script | Wiring | Auto? |
|---|---|---|---|
| Claude Code | `hooks/session-start.sh` | `hooks/hooks.json` (`${CLAUDE_PLUGIN_ROOT}`) | yes, on plugin install |
| Codex CLI | same script | `~/.codex/config.toml` under `[features] codex_hooks = true` | no — one-time manual (**[#1](https://github.com/rocne/agent-extensions/issues/1)**, deferred) |

Both agents pass JSON on stdin and read `hookSpecificOutput.additionalContext`
back, so the script is genuinely shared.

---

## Proposed repo layout

```
plugins/development-principles/
├── .claude-plugin/plugin.json
├── hooks/
│   ├── hooks.json                     # Claude: SessionStart → session-start.sh
│   └── session-start.sh               # canonical hook script (shared with Codex)
├── skills/
│   ├── single-ownership/SKILL.md      # pervasive
│   ├── engineer-above-scale/SKILL.md  # pervasive
│   ├── scope-discipline/SKILL.md      # pervasive
│   ├── principled-decisions/SKILL.md  # pervasive
│   ├── no-silent-ambiguity/SKILL.md   # pervasive
│   ├── evidence-discipline/SKILL.md   # pervasive
│   ├── intentional-placement/SKILL.md # event
│   ├── unified-io/SKILL.md            # event
│   ├── deep-modules/SKILL.md          # event
│   ├── leverage-what-exists/SKILL.md  # event
│   ├── version-control-discipline/SKILL.md # event
│   ├── ci-is-the-gate/SKILL.md        # event
│   └── tests-verify-intent/SKILL.md   # event
├── references/provenance.md           # moved from the earlier draft
└── README.md
```

Plus a new entry in `.claude-plugin/marketplace.json`.

---

## Open items (decide before or during build)

1. **Standalone-skill availability — DEFERRED.** Start as a plain plugin;
   canonical home lives inside the plugin. The cleverness of also exposing these
   standalone (via `npx skills` → `~/.agents/skills`) and the symlink-vs-canonical
   question are set aside for now — deferred, not excluded.
2. **Frontmatter marker — RESOLVED.** Use the vendor-namespaced
   `metadata.agent-extensions.hook: session-start` (see the hook section); the
   hook enumerates the pervasive set by scanning for it. Spec-legal and
   cross-agent; no top-level custom key; namespaced to avoid collisions.
3. **Directive wording** — the exact injected text is the whole experiment; no
   strong opinion, so we **research current practice and try variants** once we
   can test whether agents actually load-on-directive.
4. **Plugin-hook injection bug [#16538]** — build the correct hook first; add the
   workaround (e.g. `UserPromptSubmit`, or user-level `settings.json`) only if it
   actually bites your installed version.
5. **Supersede the earlier monolith.** The single big `skills/development-principles/SKILL.md`
   I drafted earlier gets replaced by these 13. Per §11 (deletion is the last
   step) it stays until the 13 are live and verified, then it's deleted — its
   `references/provenance.md` moves into the new plugin.
