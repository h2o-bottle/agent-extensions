# mattpocock-curated — Provenance

A vendored, curated subset of **Matt Pocock's skills** — upstream
[`github.com/mattpocock/skills`](https://github.com/mattpocock/skills), MIT
licensed (see `../LICENSE`). Pinned commit is recorded in
[`UPSTREAM_COMMIT`](UPSTREAM_COMMIT).

## What's vendored (22 skills)

Copied **verbatim** and **flattened** — the upstream `skills/<category>/<name>/`
layout becomes `skills/<name>/` here (category dropped; see the flatten note
below). Each skill dir travels whole, including its `agents/` subdir (and, for
`diagnosing-bugs`, its own `scripts/hitl-loop.template.sh`).

- **Engineering (17):** ask-matt, codebase-design, code-review, diagnosing-bugs,
  domain-modeling, grill-with-docs, implement, improve-codebase-architecture,
  prototype, research, resolving-merge-conflicts, setup-matt-pocock-skills, tdd,
  to-spec, to-tickets, triage, wayfinder.
- **Productivity (5):** grilling, grill-me, handoff, teach, writing-great-skills.

The authoritative list lives in [`../scripts/update.sh`](../scripts/update.sh)
(`SKILLS`); this section mirrors it for readers.

## What's excluded, and why

- **`resolving-merge-conflicts`** was *not* previously installed on the author's
  machine but is **included** here — it fits the engineering set.
- **`misc/`** (git-guardrails-claude-code, migrate-to-shoehorn, scaffold-exercises,
  setup-pre-commit) — mostly TypeScript/tooling-specific; not used.
  `git-guardrails-claude-code` is **deferred** with a condition (only adopt if
  modified so it never blocks the agent's own process) — see issue #8.
- **`personal/`** (edit-article, obsidian-vault) — Matt's personal setup.
- **`in-progress/`** — unstable; several are evolutions of skills already vendored
  (batch-grill-me, claude-handoff).
- **`deprecated/`** — obsolete.

Vendoring here also retires two **stale** installs on the author's machine —
`to-issues` and `to-prd` were renamed upstream to `to-tickets` / `to-spec`.

## Coherence

The subset is self-contained: no cross-skill *path* dependencies, and the one
shared script (`hitl-loop.template.sh`) is bundled inside `diagnosing-bugs`.
Cross-skill references are by **slash-command name** (e.g. `grill-me` runs
`/grilling`; `ask-matt` chains `/grill-with-docs → /to-spec → /to-tickets →
/implement`).

### Flatten note & the plugin-namespacing caveat

Upstream distributes these for a **flat `~/.agents/skills` install** (via its
`link-skills.sh`), where skills are invoked by bare name — which is what the
`/grilling`-style cross-references expect. This repo packages them as a
**marketplace plugin**, where Claude Code **namespaces** plugin skills
(`mattpocock-curated:grilling`). So the internal bare `/command` chains
(`ask-matt`, `grill-me`/`grill-with-docs` → `/grilling`, the
`to-spec → to-tickets → implement` flow) **may not resolve** under the plugin.
Individual skills invoked directly are unaffected. This needs live verification;
if the chains break, the fix is either to rewrite the internal references to the
namespaced form or to consume the collection flat via `npx skills` instead.

## Updating

Run [`../scripts/update.sh`](../scripts/update.sh) `[git-ref]` (default `main`).
It re-clones upstream, overwrites the vendored dirs (safe — we make no local
edits), refreshes `LICENSE`, and rewrites `UPSTREAM_COMMIT`. Review with
`git status` / `git diff`, then commit.

## Attribution

Skills © Matt Pocock, MIT licensed. `LICENSE` is carried verbatim from upstream.
This plugin is a curation/vendoring only; the skill content is unmodified.
