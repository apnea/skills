---
name: cc-report
description: Per-function cyclomatic complexity report and pass/fail gate for source files or directories, using Robert C. Martin's (Uncle Bob's) decision-point rules and thresholds. Use when asked for "cyclomatic complexity", "CC", "complexity", "CRAP", or "lizard" on a file or directory; runs lizard via uv, no project build or test run needed.
---

# cc-report — cyclomatic complexity report and gate

Point this at a file or a directory (a script an agent just wrote, or a
pile of leftover helpers). It reports CC per function using the same
decision-point rules as Uncle Bob's CRAP tools (`crap4go`, `crap4clj`),
with a pass/fail gate against his thresholds.

## Run it

```sh
uv run --with lizard lizard --csv -Eoutside -Ecognitive <path>
```

- Verified 2026-12-21: lizard 1.26.2, fetched on demand by `uv run --with`.
- `<path>` may be a file or a directory. Directories are walked
  recursively; `.gitignore` is respected by default (`--no-gitignore`
  disables that).
- CSV columns: `NLOC, CCN, tokens, params, length, "name@start-end@path",
  path, name, signature, start, end, cognitive`. CCN is column 2; cognitive
  (SonarSource cognitive complexity) is the last column.
- `-Eoutside` is mandatory for scripts: it counts top-level code as one
  `*global*` function. Without it a flat script measures nothing and looks
  falsely clean.
- Unknown file extension: add `-l <lang>` (`cpp`, `java`, `csharp`,
  `javascript`, `python`, `go`, ...).

## Report format

One merged table, worst-CC-first across all files (CSV rows come grouped
per file, so sort them yourself):

```
CC  cog  function        file         lines    verdict
12  18   Widget.Run      widget.go    40-58    high — split it
7   10   *global*        tidy.py      1-12     moderate
5   2    simple          widget.go    60-62    low
```

Verdict bands, derived from his numbers:

- CC ≤ 5 — low. Passes his "keep CRAP below 4–6" gate for tested code.
- CC 6–10 — moderate. Refactor candidate.
- CC > 10 — high. Classic McCabe limit exceeded; split the function.

Cognitive complexity penalizes nesting, which CC under-reports (five
nested ifs score like five sequential ones in CC). Flag cognitive > 15 as
nesting rot even when CC looks fine.

Close with the CRAP framing in one or two lines:
`CRAP = CC² × (1 − coverage)³ + CC`, so CC is the fully-tested floor and
CC² + CC is the untested ceiling (CC 6 jumps to 42 if untested). For true
CRAP with coverage, delegate to `go run
github.com/unclebob/crap4go/cmd/crap4go@latest` on Go modules.

## Gate mode (pass/fail for throwaway scripts)

```sh
uv run --with lizard lizard -w -Eoutside -C 6 <path>
```

One warning line per offending function; exit 0 = clean, exit 1 =
something breached the threshold (verified 2026-12-21). This is the
acceptance step for a helper script an agent just wrote — run it yourself,
or have the agent run it before handing over.

`-T <field>=<limit>` gates other fields; valid names (verified): `nloc`,
`cyclomatic_complexity`, `token_count`, `parameter_count`, `length`,
`cognitive_complexity`. Example: `-T cognitive_complexity=15 -T nloc=40`.

## Sweep mode (auditing accumulated rot)

```sh
uv run --with lizard lizard -w -Eoutside -C 6 -s cyclomatic_complexity <dir>
```

Gate mode plus warnings sorted worst-first (verified descending).
`-x "<pattern>"` excludes what `.gitignore` doesn't.

## Counting rules (hand-checked against crap4go's source)

crap4go starts at 1 and adds 1 per: `if`, `for`, `range`, every `case`
clause **including `default`**, every `select` comm clause, and each
`&&`/`||`. lizard matches this exactly on Go.

Other languages count the same decision family: `if`/`elif`, loops,
`case` clauses, `catch`/`except`, conditional expressions (ternary),
short-circuit operators (`&&`, `||`, `and`, `or`), and Python
comprehension `for`/`if`. Hand-checked anchors (CC, cognitive):

- two plain `if`s → 3, 2
- `if a and b:` + `if c or a:` → 5, 4
- flat script with for+for+if+and+elif+if → 7, 10 (as one `*global*`)

If a number looks wrong, re-derive it by hand from these rules before
trusting the tool.
