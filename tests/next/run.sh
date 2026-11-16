#!/usr/bin/env bash
# Rule tests for `/clew:next`: one fixture folder per row of the table.
# Each fixture holds a project tree and `expected.txt`; every line of `expected.txt`
# must appear in the output of `/clew:next` run in a copy of the fixture.
# Needs the `claude` CLI. Usage: tests/next/run.sh [fixture-name ...]
set -u
here=$(cd "$(dirname "$0")" && pwd)
plugin=$(cd "$here/../.." && pwd)
names=("$@"); [ ${#names[@]} -eq 0 ] && mapfile -t names < <(ls "$here/fixtures")
fail=0
run_one() {
  local name=$1 work out
  work=$(mktemp -d) || return 1
  cp -a "$here/fixtures/$name/." "$work/" && rm "$work/expected.txt"
  out=$(cd "$work" && claude -p "/clew:next" --plugin-dir "$plugin" --allowedTools "Read,Glob,Grep,Bash" 2>&1)
  local bad=0
  while IFS= read -r want; do
    grep -qF -- "$want" <<<"$out" || { echo "FAIL $name: missing: $want"; bad=1; }
  done < "$here/fixtures/$name/expected.txt"
  [ $bad -eq 0 ] && echo "PASS $name" || { echo "--- output of $name:"; echo "$out"; echo "---"; }
  rm -rf "$work"
  return $bad
}
for n in "${names[@]}"; do run_one "$n" || fail=1; done
exit $fail
