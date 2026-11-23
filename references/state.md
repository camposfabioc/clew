# State: paths and markers

The single definition of every path and state marker that clew skills read or write. A skill that needs a path or a format takes it from here and does not restate it.

"Stage" in the last column of the path table is the build stage (see the design doc, "Build order") in which the file or folder is first created. A path marked with a stage later than the one a skill runs in does not exist yet.

## Feature slug

A feature is identified by a slug: lower case, words joined by hyphens, at most 30 characters, characters `a-z`, `0-9` and `-` only. The slug names the feature's folder under `.scratch/` and its design doc under `docs/designs/`. `<feature>` below stands for the slug.

## Paths

All paths are relative to the repository root of the project being worked on.

| Path | Holds | Written by | Stage |
|---|---|---|---|
| `AGENTS.md` | Project instructions. Claude Code does not load it by itself, so a skill that starts a reviewer passes its path | the user | exists in the project |
| `GLOSSARY.md` | The project's terms | `interview`, `resolve` | 2 |
| `docs/adr/` | Architecture decision records, one file `NNNN-slug.md` each (numbering rules: `references/domain-modeling.md`, created in stage 2) | `interview`, `resolve` | 2 |
| `docs/designs/<feature>.md` | The design doc, with its `Status:` line | `design`, `resolve` | 2 |
| `.scratch/` | Working state for one person in one clone; the README advises listing it in `.gitignore` | | 2 |
| `.scratch/<feature>/brief.md` | The brief | `interview` | 2 |
| `.scratch/<feature>/log.md` | The feature log | every flow skill except `next` | 2 |
| `.scratch/<feature>/reviews/` | Review reports and design doc copies | `review-design`, `review-code`, `resolve` | 3 |
| `.scratch/<feature>/reviews/<YYYY-MM-DD>-<HHMMSS>-<level>.md` | One review report (format below) | `review-design`, `review-code` | 3 |
| `.scratch/<feature>/reviews/<report-name>.before.md` | Copy of the design doc taken before `resolve`'s first edit. `<report-name>` is the report's file name without `.md`. Not a report | `resolve` | 3 |
| `.scratch/<feature>/inputs/` | Files that a skill writes so that a reviewer can read them | `review-design`, `review-code` | 3 |
| `.scratch/<feature>/inputs/design-recheck.diff` | Diff between the most recent `.before.md` copy and the current design doc | `review-design recheck` | 3 |
| `.scratch/<feature>/inputs/code-<NN>.patch` | Patch of the commit of ticket `<NN>` | `review-code` | 6 |
| `.scratch/<feature>/inputs/code-<NN>-recheck.patch` | Patch of the fix commit of ticket `<NN>` | `review-code <NN> recheck` | 6 |
| `.scratch/<feature>/tickets/` | Tickets | `tickets`, `implement`, `review-code`, `resolve` | 5 |
| `.scratch/<feature>/tickets/<NN>-<slug>.md` | One ticket, numbered from `01` | `tickets` | 5 |

Reports under `reviews/` and files under `inputs/` are never read as reports unless they match the report file name above. `next` and `resolve` skip every file that ends in `.before.md` or `.diff`.

## Design doc status

One line near the top of `docs/designs/<feature>.md`:

```text
Status: draft | reviewed | approved
```

A skill reads the value after stripping any leading bullet and `**`, so `Status: draft` and `*   **Status:** draft` are both valid. A value outside the three is a malformed doc: the skill stops and names the file.

| Value | Meaning |
|---|---|
| `draft` | Written by `design`; no review has run |
| `reviewed` | A review ran and findings exist, or the doc was edited after approval |
| `approved` | The latest review found nothing, or `resolve` accepted no finding |

Any skill that edits the design doc after it is `approved` sets `Status: reviewed`. Recording a rejected finding in "Alternatives Considered" is not an edit for this rule.

## Review report

File name: `.scratch/<feature>/reviews/<YYYY-MM-DD>-<HHMMSS>-<level>.md`. The latest report is the one with the highest file name.

Levels: `quick`, `full`, `recheck`, `code-<NN>`, `code-<NN>-recheck`.

Format:

```text
# Review: <design doc or ticket> (<level>, <date>)

## F1: <one-line claim>
Status: open
Severity: high | medium | low
Lens: <reviewer>[, <reviewer>]
<evidence and explanation>
Resolution: <filled by resolve: what changed, or why rejected>

## F2: ...
```

*   `Status:` takes exactly `open`, `accepted` or `rejected`, in lower case, on the line after the heading.
*   `resolve` changes only the `Status:` line and fills `Resolution:`. For a code report it also writes `Fix commit: <sha>` on a line at the end of the report.
*   `Lens:` holds one reviewer name. A finding that a `full` review merged from duplicates (see `fresh-eyes.md`) holds every reviewer that raised it, separated by `, `. A skill that needs the lenses of a finding splits the line at the commas.
*   Reviewer severities map as `Blocker` → `high`, `Major` → `medium`, `Nit` → `low`.
*   Two final headings have no `Status:` line and are not findings:
    *   `## Pre-existing (not counted)`: problems a recheck found outside the diff.
    *   `## Not run (not counted)`: one line `- <lens>: <reason>` for each reviewer that did not finish. A `full` review that stopped after phase 1 adds the line `- phases 2-4: not run, phase 1 reported a Blocker`. A `recheck` copies every line under this heading of its source report. A review with a line under this heading never sets `approved`, and neither does a `recheck` that copied one: the next command is the review at the source level (`quick` or `full`), which reads the whole doc again.

### Count check

`next` and `resolve` run this before they count findings in a report:

1.  List the files in `reviews/` whose names match the report file name above. Skip files ending in `.before.md` or `.diff`.
2.  For each report, count the headings that start with `## F` followed by a number. Ignore `## Pre-existing (not counted)` and `## Not run (not counted)`.
3.  Count the `Status:` lines that sit on the line directly after one of those headings and hold exactly `open`, `accepted` or `rejected`.
4.  If the two counts differ, or a `Status:` value is outside the three, stop. Name the file and the finding (its `F<n>` number and claim) and tell the user to fix it by hand. Do not count past the malformed finding and do not recommend a command.
5.  Otherwise the report is valid and its `open`, `accepted` and `rejected` findings are counted from the `Status:` lines.

## Tickets

Local files only. Header lines near the top of `.scratch/<feature>/tickets/<NN>-<slug>.md`:

```text
Status: ready | in-progress | in-review | done
Blocked by: <NN>, <NN>
Commit: <sha>
```

*   The first line of the file is `# <title>`; `implement` uses it in its commit message.
*   `Blocked by:` is `Blocked by: none` when nothing blocks the ticket.
*   `Commit:` is absent until `implement` has committed; then it sits directly below the `Blocked by:` line and holds the full sha of that commit. The ticket's diff is `<Commit>^..<Commit>`.
*   `Status:` changes only as described in the design doc, "Tickets": `tickets` creates `ready`; `implement` sets `in-progress`, then `in-review`; `review-code` or `resolve` sets `done`.

## Fix commit

In a code report, the last line may be:

```text
Fix commit: <sha>
```

`resolve` writes it after it commits the fixes for accepted findings. A code report with this line and no later `code-<NN>-recheck` report needs a recheck.

## Feature log

`.scratch/<feature>/log.md` starts with the line `# Log: <feature>`. Every flow skill except `next` appends one entry when it finishes:

```text
- <date> · <skill>: <what it did>. Pending: <...>. Next: <command>.
```

`<date>` is `YYYY-MM-DD`. `tdd` is not a flow skill and writes no entry; `next` reads every feature and writes no entry. A session-freshness override ("continue" in `implement`) and the count of recommended answers the user accepted unchanged or corrected (`interview`, `design`) are recorded in the entry.
