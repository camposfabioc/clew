# Show the open count of the other reports in `resolve`

Status: in-review
Blocked by: none
Commit: PENDING

## Scope

When `resolve` picks the latest report that has open findings, it lists the other reports that still have open findings. The list also says how many findings are open in each of them.

Only `skills/resolve/SKILL.md` changes.

## Acceptance criteria

- The list of other reports with open findings shows the number of open findings of each report.
- The way `resolve` picks the latest report does not change.

## Design doc section

Detailed Implementation Plan, item 7 (`skills/resolve/SKILL.md`).

## Comments
