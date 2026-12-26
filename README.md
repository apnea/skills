# skills

Self-authored agent skills, standalone by design: nothing here depends on the
repo it is edited in. Skills tied to a specific repo live in that repo instead
(e.g. `research-note` lives in `~/src/research`).

## Layout

- `skills/<name>/SKILL.md` — one skill per directory (agentskills.io format;
  this layout is discoverable by `npx skills add <git-url>`)
- `skills/<name>/scripts/` — optional bundled scripts
- `scripts/install.sh` — symlink every `skills/*/` into `~/.agents/skills/`
  (the cross-agent store OpenCode reads natively)

## Install

```sh
./scripts/install.sh
```

## Skills

- **cc-report** — per-function cyclomatic complexity report and pass/fail
  gate for files or directories (lizard via uv): Uncle Bob's decision-point
  rules, verdict bands, gate and sweep modes, CRAP interpretation.
- **session-forensics** — audit OpenCode session history from
  `~/.local/share/opencode/opencode.db`: per-skill/per-tool invocation counts,
  errored calls, usage evidence for keep/remove decisions.
- **skill-writer** — capture a workflow, correction, or discovery from the
  current agent session as a validated, globally installed agent skill
  (agentskills.io format).
- **setup-repo-research** — scaffold a research project alongside code
  (`sources/`, `knowledge_base/`, `scripts/`, `notes/`), cataloged in
  `sources/README.md` and registered in `codebase-index.json`.
- **search-intent** — ambiguity gate before web research: classify the
  task's specificity; when vague, run one exploratory query, grill 1-3
  questions seeded with its results, then dispatch an anchor-rich brief.
