---
name: cc-report
description: Per-function cyclomatic complexity report for a single source file, using Robert C. Martin's (Uncle Bob's) decision-point rules and thresholds. Use when asked for "cyclomatic complexity", "CC", "complexity", or "CRAP" on a file; runs lizard via uv, no project build or test run needed.
---

# cc-report — per-function cyclomatic complexity

Point this at one source file. It reports CC per function using the same
decision-point rules as Uncle Bob's CRAP tools (`crap4go`, `crap4clj`),
without a build, test run, or coverage profile.

## Run it

```sh
uv run --with lizard lizard --csv <file>
```

- Verified 2026-12-21: lizard 1.26.2, fetched on demand by `uv run --with`.
- CSV columns: `NLOC, CCN, tokens, params, length, "name@start-end@path",
  path, name, signature, start, end`. CCN is column 2; name and start/end
  lines are the last three fields.
- If the file extension doesn't reveal the language, add `-l <lang>`
  (`cpp`, `java`, `csharp`, `javascript`, `python`, `go`, ...).

## Report format

Worst-CC-first table:

```
CC  function                      lines    verdict
12  Widget.Run                    40-58    high — split it
5   simple                        60-62    low
```

Verdict bands, derived from his numbers:

- CC ≤ 5 — low. Passes his "keep CRAP below 4–6" gate for tested code.
- CC 6–10 — moderate. Refactor candidate.
- CC > 10 — high. Classic McCabe limit exceeded; split the function.

Close with the CRAP framing in one or two lines:
`CRAP = CC² × (1 − coverage)³ + CC`, so CC is the fully-tested floor and
CC² + CC is the untested ceiling (CC 6 jumps to 42 if untested). For true
CRAP with coverage, delegate to `go run
github.com/unclebob/crap4go/cmd/crap4go@latest` on Go modules.

## Counting rules (hand-checked against crap4go's source)

crap4go starts at 1 and adds 1 per: `if`, `for`, `range`, every `case`
clause **including `default`**, every `select` comm clause, and each
`&&`/`||`. lizard matches this exactly on Go.

Other languages count the same decision family: `if`/`elif`, loops,
`case` clauses, `catch`/`except`, conditional expressions (ternary),
short-circuit operators (`&&`, `||`, `and`, `or`), and Python
comprehension `for`/`if`. Two hand-checked anchors:

- two plain `if`s → CC 3
- `if a and b:` + `if c or a:` → CC 5 (two ifs plus both operators)

If a number looks wrong, re-derive it by hand from these rules before
trusting the tool.
