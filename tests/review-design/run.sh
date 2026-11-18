#!/usr/bin/env bash
# Rule tests for `/clew:review-design`: the `full` branch (stopped after phase 1, and completed),
# a `recheck` after a stopped `full` run, and a `recheck` after a completed `full` run.
# Each fixture holds a project tree, `prompt.txt` (the command to run), `expected.txt`
# (lines that must appear in the output), an optional `forbidden.txt` (lines that must not
# appear) and `files.txt` (lines `<glob>|<fixed string>`: some
# file matching the glob, relative to the project, must contain the string).
# The reply names the reviewers that ran, so `expected.txt` can check which ones started; it does
# not prove that each one finished. `recheck-after-stopped-full` asserts the footer
# `/clew:review-design full`, which holds only while the recheck finds nothing in its one-line edit;
# `full-complete` assumes that phase 1 does not stop on a sound doc.
# The reviewers are real agents, so a run costs tokens and the result depends on the model.
# Needs the `claude` CLI. Usage: tests/review-design/run.sh [fixture-name ...]
set -u
here=$(cd "$(dirname "$0")" && pwd)
plugin=$(cd "$here/../.." && pwd)
names=("$@"); [ ${#names[@]} -eq 0 ] && mapfile -t names < <(ls "$here/fixtures")
fail=0
run_one() {
  local name=$1 work out bad=0
  work=$(mktemp -d) || return 1
  cp -a "$here/fixtures/$name/." "$work/" && rm -f "$work/expected.txt" "$work/forbidden.txt" "$work/files.txt" "$work/prompt.txt"
  out=$(cd "$work" && claude -p "$(cat "$here/fixtures/$name/prompt.txt")" --plugin-dir "$plugin" --permission-mode acceptEdits --allowedTools "Read,Glob,Grep,Bash,Write,Edit,Agent" 2>&1)
  while IFS= read -r want; do
    grep -qF -- "$want" <<<"$out" || { echo "FAIL $name: output lacks: $want"; bad=1; }
  done < "$here/fixtures/$name/expected.txt"
  if [ -f "$here/fixtures/$name/forbidden.txt" ]; then
    while IFS= read -r nope; do
      ! grep -qF -- "$nope" <<<"$out" || { echo "FAIL $name: output has: $nope"; bad=1; }
    done < "$here/fixtures/$name/forbidden.txt"
  fi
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
