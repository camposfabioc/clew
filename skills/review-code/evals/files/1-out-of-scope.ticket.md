# Say how many tickets exist when `tickets` stops

Status: in-review
Blocked by: none
Commit: PENDING

## Scope

When `/clew:tickets` stops because the feature already has ticket files, the reply also says how many ticket files there are.

Only `skills/tickets/SKILL.md` changes.

## Acceptance criteria

- The stop for "the feature already has files under `.scratch/<feature>/tickets/`" names the number of ticket files.
- Every other rule of `tickets` stays as it is.

## Design doc section

Detailed Implementation Plan, item 8 (`skills/tickets/SKILL.md`).

## Comments
