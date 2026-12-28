---
name: session-forensics
description: Audit OpenCode session history — per-skill or per-tool invocation counts, errored tool calls, session provenance, or any "how often was X actually used" question. Queries the local OpenCode SQLite store; use when usage evidence is needed to decide keep/remove/merge for skills, tools, or MCP servers.
---

# OpenCode session forensics

All history lives in one SQLite database: `~/.local/share/opencode/opencode.db`.
Always open it read-only: `sqlite3 -readonly`.

## Facts that save the rediscovery tax

- The `part` table is empty (legacy). Real message parts live in **`session_part`**
  (columns: `session_id`, `type`, `time_created`, `data` — `data` is JSON).
- Tool name is at `$.name` (not `$.tool`); its arguments at `$.state.input.*`;
  outcome at `$.state.status`.
- `time_created` / `time_updated` are **milliseconds**.
- Session identity: `session_v2` (`id` = `ses_…`, `slug`, `title`, `directory`);
  the current session is the newest `time_updated`.
- The DB is a rolling window: it holds roughly the last 2 weeks, not all
  history. State the coverage window in any answer.
- MCP tool calls appear in the same table with namespaced names
  (`server_tool`); a GROUP BY over `$.name` shows everything at once.

## Transcript export (verified 2026-12-28)

Full transcript as JSON, no SQL needed:

```sh
opencode session export <ses_id> [--sanitize]
```

- Works from any cwd (session lookup is global, not project-scoped);
  `--sanitize` redacts transcript and file data.
- Shape: `info` (session metadata) + `messages[]`.
  User text is at `messages[].text` with the role in `messages[].type`
  (`user` / `assistant`), **not** a `role` field. Assistant text blocks are at
  `messages[].content[]`, keeping entries where `.type == 'text'`; tool-call
  parts live in the same array with other `type` values.

## Queries (verified 2026-12-18)

Per-skill invocation counts and last use:

```sql
SELECT json_extract(data,'$.state.input.id') AS skill, COUNT(*) AS calls,
       datetime(MAX(time_created)/1000,'unixepoch') AS last_used
FROM session_part
WHERE type='tool' AND json_extract(data,'$.name')='skill'
GROUP BY skill ORDER BY calls DESC;
```

Tool totals with a recent-window column:

```sql
SELECT json_extract(data,'$.name') AS tool, COUNT(*) AS total,
       SUM(CASE WHEN time_created >= (strftime('%s','now')-2592000)*1000
                THEN 1 ELSE 0 END) AS recent
FROM session_part WHERE type='tool' GROUP BY tool ORDER BY total DESC;
```

Errored tool calls:

```sql
SELECT COUNT(*) FROM session_part
WHERE type='tool' AND json_extract(data,'$.state.status')='error';
```

Shell-command usage (e.g. did anything actually run a binary):

```sql
SELECT json_extract(data,'$.state.input.command')
FROM session_part
WHERE type='tool' AND json_extract(data,'$.name')='shell'
  AND json_extract(data,'$.state.input.command') LIKE '%<needle>%';
```

`scripts/session-stats.sh` wraps the first two plus errors; pass a window in
days (default 30). Interpretation caveats: invocation counts understate skills
that shape behavior without being formally called (AGENTS.md guidance, direct
script runs); always separate "tool invoked" from "thing the tool manages was
used".
