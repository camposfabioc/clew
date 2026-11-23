# Archive finished features

*   **Author:** eval-fixture
*   **Status:** draft
*   **Date:** 2026-11-20

--------------------------------------------------------------------------------

## Overview

`.scratch/` grows with every feature: briefs, reports, patches and tickets stay there after the work is over. This change adds a skill, `/clew:archive <feature>`, that moves the working folder of a sealed feature to `.scratch/archive/<feature>/`, so that `/clew:next` stops listing it.

## The Problem

`/clew:next` prints one line for every folder in `.scratch/` that has a `brief.md` or a `log.md`. After a project has shipped a dozen features, the output is mostly lines that read `feature complete`, and the one feature that needs attention is hard to see. The user can move the folders by hand, but nothing tells them which folders are safe to move.

## Goals

*   `/clew:archive <feature>` moves `.scratch/<feature>/` to `.scratch/archive/<feature>/` when the feature is sealed.
*   After the move, `/clew:next` prints no line for the feature.
*   The skill refuses to move a feature that is not sealed and says which condition fails.

## Non-Goals

*   No command to restore an archived feature; the user moves the folder back by hand.
*   No deletion of any file.
*   No change to `docs/designs/<feature>.md`, which stays where it is.

## Terms and sources

*   **Feature**, **Ticket**, **Feature log**: as in `GLOSSARY.md`.
*   `references/state.md` defines the paths; `skills/next/SKILL.md` is the skill whose output changes.

## Open Questions

None open.

## Critical User Journeys (CUJs)

### CUJ 1: Archiving a sealed feature

*   **Given**: Feature `alpha` is sealed.
*   **When**: The user runs `/clew:archive alpha`.
*   **Then**: `.scratch/alpha/` no longer exists, `.scratch/archive/alpha/` holds its files and `/clew:next` prints no line for `alpha`.

### CUJ 2: Archiving a feature that is not sealed

*   **Given**: Feature `beta` is not sealed.
*   **When**: The user runs `/clew:archive beta`.
*   **Then**: The skill moves nothing and names the condition that is not met.

## Technical Plan (Architecture)

1.  The skill takes one argument, the feature slug, and stops with a usage message if it is missing, if it is `archive` or if `.scratch/<slug>/` does not exist.
2.  The skill checks that the feature is sealed. If it is not, it stops and names the failing condition, without moving anything.
3.  The skill creates `.scratch/archive/` if needed and moves the folder with `mv`. It stops with an error if `.scratch/archive/<slug>/` already exists.
4.  The skill appends one entry to the moved `log.md` in the log format of `references/state.md` (the date, the skill `archive`, what moved, `Pending: none` and `Next: /clew:next`). It then prints the footer from `references/footer.md` with `Next: /clew:next`.
5.  `next` skips the folder `.scratch/archive/` by an explicit rule in its step 1 (file 2 below).

## Alternatives Considered

### Where archived features go

#### A1: A `.scratch/_archive/` folder with an underscore

*   **Pros**: It sorts before the feature folders.
*   **Cons**: The slug rules of `references/state.md` allow only `a-z`, `0-9` and `-`, so the name would be a second naming scheme.
*   **Reason for Rejection**: `archive` follows the slug rules.

--------------------------------------------------------------------------------

## Non-Functional Requirements

None.

## Risks and Mitigations

| Risk | Impact | Mitigation | Residual risk |
|---|---|---|---|
| A user names a feature `archive` | The feature folder and the archive folder collide | The skill refuses the slug `archive` (Technical Plan, step 1) | None |

--------------------------------------------------------------------------------

## Detailed Implementation Plan

### Target Files to Create/Modify

#### 1. `skills/archive/SKILL.md` (Create)

*   **Type / Scope**: A flow skill with `disable-model-invocation: true`.
*   **Proposed Changes**: Steps 1 to 4 of the Technical Plan, the footer, and the reply in the user's language.

#### 2. `skills/next/SKILL.md` (Modify)

*   **Type / Scope**: The `next` skill.
*   **Proposed Changes**: Step 1 skips `.scratch/archive/`.

#### 3. `README.md` (Modify)

*   **Type / Scope**: The skills table.
*   **Proposed Changes**: One row for `/clew:archive`.

### Verification Plan

*   **Build**: None; the plugin is Markdown and JSON.
*   **Tests**: `tests/next/run.sh` passes; a new fixture holds a folder `.scratch/archive/alpha/` and expects no line for `alpha`.
*   **Type check and linting**: None.
*   **Journeys**: Walk CUJ 1 and CUJ 2 by hand in a scratch repository.
