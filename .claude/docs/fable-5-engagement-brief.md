# Preparing a Fable 5 Engagement — Distilled Guide & Skill Brief

**Status:** Distillation / handoff brief. **Task-agnostic by design** — this captures the *meta-process* of preparing for and adapting to a Claude Fable 5 engagement, derived from one project's research but stripped of that project's subject matter. Nothing here is about any particular system being built.

---

## How to use this document

**What this is.** A single, self-contained brief distilling what was learned about setting up a Fable 5 engagement well — model configuration, the model's behavior profile, input-document adaptation, and the sourcing discipline used to gather all of it. It exists to be read by a **Claude Code agent with web access**.

**What this is not.** Not a design for any specific system. Not the skill itself — the skill's structure and implementation are deliberately left to you (the building agent). Not a source of settled facts about Fable 5 pricing, access, or documentation URLs; those are volatile and flagged for re-verification.

**Your two-phase job (building agent):**

1. **Validate & complete.** Confirm the claims below against live Anthropic documentation, fill the gaps flagged in Part VI, and re-verify everything time-sensitive. Most Fable-5-specific claims here are unconfirmed-but-attributed (see the tier legend) — treating them as fact without confirming is the exact error this document is structured to prevent.
2. **Build one Claude Code skill** with two functions (environment preparation + document adaptation), per the goals in Part V. Design its structure yourself; validate it against current Claude Code skill-authoring conventions first.

**Source-tier legend** (carried from the underlying research — preserve this discipline in anything you generate):

- **[OFFICIAL]** — an established public Anthropic writeup, independently recognizable as genuine rather than dependent solely on this-session retrieval. Treated as fact.
- **[OFFICIAL-SNIPPET]** — attributed to an Anthropic-owned URL and returned as real quoted text by a search engine, but **never confirmed via a successful direct page fetch**. Treat as "very likely accurate, pending confirmation." **Nearly everything Fable-5-specific below is this tier — that is why Phase 1 exists.**
- **[COMMUNITY]** — practitioner sources; corroborating context only, never fact.

**A critical caveat about how this research was gathered.** For new / post-cutoff pages, `web_search` surfaced real, attributed snippet text while direct `web_fetch` on the same URLs returned only a title/URL stub with no body. That fetch-failure phenomenon is the reason so many claims sit at snippet tier. Your validation pass must assume some pages may still resist direct fetch; plan to corroborate via alternate fetch tooling, JS rendering, or cross-source agreement rather than a single fetch.

---

## Part I — Philosophy: why preparation is the work

The premise is that a frontier-tier engagement is a scarce, high-leverage resource, and most of its value is won or lost *before the session starts* — in how the environment is configured and how the inputs are written. Preparation is not overhead around the real work; for this class of engagement, preparation largely *is* the work. Six principles follow.

**1. Match the model to the work.** Spend frontier capacity on what actually benefits from frontier judgment — high-ambiguity, high-tradeoff, first-shot-correctness-sensitive work — not on what a lesser model does equally well. There are two symmetric failure modes: wasting the capacity on low-value work, and hoarding it so cautiously that it goes unused before access lapses. Aim between them.

**2. The operational layer deserves equal investment to the content layer.** A recurring, easy-to-make mistake is to lavish effort on document *content* while under-investing in operational setup: model selection, effort level, skill hygiene, `CLAUDE.md` reconciliation, verification loops, and progress/autonomy affordances. A brilliant brief handed to a misconfigured environment underperforms a merely-good brief in a well-prepared one.

**3. Adapt inputs to the model's actual behavior profile.** Fable 5 does not behave like its predecessors, and — this is the load-bearing part — instructions written for older models can *actively degrade* it. Preparation is therefore not "write good instructions" in the abstract; it is "write instructions tuned to how *this* model behaves," which requires knowing that behavior (Part II).

**4. Honest sourcing; never manufacture confidence.** The three-tier sourcing discipline exists because a false verification claim was caught mid-research — a costly trust error. Every claim's authority must be tracked to its real evidentiary basis, and unverified-but-attributed material must be labeled as such, never laundered into fact. This discipline must survive into whatever the skill generates.

**5. Design the handoff for clean continuation by lesser models.** The goal of a frontier session is rarely a finished artifact; it is a *cleanly continuable* one. A shorter handoff a weaker model can finish without reverse-engineering intent beats a longer one that leaves load-bearing judgment calls implicit. Stopping at a clean decision point is preferable to rushing to completion and leaving ambiguity only a stronger model could safely resolve.

**6. Firm isn't fixed.** Settled decisions in the input documents are a strong starting point, not something to relitigate on a whim — but a genuinely compelling, substantive disagreement should be *surfaced*, not silently complied with and not silently overridden. The bar for raising it is high; the option to raise it must stay open. This posture must be carried into the adapted documents and the kickoff prompt, not trained out by the framing.

---

## Part II — Fable 5 knowledge base (validation payload)

Each item below is a behavior plus the countermeasure to encode. Anthropic's guidance is paraphrased; where exact wording is load-bearing, reproduce it from the *validated live source*, not from this distillation. Tier tags mark what must still be confirmed in Phase 1.

### Behavior profile

- **B1 — Long runs; convergent bursts; overplanning risk.** *[OFFICIAL-SNIPPET]* Hard tasks can run many minutes at high effort; autonomous runs can extend for hours. Fable 5 can overplan ambiguous tasks, surveying options at length instead of committing. Countermeasure: instruct it to act once it has enough information — don't re-derive established facts, don't relitigate decisions already made, don't narrate options it won't pursue; when weighing a choice, give a recommendation, not an exhaustive survey.
- **B2 — Effort is the primary dial.** *[OFFICIAL-SNIPPET]* `high` as the default, `xhigh` for the hardest / most capability-sensitive work, `medium`/`low` for routine work. Lower settings still perform strongly. Choose deliberately; "always max it out" is not the guidance.
- **B3 — Scope creep at high effort.** *[OFFICIAL-SNIPPET]* At high effort it can over-gather context, over-verify, and add unrequested features, refactors, or abstractions. Countermeasure: bound scope explicitly — build only what the task requires, no speculative future-proofing, validate only at system boundaries. Critically, it must not "helpfully" resolve intentionally-open TBDs as a side effect of thoroughness.
- **B4 — Short, principled instructions beat long enumerated ones.** *[OFFICIAL-SNIPPET]* Strong instruction-following means brief brevity-style guidance works as well as itemized behavior lists. Lead with the outcome; prioritize readability over raw terseness.
- **B5 — Grounding claims in tool output nearly eliminates fabricated status.** *[OFFICIAL-SNIPPET]* On long runs, instruct it to audit each progress claim against an actual tool result and report only verified work, flagging anything unverified. This generalizes past code: don't call a design decision "resolved" or "handled" unless it's traceable to something concrete.
- **B6 — Unrequested actions; state boundaries.** *[OFFICIAL-SNIPPET]* It can take actions the user didn't request. Countermeasure: when the user is describing a problem, asking a question, or thinking aloud rather than requesting a change, the deliverable is the *assessment* — report findings and stop. Pairs with the "surface disagreement, don't act on it unilaterally" posture.
- **B7 — Subagents are reliable and encouraged.** *[OFFICIAL-SNIPPET] / [OFFICIAL]* Delegate independent subtasks, keep working, intervene if one drifts or lacks context. Best used for parallelizable exploration and verification — not for authoring a single coherent artifact (see Part III).
- **B8 — A persistent lessons/decisions file helps multi-stage work.** *[OFFICIAL-SNIPPET]* One lesson per entry with a one-line summary on top; record corrections and confirmed approaches alike with *why* they mattered; don't duplicate what the repo or chat already records; update rather than duplicate; delete notes that prove wrong. This is also the primary clean-continuation artifact for a lesser model (Philosophy §5).
- **B9 — Don't reuse old-model skills/prompts unedited.** *[OFFICIAL-SNIPPET]* Skills and scaffolding built for prior models are often too prescriptive and can degrade Fable 5; review and consider removing. This directly motivates the skill's environment-prep function.
- **B10 — Don't instruct it to narrate its internal reasoning.** *[OFFICIAL-SNIPPET]* "Show your work" / echo-your-reasoning instructions can trip a reasoning-extraction refusal and cause a fallback to a lesser model. Avoid this class of instruction entirely.
- **B11 — Scaffolding for hard, ambiguous work.** *[OFFICIAL-SNIPPET]* Start at the top of your difficulty range and let it scope. Make self-verification explicit via *fresh-context verifier subagents* checking work against the specification at stated intervals — preferred over self-critique.
- **B12 — On long unattended runs it can stall on a stated intention or pause for permission.** *[OFFICIAL-SNIPPET]* It may end a turn saying "I'll now run X" without issuing the tool call, or ask permission it doesn't need. Countermeasure for genuinely unattended runs: tell it explicitly that no one is watching and cannot answer mid-task, that it should proceed on reversible actions following from the original request, and that stopping is reserved for destructive/irreversible actions or real scope changes. Reproduce Anthropic's exact autonomy wording from the validated source.
- **B13 — Don't surface a token/context countdown to the model.** *[OFFICIAL-SNIPPET]* Seeing a context-budget counter can make it wrap up early, trim its own work, or suggest a new session prematurely. Hide it, or add a brief "ample context remaining" reassurance. Most relevant on multi-hour runs where harness progress bars are likely present.
- **B14 — Use a send-to-user tool for progress without ending the turn.** *[OFFICIAL-SNIPPET]* A client-side tool that delivers a status message verbatim without ending the turn lets it push updates and keep working, instead of every update forcing a stop-and-wait. Pairs naturally with appending status to the lessons file (B8), so an unattended run is reviewable afterward without having stalled on an unanswered question.

### Claude Code operational facts

*[OFFICIAL-SNIPPET], from the model-configuration docs:*

- Fable 5 is **not** the default model — it must be explicitly selected (e.g. `/model fable`). If the setup assumes "Fable 5 is simply running," that is a bug, not an assumption.
- Default effort for Fable 5 in Claude Code is already `high`; `xhigh` is available via `/effort`. There is also an `ultracode` setting specific to Claude Code (sends `xhigh` and additionally has the model orchestrate its own dynamic workflows) — treat as Claude-Code-only, not a general Fable 5 concept.
- **Classifier-triggered fallback to a lesser model (e.g. Opus) is automatic and visible, and can fire on the very first request of a session** — including one carrying only workspace context (`CLAUDE.md`, git status) before any task is described. The session then *continues on the fallback model* until the Fable 5 model is re-selected; if the original trigger persists in context, the next request can bounce back again. On an unattended overnight run, this can silently complete on the fallback model with no one to notice — so a morning-after "which model actually ran, and for how long?" check is worth building into the review process.

---

## Part III — Planning vs. implementation allocation

- *[OFFICIAL-SNIPPET]* Claude Code's default workflow is **explore → plan → code**. Planning is most valuable when the approach is uncertain, the change spans multiple files, or the model is unfamiliar with the code; it is skippable only when the diff is describable in one sentence. For any non-trivial, from-scratch, cross-file work, plan-first is effectively unconditional.
- *[OFFICIAL]* Agentic architectures burn tokens fast: agents use roughly 4× the tokens of chat, multi-agent systems roughly 15×. They pay off only when task value justifies the cost, and are best suited to heavy parallelization, information exceeding a single context window, or many independent tool-using subtasks. Most coding work parallelizes less than research does, and models are not yet strong at real-time coordination of tightly-coupled subtasks. Implication: spend subagents on *exploration and verification*, not on parallelizing the authorship of a single coherent plan.
- Frontier value concentrates on well-specified, first-shot-correctness-sensitive, genuinely hard work — the kind a weaker model would need several iterations to get right.
- **True research gap:** there is no Anthropic-official general ratio for planning-time vs. code-time in a frontier engagement. Do not assume one exists. Per-engagement, this is a *user decision* to elicit, not a value to infer. The skill should ask for the ordering rather than hardcode it.

---

## Part IV — Two reusable practices

### The sourcing & verification methodology

Beyond the tier legend, two practices are worth reproducing in anything the skill generates. First, the **verification appendix**: enumerate every unconfirmed claim, map it to its source URL, and record the exact queries that surfaced it, so an independent agent can re-run confirmation cheaply. Second, an honest account of **retrieval limits**: if a page's body could not be fetched and a claim rests only on a search snippet, say so at the point of the claim rather than presenting it as settled. The whole point is that authority travels with evidence, and gaps are labeled, not filled from assumption.

### The two-tier documentation pattern

Separate a **stable "why" layer** (philosophy / PRD — changes rarely, defines non-negotiables) from a **faster-moving "how" layer** (technical spec — changes often), cross-referenced rather than merged, with an explicit rule that the why-layer wins on conflict. The two layers change at different rates and serve different readers; merging them lets implementation churn quietly drag the underlying principles along with it. The skill's document-adaptation function operates on exactly this kind of layered material and should preserve the layering rather than flatten it.

---

## Part V — What the skill must accomplish (goals only)

The structure, file layout, and implementation of the skill are yours to design; validate against current Claude Code skill-authoring conventions before you commit to a shape. Below are the *goals*, not the *how*.

### Function A — Environment preparation

Prepare a Claude Code repo/environment so a Fable 5 engagement starts with maximal advantage.

- Ensure Fable 5 is *actually selected* (not assumed) and that effort is set deliberately for the engagement's hardest portion (B2).
- **Skill hygiene:** identify and disable or prune skills and prompt scaffolding likely to degrade Fable 5 through over-prescription, or to risk a classifier fallback (B9, operational facts).
- **Reconcile `CLAUDE.md` files, including the global `~/.claude/CLAUDE.md` merge behavior** (a known gap — research how global- and project-level instructions combine, and ensure nothing there conflicts with the engagement or risks a first-request fallback).
- Generate the **persistent lessons/decisions log** scaffold as the continuity artifact (B8).
- Wire the **unattended-run affordances**: a send-to-user progress mechanism (B14), the autonomy reminder (B12), suppression or replacement of any token/context countdown surfaced to the model (B13), and a **permission-gating policy** for unattended runs (a known open question — define which actions may proceed unwatched versus which must wait).
- Establish a **runnable verification loop** (tests / build / lint) wherever implementation is in scope (B5, and the quality bar below).
- Emit a **human-facing prep checklist** plus a **morning-after check**, including confirmation of which model actually ran throughout (operational facts).

### Function B — Document adaptation

Take a project's preparation documents (for example: a stable philosophy layer, a technical spec, a statement of engagement intent, prior research) and adapt them for Fable 5.

- Walk each document section-by-section, judge its fit for Fable 5, and record a rationale for each significant change.
- Remove or soften over-prescriptive, itemized instruction that could degrade Fable 5 (B4, B9) while preserving intent and the "why."
- Add specificity only where it is load-bearing; do not manufacture detail to fill space.
- Mark settled decisions as settled so Fable 5 doesn't relitigate them (B1), while explicitly preserving the "firm isn't fixed — surface disagreement" posture (Philosophy §6, B6).
- Ensure intentionally-open TBDs stay open and are labeled, so high-effort thoroughness won't resolve them prematurely (B3).
- Encode clean continuation for lesser models (Philosophy §5): clear decision points, no load-bearing judgment call left implicit.
- Produce a **fresh kickoff prompt** written for Fable 5's behavior profile — not ported from an older template (B9) — stating the goal and the *why*, the scope bounds, the autonomy/verification setup, and the planning-vs-code ordering elicited for this engagement (Part III).

### Cross-cutting goals

- Carry the honest-sourcing discipline (tier tags, verification appendix) into everything the skill generates.
- The skill's own generated instructions should embody Fable-5-appropriate brevity: lead with the outcome, principled rather than enumerated (B4).
- Apply a standing code-quality bar to anything the engagement builds: established, well-respected libraries over hand-rolled implementations where a solid one exists; DRY and internally consistent; best practices regardless of "it's just a prototype" — enforced by a runnable check, not left aspirational.

---

## Part VI — Phase 1 validation checklist & known gaps

### Confirm against live Anthropic documentation

Expect some pages to resist direct fetch; corroborate rather than relying on a single attempt.

- Behavior-profile claims **B1–B14** and the Claude Code operational facts.
- The exact autonomy-reminder wording to reproduce (B12).
- Source URLs carried from the underlying research (confirm each still exists and says what's attributed): the "Prompting Claude Fable 5" page (behavior profile); the Fable 5 / Mythos 5 introduction page (model specs, refusal/fallback mechanics, plan-inclusion/pricing); the Claude Code model-configuration page (model selection, default effort, fallback persistence, `ultracode`); the multi-agent research engineering writeup *[OFFICIAL]* (the 4× / 15× token-cost figures); the "Building Effective AI Agents" guide *[OFFICIAL]*; and the Claude Code best-practices page (explore→plan→code, verification loop).

### Re-verify as volatile (likely already stale)

- **Any plan-inclusion window, usage-credit billing terms, pricing, or redeployment/access dates.** The underlying research captured a specific plan-included window with a near-term cutoff and a redeployment timeline; treat *all* such specifics as expired-until-reconfirmed and do not carry any date forward as load-bearing.
- Current model availability/access status, and whether fallback targets or effort defaults have since changed.

### Known operational gaps to research (not resolved here)

- Global `~/.claude/CLAUDE.md` merge behavior with a project-level `CLAUDE.md`.
- Permission-gating policy for unattended / overnight runs (which actions proceed unwatched vs. must wait).
- Silent-fallback detection — the morning-after model-attribution check.

### One true general research gap

No Anthropic-official planning-vs-code ratio for frontier engagements exists. Don't assume one; elicit the ordering per engagement.

---

*This document is itself an input, and "firm isn't fixed" (Philosophy §6) applies to it too: if validation turns up something that substantively changes the right course of action here — not a stylistic preference, but a real correction — surface it rather than silently working around it.*
