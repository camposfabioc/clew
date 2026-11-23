# Stale ticket warning

*   **Author:** eval-fixture
*   **Status:** draft
*   **Date:** 2026-11-20

--------------------------------------------------------------------------------

## Overview

`/clew:next` prints one line per feature. This change adds a `stale` mark to that line when a ticket of the feature has stayed `in-progress` or `in-review` for more than 7 days. The mark tells the user that work was started and then left.

## The Problem

A user starts `/clew:implement 03`, is pulled away for two weeks and returns to a feature whose `next` line reads `implement 03 in progress`. Nothing says that the ticket has been open for a long time, so the user does not know that the code, the design doc or the other tickets may have moved on.

## Goals

*   `next` marks a feature `stale` when at least one of its tickets has been `in-progress` or `in-review` for more than 7 days.
*   The mark appears in the stage column of the line and changes no other column.
*   A ticket that is `ready` or `done` never causes the mark.

## Non-Goals

*   No automatic action: `next` still only reads and reports.
*   No setting for the number of days; the threshold is 7 in v1.
*   No mark for a design doc that has stayed `draft` or `reviewed` for a long time.

## Terms and sources

*   **Feature**, **Ticket**, **Feature log**: as in `GLOSSARY.md`.
*   **Stale**: a ticket is stale when it has stayed `in-progress` or `in-review` for more than 7 days, counted in whole days.
*   `skills/next/SKILL.md` and `references/state.md` are the files this change touches.

## Open Questions

None open.

## Critical User Journeys (CUJs)

### CUJ 1: Returning after two weeks

*   **Given**: Ticket 03 of feature `alpha` has been `in-progress` for 14 days.
*   **When**: The user runs `/clew:next`.
*   **Then**: The line for `alpha` shows the stage `implementation not finished (stale)` and the same command as before.

### CUJ 2: Recent work

*   **Given**: Ticket 03 of feature `alpha` has been `in-progress` for 2 days.
*   **When**: The user runs `/clew:next`.
*   **Then**: The line for `alpha` has no `stale` mark.

## Technical Plan (Architecture)

1.  After `next` has chosen the stage of a feature (step 3 of its skill), it checks every ticket of the feature that is `in-progress` or `in-review`. The check reads the date on which the ticket's `Status:` last changed and compares it with today's date.
2.  If the difference is more than 7 whole days for any such ticket, the stage column gets the suffix ` (stale)`. The suffix does not change which command is recommended, so a stale feature still gets the command that the table gives.
3.  The test fixtures of `tests/next/` get two more folders, one for CUJ 1 and one for CUJ 2.

## Alternatives Considered

### Where the mark appears

#### A1: A separate column for the mark

*   **Pros**: The stage text stays exactly as before.
*   **Cons**: Every consumer of the line has to learn a new column, and the fixtures' `expected.txt` files all change.
*   **Reason for Rejection**: A suffix on the stage leaves the four existing columns in place.

--------------------------------------------------------------------------------

## Non-Functional Requirements

None.

## Risks and Mitigations

| Risk | Impact | Mitigation | Residual risk |
|---|---|---|---|
| A user finds 7 days too short for large tickets | The mark appears on healthy work | The mark changes no command, so it can be ignored | A fixed threshold cannot suit every project |

--------------------------------------------------------------------------------

## Detailed Implementation Plan

### Target Files to Create/Modify

#### 1. `skills/next/SKILL.md` (Modify)

*   **Type / Scope**: The `next` skill.
*   **Proposed Changes**: After the stage of a feature is chosen, add the stale check of Technical Plan item 1 and the suffix of item 2. Add the suffix to the example output in the skill.

#### 2. `tests/next/fixtures/19-stale-in-progress/` and `tests/next/fixtures/20-recent-in-progress/` (Create)

*   **Type / Scope**: Rule-test fixtures in the format of the existing ones.
*   **Proposed Changes**: One fixture for CUJ 1 and one for CUJ 2, each with the project tree, `prompt.txt` and `expected.txt`.

### Verification Plan

*   **Build**: None; the plugin is Markdown and JSON.
*   **Tests**: `tests/next/run.sh` passes with the two new fixtures.
*   **Type check and linting**: None.
*   **Journeys**: Run `/clew:next` by hand on a feature with a ticket that is `in-progress`.
