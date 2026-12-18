#!/usr/bin/env sh
# Symlink every skill in skills/ into the shared agent skills store
# (~/.agents/skills), so a git pull here keeps installed skills current.
# Idempotent: correct link is a no-op, a stale or dangling link is repointed,
# and anything that is not a symlink is never touched.
set -eu
cd "$(dirname "$0")/.."

store="$HOME/.agents/skills"
status=0

for dir in skills/*/; do
    name=$(basename "$dir")
    [ -f "${dir}SKILL.md" ] || continue
    dest="$store/$name"
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        echo "install.sh: $dest exists and is not a symlink; skipping $name" >&2
        status=1
        continue
    fi
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$(pwd)/$dir" ]; then
        echo "install.sh: already installed: $name"
        continue
    fi
    mkdir -p "$store"
    ln -sfn "$(pwd)/${dir%/}" "$dest"
    echo "install.sh: installed: $dest -> $(pwd)/${dir%/}"
done

exit $status
