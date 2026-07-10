# Source material adaptation

Take whatever material exists — handed to you or discovered — and get it to the right level of specificity and direction for Fable 5. Instructions written for older models don't merely underperform here; they can actively degrade the model.

Read `references/fable-5.md` first. Everything below judges material against it.

## Establish the mode, then judge readiness against it

Settle which mode this is before reading a single document: **planning**, **implementation of an existing spec**, or **scope-then-execute** (`references/fable-5.md` §3). Material can only be judged against a mode, not against an abstract standard.

**Planning.** The material needs to convey intent — what is wanted, for whom, and why — plus whatever constraints are real. It does *not* need files, interfaces, or a verification plan. Those are what the session produces. Flagging their absence would be asking the input to contain its own output.

**Implementation.** Hold it to the spec bar: names the files and interfaces involved, states what is out of scope, ends with an end-to-end verification step that proves the feature works. If it doesn't, say so and stop. Handing an underspecified task to an implementation session means paying exploration rates to watch the model derive a specification, while it quietly settles open questions along the way.

**Scope-then-execute.** Intent must be clear, and open questions must be marked *as* open. A thorough model with no boundary will resolve them as a side effect of being helpful.

The universal bar, in every mode: the user must be able to say what they want. Not "I want to build an app," but an app that does these things, for these people, under these constraints.

**The gate's remedy is never "go away."** When intent is there but the spec isn't, run a planning session: let Fable 5 interview the user, produce the spec, then execute in a **fresh session** whose context carries the spec rather than the conversation that produced it. The user can always override the gate. The default is to name the gap.

There is no Anthropic-official ratio for planning time versus implementation time. Don't infer one. The mode is the useful question; a ratio isn't.

## Adapt, section by section

Record a rationale for each significant change. A diff without reasons is a diff nobody can review. Prefer adapted copies alongside the originals over editing in place — a document the user can diff is one they can argue with. Back up first (`cp <file> <file>.bak`), and ask which documents are in scope rather than guessing at filenames or assuming a layout.

**Soften over-prescription; preserve intent.** Fable 5's instruction-following is strong enough that a brief principled instruction steers as well as an itemized list. Long enumerations of "ALWAYS do X, NEVER do Y, you MUST Z" are the pattern that degrades it. Delete the enumeration; keep the *why* it was protecting.

**Strip reasoning-narration instructions entirely.** Anything telling the model to show its work or explain its thought process in the response can trigger the `reasoning_extraction` classifier and force a fallback to Opus. Not a style preference — a correctness bug that costs you the model you're paying double for.

**Add specificity only where it is load-bearing.** A number that changes what someone does belongs in the document. A number added because the section looked thin reads later as a decision nobody made.

**Mark settled decisions as settled**, so Fable 5 doesn't relitigate them and burn a long turn surveying alternatives. Two sentences: what was decided, and why.

**And keep the disagreement channel open in the same breath.** A settled decision is a strong starting point, not a gag order. Say explicitly that a substantive disagreement should be surfaced rather than silently complied with or silently overridden, and that the bar for raising one is high. It's easy to mark things settled so emphatically that the model won't tell you when one is wrong — which costs you the main thing a frontier model is for.

**Keep intentionally-open questions open, and label them as intentional**, noting what each is waiting on. The scope-bound instruction in `references/fable-5.md` §4 is what keeps a thorough model's hands off them.

**Encode clean continuation.** The goal of an expensive session is rarely a finished artifact; it's a cleanly continuable one. A shorter handoff a weaker model can finish beats a longer one that leaves load-bearing judgement implicit.

**Preserve whatever layering already exists.** Where a project separates a stable "why" layer from a faster-moving "how" layer, keep them separate — merging feels tidy and lets implementation churn drag the principles along with it. Where no such split exists, don't impose one. That's a refactor nobody asked for.

## Write a fresh kickoff prompt

Write it for Fable 5. Don't port an older template — that's the same mistake as reusing an old-model skill, and it's the mistake this function exists to catch.

Carry: the goal and the *why*, in the shape *"I'm working on [larger task] for [who]. They need [what it enables]. With that in mind: [request]"*; the mode, stated plainly; the verbatim scope-bound block; where the settled decisions and open questions are, with standing permission to disagree; the verification setup, using fresh-context verifier subagents against the spec at a stated interval; and, if the run is long or unattended, the autonomy reminder and readability addendum verbatim from §4.

Lead with the outcome. Keep it principled rather than enumerated. A kickoff prompt that violates the brevity guidance it contains is a poor advertisement for the guidance.

## Sourcing

Every factual claim about Fable 5 in an adapted document should trace to `references/fable-5.md` or to a tool result from this session. Where a claim can't be confirmed, label it unconfirmed **at the point it appears** — not in a footnote — and say what would confirm it.

The tempting failure is laundering a plausible claim into a stated fact because it makes the document read better. A document whose confidence is calibrated is worth more than one that sounds authoritative and is wrong in two places nobody can find.
