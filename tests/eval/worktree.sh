#!/usr/bin/env bash
# Builds a throwaway project for one A/B evaluation run: a clone of the tag `eval-base` alone
# (`--no-local`, one tag, no remote), which predates every `evals/` folder. A reviewer that reads the
# code root, or runs `git` in it, cannot reach the expectations: the clone holds none of this
# repository's other refs or objects. Prints the path of the project on the last line.
#
#   tests/eval/worktree.sh design <fixture>   fixture: unstated-premise | undefined-term |
#                                             decision-left-open | missing-file
#       Copies skills/review-design/evals/files/<fixture>.md to docs/designs/<fixture>.md
#       (Status: draft). Run `/clew:review-design quick|full` there with the feature <fixture>.
#   tests/eval/worktree.sh code <fixture>     fixture: 1-out-of-scope | 2-avoided-term |
#                                             3-adr-conflict | 4-unmet-criterion
#       Applies skills/review-code/evals/files/<fixture>.diff, commits it as `clew <NN>: <title>`,
#       writes the ticket to .scratch/clew/tickets/<NN>-<name>.md with Status: in-review and
#       `Commit: <sha>`. The feature is `clew`, so its design doc is docs/designs/clew.md of the tag.
#       Run `/clew:review-code <NN>` there.
#   tests/eval/worktree.sh clean <path>       removes a project made by this script.
# The tag is local and must not be pushed or moved. Needs git.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
tag=eval-base
git -C "$repo" rev-parse -q --verify "refs/tags/$tag" >/dev/null || { echo "missing tag $tag" >&2; exit 1; }

kind=${1:-}; name=${2:-}
case "$kind" in
  clean)
    [ -n "$name" ] || { echo "usage: worktree.sh clean <path>" >&2; exit 1; }
    case "$name" in /tmp/*|"${TMPDIR:-/tmp}"/*) ;; *) echo "refusing to remove $name: not under a temporary folder" >&2; exit 1 ;; esac
    [ -d "$name/.git" ] || { echo "$name is not a project made by this script" >&2; exit 1; }
    rm -rf "$name"; exit 0 ;;
  design|code) [ -n "$name" ] || { echo "usage: worktree.sh $kind <fixture>" >&2; exit 1; } ;;
  *) echo "usage: worktree.sh design|code <fixture> | clean <path>" >&2; exit 1 ;;
esac

work=$(mktemp -d)
rm -rf "$work"
git clone -q --no-local --single-branch --no-tags --branch "$tag" "$repo" "$work" 2>/dev/null
git -C "$work" remote remove origin
fail() { echo "$1" >&2; rm -rf "$work"; exit 1; }

if [ "$kind" = design ]; then
  src="$repo/skills/review-design/evals/files/$name.md"
  [ -f "$src" ] || fail "no fixture $src"
  cp "$src" "$work/docs/designs/$name.md"
  echo "$work"; exit 0
fi

diff="$repo/skills/review-code/evals/files/$name.diff"
ticket="$repo/skills/review-code/evals/files/$name.ticket.md"
[ -f "$diff" ] && [ -f "$ticket" ] || fail "no fixture $name"
num=${name%%-*}; slug=${name#*-}
nn=$(printf '%02d' "$num")
title=$(sed -n '1s/^# //p' "$ticket")
cd "$work"
git apply --check "$diff" || { cd "$repo"; fail "$name.diff does not apply to $tag"; }
git apply "$diff"
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "clew $nn: $title"
sha=$(git rev-parse HEAD)
mkdir -p .scratch/clew/tickets
sed "s/^Commit: PENDING$/Commit: $sha/" "$ticket" > ".scratch/clew/tickets/$nn-$slug.md"
echo "$work"
