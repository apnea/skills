#!/usr/bin/env sh
# Validate an Agent Skill directory against the agentskills.io spec essentials:
# SKILL.md exists, frontmatter is first, name syntax + directory match,
# description length, 500-line body cap.
# Usage: validate.sh <skill-dir>
set -eu

[ $# -eq 1 ] || { echo "usage: $0 <skill-dir>" >&2; exit 2; }
dir=$1
f="$dir/SKILL.md"
status=0

fail() { echo "FAIL: $1" >&2; status=1; }

[ -f "$f" ] || { echo "FAIL: $f not found" >&2; exit 1; }

# Frontmatter must start at line 1 and have a closing ---
first=$(head -n1 "$f")
[ "$first" = "---" ] || fail "frontmatter must start on line 1 (got: $first)"

fm=$(awk 'NR==1 && $0!="---"{exit} NR>1{if($0=="---")exit; print}' "$f")
[ -n "$fm" ] || fail "frontmatter block is empty"

# name: extract, syntax check, directory match
name=$(printf '%s\n' "$fm" | sed -n 's/^name:[[:space:]]*//p' | head -n1)
if [ -z "$name" ]; then
    fail "missing required field: name"
elif ! printf '%s' "$name" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$'; then
    fail "name '$name' violates ^[a-z0-9]+(-[a-z0-9]+)*\$ (lowercase, digits, single hyphens)"
elif [ ${#name} -gt 64 ]; then
    fail "name longer than 64 chars"
elif [ "$(basename "$dir")" != "$name" ]; then
    fail "name '$name' does not match directory name '$(basename "$dir")'"
fi

# description: first line after the key plus indented continuation lines
# (bounded to the frontmatter block); strip block-scalar markers, count chars.
desc=$(printf '%s\n' "$fm" | awk '
    /^description:/ { d=1; sub(/^description:[[:space:]]*/, ""); print; next }
    d && /^[ \t]/   { sub(/^[ \t]*/, ""); print; next }
    { d=0 }
' | sed 's/^[|>][-+]*//' | tr -d '\n')
desc_len=$(printf '%s' "$desc" | wc -c)
[ "$desc_len" -gt 0 ] || fail "missing required field: description"
[ "$desc_len" -le 1024 ] || fail "description is $desc_len chars (limit 1024)"

# body cap: whole file under 500 lines
lines=$(wc -l < "$f")
[ "$lines" -le 500 ] || fail "SKILL.md is $lines lines (spec recommends under 500)"

if [ "$status" -eq 0 ]; then
    echo "OK: $dir (name=${name:-?}, description=${desc_len} chars, ${lines} lines)"
fi
exit "$status"
