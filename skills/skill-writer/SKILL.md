---
name: skill-writer
description: Write a new Agent Skill (agentskills.io SKILL.md format) that captures a workflow, correction, or discovery from the current session as a reusable, installable skill. Use when the user asks to save, capture, write, create, or package something as a skill — "make this a skill", "save this workflow", "capture what we just did", "remember this as a skill" — or wants a procedure from this session made repeatable, even without naming skills explicitly. Extracts the real steps and corrections from session context, writes spec-compliant frontmatter and instructions, validates, and installs globally. Not for using or reviewing existing skills.
---

# Skill writer

Turn what just happened in this session — a workflow that worked, corrections
the user made, facts that were expensive to discover — into an Agent Skill: a
directory containing `SKILL.md` (YAML frontmatter + Markdown instructions).

The single most important rule: **a skill only adds value if it contains what
the agent would not know anyway.** Mine the session for real specifics; never
pad with generic advice the target agent already has.

## Workflow

- [ ] 1. Scope and extract: pick the slice (default: the last coherent
      operation), then extract the expertise from it
- [ ] 2. Confirm name, home, and boundary with the user
- [ ] 3. Write `SKILL.md` (and optional `scripts/` / `references/`)
- [ ] 4. Validate, fix, re-validate
- [ ] 5. Install and register

## 1. Extract from the session

Scope first: a skill captures ONE coherent unit of work — the operation just
completed, or a small logical group of operations that belong together —
not the whole session. Default to the most recent completed operation.
Earlier parts of the session are material only when they feed that slice
(a correction, a discovered fact); unrelated work is left out. If the
session contains several plausible slices or the boundary is unclear, ask
the user which one to capture before writing anything.

Then re-read just that slice and collect:

- **Steps that worked** — the sequence that led to success. Include false
  starts only when they are likely mistakes worth warning against.
- **Corrections** — every place the user steered you ("use X not Y", "check Z
  first"). These are the highest-value content; they become the gotchas.
- **Expensive facts** — anything that required a tool call, doc fetch, or a
  failed attempt to learn (paths, API quirks, schema details, version pins).
- **Input/output shapes** — what the data looked like going in and coming out.
- **Context the user supplied** — conventions, constraints, preferences.

If the session contains none of this (nothing was done, nothing learned), say
so and ask what expertise to encode instead of inventing it.

## 2. Confirm scope with the user

One round of questions (use the question tool if available):

1. **Name** — kebab-case, verb-noun where possible (`cut-release`,
   `fix-flaky-tests`).
2. **Home** — standalone skills live in `~/src/skills/skills/<name>/` (the
   default; `scripts/install.sh` there symlinks them into `~/.agents/skills/`
   so they are globally available). Skills tied to one repo live in that repo
   instead. Confirm which.
3. **Boundary** — one line on what nearby tasks should NOT trigger it.

## 3. Write SKILL.md

### Frontmatter (hard spec requirements)

- `name`: 1–64 chars, `^[a-z0-9]+(-[a-z0-9]+)*$` only, no consecutive
  hyphens, and it **must match the parent directory name exactly**.
- `description`: 1–1024 chars. This is the ONLY trigger mechanism — the agent
  loads just name + description at startup and decides from that. Write it as
  an instruction to the agent: what it does + "Use when…" with concrete
  trigger phrases (including casual ones that don't say "skill") + a boundary
  clause ("Not for…") to prevent near-miss false triggers.
- Frontmatter must be the first bytes of the file. Everything else is
  optional; keep it minimal unless there is a real need.

### Body

- Keep the whole body under 500 lines — it loads entirely on every activation.
  Push detail into `references/*.md` and say **when** to load each file
  ("Read `references/api-errors.md` if X happens"), not just "see references/".
  File references are relative to the skill root, one level deep.
- **Procedures over declarations**: teach how to approach the class of
  problem, not the answer to one instance.
- **Defaults, not menus**: pick one default tool/approach; mention
  alternatives only as escape hatches.
- **Specificity to fragility**: be prescriptive where sequence matters
  ("run exactly this"), explain the why and leave freedom where variation is
  safe.
- Include a **Gotchas** section near the top when there are non-obvious
  environment facts (indented continuations, units, soft deletes, name
  mismatches). Gotchas belong in `SKILL.md` itself, not a reference file —
  the agent won't know when to load a file for a surprise it can't foresee.
- For multi-step workflows, use an explicit checklist with validation gates.
- Provide a concrete example (input → output) when the format matters.

### Template

```markdown
---
name: <kebab-case-name>
description: <what it does>. Use when <trigger phrases>, even if
  <variant wording>. Not for <near-miss boundary>.
---

# <Title>

<One-sentence purpose.>

## Workflow

- [ ] 1. …
- [ ] 2. …

## <Step sections with the actual commands/patterns>

## Gotchas

- <concrete correction>

## Example

<input → output>
```

## 4. Validate

Run the validator bundled with this skill on the new skill directory:

```sh
bash scripts/validate.sh <path-to-new-skill-dir>
```

It checks frontmatter presence, name syntax and directory match, description
length, and the 500-line body cap. Fix every failure and re-run until it
passes, then re-read the skill once against this checklist:

- Does the description cover casual trigger phrasings that never say "skill"?
- Is there any generic sentence the target agent would already know? Cut it.
- Would each instruction change behavior, or is it decoration?

## 5. Install and register

- Standalone (`~/src/skills`): run `./scripts/install.sh` from that repo, and
  add a one-line bullet for the skill to its `README.md` under "Skills".
- Repo-specific: follow that repo's own skill conventions and registration
  steps; ask if unclear.

Report to the user: name, location, what triggers it, and how to test it
(a realistic prompt that should fire it).
