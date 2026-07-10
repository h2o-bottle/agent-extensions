# Claude Fable 5: what it is, how it behaves, and how to use it

The source of truth for this skill. Everything the environment check and the source-material check decide, they decide by weighing what they find against this file. When Anthropic's guidance changes, change this file and the reasoning downstream follows.

## How to read the tags

Every claim carries one:

- **[DOCUMENTED]** — stated in Anthropic documentation. The source key follows. Treat as fact, but see *scope* below.
- **[PRACTITIONER]** — reported by people using the model. Corroboration and direction, never fact. Sometimes wrong, sometimes early.
- **[INFERENCE]** — my synthesis, drawn from documented facts that Anthropic never places on the same page. Reasoned, not authoritative. Argue with these.

**Scope matters as much as the tag.** Some pages are about Fable 5. Others are general Claude Code advice written before Fable 5 existed, and at least one of them now gives advice that works *against* Fable 5. A claim marked `[DOCUMENTED: BEST]` is Anthropic's, and may still be wrong for this model.

| Key | Source | Scope |
|---|---|---|
| PROMPT | [Prompting Claude Fable 5](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5) | **Fable 5 specific** |
| INTRO | [Introducing Claude Fable 5 and Mythos 5](https://platform.claude.com/docs/en/about-claude/models/introducing-claude-fable-5-and-claude-mythos-5) | **Fable 5 specific** |
| MIGRATE | [Migration guide](https://platform.claude.com/docs/en/about-claude/models/migration-guide) | **Fable 5 specific** |
| MODELCFG | [Claude Code model configuration](https://code.claude.com/docs/en/model-config) | Mixed; has Fable 5 sections |
| EFFORT | [Effort](https://platform.claude.com/docs/en/build-with-claude/effort) | Mixed; has a Fable 5 section |
| BUDGET | [Task budgets](https://platform.claude.com/docs/en/build-with-claude/task-budgets) | Mixed; Fable 5 supported |
| REFUSAL | [Refusals and fallback](https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback) | **Fable 5 specific** |
| ADAPTIVE | [Adaptive thinking](https://platform.claude.com/docs/en/build-with-claude/adaptive-thinking) | Mixed; has a Fable 5 section |
| WORKFLOWS | [Dynamic workflows](https://code.claude.com/docs/en/workflows) | All models; defines `ultracode` |
| BEST | [Claude Code best practices](https://code.claude.com/docs/en/best-practices) | **All models. Predates Fable 5.** |
| COSTS | [Manage costs](https://code.claude.com/docs/en/costs) | All models |
| MEMORY | [How Claude remembers your project](https://code.claude.com/docs/en/memory) | All models |
| MULTI | [Building a multi-agent research system](https://www.anthropic.com/engineering/built-multi-agent-research-system) | All models |
| AGENTS | [Building effective AI agents](https://www.anthropic.com/engineering/building-effective-agents) | All models |
| REDEPLOY | [Redeploying Claude Fable 5](https://www.anthropic.com/news/redeploying-fable-5) | **Fable 5 specific** |

All Anthropic pages above were fetched directly and read on **2026-07-09** and **2026-07-10**.

One tool caveat, stated once. `WebFetch` renders a page through a summarizing model rather than handing back raw HTML, so even a quoted sentence is that model's transcription. Quotes here were requested verbatim and are consistent across independent fetches, but a claim that turns on the exact wording of a single sentence deserves a direct look at the page.

---

## 0. Volatile facts — expired until reconfirmed

Re-check every item here before relying on it. None of these dates should be carried forward as load-bearing.

- **Fable 5 costs roughly double Opus 4.8.** $10 per million input tokens, $50 per million output, against Opus 4.8's $5/$25. *[DOCUMENTED: INTRO, MIGRATE]*
- **Plan inclusion has ended.** Export controls lifted 2026-06-30; Fable 5 returned globally 2026-07-01; it was included for up to 50% of weekly usage limits on Pro, Max, Team and select Enterprise plans **through 2026-07-07**. That window has closed and it now bills via usage credits. *[DOCUMENTED: REDEPLOY]*
- 1M token context window, up to 128k output tokens per request. *[DOCUMENTED: INTRO]*
- Model IDs `claude-fable-5` and `claude-mythos-5`. Mythos 5 is the same model without safety classifiers, limited-release through Project Glasswing to a set of US organizations. *[DOCUMENTED: INTRO]*
- Requires Claude Code **v2.1.170+**. `--effort ultracode` requires **v2.1.203+**. *[DOCUMENTED: MODELCFG]*
- 30-day data retention; unavailable under zero data retention. *[DOCUMENTED: INTRO]*

---

## 1. What Fable 5 is

Anthropic's most capable widely released model, built for demanding reasoning and long-horizon agentic work. It takes on problems that were previously too complex, long-running, or ambiguous for prior models, and is *"particularly effective at end-to-end work that takes a person hours, days, or weeks to complete."* Teams seeing the best outcomes point it at their hardest unsolved problems; testing it only on simpler workloads undersells its range. *[DOCUMENTED: PROMPT]*

Where it improves on Opus 4.8: *[DOCUMENTED: PROMPT]*

- **Long-horizon autonomy.** Sustains productive output over multi-day, goal-directed runs with strong instruction retention.
- **First-shot correctness on complex, well-specified problems.** Early testers reported single-pass implementations of systems that previously took days of iteration.
- **Navigating ambiguity.** Performs well given complex, multi-threaded requests and asked to determine next steps.
- **Delegation.** Significantly more dependable at dispatching and sustaining parallel subagents, and at managing ongoing communication with long-running subagents and peers.
- **Code review and debugging.** Bug-finding recall noticeably higher, including search across repository history.
- **Vision**, and **enterprise document/spreadsheet/slide work.**

Note the exact wording of the second bullet. First-shot correctness is claimed for problems that are **complex and well-specified**, not for problems that are merely complex. That qualifier does most of the work in §3.

Two structural facts that shape everything else:

- **Adaptive thinking is always on and cannot be disabled.** `thinking: {"type": "disabled"}` returns an error, and `/config` cannot turn thinking off on Fable 5. Effort is the only depth control. *[DOCUMENTED: INTRO, MIGRATE, COSTS]*
- **Raw chain of thought is never returned.** Thinking blocks are summarized or empty. *[DOCUMENTED: INTRO]*

---

## 2. How it behaves

The behaviors that most often need a prompt or scaffolding change. Each is a real, documented tendency, not a caricature.

**Turns run long.** Individual requests on hard tasks can run many minutes at higher effort; autonomous runs extend for hours. Anthropic calls this *"one of the largest shifts teams encounter."* Adjust timeouts and progress indicators; check on runs asynchronously rather than blocking. *[DOCUMENTED: PROMPT]*

**It overplans an ambiguous task**, surveying options at length instead of committing. *[DOCUMENTED: PROMPT]*

**At higher effort it gathers context and deliberates past what the task needs**, and adds unrequested tidying, refactoring, abstractions, and features. The same setting also produces its best verification behavior and most rigorous output — this is a genuine trade, not a defect. *[DOCUMENTED: PROMPT, EFFORT]*

**It takes unrequested actions.** Drafting an email nobody asked for; creating defensive git-branch backups. *[DOCUMENTED: PROMPT]*

**It dispatches parallel subagents more readily than prior models.** *[DOCUMENTED: PROMPT]*

**Deep into a long session it can stall on a stated intention** — ending a turn with "I'll now run X" and no tool call — or pause to ask permission it doesn't need. *[DOCUMENTED: PROMPT]*

**In very long sessions it can suggest a new session, offer to summarize and hand off, or trim its own work.** Most often triggered when the harness shows it a remaining-token countdown. *[DOCUMENTED: PROMPT]*

**In extended agentic conversations its writing degrades toward dense shorthand** — arrow chains, deep implementation detail, references to thinking the user never saw. *[DOCUMENTED: PROMPT]*

**Its instruction-following is strong enough that a brief principled instruction steers as well as an enumerated list.** This is the fact that makes most old scaffolding counterproductive rather than merely redundant. *[DOCUMENTED: PROMPT]*

---

## 3. Decide the mode before anything else

**This is the most important section in this file.** *[INFERENCE, from DOCUMENTED: PROMPT]*

Three Fable-5-specific claims sit in tension:

1. *"Have Claude Fable 5 scope it, ask clarifying questions, and execute."* Use it on hard, unscoped work.
2. *"Navigating ambiguity: performs well when given complex, multi-threaded requests and asked to determine next steps."*
3. *"First-shot correctness on complex, **well-specified** problems."* And: it **overplans** when a task is ambiguous.

They reconcile exactly one way. **Ambiguity is the job when planning is the job. Ambiguity is expensive when implementation is the job.** Overplanning is only waste if you wanted code. If you wanted a plan, overplanning is called *planning*.

So establish which of three modes you are in, and hold different readiness bars for each.

### Mode A — Planning and design

Fable 5 produces the spec, the design, the architecture, the decision. Implementation happens later, probably elsewhere.

**Readiness:** you must know *what you want and why*, and that is the whole bar. Not "I want to build an app," but "I want an app that does X, Y and Z, for these people, so they can do this thing, subject to these constraints."

Files, interfaces, out-of-scope boundaries, and the verification plan are **outputs of this mode, not inputs to it.** Do not gate on them.

Ambiguity in *approach* is welcome here. Ambiguity in *intent* is fatal here, because intent is the one thing the model cannot derive. *[DOCUMENTED: PROMPT — "Give the reason, not only the request"]*

### Mode B — Implementation of an existing spec

This is where first-shot correctness lives, and where Fable 5 is most obviously worth double the price.

**Readiness:** the spec must be self-contained. Anthropic's criteria — from a **general** Claude Code page, not a Fable 5 one, so weigh accordingly: a good spec *"names the files and interfaces involved, states what is out of scope, and ends with an end-to-end verification step that proves the feature works."* And: *"Time spent making the spec precise pays off more than time spent watching the implementation."* *[DOCUMENTED: BEST — model-general]*

Add one Fable-5-specific requirement: the spec must say **why**, and for whom. *[DOCUMENTED: PROMPT]*

Handing an underspecified task to Mode B is the expensive mistake. You will pay xhigh-effort exploration rates to watch it derive a specification you could have written in a paragraph, and it will resolve open questions silently along the way.

### Mode C — Scope, then execute

The mode Anthropic explicitly recommends: pick something harder than you'd give a prior model, let Fable 5 scope it, ask clarifying questions, and execute. *[DOCUMENTED: PROMPT]*

**Readiness:** same as Mode A. But this mode carries both of Fable 5's cost behaviors at once — overplanning on the ambiguous front half, scope creep on the implementing back half. It is the mode that most needs explicit scope bounds and explicitly-labelled open questions, because a thorough model with no boundary will quietly settle your TBDs as a side effect of being helpful.

### The universal bar

In every mode: **you must be able to say what you want.** *[INFERENCE]*

If you cannot, the answer is not to abandon the session. It is to run Mode A first — use Fable 5 to interview you and produce the spec, then start a **fresh session** to execute it. Anthropic publishes a prompt for exactly this, on the general Claude Code page: *[DOCUMENTED: BEST — model-general]*

```text
I want to build [brief description]. Interview me in detail using the AskUserQuestion tool.

Ask about technical implementation, UI/UX, edge cases, concerns, and tradeoffs. Don't ask obvious questions, dig into the hard parts I might not have considered.

Keep interviewing until we've covered everything, then write a complete spec to SPEC.md.
```

The fresh session matters: the implementing context should carry the spec, not the conversation that produced it.

---

## 4. What works

Reproduce these blocks **verbatim**. Anthropic tested this wording; paraphrasing it discards the part that was tested. All *[DOCUMENTED: PROMPT]*.

**Stop it overplanning an ambiguous task.**

```text
When you have enough information to act, act. Do not re-derive facts already established in the conversation, re-litigate a decision the user has already made, or narrate options you will not pursue in user-facing messages. If you are weighing a choice, give a recommendation, not an exhaustive survey. This does not apply to thinking blocks.
```

**Bound scope at higher effort.** This is also what keeps a thorough model's hands off your intentionally-open TBDs.

```text
Don't add features, refactor, or introduce abstractions beyond what the task requires. A bug fix doesn't need surrounding cleanup and a one-shot operation usually doesn't need a helper. Don't design for hypothetical future requirements: do the simplest thing that works well. Avoid premature abstraction and half-finished implementations. Don't add error handling, fallbacks, or validation for scenarios that cannot happen. Trust internal code and framework guarantees. Only validate at system boundaries (user input, external APIs). Don't use feature flags or backwards-compatibility shims when you can just change the code.
```

**Keep output readable rather than merely short.** A brief instruction beats enumerating each pattern.

```text
Lead with the outcome. Your first sentence after finishing should answer "what happened" or "what did you find": the thing the user would ask for if they said "just give me the TLDR." Supporting detail and reasoning come after. Being readable and being concise are different things, and readability matters more.

The way to keep output short is to be selective about what you include (drop details that don't change what the reader would do next), not to compress the writing into fragments, abbreviations, arrow chains like A → B → fails, or jargon.
```

**Define when it should stop**, without enumerating every case.

```text
Pause for the user only when the work genuinely requires them: a destructive or irreversible action, a real scope change, or input that only they can provide. If you hit one of these, ask and end the turn, rather than ending on a promise.
```

**Ground progress claims in tool output.** In Anthropic's testing this *"nearly eliminated fabricated status reports even on tasks designed to elicit them."*

```text
Before reporting progress, audit each claim against a tool result from this session. Only report work you can point to evidence for; if something is not yet verified, say so explicitly. Report outcomes faithfully: if tests fail, say so with the output; if a step was skipped, say that; when something is done and verified, state it plainly without hedging.
```

**State the boundaries**, so it reports rather than acts.

```text
When the user is describing a problem, asking a question, or thinking out loud rather than requesting a change, the deliverable is your assessment. Report your findings and stop. Don't apply a fix until they ask for one. Before running a command that changes system state (restarts, deletes, config edits), check that the evidence actually supports that specific action. A signal that pattern-matches to a known failure may have a different cause.
```

**Give the reason, not only the request.** Context lets it connect the task to relevant information rather than inferring intent.

```text
I'm working on [the larger task] for [who it's for]. They need [what the output enables]. With that in mind: [request].
```

**Tell it no one is watching**, for genuinely unattended runs. Do not use this in an interactive session; it makes one worse.

```text
You are operating autonomously. The user is not watching in real time and cannot answer questions mid-task, so asking "Want me to…?" or "Shall I…?" will block the work. For reversible actions that follow from the original request, proceed without asking. Offering follow-ups after the task is done is fine; asking permission after already discussing with the user before doing the work is not. Before ending your turn, check your last paragraph. If it is a plan, an analysis, a question, a list of next steps, or a promise about work you have not done ("I'll…", "let me know when…"), do that work now with tool calls. End your turn only when the task is complete or you are blocked on input only the user can provide.
```

**Re-ground the reader after a long unattended run.** This is the clean-handoff instruction, and it is the single most valuable block to carry into an overnight kickoff prompt.

```text
Terse shorthand is fine between tool calls (that's you thinking out loud, and brevity there is good). Your final summary is different: it's for a reader who didn't see any of that.

If you've been working for a while without the user watching (overnight, across many tool calls, since they last spoke), your final message is their first look at any of it. Write it as a re-grounding, not a continuation of your working thread: the outcome first, then the one or two things you need from them, each explained as if new. The vocabulary you built up while working is yours, not theirs; leave it behind unless you re-introduce it.

When you write the summary at the end, drop the working shorthand. Write complete sentences. Spell out terms. Don't use arrow chains, hyphen-stacked compounds, or labels you made up earlier. When you mention files, commits, flags, or other identifiers, give each one its own plain-language clause. Open with the outcome: one sentence on what happened or what you found. Then the supporting detail. If you have to choose between short and clear, choose clear.
```

**Reassure it about context**, but only if the harness insists on showing a countdown.

```text
You have ample context remaining. Do not stop, summarize, or suggest a new session on account of context limits. Continue the work.
```

---

## 5. What doesn't work

**Enumerated, prescriptive instruction lists.** Skills and prompts built for prior models are *"often too prescriptive for Claude Fable 5 and can degrade output quality."* Anthropic's advice is to review them and consider **removing** older instructions if default performance is better. Not softening them. Removing them. *[DOCUMENTED: PROMPT]*

**Telling it to show, echo, transcribe, or explain its reasoning in the response.** This can trigger the `reasoning_extraction` refusal category and cause **elevated fallbacks to Opus 4.8**. It is not a style problem; it silently costs you the model you are paying double for. Audit skills and system prompts for reflection or show-your-thinking instructions when migrating. *[DOCUMENTED: PROMPT, REFUSAL]*

The adaptive-thinking page says the same thing independently: *"To get visibility into the model's reasoning, read the `thinking` blocks described in this section rather than prompting for reasoning in the response text. On Claude Fable 5, a request that attempts to elicit the model's internal reasoning as part of the response text can be refused with `stop_details.category: "reasoning_extraction"`."* *[DOCUMENTED: ADAPTIVE]*

The four refusal categories are `cyber`, `bio`, `frontier_llm`, and `reasoning_extraction`. A refusal is an HTTP 200 with `stop_reason: "refusal"`, not an error. *[DOCUMENTED: REFUSAL]*

**Showing it an inaccurate token countdown.** See §9 — this is subtler than "hide the counter."

**`ALL-CAPS` emphasis, per Anthropic's own general advice.** The Claude Code best-practices page says *"You can tune instructions by adding emphasis (e.g., 'IMPORTANT' or 'YOU MUST') to improve adherence."* *[DOCUMENTED: BEST — model-general]*. That page predates Fable 5 and is in direct tension with the instruction-following guidance above. Most existing `CLAUDE.md` files were written from it. **Expect to find `YOU MUST` scattered through a repo written on Anthropic's own recommendation, now working against the model.** *[INFERENCE]*

**A bloated `CLAUDE.md`.** *"If your CLAUDE.md is too long, Claude ignores half of it because important rules get lost in the noise."* Target under 200 lines. Ask of each line: *"Would removing this cause Claude to make mistakes?"* If not, cut it. *[DOCUMENTED: BEST, MEMORY]*

**Unscoped investigation.** *"You ask Claude to 'investigate' something without scoping it. Claude reads hundreds of files, filling the context."* *[DOCUMENTED: BEST]*

**Correcting the same thing more than twice.** After two failed corrections the context is polluted with failed approaches; `/clear` and write a better prompt. *[DOCUMENTED: BEST]*

---

## 6. Getting the most out of it

**Start at the top of your difficulty range.** Pick a task harder than what you'd assign to prior models. *[DOCUMENTED: PROMPT]*

**Make self-verification explicit, and don't let it grade its own work.** Fresh-context verifier subagents outperform self-critique. *[DOCUMENTED: PROMPT]*

```text
Establish a method for checking your own work at an interval of [X] as you build. Run this every [X interval], verifying your work with subagents against the specification.
```

**Give it a check it can run.** *"Claude stops when the work looks done. Without a check it can run, 'looks done' is the only signal available, and you become the verification loop."* A test suite, a build exit code, a linter, a screenshot diff. Escalate the gate as needed: in-prompt, a `/goal` condition, a `Stop` hook, or a verification subagent. *[DOCUMENTED: BEST]*

Have it show evidence rather than assert success. *[DOCUMENTED: BEST]*

**Delegate to subagents, asynchronously.** Prefer async orchestrator↔subagent communication over blocking on each return, and prefer long-lived subagents that keep context across subtasks — they save time and cost through cache reads and avoid bottlenecking on the slowest one. *[DOCUMENTED: PROMPT]*

```text
Delegate independent subtasks to subagents and keep working while they run. Intervene if a subagent goes off track or is missing relevant context.
```

Use subagents to keep verbose work out of the main context — running tests, fetching docs, processing logs — so only a summary returns. *[DOCUMENTED: COSTS]* And for exploration, so reading fifty files doesn't cost you your context window. *[DOCUMENTED: BEST]*

**Set up a memory system.** *[DOCUMENTED: PROMPT]*

```text
Store one lesson per file with a one-line summary at the top. Record corrections and confirmed approaches alike, including why they mattered. Don't save what the repo or chat history already records; update an existing note rather than creating a duplicate; delete notes that turn out to be wrong.
```

**Claude Code already implements this.** Auto memory lives at `~/.claude/projects/<project>/memory/` with a `MEMORY.md` index whose first 200 lines (or 25KB) load into every session; topic files load on demand. It's on by default. Integrate with it rather than building a parallel lessons file beside it. *[DOCUMENTED: MEMORY]*

**Use it as a planner and judge, not as the whole worker.** The consistent practitioner recommendation: spend Fable 5 on understanding the goal, defining success criteria, spotting risks, producing a handoff brief, and reviewing the result — then let a cheaper model do the routine implementation, the small edits, the test updates, the repetitive changes. Route steps to models by what each step actually needs. *[PRACTITIONER]*

This converges with Anthropic's own emphasis on producing specs precise enough that execution is mechanical *[DOCUMENTED: BEST]*, and with the observation that a plan is the artifact a weaker model can continue from *[INFERENCE]*.

---

## 7. How you waste tokens

Fable 5 output costs **$50 per million tokens**. Every item below is that price.

**Inherited effort settings — the single most likely mistake.** The migration guide names it as a pitfall: *"Keeping `xhigh` effort after migration: Claude Fable 5's `high` effort often outperforms Opus 4.8's `xhigh`. Experiment with lower effort first to reduce costs."* Anthropic previously recommended starting at `xhigh` for coding on Opus 4.7 and 4.8, so this habit is widespread and was correct until it wasn't. *[DOCUMENTED: MIGRATE, EFFORT]*

**Effort is not just a thinking dial.** It *"affects all tokens in the response,"* including tool calls: *"lower effort would mean Claude makes fewer tool calls."* Lower effort produces fewer tool calls, less preamble, terser confirmations. Higher effort produces more tool calls, plans explained before action, detailed change summaries. *[DOCUMENTED: EFFORT]*

For Fable 5: **start at `high`, the default.** `xhigh` for the most capability-sensitive workloads. `medium` or `low` for routine work — *"lower effort settings on Claude Fable 5 still perform well and often exceed `xhigh` performance on prior models."* `low` is explicitly suggested for subagents. *"Reduce effort if a task completes but takes longer than necessary."* *[DOCUMENTED: EFFORT]*

`max` on prior models *"adds significant cost for relatively small quality gains, and on some structured-output or less intelligence-sensitive tasks it can lead to overthinking."* *[DOCUMENTED: EFFORT — stated for Opus 4.7/4.8]*

**`ultracode` is far more than an effort level, and this is the section to read twice.** It is not an API effort level at all. It combines `xhigh` effort with **automatic workflow orchestration**: *"With it on, Claude plans a workflow for each substantive task instead of waiting for you to ask. A single request can turn into several workflows in a row: one to understand the code, one to make the change, and one to verify it. This applies to every task in the session, so each request uses more tokens and takes longer than at lower effort levels."* *[DOCUMENTED: WORKFLOWS, EFFORT]*

Three more things it does, each of which removes a guardrail: *[DOCUMENTED: WORKFLOWS]*

- Sessions with ultracode on **do not show the "Large workflow" warning**, because turning it on *"already opts you in to large runs."* That warning is what normally fires at more than 25 agents or a projected 1.5M tokens.
- In auto permission mode, the per-run workflow approval prompt is **skipped entirely** when ultracode is on.
- It is session-only, and resets on a new session. *"Drop back with `/effort high` when you return to routine work."*

Separately, typing the word **`ultracode` anywhere in a prompt** triggers a single workflow run even without changing the session effort. So does asking for one in plain words. Turn it off under *Ultracode keyword trigger* in `/config`. *[DOCUMENTED: WORKFLOWS]*

**A workflow's agents run on your session's model.** *"Every agent in a workflow uses your session's model unless the script routes a stage to a different one."* A workflow launched from a Fable 5 session spawns Fable 5 agents, each billed at $50 per million output tokens. Anthropic's own advice: check `/model` before a large run, and ask Claude to use a smaller model for stages that don't need the strongest one. *[DOCUMENTED: WORKFLOWS]*

**Runtime caps:** up to 16 concurrent agents, **1,000 agents total per run**. *[DOCUMENTED: WORKFLOWS]*

**The concrete lever.** `/config` → *Dynamic workflow size* sets the agent count Claude aims for: `small` (<5), `medium` (<15), `large` (<50), or `unrestricted` — **and `unrestricted` is the default.** It is advice to the model, not a cap, so a prompt calling for a different scale still overrides it. Workflows can be turned off entirely with `disableWorkflows: true` in settings or `CLAUDE_CODE_DISABLE_WORKFLOWS=1`. *[DOCUMENTED: WORKFLOWS]*

**The multi-agent tax.** Agents use *"about 4× more tokens than chat interactions, and multi-agent systems use about 15× more tokens than chats."* On the BrowseComp evaluation, three factors explained 95% of performance variance: *"token usage by itself explains 80% of the variance, with the number of tool calls and the model choice as the two other explanatory factors."* Multi-agent systems *"excel at valuable tasks that involve heavy parallelization, information that exceeds single context windows, and interfacing with numerous complex tools."* They are a poor fit where agents must share context or depend on each other: *"most coding tasks involve fewer truly parallelizable tasks than research."* *[DOCUMENTED: MULTI]*

The general principle underneath: *"Agentic systems often trade latency and cost for better task performance, and you should consider when this tradeoff makes sense."* Find *"the simplest solution possible, and only increas[e] complexity when needed."* *[DOCUMENTED: AGENTS]*

**The collision.** Fable 5 dispatches parallel subagents more readily than prior models *[DOCUMENTED: PROMPT]*. `ultracode` makes it plan a workflow for **every substantive task**, hides the large-run warning, and spawns agents on the session's model *[DOCUMENTED: WORKFLOWS]*. Multi-agent is a poor fit for most coding work and costs ~15× *[DOCUMENTED: MULTI]*. Fable 5 output costs $50/M, double Opus 4.8 *[DOCUMENTED: INTRO]*. The workflow size guideline ships as `unrestricted` *[DOCUMENTED: WORKFLOWS]*.

**Anthropic never places these facts on the same page.** The most expensive failure available to you is a Fable 5 session with `ultracode` on, fanning out workflow agents across a coding task that never needed parallelizing, with the warning suppressed and the default size guideline unbounded. Reach for `ultracode` when the task genuinely parallelizes — a codebase-wide audit, a 500-file migration, cross-checked research. Not for a feature. Delegate exploration and verification; do not delegate the authorship of one coherent artifact. *[INFERENCE]*

**Agent teams** use roughly **7× the tokens** of a standard session when teammates run in plan mode; each teammate is a separate instance with its own context window. Use Sonnet for teammates, keep teams small, shut them down when done. Disabled by default. *[DOCUMENTED: COSTS]*

**You are billed for thinking you cannot see.** Fable 5 defaults `thinking.display` to `"omitted"`, and *"you're still charged for the full thinking tokens. Omitting reduces latency, not cost."* The billed output count will not match anything visible in the response. Read `usage.output_tokens_details.thinking_tokens` to see what reasoning actually cost. *[DOCUMENTED: ADAPTIVE]*

`max_tokens` is a hard limit on **thinking plus response text combined**. At `high` and `max`, Claude *"may think more extensively and can be more likely to exhaust the `max_tokens` budget."* Seeing `stop_reason: "max_tokens"` means raise `max_tokens` or lower effort. *[DOCUMENTED: ADAPTIVE]*

**Vague prompts trigger broad scanning.** *"Improve this codebase"* costs orders of magnitude more than *"add input validation to the login function in auth.ts."* *[DOCUMENTED: COSTS]*

**Context fills, and performance degrades as it fills.** This is the constraint most best practices derive from. `/clear` between unrelated tasks — stale context is billed on every subsequent message. *[DOCUMENTED: BEST, COSTS]*

**The adversarial reviewer that always finds something.** *"A reviewer prompted to find gaps will usually report some, even when the work is sound, because that is what it was asked to do. Chasing every finding leads to over-engineering."* On a model already prone to scope creep at high effort, an unbounded review loop compounds. Tell the reviewer to flag only gaps affecting correctness or the stated requirements. *[DOCUMENTED: BEST]*

**Classifier fallback costs you twice.** When a request is flagged, you pay for the declined attempt's handoff and then run on a model you didn't choose. Practitioners report this as *"you pay the complexity cost twice (handoff latency + quota)."* On the API, a refusal before any output is not billed; a mid-stream refusal bills the input and the output already streamed. *[PRACTITIONER; DOCUMENTED: REFUSAL for the billing detail]*

**Cheap wins:** prefer CLI tools (`gh`, `aws`) over MCP servers for context efficiency; disable unused MCP servers; move workflow instructions out of `CLAUDE.md` into skills so they load on demand; use hooks to preprocess verbose output before Claude sees it. *[DOCUMENTED: COSTS]*

---

## 8. Operating it in Claude Code

**Fable 5 is not the default on any account type.** A session uses it only after `/model fable`, a `model` setting, or the `best` alias. Selecting it with `/model` persists to user settings. *[DOCUMENTED: MODELCFG]*

**Effort levels are `low`, `medium`, `high`, `xhigh`, `max`.** Default `high`. Three traps: *[DOCUMENTED: MODELCFG]*

- On first run of Fable 5, Claude Code applies **that model's** default effort even if you previously set a different level for another model, and holds it across sessions until you make an explicit choice.
- **`/effort` in non-interactive mode reports `Not applied` on Fable 5** and the session stays at the model default. Pass `--effort` at launch instead. A headless prep step that "sets effort" and reports success has done nothing.
- `max` is session-only except via `CLAUDE_CODE_EFFORT_LEVEL`. `ultracode` is session-only and rejected by both the persisted `effortLevel` setting and the env var.

**Classifier fallback is automatic, visible, and sticky.** A flagged request is re-run on the default Opus model with a notice, and **the session then continues on Opus** until `/model fable`. It can fire on the **very first request**, because that request carries `CLAUDE.md` content and git status — a repo holding security or biology material can trip it on context alone. *[DOCUMENTED: MODELCFG]*

Offensive security, CTF work, penetration testing, and biology-adjacent codebases trigger fallback *"frequently, often on the first request."* This is expected routing, not an account flag. Practitioners additionally report medical imaging, lab automation, health-data analysis and music firmware being caught, with terms like `vulnerability`, `exploit`, `hook` and `fix` implicated. *[DOCUMENTED: MODELCFG; PRACTITIONER for the specific domains]*

`/config` → turn off *"switch models when a message is flagged"* and a flagged request **pauses** with a choice instead of switching silently. But in non-interactive mode a flagged request then **ends the turn with a refusal**. For an unattended run this is a real trade — silent completion on a weaker model, or a hard stop — and the docs do not settle it. *[DOCUMENTED: MODELCFG]*

**`CLAUDE.md` files are concatenated, never overridden.** Load order runs broadest to most specific: managed policy, `~/.claude/CLAUDE.md`, project `CLAUDE.md` / `.claude/CLAUDE.md` walking down the tree, with `CLAUDE.local.md` appended after `CLAUDE.md` at each level. Managed policy cannot be excluded by any setting; `claudeMdExcludes` handles the rest. `/memory` lists what actually loaded; the `InstructionsLoaded` hook logs when and why. *[DOCUMENTED: MEMORY]*

**Task budgets do not exist here.** They are unsupported on Claude Code and Cowork surfaces. *[DOCUMENTED: BUDGET]*

**Workflow subagents ignore your permission mode.** *"The subagents the workflow spawns always run in `acceptEdits` mode and inherit your tool allowlist, regardless of your session's mode. File edits are auto-approved."* Shell commands, web fetches, and MCP tools outside the allowlist can still prompt mid-run — so allowlist what the agents need before a long run, or it will stall waiting for you. *[DOCUMENTED: WORKFLOWS]*

**Under `claude -p` and the Agent SDK, a workflow launches with no prompt at all.** *"There is no one to prompt, so tool calls follow your configured permission rules without interactive confirmation."* Combined with bypass-permissions mode, this is the configuration where an unattended Fable 5 session can spawn up to 1,000 agents with nobody asked. *[DOCUMENTED: WORKFLOWS; INFERENCE for the combination]*

**Fable 5 rejects non-default `temperature`, `top_p`, and `top_k`** with a 400 error, on every request, whether or not thinking is active. *[DOCUMENTED: ADAPTIVE]*

---

## 9. Where the sources disagree

Two live contradictions. Both matter, and neither is acknowledged by Anthropic.

### The token countdown

The Fable 5 page says *"avoid surfacing explicit context-budget counts where possible"* — a countdown makes it wrap up early, trim its work, or suggest a new session. *[DOCUMENTED: PROMPT]*

The task-budgets page describes a feature that **deliberately shows Fable 5 a running countdown** so it can *"pace itself and finish gracefully."* *[DOCUMENTED: BUDGET]*

The same page supplies the resolution. A budget too small and Claude *"may decline to attempt the task at all, scope it down aggressively, or stop early with a partial result."* A `remaining` value decremented incorrectly and *"the countdown drops faster than it should, causing Claude to wrap up earlier than the budget actually allows."*

**So the rule is not "hide the number." It is: Fable 5 believes any budget signal it sees, and paces against it. Give it an accurate one, or none.** A harness's context meter is an *inaccurate* signal — it measures context consumed, not work remaining — which is precisely why it causes premature wrap-up. Since task budgets are unsupported in Claude Code, no accurate signal is available there, so suppression is the only correct move. *[INFERENCE]*

### Emphasis and prescription

`[DOCUMENTED: BEST]` recommends `IMPORTANT` and `YOU MUST` to improve adherence. `[DOCUMENTED: PROMPT]` says brief principled instruction steers as well as enumeration, and that prescriptive scaffolding degrades Fable 5.

The best-practices page is model-general and older. On Fable 5, follow the Fable 5 page. Expect the environment to be full of instructions written from the other one. *[INFERENCE]*

---

## 10. Not verified, and open

- The 4× / 15× multipliers and the 80% / 95% variance figures are now quoted directly from `MULTI` rather than a secondhand summary. What remains unexamined is the **methodology**: these come from Anthropic's BrowseComp research evaluation, on a research task, not a coding task. Applying them to coding work is reasonable — the article itself says coding parallelizes *less* than research, so the multiplier there is if anything less favorable — but it is an extrapolation, not a measurement.
- **No Anthropic-official ratio exists for planning time versus implementation time** in a frontier engagement. Do not assume one. The mode distinction in §3 is the useful question; a ratio is not.
- Whether `max` effort's "overthinking on structured output" caveat, stated for Opus 4.7 and 4.8, holds on Fable 5. Anthropic does not repeat it in the Fable 5 section.
- Whether the `ultracode` collision in §7 shows up in practice at the severity the arithmetic suggests. Nobody has published a measurement. The individual facts are documented; the compounding is inferred.
- The practitioner claims in §6, §7 and §8 are blog posts and forum threads. They point consistently in one direction, which is worth something and is not evidence.
