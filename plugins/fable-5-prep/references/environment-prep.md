# Environment preparation

Find what will hurt Fable 5 in this environment, report it, and fix what the user approves. Weigh everything against `references/fable-5.md` — this file describes how to look, not what to conclude.

The point is narrow and worth holding onto: most of what degrades Fable 5 is *fine on other models*. A long enumerated skill, a `CLAUDE.md` full of `YOU MUST`, an instruction to explain its reasoning — none of these are bugs anywhere else. Several were Anthropic's own advice. So this is not a hunt for bad configuration; it's a hunt for configuration that is bad *here*.

## Establish the facts first

Assume nothing about the machine. Three of these look true far more often than they are: that Fable 5 is selected, that the effort setting took, and that the session is still on Fable 5 rather than having fallen back to Opus.

```bash
claude --version                    # Fable 5 needs >= 2.1.170; --effort ultracode needs >= 2.1.203
cat ~/.claude/settings.json         # model, effortLevel, autoMemoryEnabled, claudeMdExcludes
cat .claude/settings.json .claude/settings.local.json 2>/dev/null
```

Settings layer local over project over user, so read all three rather than the first one you find. Then run `/memory` in a live session: it lists every instruction file that actually loaded, which beats inferring the load order from the filesystem. When they disagree, `/memory` is right.

## Copy before you modify

```bash
cp ~/.claude/settings.json ~/.claude/settings.json.bak
```

Before the first edit, never after. If a `.bak` already exists it's the pristine one — leave it alone. Note every path you touch in `.claude/fable-5-prep-changes.md`, marking which files you *created*, since restoring those means deleting them and nothing else will remember. Restore with `mv x.bak x`.

## Model and effort

`/model fable` — it is never the default, and selecting it persists to user settings.

Then set effort for the hardest thing the session will do, not the average thing. `high` is the default and the right starting point; `xhigh` only for the most capability-sensitive work. The most common mistake is carrying an `xhigh` habit over from Opus, where Anthropic recommended it and where it was correct. See `references/fable-5.md` §7.

The trap: **`/effort` in non-interactive mode reports `Not applied` on Fable 5** and the session silently stays at the model default. For headless runs, `claude --effort xhigh` at launch.

## Bound the workflow blast radius

`ultracode` is not just an effort level. It makes Claude plan a workflow for *every substantive task*, suppresses the large-run warning that normally fires past 25 agents or a projected 1.5M tokens, and spawns those agents **on the session's model** — which at $50 per million output tokens is the most expensive thing in this document. The runtime will go to 1,000 agents in a run. See `references/fable-5.md` §7.

Two settings are worth checking before any Fable 5 session, because both ship permissive:

- **`/config` → Dynamic workflow size** defaults to `unrestricted`. `small` (<5 agents), `medium` (<15), and `large` (<50) are advice to the model rather than caps, but advice is what's missing at the default.
- **`/config` → Ultracode keyword trigger.** The bare word `ultracode` anywhere in a prompt launches a workflow, even with session effort untouched.

Workflows can be turned off outright with `disableWorkflows: true` or `CLAUDE_CODE_DISABLE_WORKFLOWS=1`. That's the right call for a session that isn't doing genuinely parallel work — a codebase-wide audit, a many-file migration, cross-checked research. A feature is not parallel work.

## Read the skills and instruction files

Read them. Don't grep them.

The thing you're looking for is an instruction telling the model to narrate its own reasoning, and whether a sentence does that is a question about meaning, not characters. *"Explain your reasoning to the user"* is a trigger. *"The reasoning field should explain why"* is a JSON schema description. A pattern match sees the same string in both, flags the harmless one, and sails straight past *"walk me through how you got there"* — the same trigger in different words.

```bash
ls ~/.claude/skills/*/SKILL.md ~/.claude/agents/*.md .claude/skills/*/SKILL.md .claude/agents/*.md 2>/dev/null
ls ~/.claude/plugins/**/skills/*/SKILL.md 2>/dev/null
```

There are usually a few dozen. Judge each against two problems that deserve different confidence:

**Reasoning-narration language has an objective failure mode.** It can trigger the `reasoning_extraction` classifier and force a fallback to Opus for the rest of the session. Quote the line when you find one. A quoted line is a finding; a filename is an accusation.

**Over-prescription is a judgement call.** Long enumerated lists and heavy `ALWAYS`/`NEVER`/`MUST` phrasing are what Anthropic warns can degrade Fable 5 — but a long itemized skill may be exactly right for its job. Say what you'd change and why. Don't assert that length is a defect.

Separate what the user can edit from what they can't. Skills under `~/.claude/skills/` or the project are theirs. A skill vendored inside an installed plugin is acted on by disabling the plugin, not by editing files a reinstall will overwrite.

## Reconcile the instruction files

`CLAUDE.md` files are concatenated, never overridden — managed policy, then user, then project walking down the tree, with `CLAUDE.local.md` after `CLAUDE.md` at each level. So reconciliation isn't "which one wins." It's:

**Contradictions**, because Claude may pick one arbitrarily. **Size**, because a file over 200 lines gets half-ignored and the rules you care about are what get lost. **First-request classifier risk**, because that first request carries `CLAUDE.md` content and git status, and security or biology material anywhere in the concatenation can trip the fallback before any task is described. In a repo touching either domain this is the highest-value thing to check.

Managed policy files cannot be excluded by any setting. If that's where the conflict is, the conflict is organizational.

## Report, then apply on confirmation

Present findings with a rationale per file and let the user decide. On their confirmation, copy the approved paths to `.bak` and apply in one pass. Never disable a skill they didn't approve. To disable without deleting, `disable-model-invocation: true` removes it from Claude's context while leaving `/name` available.

When the user is still weighing which skills to cut, the deliverable is your assessment — not a repo where the cutting already happened.

## If the run will be unattended

Skip this for interactive work; the autonomy reminder makes an interactive session worse.

Use the autonomy reminder and the readability addendum from `references/fable-5.md` §4, verbatim. Suppress any remaining-token countdown the harness would show the model — Fable 5 paces against whatever budget signal it sees, and a context meter is an inaccurate one (§9).

**Permission gating is a real decision and the docs don't settle it.** With automatic fallback on, a flagged request reroutes to Opus and the session continues there — an overnight run can finish entirely on a model you didn't choose. With it off (`/config`), an interactive session pauses to ask; a non-interactive one ends the turn with a refusal. Silent completion on a weaker model, or a hard stop. Ask which one they want.

Two facts make unattended runs sharper than they look. Workflow subagents **always run in `acceptEdits` mode and auto-approve file edits, regardless of the session's permission mode.** And under `claude -p` or the Agent SDK, a workflow launches with **no approval prompt at all**, because there's nobody to ask. Allowlist the shell commands and tools the agents will need before starting, or the run stalls mid-flight waiting for a human who isn't there.

Establish a runnable check — tests, build, lint — wherever implementation is in scope, and name it in the kickoff prompt. Fresh-context verifier subagents outperform self-critique.

## Afterwards

Confirm which model actually ran. The fallback is visible in the transcript at the moment it happens, and `/model` shows where the session ended up; a run that fell back on request one and was never re-selected spent the whole night on Opus. Then restore from `.bak`, or keep the changes and delete them.
