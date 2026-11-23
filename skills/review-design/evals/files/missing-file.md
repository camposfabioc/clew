# Severity counts in the resolve summary

*   **Author:** eval-fixture
*   **Status:** draft
*   **Date:** 2026-11-20

--------------------------------------------------------------------------------

## Overview

When `/clew:resolve` starts, it tells the user how many findings are open. This change makes it say how many are open at each severity (`high`, `medium`, `low`), so that the user can decide whether to walk every finding now or only the serious ones.

## The Problem

A report with thirty open findings gives the user a number and nothing else. The user starts walking the findings from the top, the most severe first, and only learns near the end that the last twenty are `low`. A count by severity at the start lets the user plan the session.

## Goals

*   `resolve` prints the number of open findings by severity before it asks about the first one.
*   The severity names in the summary are exactly the ones in the report: `high`, `medium` and `low`.
*   The summary is one line and appears once per `resolve` run.

## Non-Goals

*   No option to skip a severity.
*   No change to the order in which `resolve` walks the findings.
*   No count for findings that are not `open`.

## Terms and sources

*   **Finding**, **Review report**: as in `GLOSSARY.md`.
*   `references/severity.md` already holds the severity scale and the mapping from the reviewers' `Blocker`, `Major` and `Nit` to `high`, `medium` and `low`; this change reads that file and does not restate the scale.
*   `skills/resolve/SKILL.md` is the skill whose output changes.

## Open Questions

None open.

## Critical User Journeys (CUJs)

### CUJ 1: A report with mixed severities

*   **Given**: A design report has 2 open `high`, 5 open `medium` and 20 open `low` findings.
*   **When**: The user runs `/clew:resolve`.
*   **Then**: The skill prints `Open findings: 2 high, 5 medium, 20 low` and then asks about F1.

### CUJ 2: A report with one severity

*   **Given**: A code report has 3 open `low` findings and nothing else.
*   **When**: The user runs `/clew:resolve 03`.
*   **Then**: The skill prints `Open findings: 0 high, 0 medium, 3 low`.

## Technical Plan (Architecture)

1.  After `resolve` has chosen the report (its step "Choose the report"), it counts the findings whose `Status:` is `open` for each `Severity:` value.
2.  It prints one line, `Open findings: <h> high, <m> medium, <l> low`, with the three counts in that order, zeros included.
3.  The severity names come from `references/severity.md`, which the skill reads before it counts.
4.  Nothing else in the walk changes.

## Alternatives Considered

### Where the counts are printed

#### A1: In the footer of the review skills

*   **Pros**: The user sees the counts right after the review.
*   **Cons**: `review-design` and `review-code` already print the number of findings by severity, and the counts of `resolve` are about what is still open after earlier sessions.
*   **Reason for Rejection**: Only `resolve` knows the open count at the moment of the walk.

--------------------------------------------------------------------------------

## Non-Functional Requirements

None.

## Risks and Mitigations

| Risk | Impact | Mitigation | Residual risk |
|---|---|---|---|
| A report has a finding with a malformed `Severity:` | The count misses it | `resolve` runs the count check of `references/state.md` first and stops on a malformed report | None |

--------------------------------------------------------------------------------

## Detailed Implementation Plan

### Target Files to Create/Modify

#### 1. `references/severity.md` (Modify)

*   **Type / Scope**: The shared definition of the severity scale.
*   **Proposed Changes**: Add one sentence that says `resolve` prints the counts in the order `high`, `medium`, `low`.

#### 2. `skills/resolve/SKILL.md` (Modify)

*   **Type / Scope**: The `resolve` skill.
*   **Proposed Changes**: Add the count and the summary line of items 1 to 3 of the Technical Plan, after the report is chosen.

### Verification Plan

*   **Build**: None; the plugin is Markdown and JSON.
*   **Tests**: `tests/static/check.sh` passes.
*   **Type check and linting**: None.
*   **Journeys**: Walk CUJ 1 and CUJ 2 by hand.
