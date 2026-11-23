#!/usr/bin/env bash
# Tests of the git commands that the skills run, not of the skills. Deterministic, no `claude`.
# A pass means the command behaves as `skills/review-code/SKILL.md` (steps 3 and 4) and
# `skills/review-design/SKILL.md` (recheck) assume. It does not show that a skill runs the command.
# Usage: tests/git-commands/check.sh      Exit status 0 when every check passes.
set -u
fail=0
bad() { echo "FAIL $*"; fail=1; }
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
cd "$work" || exit 1
git init -q -b main . && git config user.name t && git config user.email t@example.invalid
n=0
commit() { n=$((n+1)); echo "$1" > "f$n.txt"; git add "f$n.txt"; git commit -q -m "$1"; }
lookup() { git log --format=%H --grep="^$1 $2:"; }   # the command of review-code step 3

commit "alpha 01: first"
commit "alpha 02: second"
commit "alpha 02 fix: a finding"
commit "alpha-2 02: other feature, same number"
commit "beta 01: first of beta"

# Exactly one match, and the neighbours do not match.
[ "$(lookup alpha 02 | wc -l)" -eq 1 ] || bad "alpha 02: expected one match"
[ "$(lookup alpha 02)" = "$(git rev-parse :/'^alpha 02:')" ] || bad "alpha 02: the match is not the ticket commit"
[ "$(lookup alpha 01 | wc -l)" -eq 1 ] || bad "alpha 01: expected one match"
# Zero matches.
[ -z "$(lookup alpha 09)" ] || bad "alpha 09: expected no match"
# Several matches: the skill must stop, so the command has to return more than one line.
commit "alpha 03: first try"
commit "alpha 03: second try"
[ "$(lookup alpha 03 | wc -l)" -eq 2 ] || bad "alpha 03: expected two matches"

# After an amend the sha changes: the old sha is no longer on the branch, and the lookup finds exactly the new commit.
commit "delta 01: to be amended"
old=$(lookup delta 01)
git commit -q --amend -m "delta 01: to be amended, reworded"
new=$(lookup delta 01)
[ "$new" != "$old" ] || bad "after amend: the sha should have changed"
[ "$(printf '%s\n' "$new" | wc -l)" -eq 1 ] || bad "after amend: expected one match for delta 01"

# A rebase that rewrites shas: the ticket's old Commit: sha must not be found on the branch, the lookup must.
git checkout -q -b topic main
commit "gamma 01: on topic"
sha=$(lookup gamma 01)
git checkout -q main
commit "main moves on"
git checkout -q topic && git rebase -q main
[ "$(lookup gamma 01 | wc -l)" -eq 1 ] || bad "after rebase: expected one match for gamma 01"
[ "$(lookup gamma 01)" != "$sha" ] || bad "after rebase: the sha should have changed"
git branch --contains "$sha" 2>/dev/null | grep -q topic && bad "after rebase: the old sha is still on topic"
git checkout -q main

# The patch of a commit, and the error for a commit with no parent (review-code step 3).
c=$(lookup beta 01)
git diff "$c^" "$c" > p.patch || bad "git diff <commit>^ <commit> failed on a normal commit"
[ -s p.patch ] || bad "the patch of a normal commit is empty"
root=$(git rev-list --max-parents=0 HEAD | head -n1)
git diff "$root^" "$root" >/dev/null 2>&1 && bad "git diff on a commit with no parent should fail"

# `git diff --no-index` exits 1 when the files differ and 0 when they are equal (review-design recheck).
printf 'one\n' > before.md; printf 'one\ntwo\n' > doc.md; cp before.md same.md
git diff --no-index before.md doc.md > d.diff; rc=$?
[ $rc -eq 1 ] || bad "--no-index on different files exited $rc, expected 1"
[ -s d.diff ] || bad "--no-index on different files wrote an empty diff"
git diff --no-index before.md same.md > e.diff; rc=$?
[ $rc -eq 0 ] || bad "--no-index on equal files exited $rc, expected 0"
[ ! -s e.diff ] || bad "--no-index on equal files wrote a diff"
# Caveat the skill does not cover: a missing file also exits 1 and writes an empty diff, so only the
# existence of the `.before.md` copy (which the skill picks from the folder) keeps that case away.
git diff --no-index before.md missing.md > m.diff 2>/dev/null; rc=$?
{ [ $rc -eq 1 ] && [ ! -s m.diff ]; } || bad "--no-index on a missing file: expected status 1 and an empty diff, got $rc"

[ $fail -eq 0 ] && echo "PASS git command checks"
exit $fail
