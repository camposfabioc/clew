#!/usr/bin/env bash
# Rule tests for `/clew:review-design`: the `full` branch that stops after phase 1, and a
# `recheck` after a stopped `full` run. Each fixture holds a project tree, `expected.txt`
# (lines that must appear in the output) and `files.txt` (lines `<glob>|<fixed string>`: some
# file matching the glob, relative to the project, must contain the string).
# The reviewers are real agents, so a run costs tokens and the result depends on the model.
# Needs the `claude` CLI. Usage: tests/review-design/run.sh [fixture-name ...]
set -u
here=$(cd "$(dirname "$0")" && pwd)
plugin=$(cd "$here/../.." && pwd)
names=("$@"); [ ${#names[@]} -eq 0 ] && mapfile -t names < <(ls "$here/fixtures")
declare -A prompt=( [full-stopped]="/clew:review-design full demo" [recheck-after-stopped-full]="/clew:review-design recheck demo" )
fail=0
run_one() {
  local name=$1 work out bad=0
  work=$(mktemp -d) || return 1
  cp -a "$here/fixtures/$name/." "$work/" && rm "$work/expected.txt" "$work/files.txt"
  out=$(cd "$work" && claude -p "${prompt[$name]}" --plugin-dir "$plugin" --permission-mode acceptEdits --allowedTools "Read,Glob,Grep,Bash,Write,Edit,Agent" 2>&1)
  while IFS= read -r want; do
    grep -qF -- "$want" <<<"$out" || { echo "FAIL $name: output lacks: $want"; bad=1; }
  done < "$here/fixtures/$name/expected.txt"
  while IFS='|' read -r glob want; do
    # shellcheck disable=SC2086
    files=$(cd "$work" && ls $glob 2>/dev/null)
    if [ -z "$files" ] || ! (cd "$work" && grep -qF -- "$want" $files); then echo "FAIL $name: $glob lacks: $want"; bad=1; fi
  done < "$here/fixtures/$name/files.txt"
  if [ $bad -eq 0 ]; then echo "PASS $name"; else echo "--- output of $name:"; echo "$out"; echo "---"; fi
  rm -rf "$work"
  return $bad
}
for n in "${names[@]}"; do run_one "$n" || fail=1; done
exit $fail
