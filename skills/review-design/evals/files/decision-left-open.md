# Export the next table

*   **Author:** eval-fixture
*   **Status:** draft
*   **Date:** 2026-11-20

--------------------------------------------------------------------------------

## Overview

`/clew:next` prints one line per feature, and the line is gone when the conversation scrolls. This change adds `/clew:next export`, which writes the same lines to a file in the project, so that the user can keep or share the state of the features.

## The Problem

A user who wants to put the state of three features into a pull request description or a status message has to copy it from the terminal. The lines are plain text and the user copies them well enough, but the copy is a manual step that is easy to forget and impossible to repeat in a script.

## Goals

*   `/clew:next export` writes the lines that `/clew:next` prints, with the same columns and the same order, to a file.
*   Running `export` twice in a row leaves one file with the content of the second run.
*   `export` runs nothing and edits nothing apart from the output file. Plain `/clew:next`, and `next help`, still write no file.

## Non-Goals

*   No new information in the export: it has the four columns of `next` and nothing else.
*   No scheduling and no automatic export after another command.
*   No export of `next help`.

## Terms and sources

*   **Feature**, **Feature log**: as in `GLOSSARY.md`.
*   `skills/next/SKILL.md` defines the lines; `references/state.md` defines the paths.

## Open Questions

None open.

## Critical User Journeys (CUJs)

### CUJ 1: Exporting the state

*   **Given**: The folder `.scratch/` holds features `alpha` and `beta`.
*   **When**: The user runs `/clew:next export`.
*   **Then**: The skill prints the two lines as usual, writes them to the output file and prints the path of that file.

### CUJ 2: Exporting with no feature

*   **Given**: `.scratch/` holds no feature folder.
*   **When**: The user runs `/clew:next export`.
*   **Then**: The output file holds the one line that `next` prints for that case, `- | no feature folder | /clew:interview | same session`.

## Technical Plan (Architecture)

1.  `next` accepts a second argument, `export`, besides `help`. This changes the rule of `skills/next/SKILL.md` that `next` writes no file: the rule holds for every argument except `export`. Any other argument still prints the usage message, which now reads `Usage: /clew:next, /clew:next export or /clew:next help`.
2.  With `export`, the skill runs its steps 1 to 4 unchanged, so the lines are the ones the state report would print.
3.  The skill then writes the lines to the output file. The name, the location and the format of the output file (plain text, Markdown table or JSON) are left to the implementer.
4.  The skill prints the path of the file after the lines, and ends with the footer.
5.  `export` overwrites an existing output file without asking; the file is a report, not a record.

## Alternatives Considered

### Output

#### A1: Print to the terminal only

*   **Pros**: Nothing to write or overwrite.
*   **Cons**: Does not solve the problem: the lines still have to be copied by hand.
*   **Reason for Rejection**: The goal is a repeatable export.

--------------------------------------------------------------------------------

## Non-Functional Requirements

None.

## Risks and Mitigations

| Risk | Impact | Mitigation | Residual risk |
|---|---|---|---|
| The output file has the name of a file that already exists in the project | That file is lost | Technical Plan item 5 says that the file is overwritten, and the skill prints its path | A file of the same name is lost without a prompt |

--------------------------------------------------------------------------------

## Detailed Implementation Plan

### Target Files to Create/Modify

#### 1. `skills/next/SKILL.md` (Modify)

*   **Type / Scope**: The `next` skill.
*   **Proposed Changes**: Add the `export` argument, the usage message of item 1 of the Technical Plan and the write of items 3 to 5.

#### 2. `README.md` (Modify)

*   **Type / Scope**: The `next` row of the skills table.
*   **Proposed Changes**: Mention `next export`.

#### 3. `tests/next/fixtures/19-export/` (Create)

*   **Type / Scope**: A rule-test fixture in the format of the existing ones.
*   **Proposed Changes**: A project with one feature, `prompt.txt` with `/clew:next export` and an `expected.txt` that holds the feature's line.

### Verification Plan

*   **Build**: None; the plugin is Markdown and JSON.
*   **Tests**: `tests/next/run.sh` passes with the new fixture.
*   **Type check and linting**: None.
*   **Journeys**: Walk CUJ 1 and CUJ 2 by hand.
