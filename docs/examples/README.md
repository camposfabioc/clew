# Examples: clew reviewing itself

clew was built with its own flow. These are the real review reports, copied without edits, from two review loops in its development. They show what a report looks like and how a loop ends. The commit hashes inside the reports (`Fix commit:` lines) are those of the history before it was rewritten to a no-reply author address, so they match no commit here; the hashes in the tables below are the current ones, and the commit messages (`clew 07 fix: ...`) are unchanged. The ticket and design doc they cite as `.scratch/clew/...` were working state of one clone and are not in this repository; the design doc is [../designs/clew.md](../designs/clew.md).

## Code review loop: ticket 07, the `full` design review

`/clew:review-code 07` started two fresh-eyes reviewers (`code-standards` and `code-spec`) on the commit of the ticket. After each `/clew:resolve` the author's fixes went into one commit, and `review-code recheck` read only that commit.

| Round | Report | Findings | Result |
|---|---|---|---|
| 1 | [1-review.md](code-review/1-review.md) | 13 (4 medium, 9 low) | all accepted, fixed in `9c89bee` |
| 2 | [2-recheck.md](code-review/2-recheck.md) | 8 | all accepted, fixed in `d15ff5d` |
| 3 | [3-recheck.md](code-review/3-recheck.md) | 1 | accepted, fixed in `085155c` |
| 4 | [4-recheck.md](code-review/4-recheck.md) | 0 | ticket set to `done` |

## Design review loop: the design doc itself

`/clew:review-design quick` ran one reviewer (`quick-reviewer`) on `docs/designs/clew.md`. `/clew:resolve` walked each finding with the author, who accepted or rejected it.

| Round | Report | Findings | Result |
|---|---|---|---|
| 1 | [1-quick.md](design-review/1-quick.md) | 11 | all accepted; the doc was edited |
| 2 | [2-recheck.md](design-review/2-recheck.md) | 6 | all accepted; the doc was edited |
| 3 | [3-recheck.md](design-review/3-recheck.md) | 8 | all rejected, with reasons recorded in the design doc's "Alternatives Considered" (A28 to A35); the author stopped the loop |

Round 3 is there on purpose. The reviewer kept finding things, and the decision to stop was the author's, made in the main session. That is the rule the flow is built on: reviewers report, the user decides.

## What these do not show

The reviewers and the author are the same model family, and the author wrote the skills under test. These loops show the workflow running end to end; they do not show that the reviewers catch more than a baseline would. The evaluation that would is planned and not run: see "Status" in the [README](../../README.md).
