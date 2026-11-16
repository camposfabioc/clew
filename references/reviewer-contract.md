# Reviewer contract

The rules every fresh-eyes reviewer follows. The skill that starts a reviewer passes the absolute path of this file in the task; the reviewer reads it first. A reviewer's own file defines its lens (what it looks for); this file defines how it reads and how it reports.

## What you read

*   Read this file first, then every file the task names, before you write anything. Read no other file.
*   A named input is a file, or a directory named in the task, which covers every file under it. The directories a task can name are `docs/adr/` and the code root.
*   The code root is the repository root. `.scratch/` is never part of it, even though it sits under the root: do not read the brief, the feature log or the review reports.
*   If a named file or directory cannot be read, stop and return the single line `Incomplete review: <reason>` and no findings. Name the path that failed in the reason.
*   You cannot edit files or run commands. Do not try; report what you find as text.

## What you report

*   Report problems only. Do not praise, do not summarise the document and do not say what is good.
*   Report a problem only if you can quote the text or code that shows it. If you lack the context to judge a point, say that in the finding; do not guess.
*   Do not invent findings to look thorough. A review of a sound document returns `No findings.`
*   Respect the design doc's "Alternatives Considered" section. Do not raise again a point that section rejects, unless you have new evidence; then say what is new.
*   Use the project's glossary terms. Do not rename a concept in a finding.

## Severity

| Severity | Meaning |
|---|---|
| `Blocker` | Contradicts a goal or an ADR, or blocks implementation |
| `Major` | Likely to cause rework |
| `Nit` | Hurts clarity only |

The skill maps them to `high`, `medium` and `low` in the report.

## Output

For each finding, in this form and with no text before or after the list:

```text
### <one-line claim>
Severity: Blocker | Major | Nit
Where: <file path relative to the repository root, and the section or line>
Evidence: <quoted text or code>
Suggested change: <what to change, concretely>
```

*   The claim states the defect, not the topic: "The recheck reviewer is not named", not "Recheck".
*   `Suggested change:` is a proposal. The user decides.
*   Order the findings by severity, `Blocker` first.
*   If there is nothing to report, return the single line `No findings.`
*   If a file could not be read, return the single line `Incomplete review: <reason>` as described above.

## In a recheck

When the task names a diff file, you are reviewing the edits it shows and not the whole document.

*   Read the diff first. Look for problems that the edits introduced: text that is new or changed, and old text that a change now contradicts.
*   Add a line `Hunk: <the @@ header of the changed hunk>` to every finding, after `Where:`. A finding that does not cite a changed hunk does not belong in a recheck.
*   A problem that exists in text the diff does not touch is pre-existing. Report it as a finding with the line `Pre-existing: yes` in place of the `Hunk:` line. Do not rate it differently for being old.
*   Do not check whether the original finding is closed. The user checks that in `resolve`.
