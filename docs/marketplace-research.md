# Claude Code vs. Codex — Plugins, Skills & Marketplaces

**Handoff reference for setting up a marketplace.** Verified against official docs + primary sources (see Sources). Both plugin systems are young and shifting — Codex's especially — so treat the official docs as final authority and re-check version-specific paths before committing config.

## Verification status

**Spot-checked — not exhaustively validated.** As of **2026-07-26**, five claims were tested by hand against **Claude Code 2.1.220**. Everything else in this document rests on its cited sources alone and carries whatever confidence those sources carry. Treat an unlisted claim as *unverified*, not as *verified by omission*.

**Confirmed by execution:**

| Claim | §  | How |
|---|---|---|
| `git-subdir` source entries are accepted | §1, §5 | `claude plugin validate` on a catalog using them |
| Catalog at repo root with `.claude-plugin/marketplace.json` as a symlink to it | §2 | validated through the symlink |
| Catalog outside `.claude-plugin/` entirely (the v2.1.196+ change) | §2 | validated a bare root-level `marketplace.json` |
| A marketplace entry's `name` overrides the plugin's own `plugin.json` name as the install identity | §7 | live 42Crunch entry: catalog key is `42crunch-api-security-testing@claude-plugins-official`, upstream `plugin.json` says `api-security-testing` |
| Non-kebab-case plugin names warn rather than fail | — | validator emits: accepted by Claude Code, but claude.ai marketplace sync requires kebab-case |

**The important limit on the three validator results above:** `claude plugin validate` is not the same code path as `/plugin marketplace add owner/repo`. Passing validation proves the *manifest shape* is accepted; it does **not** prove the discovery flow finds or resolves the file. §2's caution — that a root-level catalog "is not yet promised for `add owner/repo`" — is untouched by these tests.

**Explicitly not verified:**

- **The entire Codex half** (§1 Codex rows, §3–§6 Codex columns, §8 items 3/6/7). No Codex CLI was available. This is roughly half the document.
- **URL-hosted catalogs** (§1) — `/plugin marketplace add https://…/marketplace.json`, and the corresponding Codex 404. This is the central motivation for preferring `git-subdir`, and it is untested.
- **`strict`, `metadata.pluginRoot`, and the `npm` source type** (§5).
- **The version-pinning footgun** (§8 item 5) — that `plugin.json`'s `version` silently wins over a marketplace entry's, and how that interacts with a git `ref`/`sha`.

---

## 1. RECOMMENDED PATTERN — location-independent catalog via `git-subdir`

This is the pattern to build around. It makes the marketplace catalog portable and decouples it from where any plugin actually lives.

**The idea:** every plugin entry in `marketplace.json` uses an **absolute** source (`git-subdir` or a full git `url`) that names the GitHub repo + subpath directly. Because the entries don't depend on relative paths, the *same catalog file* resolves identically no matter how it's fetched:

- **Committed in a git repo** → added with `/plugin marketplace add owner/repo`. Claude clones the repo and reads the catalog.
- **Served from a plain URL** (e.g. your personal website) → added with `/plugin marketplace add https://you.dev/marketplace.json`. Claude downloads only that one file — and since the plugin sources are absolute git references, they still resolve. [S1]

Relative (`./plugins/x`) sources would break in the URL case, because a URL add only downloads the single file. [S1] `git-subdir` avoids that entirely, and as a bonus lets one GitHub repo hold many plugins in subdirectories (sparse partial clone fetches only the needed subdir). [S1]

**Claude `git-subdir` entry:**
```json
{
  "name": "my-formatter",
  "source": {
    "source": "git-subdir",
    "url": "https://github.com/rocne/claude-plugins.git",
    "path": "plugins/my-formatter",
    "ref": "main"
  }
}
```
- `url` also accepts GitHub `owner/repo` shorthand and SSH (`git@github.com:owner/repo.git`). [S1]
- Optional `ref` (branch/tag) and `sha` (exact commit); when both are set, `sha` is the effective pin. [S1]

**Standalone-repo alternative (`github` / `url` source):** if a plugin lives in its own repo where the repo *is* the plugin (root has `.claude-plugin/plugin.json`), point at it directly:
```json
{ "name": "my-tool", "source": { "source": "github", "repo": "rocne/my-tool-plugin", "ref": "v1.0.0" } }
```

### Same pattern on Codex — mostly
Codex supports the equivalent source types, so the git-subdir plugin entries port over almost verbatim (see §5 for the field-shape mapping). **One exception that breaks the website-hosted half of this pattern:** Codex's `codex plugin marketplace add` *clones a git repository* — it cannot read a catalog from a raw `marketplace.json` URL (a file URL is treated as a repo URL and 404s). [S8] So on Codex the catalog must live in a git-clonable repo; only the *plugin* entries can be git-subdir/url. The "serve the JSON from my website" trick is **Claude-only**.

| Distribution | Claude Code | Codex |
|---|---|---|
| Catalog committed in git repo (`add owner/repo`) | ✅ | ✅ |
| Catalog served from a plain URL / website | ✅ (`add https://.../marketplace.json`) | ❌ (add clones a git repo; raw file URL 404s) [S8] |
| `git-subdir` plugin entries | ✅ | ✅ [S9][S10] |
| Full-repo git `url` plugin entries | ✅ | ✅ [S9] |
| Relative `./` plugin entries | ✅ (git-add only) | ✅ (repo/local marketplaces) |

---

## 2. The one thing people get wrong about manifest locations

The **marketplace manifest is a separate repo/root from any plugin** in both systems. A marketplace is a *catalog that points at plugins*; it does not live inside a plugin.

- **Claude Code:** the `.claude-plugin/` directory name is overloaded. A *plugin* repo puts `plugin.json` in `.claude-plugin/`; a *marketplace* repo puts `marketplace.json` in `.claude-plugin/`. Same folder name, different files, different repo roots. [S1][S2]
- **Codex:** cleaner separation. `.codex-plugin/` holds **only** `plugin.json`. The catalog lives elsewhere: `$REPO_ROOT/.agents/plugins/marketplace.json` (repo) or `~/.agents/plugins/marketplace.json` (personal). [S3][S4]

**Is the Claude `.claude-plugin/` wrapper required, or legacy?** It's the current documented convention for the git-add discovery flow, not legacy cruft — the "host on GitHub" steps and the "marketplace not loading" troubleshooting both reference `.claude-plugin/marketplace.json`. [S1] But it's loosening: as of **Claude Code v2.1.196** the validator runs when `marketplace.json` sits *outside* a `.claude-plugin/` directory and resolves sources against the file's own directory, whereas earlier versions only descended from `.claude-plugin/marketplace.json`. [S1] Net guidance: keep the catalog at `.claude-plugin/marketplace.json` for reliable git-add discovery; a root-level file is not yet promised for `add owner/repo`, so verify against your installed version before relying on it. The URL-hosted route (§1) sidesteps this — a URL add reads the file at whatever path you host it.

| | Claude Code | Codex |
|---|---|---|
| Plugin manifest | `.claude-plugin/plugin.json` | `.codex-plugin/plugin.json` |
| Plugin manifest required? | **No** — auto-discovered if omitted; name derived from dir [S2] | **Yes** — only required file [S5] |
| Marketplace manifest | `.claude-plugin/marketplace.json` (repo root); v2.1.196+ tooling also accepts it outside that dir [S1] | `.agents/plugins/marketplace.json` (repo) or `~/.agents/plugins/marketplace.json` (personal) [S3][S4] |

---

## 3. Shared mental model

Both were built on the same architecture (Codex's shipped Mar 2026 as a deliberate clone), so knowing one mostly means knowing the other:

- A **plugin** is a directory with a declarative JSON manifest that *points at* components (it does not execute init code). [S2][S6]
- A **marketplace** is a JSON catalog decoupled from the plugins it lists; one catalog can reference plugins from many repos, each pinned independently. [S1]
- Install is **cache-based**: the tool copies the plugin directory into a versioned cache rather than running from source. Consequence in **both**: a plugin **cannot reference files outside its own copied root** (`../shared/...` breaks after install). To share files across plugins, **use symlinks** (Claude's documented recommendation) — do not rely on `../` references. [S1][S2][S6]
- **Skills** in both use the same on-disk contract: `skills/<name>/SKILL.md`. This is what makes skills portable across harnesses. [S6][S8-skills]

---

## 4. Plugin directory layouts (side by side)

**Claude Code plugin**
```
my-plugin/
├── .claude-plugin/
│   └── plugin.json        # metadata (OPTIONAL — auto-discovery if absent)
├── skills/                # skills/<name>/SKILL.md
├── agents/                # subagents
├── commands/              # slash commands (LEGACY — prefer skills/) [S7]
├── hooks/                 # event handlers
├── .mcp.json              # bundled MCP servers
├── .lsp.json              # custom LSP servers (optional) [S-market]
└── README.md
```
Components: **skills, subagents, hooks, MCP servers, LSP servers, output styles, monitors**, plus legacy slash commands. [S2]

**Codex plugin**
```
my-plugin/
├── .codex-plugin/
│   └── plugin.json        # metadata (REQUIRED — only mandatory file)
├── skills/                # skills/<name>/SKILL.md
├── .mcp.json              # bundled MCP server config
├── .app.json              # app integration / connector mapping (maps a registered MCP connection)
├── hooks.json             # lifecycle hooks
└── assets/                # icons, logos, screenshots
```
Components: **skills, MCP servers, app connectors (`.app.json`), lifecycle hooks**. Everything except `plugin.json` stays at the plugin root — do **not** put anything else in `.codex-plugin/`. [S6][S9-layout]

**Component-set differences that matter:**
- Claude Code can ship **subagents, LSP servers, and monitors** as plugin components; Codex cannot. A plugin whose value is a bundled subagent or language server does **not** port to Codex. [S2]
- Codex adds `.app.json` — a distinct connector/OAuth-app primitive layered over MCP, reflecting the ChatGPT connector ecosystem. Claude folds all external tooling into `.mcp.json`. [S9-layout]

---

## 5. Marketplace manifests & source types (side by side)

### Claude Code — `.claude-plugin/marketplace.json`
Top-level: `name`, `owner`, `plugins[]`. Optional: `description`, `version`, `metadata.pluginRoot` (base dir prepended to relative sources), `strict`, `renames`. [S1]

Plugin `source` types: [S1]
- **`git-subdir`** — `{ url, path, ref?, sha? }` — subdir of a git repo, sparse clone. **(preferred, see §1)**
- **`github`** — `{ repo, ref?, sha? }` — standalone repo as a plugin.
- **`url`** — `{ url, ref?, sha? }` — any git URL.
- **`npm`** — `{ package, version?, registry? }`.
- **relative** — `"./plugins/x"` — resolves against marketplace root; git-add only, breaks under URL hosting.

`strict` per entry: `true` (default) = plugin's own `plugin.json` is authoritative, marketplace entry supplements; `false` = marketplace entry is the whole definition (and a `plugin.json` declaring components then conflicts). [S1]

### Codex — `.agents/plugins/marketplace.json`
Top-level: `version` (schema, always `1`), `name`, optional `interface.displayName`, `plugins[]`. [S9][S10]

Plugin `source` types (shape mirrors Claude): [S9][S10]
- **`git-subdir`** — `{ url, path, ref? }`.
- **`url`** — `{ url, ref? }` — full git repo URL.
- **`local`** — `{ path }` or `"./plugins/x"` — relative to marketplace root.

Codex extras Claude lacks: per-entry **`policy.installation`** (`INSTALLED_BY_DEFAULT` / `AVAILABLE` / `NOT_AVAILABLE`) and **`policy.authentication`** (`ON_INSTALL` / `ON_FIRST_USE`), plus `policy.products` — the enterprise-governance layer. [S10]

Codex gotcha: a marketplace entry's `source.path` cannot be the marketplace root (`./`) — it must target a concrete plugin subdirectory. [S11]

---

## 6. CLI + install locations

| | Claude Code | Codex |
|---|---|---|
| Add marketplace (git) | `/plugin marketplace add owner/repo` (also non-interactive `claude plugin marketplace add`) [S1] | `codex plugin marketplace add owner/repo` [S4] |
| Add marketplace (URL/website) | `/plugin marketplace add https://you.dev/marketplace.json` ✅ [S1] | ❌ not supported — clones a git repo; raw file URL 404s [S8] |
| Install plugin | `/plugin install <name>@<marketplace>` [S13] | `/plugin install <name>@<marketplace>` [S6] |
| Validate | `claude plugin validate .` | (validate via tooling / restart) |
| Reload | `/reload-plugins` [S2] | restart Codex [S6] |
| Cache location | `~/.claude/plugins/cache/` [S1] | `~/.codex/plugins/cache/<marketplace>/<plugin>/<version>/.codex-plugin/plugin.json` [S12] |
| Marketplace config record | `~/.claude/plugins/known_marketplaces.json` [S1] | `~/.codex/config.toml` → `[marketplaces.<name>]` (`source_type`, `source`, `ref`, `sparse_paths`) [S12] |
| Enterprise controls | `strictKnownMarketplaces`, `extraKnownMarketplaces`, seed dir [S1] | `policy.*` per entry; admin-disabled plugins [S10] |

---

## 7. Skills specifically

- **On-disk format is identical** in both: a `skills/<name>/SKILL.md` folder with front-matter + instructions. The same `skills/` tree can be shared across Claude Code, Codex, and other harnesses implementing the contract. [S6][S8-skills]
- **Claude Code namespaces** plugin skills as `/<plugin-name>:<skill>` so bundled skills won't collide with globals. [S8-skills][S14]
- A standalone skill needs **no manifest** in either system — drop `SKILL.md` in the right dir and it's discovered. A **plugin** is the packaging layer you add once you need versioning, namespacing, and marketplace distribution. [S6]

---

## 8. Setup checklist for the implementing agent

1. **Build around §1.** Use `git-subdir` (or full-repo `url`) sources for every plugin entry so the catalog is location-independent. Reserve relative `./` sources for local dev only.
2. **Marketplace ≠ plugin.** Keep the catalog separate from the plugin dirs. Claude: `.claude-plugin/marketplace.json`. Codex: `.agents/plugins/marketplace.json`. A repo serving both harnesses needs both manifest files (they can point at the same plugin subdirs).
3. **Website-hosted catalog is Claude-only.** If serving `marketplace.json` from a personal site, that's the Claude URL-add path. For Codex, commit the catalog to a git repo.
4. **No `../` references.** Cache-based install copies only the plugin folder. Share files across plugins via **symlinks**, or make each plugin self-contained. [S1]
5. **Version pinning footgun (Claude).** Don't set `version` in both `plugin.json` and the marketplace entry — the `plugin.json` value wins silently. Omit `version` on git sources to use the commit SHA; set it in one place otherwise. [S1]
6. **Codex entry paths** must target a concrete subdir, never the marketplace root. [S11]
7. **Codex self-serve publishing** to the official directory is approval-gated as of mid-2026; repo + personal marketplaces work today. [S6]
8. **Scaffolders:** Codex `@plugin-creator` generates `.codex-plugin/plugin.json` + a local marketplace entry; Claude has marketplace starter templates + `claude plugin validate`. [S9-layout][S15]

---

## Sources

- [S1] Claude Code — Create and distribute a plugin marketplace (official; source types, git-subdir, URL vs git-add, v2.1.196 validator, symlinks, cache, version rules): https://code.claude.com/docs/en/plugin-marketplaces
- [S2] Claude Code — Plugins reference (official; components, optional manifest, cache): https://code.claude.com/docs/en/plugins-reference
- [S3] Codex marketplace manifest example: https://github.com/joshuaswarren/remnic/blob/main/docs/plugins/codex-marketplace.md
- [S4] Codex marketplace read paths + cache pattern: https://xairouter.com/en/blog/codex-plugins-guide/
- [S5] Codex required `.codex-plugin/plugin.json`: https://docs.bswen.com/blog/2026-03-27-codex-plugin-structure/
- [S6] Codex — Build plugins (official): https://developers.openai.com/codex/plugins/build
- [S7] Claude Code SDK — `commands/` is legacy, prefer `skills/`: https://platform.claude.com/docs/en/agent-sdk/plugins
- [S8] Codex — Package your plugin (official; `.app.json`, `.mcp.json`, `@plugin-creator`): https://developers.openai.com/plugins/build/plugins
- [S8-skills] Shared `skills/<name>/SKILL.md` contract + Claude namespacing: https://github.com/xiaolai/claude-plugin-marketplace
- [S8-url-warning] "Do not use a raw marketplace.json URL with `codex plugin marketplace add`" (Codex clones a git repo): https://github.com/hashgraph-online/awesome-codex-plugins
- [S9] Codex marketplace source variants incl. `git-subdir` and `url` (worked manifest): https://github.com/shanraisshan/codex-cli-best-practice/blob/main/best-practice/codex-marketplace.md
- [S9-layout] Codex standardized plugin layout / `@plugin-creator`: https://www.codex-marketplace.com/docs
- [S10] Codex `git-subdir` + `policy.installation`/`authentication` example: https://codex.danielvaughan.com/2026/04/24/codex-cli-plugin-marketplace-building-distributing-extending/
- [S11] Codex entry path must target a concrete subdir (not `./`): https://github.com/affaan-m/ECC/tree/main/.codex-plugin
- [S12] Codex cache/config layout (`config.toml` `[marketplaces.<name>]`, `sparse_paths`): https://github.com/shanraisshan/codex-cli-best-practice/blob/main/best-practice/codex-marketplace.md
- [S13] Claude install command example: https://github.com/anthropics/claude-plugins-official
- [S14] Claude namespacing deep dive: https://ice-ice-bear.github.io/posts/2026-04-03-claude-code-plugin-marketplace/
- [S15] Claude marketplace starter template: https://github.com/Nagell/claude-marketplace-template
- [S-cross-repo] OpenAI PR — cross-repo git plugin sources in Codex marketplace manifests (first-class feature): https://github.com/openai/codex/pull/18017

> Note on source ID references above: `[S8]`, `[S9]`, `[S12]` etc. are cited inline where relevant; the URL-warning source is `[S8-url-warning]`. Primary/official: S1, S2, S6, S7, S8. Treat community blogs as corroborating and re-verify version-specific paths against official docs, since Codex's plugin layer changed between CLI v0.117 and v0.131+.
