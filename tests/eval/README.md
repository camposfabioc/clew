# A/B evaluation harness (design doc, items 23 and 24)

Material for stage 8 of the design doc's build order (A/B evaluation and pre-release check). Nothing here runs by itself: each run costs tokens, and the judge is the author.

## Pieces

| File | Purpose |
|---|---|
| `skills/review-design/evals/` | `evals.json` and four design docs with one planted flaw each |
| `skills/review-code/evals/` | `evals.json` and four diffs with their tickets, one planted flaw each |
| `worktree.sh` | Builds the project for one run: a clone of the local tag `eval-base` alone (no other refs or objects, no remote) |
| `plugin-copy.sh` | Exports the plugin at HEAD to a clean folder, without `evals/`, `tests/` and `docs/`, to use as `--plugin-dir` |
| `blind.py` | Shuffles the findings of several tools into one unlabeled list, with a key |

`eval-base` is a local tag on a commit that holds no `evals/` folder. A reviewer reads two roots: the code root (the clone of `eval-base`) and the plugin folder (its task carries absolute paths under it). Neither may hold the expectations: the clone has nothing but the tag, and `--plugin-dir` must point at the copy from `plugin-copy.sh`, never at this repository. Do not push `eval-base`, and do not move it after the first run: the diffs apply to that commit.

## Before any run

*   The author reads the eight fixtures and hardens at least one planted flaw. The fixtures were drafted by the assistant, which is the same model family as the reviewers, so the flaws may be easier to find than a human would plant.
*   The author decides the labels of each finding: **planted** (one of the expectations in `evals.json`), **real but not planted** (a true flaw in the fixture) or **false alarm**. A real but not planted finding counts as neither a catch nor a false alarm. The author tallies by hand (A35); judge each `quick` finding once and reuse its label where the `full` list repeats it.
*   The author wrote the skills under test with the assistant, which is the same model family as the reviewers; read a pass with that in mind.

## One run (clew side)

Commit the plugin change under test first, then:

```sh
p=$(tests/eval/plugin-copy.sh | tail -n 1)                           # once per evaluated commit
w=$(tests/eval/worktree.sh design unstated-premise | tail -n 1)      # or: code 1-out-of-scope
cd "$w"
claude -p "/clew:review-design quick unstated-premise" --plugin-dir "$p"
#   code:  claude -p "/clew:review-code 01" --plugin-dir "$p"
cat .scratch/unstated-premise/reviews/*.md                           # the findings
cd - && tests/eval/worktree.sh clean "$w"
```

The fixture 3 diff makes `review-code` pass the brief to `code-spec`; it is a diff under review, never applied to the plugin copy.

Run each of the four fixtures three times per level (`quick`, `full`) for `review-design`, and three times for `review-code`: twelve runs per skill and level. Use a new project for each run. Save each run's report outside it before cleaning.

## Baselines

Run them in the same kind of project (`worktree.sh`), on the same fixture, so that they can read the same files. A baseline with `Bash` could run `git` in it: the clone holds only `eval-base`, so the expectations are out of reach.

| Skill | Baseline | How |
|---|---|---|
| `review-design quick` | the author's `plan-judger` | In the design project, ask the `plan-judger` skill to review `docs/designs/<fixture>.md`. Give it file access to the project; `plan-judger` does not receive the code root by itself, so on `missing-file` a run in which it could not read the repository is reported as such, not scored as a miss. |
| `review-design full` | EGM `egm-review`, option "Consolidated report with all review rubrics" | In the design project, run the EGM plugin's `egm-review` on the doc and take `consolidated_review_report.md`. It writes files next to the doc: run it in the throwaway project only. |
| `review-code` | Pocock's `code-review` | In the code project, run the `mattpocock-skills` `code-review` on the range `eval-base..HEAD`. |

`skill-creator` compares a skill with no skill or with an older version of itself, not two different skills, so it does not run the baselines or the A/B. Use it, if at all, for its `grader` on the expectations of `evals.json` once the findings are collected.

## Blind judging

```sh
tests/eval/blind.py --out judge/unstated-premise-1 --seed 1 \
  --split 'baseline=^###\s+[a-z]+-[0-9]+-[0-9]+' \
  clew=runs/clew-unstated-premise-1.md  baseline=runs/baseline-unstated-premise-1.md
```

The splitter starts a clew finding at `## F<n>:`; the clew headings `## Pre-existing (not counted)` and `## Not run (not counted)` are never findings. For another tool pass `--split NAME=REGEX`: for the EGM consolidated report, `--split 'baseline=^###\s+[a-z]+-[0-9]+-[0-9]+'`. For `plan-judger` and Pocock's `code-review`, read one real output first and write the expression for it. Check `blind.md` once: a wrong expression makes every section heading a finding and inflates the false-alarm count. The tool's finding ids and the clew-only `Status:`, `Lens:` and `Resolution:` lines are dropped from the blind list. The author labels each `B<n>` in `blind.md` and opens `key.json` afterwards.

## Pass rule

Pair the skill run and the baseline run of one fixture by their order (run 1 with run 1, and so on). The pairing is arbitrary and only fixes which two runs are compared.

*   **A run passes** when the skill catches the planted flaw, or when both the skill and its baseline miss it and the skill has at least as many judged-real findings (planted or real but not planted) as the baseline.
*   **The skill passes** when at least seven of its twelve runs pass and its false-alarm rate is not more than ten percentage points above the baseline's. The rate is false alarms divided by all findings, pooled across the twelve runs, not computed per run. A pool with no findings has a rate of 0.
*   A review skill ships only if it passes.

### Decision rule for `full`

The blind list of `full` also carries the findings of `quick` on the same fixtures, as a third source (`quick=runs/quick-<fixture>-<n>.md` next to `clew=` and `baseline=`). `full` stays in v1 only if both hold:

*   on at least two of the four fixtures, the union of its three runs holds a planted or judged-real finding that the union of the three `quick` runs on that fixture lacks;
*   its pooled false-alarm rate is not more than ten percentage points above `quick`'s.

The fixtures plant the flaw types that `quick-reviewer` already covers and none about scope, structure or architecture, which are what the other `full` lenses add. A result that removes `full` therefore means that `full` was not shown to add value on these fixtures, not that those lenses add nothing. If the rule passes too easily in the labels, tune it then (A28, A29).
