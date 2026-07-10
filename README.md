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

Plugins are pinned to the `version` in their manifest, so you receive updates only when it's bumped. Pull them with `claude plugin update <name>`.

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

## Layout

```
.claude-plugin/marketplace.json   # the marketplace catalog
plugins/
  fable-5-prep/
    .claude-plugin/plugin.json    # plugin manifest
    SKILL.md                      # single-skill plugin: SKILL.md at the plugin root
    references/                   # loaded on demand
```

A plugin with `SKILL.md` at its root and no `skills/` subdirectory loads as a single-skill plugin, so no `skills` manifest field is needed. Each marketplace entry's `source` is the full path from the marketplace root, `./plugins/<name>`.

Validate before committing:

```bash
claude plugin validate .
claude plugin validate ./plugins/<name>
```

Note that `claude plugin validate` checks manifest *shape*, not whether a plugin's `source` path resolves to anything. Confirm the path exists yourself, or the first install fails with `Source path does not exist`.

## License

MIT
