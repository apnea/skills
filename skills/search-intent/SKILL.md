---
name: search-intent
description: Ambiguity gate before web research — classify the task's specificity; when vague, run one exploratory query, grill the user with 1-3 questions informed by its results, then dispatch an anchor-rich brief. Use when starting web research ("research X", "find out whether", "look into", dispatching a research subagent, a multi-query search task), even phrased casually and never saying "skill". Not for a single quick lookup, questions about web search tooling itself, or codebase search.
---

# search-intent — gate, grill, then dispatch

Gate every dispatched research run. Most briefs already search well, so the
default path stays friction-free and the grill fires only on vague tasks.

## Workflow

- [ ] 1. Gate — classify the task below. Specific → dispatch as usual; the workflow ends here.
- [ ] 2. Vague → run one exploratory query on the user's raw phrasing.
- [ ] 3. Grill — 1-3 questions seeded with what the query surfaced.
- [ ] 4. Fold answers and anchors into the brief, dispatch.

## 1. Gate

Code Mode, exact shape:

```js
const r = await tools.classify({
  input: taskText, // the research task as the user stated it, or the dispatch you are about to write
  questions: [{
    type: "predicate",
    name: "specific",
    instructions: "The task states the desired outcome precisely enough to search and report back without asking the user anything.",
    criteria: {
      true: "subject, outcome, and scope are clear enough to pick search terms and judge success",
      false: "the goal, scope, or subject is fuzzy enough that searching as-is would likely miss what the user wants"
    }
  }]
})
r.specific.probability // >= 0.6 → dispatch now; < 0.6 → grill
```

0.6 is a starting line, uncalibrated. Watch the trigger rate: if nearly
every task passes, lower it; if vague tasks sail through, raise it.
A user who asks whether their query needs refinement has invoked the
grill explicitly — steps 2-3 run regardless of the score.

## 2. One exploratory query

Build it from the user's own words. Its job: harvest current terminology,
real entity names, and candidate anchors — paper IDs, repos, versions,
dataset names. The answering search runs after the brief exists, so this
query stays at exactly one.

## 3. Grill — 1-3 questions

Pick the angles that are actually unclear; seed each with what the query
surfaced, since a real name beats restating the user's phrasing:

- **Outcome** — what would you do differently depending on the answer?
- **Already known** — what do you already have, or rule out?
- **Scope** — time window, source class, geography, depth.

Where the goal is fuzzy, offer a sharpened restatement as the question —
"so the target is X specifically?" — for a one-word confirm or correct.

Completion: the answers pin down outcome, exclusions, and scope, or the
user cuts it short with "just search".

## 4. Brief and dispatch

Fold the answers in and carry the anchors. Briefs that scored highest in
the session-history intent audit carried:

- concrete identifiers — arXiv IDs, repos, versions, canonical names
- testable hypotheses — "X: confirm and source it"
- explicit scope decisions — "do not re-litigate Y"
- verification rules — primary sources, cite every claim, mark unverified

Encode query-shape guidance here too: split the task into facets, one
search per facet, and date bounds only when the task needs them.

Then dispatch as usual.

## Gotchas

- Grill HERE: the dispatched subagent runs under "work autonomously; do
  not ask questions" and cannot ask anything. Anything unresolved before
  dispatch stays unresolved.
- The gate judges task specificity only — query quality (facet coverage,
  date bounds) is brief-writing, handled in step 4.

## Example

Mid-build complaint: "FDC has no bone-in chicken item at all — idiotic.
what if I roast a whole chicken or make stock from wings?"

- Gate: 0.29 → vague.
- One query: `USDA food composition bone-in chicken roast cooked yield`
  → surfaces SR28 refuse factors, CoFID, Ciqual.
- Questions: "Nutrient accuracy for the dish as cooked, or a buyable
  product entry?" · "USDA required, or any national database?" · "Must
  the license permit redistribution?"
- Brief: "Which open national food-composition datasets cover bone-in
  chicken preparations — SR28 refuse factors, CoFID cooked yields,
  Ciqual categories? Hypothesis: none covers 'whole roasted chicken'
  directly; verify or refute. Download URLs + licenses. Primary sources
  only; mark UNVERIFIED otherwise."
- Dispatch.
