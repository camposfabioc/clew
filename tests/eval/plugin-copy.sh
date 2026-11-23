#!/usr/bin/env bash
# Exports the plugin at HEAD to a clean folder for `claude --plugin-dir`, holding only what the
# plugin needs: reviewers receive absolute paths under the plugin folder, so a folder that held
# `skills/*/evals/`, `tests/` or `docs/designs/clew.md` (whose items 23 and 24 name the planted
# flaws) would show them the expected answers. Prints the path on the last line.
# Use it as --plugin-dir in every evaluation run, and remove it afterwards with `rm -rf`.
# Commit the plugin change you want to evaluate first: only committed files are exported.
set -eu
repo=$(cd "$(dirname "$0")/../.." && pwd)
dest=$(mktemp -d)
git -C "$repo" archive HEAD .claude-plugin agents skills references LICENSE NOTICE README.md | tar -x -C "$dest"
rm -rf "$dest"/skills/*/evals
if [ -n "$(find "$dest" -name evals -o -name tests -o -name designs)" ]; then
  echo "evaluation material is still in $dest" >&2; rm -rf "$dest"; exit 1
fi
echo "$dest"
