# agent-extensions

Extensions for coding agents — skills, plugins, and MCP servers. This repository is a [Claude Code plugin marketplace](https://code.claude.com/docs/en/plugin-marketplaces).

## Install

```
/plugin marketplace add rocne/agent-extensions
/plugin install fable-5-prep@agent-extensions
```

Or from the shell:

```bash
claude plugin marketplace add rocne/agent-extensions
claude plugin install fable-5-prep@agent-extensions
```

Each plugin is pinned to its own git tag, `<plugin>/v<version>`, matching the `version` in its manifest — so the three plugins version independently and you receive updates only when a new tag is published. Pull them with `claude plugin update <name>`.

## Plugins

### `fable-5-prep`

Prepares a Claude Code environment and adapts source material for a [Claude Fable 5](https://platform.claude.com/docs/en/about-claude/models/introducing-claude-fable-5-and-claude-mythos-5) engagement.

Fable 5 is roughly twice the price of Opus 4.8 and behaves differently enough that instructions written for older models can actively degrade it. Much of what hurts it is harmless everywhere else, and some of it was Anthropic's own published advice. This plugin finds that material and helps you remove it.

It does two things:

**Environment preparation.** Reads the skills, plugins, and `CLAUDE.md` files that will actually load, judges each against Fable 5's documented behavior, and reports what to change. It reports before it modifies, and copies any file before editing it. Along the way it checks the things that look configured but usually aren't — that Fable 5 is genuinely selected (it is never the default), that the effort setting actually took (`/effort` silently does nothing in non-interactive mode), and that the session hasn't quietly fallen back to Opus after a classifier flag.

**Source material adaptation.** Brings existing specs, briefs, and design documents to the right level of specificity, and writes a kickoff prompt built for Fable 5 rather than ported from an older template.

Both turn on deciding the **mode** first — planning, implementing a settled spec, or scope-then-execute — because the readiness bar is different for each. Ambiguity is the job when planning is the job. It is expensive when implementation is the job.

`references/fable-5.md` is the source of truth everything else reasons from: what Fable 5 is, how it behaves, what works, what doesn't, how to get the most from it, and how you waste tokens. Every claim is tagged **documented**, **practitioner**, or **inference**, and every source is marked Fable-5-specific or model-general. That second distinction is load-bearing: Claude Code's general best-practices page recommends `IMPORTANT` and `YOU MUST` emphasis, which the Fable 5 page warns degrades the model.

Update that one file when Anthropic's guidance changes, and the rest follows.

### `development-principles`

Standing development principles, packaged as **modular, cross-agent skills** so each rule applies at the moment it's relevant rather than as one wall of text loaded upfront.

The spine, in one breath: everything has exactly one owner and a deliberate home; every decision is principled, never arbitrary; lean on what already exists; and prove it green in CI, not just on your machine.

The principles split by *how they load*. **Event-anchored** ones are ordinary skills with a bespoke triggering `description` — they arrive when you're writing tests, opening a PR, or designing a module. **Pervasive** ones are standing posture with no natural trigger, so a `SessionStart` hook injects a directive to load them. The hook passes a pointer, never the text: the words live only in the skill files.

`hooks/dispatch.sh` is generic. It reads the event name off the payload and finds every skill whose frontmatter carries `metadata.agent-extensions.hook: <event>`, so there's **no hardcoded list** — the tagged skills *are* the list, derived each run. Adding a pervasive principle is a one-line frontmatter tag. Routing one to a different event is a one-value change.

The skills follow the Agent Skills open standard and the hook contract is shared with Codex, so both load cross-agent; only the wiring differs. See the plugin's [README](plugins/development-principles/README.md) for that, and `references/provenance.md` for where the principles came from and what was left out.

### `mpe`

**M**att **P**ocock **E**ngineering — a vendored, curated subset of [Matt Pocock's skills](https://github.com/mattpocock/skills) (MIT), 22 of them, spanning an engineering flow and a few productivity tools. Skills are copied verbatim from a pinned upstream commit and flattened from `skills/<category>/<name>/` to `skills/<name>/`. Refresh with `third-party/mattpocock-curated/scripts/update.sh [git-ref]`, which re-clones upstream and overwrites — safe, because nothing here is locally edited.

They install namespaced: `/mpe:ask-matt` routes you to the right skill for a situation, `/mpe:grilling` interviews an idea into shape, `/mpe:tdd` and `/mpe:implement` build it, `/mpe:code-review` checks the diff.

One caveat worth knowing before leaning on the full flow: upstream distributes these for a flat `~/.agents/skills` install where skills call each other by bare name (`/grilling`), while a plugin namespaces them. Whether those internal chains still resolve under the plugin is **unverified** — individual skills invoked directly are unaffected. `references/provenance.md` has the details, the full vendored list, and what was excluded.

## Layout

```
marketplace.json                  # the marketplace catalog — canonical copy
.claude-plugin/
  marketplace.json                # symlink -> ../marketplace.json
plugins/                          # written here
  fable-5-prep/
    .claude-plugin/plugin.json    # plugin manifest
    SKILL.md                      # single-skill plugin: SKILL.md at the plugin root
    references/                   # loaded on demand
  development-principles/
third-party/                      # vendored from other authors
  mattpocock-curated/             # installs as the `mpe` plugin
```

A plugin with `SKILL.md` at its root and no `skills/` subdirectory loads as a single-skill plugin, so no `skills` manifest field is needed.

The catalog lives at the repo root because that is where it belongs conceptually — it describes the repo, it is not part of any one plugin. `.claude-plugin/marketplace.json` is a symlink to it, because that path is the one `/plugin marketplace add owner/repo` is documented to discover. Edit the root file; the symlink follows.

Marketplace entries use `git-subdir` sources naming this repo and a subpath, not relative `./` paths. That makes the catalog **location-independent**: the same file resolves whether it is discovered by cloning this repo or downloaded on its own from a URL, since every plugin source is an absolute git reference. A relative source would break the second case, because a URL add fetches only the catalog file. It also means a plugin's directory name is free of its published name — `third-party/mattpocock-curated` installs as `mpe`.

Validate before committing:

```bash
claude plugin validate .
claude plugin validate ./plugins/<name>
claude plugin validate ./third-party/<name>
```

Note that `claude plugin validate` checks manifest *shape*. It does not resolve a plugin's `source` — not a relative path's existence, and not whether a `git-subdir` entry's `ref` is a tag that has been pushed. Both fail only at install time, so **publish the tag before pointing the catalog at it**.

## License

MIT
