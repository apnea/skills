#!/usr/bin/env sh
# OpenCode session stats: per-skill invocations, per-tool totals, errored calls.
# Usage: session-stats.sh [days]   (default 30)
set -eu
db="$HOME/.local/share/opencode/opencode.db"
days="${1:-30}"
since=$(( $(date +%s) - days * 86400 ))000

echo "=== coverage:"
sqlite3 -readonly "$db" \
    "SELECT datetime(MIN(time_created)/1000,'unixepoch'), datetime(MAX(time_created)/1000,'unixepoch') FROM session_part;"
echo "=== per-skill invocations (window: last $days days):"
sqlite3 -readonly "$db" \
    "SELECT COALESCE(json_extract(data,'\$.state.input.id'),'?') AS skill, COUNT(*) AS calls,
            datetime(MAX(time_created)/1000,'unixepoch') AS last_used
     FROM session_part
     WHERE type='tool' AND json_extract(data,'\$.name')='skill'
       AND time_created >= $since
     GROUP BY skill ORDER BY calls DESC;"
echo "=== tool totals (window: last $days days):"
sqlite3 -readonly "$db" \
    "SELECT json_extract(data,'\$.name') AS tool, COUNT(*) AS total
     FROM session_part
     WHERE type='tool' AND time_created >= $since
     GROUP BY tool ORDER BY total DESC;"
echo "=== errored tool calls (window: last $days days):"
sqlite3 -readonly "$db" \
    "SELECT COUNT(*) FROM session_part
     WHERE type='tool' AND json_extract(data,'\$.state.status')='error'
       AND time_created >= $since;"
