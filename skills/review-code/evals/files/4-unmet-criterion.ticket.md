# `next` for one feature

Status: in-review
Blocked by: none
Commit: PENDING

## Scope

`/clew:next <feature>` prints the state line of one feature instead of every feature.

Only `skills/next/SKILL.md` changes.

## Acceptance criteria

- `/clew:next alpha` prints only the line of feature `alpha`, in the usual four-column form.
- `/clew:next missing`, where `.scratch/missing/` does not exist, prints `No feature named missing` and stops.
- The usage message reads `Usage: /clew:next [feature] or /clew:next help`.

## Design doc section

Detailed Implementation Plan, item 12 (`skills/next/SKILL.md`).

## Comments
