---
name: fable-5-prep
description: Prepare a Claude Code environment and adapt project documents for a Claude Fable 5 engagement. Use this whenever the user is about to hand serious work to Fable 5 — starting a long or overnight autonomous run, asking whether their CLAUDE.md or existing skills will degrade Fable 5, wondering why their session keeps falling back to Opus, choosing an effort level, or rewriting a spec, PRD, or brief that was written for an older model. Also use whenever the user mentions Fable 5, Mythos 5, `/model fable`, xhigh or ultracode effort, reasoning_extraction refusals, classifier fallback, or preparing a "frontier" / high-stakes / expensive model session. Prefer this skill over answering from memory about Fable 5 behavior; its reference files carry the validated wording.
allowed-tools: Bash(claude --version) Bash(ls *) Bash(cp *) Read Grep Glob
---

# Preparing a Fable 5 engagement

A Fable 5 engagement is expensive and scarce, and most of its value is decided before the first prompt — in how the environment is configured and how the input documents are written. Preparation isn't overhead around the real work. For this class of engagement it largely *is* the work.

Two failure modes bracket the target. One is spending frontier capacity on work a cheaper model does equally well. The other is hoarding it so carefully that it goes unused. Aim between them: Fable 5 earns its cost on high-ambiguity, high-tradeoff, first-shot-correctness-sensitive work.

## What this skill does

**Environment preparation** — `references/environment-prep.md`. Find the skills, plugins, and `CLAUDE.md` content that will hurt Fable 5 specifically, report them, and remove them on confirmation. Most of what degrades Fable 5 is perfectly fine on other models, and some of it was Anthropic's own advice, so this is not a hunt for bad configuration but for configuration that is bad *here*.

**Source material adaptation** — `references/document-adaptation.md`. Take whatever material exists and bring it to the right level of specificity and direction, then write a fresh kickoff prompt.

Environment prep comes first and matters most. If the request doesn't make the choice obvious, ask.

Both reason from `references/fable-5.md`, the source of truth: what Fable 5 is, how it behaves, what works, what doesn't, how to get the most from it, and how you waste tokens. Every claim there is tagged **documented**, **practitioner**, or **inference**, and every source is marked as Fable-5-specific or model-general — a distinction that matters, because at least one page of Anthropic's general advice now works against this model.

## Decide the mode before anything else

Ask what Fable 5 is *for* in this engagement, because the readiness bar changes completely depending on the answer. `references/fable-5.md` §3 has the full reasoning; the short version:

**Planning and design.** Fable 5 produces the spec, the architecture, the decision. Ambiguity of approach is the job here, not a problem. Files, interfaces, scope boundaries, and the verification plan are *outputs*, so don't gate on them.

**Implementation of an existing spec.** Where first-shot correctness lives, and where the model most obviously earns double the price. The spec has to name the files and interfaces involved, state what is out of scope, and end with a verification step that proves the thing works.

**Scope, then execute.** Anthropic's own recommendation: pick something harder than you'd give a prior model, let Fable 5 scope it, ask clarifying questions, and execute. It carries both cost behaviors at once — overplanning on the ambiguous front half, scope creep on the implementing back half — so it needs explicit bounds and explicitly labelled open questions.

**In every mode, one bar holds: you must be able to say what you want.** Not "I want to build an app," but an app that does these things, for these people, so they can accomplish this, under these constraints. Intent is the one thing the model cannot derive for you, and overplanning on an ambiguous task is only waste when you wanted code — if you wanted a plan, that's just planning.

When intent isn't there yet, the answer is not to send the user away. It's to run the planning mode first: let Fable 5 interview them, write the spec, and then start a **fresh session** to execute it. That reframing is the most valuable thing this skill does, because the failure it prevents is spending a scarce, expensive session on a task nobody had defined.

## Verify; don't assume

Everything downstream depends on facts about the machine you're on. Establish them with tools — `claude --version`, reading the settings files, `/memory` in a live session — rather than reasoning about what is probably configured. Three of these facts look true far more often than they are:

**Fable 5 is not the default model on any account type.** A session runs on it only after `/model fable`, a `model` setting, or the `best` alias. "We're obviously on Fable 5" is a bug waiting to happen, not a premise.

**Setting effort may silently not take.** On Fable 5, `/effort` run in non-interactive mode reports `Not applied` and the session stays at the model's default. Effort has to be passed as `--effort` at launch. A prep step that "sets effort" headlessly and reports success has done nothing at all.

**The session may not still be on Fable 5.** Safety classifiers for cybersecurity and biology content reroute a flagged request to Opus, and *the session continues on Opus* until someone runs `/model fable` again. This can fire on the very first request, before any task is described, because that request carries CLAUDE.md content and git status. A repository holding security or biology material can trip it on that context alone.

This is the discipline the whole skill rests on: audit every claim of progress against a tool result before reporting it, and say plainly when something is unverified. Don't call a decision "resolved" or a setting "configured" unless you can point at the output that shows it.

## Every change is undoable

Preparing an engagement means editing settings, skills, and instruction files — often under `~/.claude`, outside the repo, where git won't save you. So copy a file before you change it:

```bash
cp ~/.claude/settings.json ~/.claude/settings.json.bak
```

Back up before the first edit, never after. A copy taken after a modification preserves the modification, which is the one thing it exists to prevent. If a `.bak` already exists, leave it alone — it's the pristine one, and overwriting it destroys the thing you're protecting.

Keep a running list of what you touched in `.claude/fable-5-prep-changes.md`, one line per path, noting which files you *created* — those get deleted on restore rather than reverted, and nothing else will remember that. Restoring is `mv settings.json.bak settings.json`. When the engagement is over and the changes are keepers, delete the `.bak` files.

## Sourcing discipline

Anything this skill generates inherits one rule: authority travels with evidence. When you state a fact about Fable 5, it should be traceable to `references/fable-5.md` (which carries source URLs) or to a tool result from this session. When you can't confirm something, label it unconfirmed at the point you say it rather than presenting it as settled, and note what would confirm it.

The tempting failure here is laundering a plausible claim into a stated fact because it makes the document read better. Don't. A prep document whose confidence is calibrated is worth more than one that sounds authoritative and is wrong in two places nobody can find.

Time-sensitive claims — pricing, plan inclusion, access status, version requirements — go stale fast. Treat every one in the reference files as expired until reconfirmed against live documentation, and never carry a date forward as load-bearing.

## Firm isn't fixed

Settled decisions in the input documents are a strong starting point, not something to relitigate on a whim. But a genuinely substantive disagreement should be *surfaced* — not silently complied with, and not silently overridden. The bar for raising one is high; the option to raise it stays open.

This posture has to survive into the documents you produce and the kickoff prompt you write. It's easy to mark decisions "settled" so firmly that Fable 5 won't tell you when one is wrong, and that costs you the main thing a frontier model is for. It applies to this skill's own reference files too.

## Standing quality bar

Whatever the engagement builds, hold it to this, and make it checkable rather than aspirational:

Reach for established, well-respected libraries before hand-rolling something a solid one already does. Keep the work DRY and internally consistent. Apply best practices regardless of whether the thing is "just a prototype" — prototypes are what ship. And back all of it with a runnable verification loop (tests, build, lint) wherever implementation is in scope, because a quality bar nobody can execute is a preference, not a bar.
