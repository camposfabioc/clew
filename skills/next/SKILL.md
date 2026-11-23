---
name: next
description: Report where each feature stands and which clew command comes next, one line per feature, without running it. `next help` prints the flow map and the skill list. Usable at any point of the clew flow.
disable-model-invocation: true
---

# next

Read the files of every feature in `.scratch/` and print where each one stands and the one command that comes next. You only read and report: you never run the command you recommend, you write no file, you append no log entry and you print no footer. Every path below is relative to this skill's folder, except the project paths that start with `.scratch/` or `docs/`, which are relative to the current directory (the project's repository root).

Read first:

*   `../../references/state.md`: paths, the `Status:` values, the report format and its **Count check**, the ticket header lines and the **Fix commit** line.

Reply in the user's language, but print stage names and commands exactly as written below, so the output can be checked.

## Arguments

*   No argument: the state report (steps 1 to 4).
*   `help`: the flow map (the last section).
*   Anything else: print `Usage: /clew:next or /clew:next help` and stop.

## Steps

1.  **Find the features.** Each folder directly under `.scratch/` that has a `brief.md` or a `log.md` is a feature; its slug is the folder name. Take them in alphabetical order. If there is none (no `.scratch/`, or no such folder), print the single line

    ```text
    - | no feature folder | /clew:interview | same session
    ```

    and stop.

2.  **Read the state of each feature.** State markers come first; the log is context only. List folders with a shell command (`ls -A`, `find`), not with a name pattern guessed from memory: a folder such as `reviews/` or `tickets/` that you did not list is not empty, it is unread.
    *   `.scratch/<feature>/brief.md`, and `docs/designs/<feature>.md` with its `Status:` line.
    *   Every report in `.scratch/<feature>/reviews/`, selected and checked as the **Count check** in `state.md` says. Skip every file that ends in `.before.md` or `.diff`. Design reports have the level `quick`, `full` or `recheck`; code reports have `code-<NN>` or `code-<NN>-recheck`.
    *   Every ticket in `.scratch/<feature>/tickets/` with its `Status:` and `Blocked by:` lines.
    *   The last line of `.scratch/<feature>/log.md`, only to explain a state that no row below matches.

3.  **Walk the rows in order and take the first that matches.** The rows are the rule table of the design doc, "Navigation". A row that names a ticket number `<NN>` takes the lowest number that matches.

    | # | State on disk | Stage | Command | Session |
    |---|---|---|---|---|
    | 1 | no `brief.md` | `interview not finished` | `/clew:interview` | same session |
    | 2 | `brief.md`, no design doc | `ready to design` | `/clew:design` | new session |
    | 3 | any report fails the count check | `malformed report` | none (see below) | - |
    | 4 | design doc `draft`, no design report | `ready for review` | `/clew:review-design quick` | new session |
    | 5 | the latest design report has an `open` finding | `resolving` | `/clew:resolve` | same session |
    | 5b | design doc `reviewed`, the latest design report has no `open` and no `accepted` finding, and it holds the stop line defined in `state.md` under `## Not run (not counted)` | `design not fully reviewed` | `/clew:review-design full` | new session |
    | 5c | design doc `reviewed`, the latest design report has no `open` and no `accepted` finding, and it has a line under `## Not run (not counted)` for a lens that did not finish (not the stop line of row 5b) | `review incomplete` | `/clew:review-design <source level>` | new session |
    | 6 | design doc `reviewed`, and either every finding of the latest design report is closed with at least one `accepted`, or tickets exist | `design changed after review` | `/clew:review-design recheck` if a `.before.md` copy exists, otherwise `/clew:review-design quick` | new session |
    | 7 | design doc `approved`, no tickets | `ready to split` | `/clew:tickets` | same session |
    | 8 | a code report has an `open` finding | `resolving code` | `/clew:resolve <NN>` | same session |
    | 9 | a code report has `Fix commit:` and no `code-<NN>-recheck` report with a higher file name | `fixes need a recheck` | `/clew:review-code <NN> recheck` | new session |
    | 10 | a ticket is `in-review` and no code report exists for it | `waiting for review` | `/clew:review-code <NN>` | new session |
    | 11 | a ticket is `in-progress` | `implementation not finished` | `/clew:implement <NN>` | new session |
    | 12 | a ticket is `ready` and every ticket in its `Blocked by:` is `done` (or it says `none`) | `ready to build` | `/clew:implement <NN>` | new session |
    | 13 | tickets are left (not `done`) and none matches row 12 | `blocked` | none (see below) | - |
    | 14 | every ticket is `done` | `feature complete` | none | - |

    Notes on the rows:
    *   Rows 1 and 2 are about `brief.md` and the design doc. A feature with a design doc but no `brief.md` is row 1.
    *   Row 5c: the source level is the level (`quick` or `full`) of the latest design report whose level is `quick` or `full`; the latest report may be a `recheck` that copied the line. A recheck reads only a diff, so it cannot give that lens the whole doc.
    *   "No design report" in row 4 means no report with the level `quick`, `full` or `recheck`. The latest design report is the one with the highest file name among them.
    *   A design doc whose `Status:` is outside `draft`, `reviewed` and `approved`, or a ticket whose `Status:` is outside `ready`, `in-progress`, `in-review` and `done`, is a malformed file: treat it like row 3 and name the file and the value.
    *   Before you report `state not recognised`, list `reviews/` and `tickets/` of that feature again and walk the rows once more; most misses are an unread file.
    *   If no row matches (for example a `reviewed` doc with no report and no tickets), report the stage `state not recognised`, the command `none`, and add the last log entry's `Pending:` and `Next:` text so the user can see what the log expected.
    *   A ticket's `Blocked by:` lists numbers; a number with no ticket file counts as not `done`.
    *   Row 4 has an alternative, `full`, in the design doc. Do not print it here; the footers of the flow skills carry alternatives.

4.  **Print one line per feature**, in this form, and nothing else except what the malformed and blocked cases below add:

    ```text
    <slug> | <stage> | <command> | <session>
    ```

    *   **Malformed report (row 3, CUJ 7).** The command column reads `none: <path of the file> <F<n>: claim> has Status "<value>"; fix it by hand`. Use the count check's own finding: the file, the `F<n>` number and claim, and the value or count mismatch. Recommend no command and do not count past that finding. The same wording applies to a malformed design doc or ticket, with the file and the value.
    *   **Blocked (row 13).** The command column reads `none: <NN> blocked by <NN>, <NN>; <NN> blocked by <NN>`, one entry for each open ticket, with what blocks it.
    *   **Complete (row 14)** and **not recognised**: the command column starts with `none`.

## `next help`

Print the contents of `../../references/flow.md`. Then, for each folder `../<skill>/` that has a `SKILL.md`, print one line `/clew:<name>: <description>`, taking `name` and `description` from its frontmatter, in alphabetical order. Copy each `description` character for character and do not reword it. Add no comment and no closing remark; nothing else is printed and nothing is written.
