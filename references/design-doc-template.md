# Design doc template

Used by `design`. Copy the structure below into `docs/designs/<feature>.md`, replace every placeholder and delete the comments. Keep the sections in this order. The doc is written in English.

The doc has to stand alone: fresh-eyes reviewers read it without the brief or the conversation, so every decision that matters is written here with its reason.

```text
# <Feature name>

*   **Author:** <value of `git config user.name`>
*   **Status:** draft
*   **Date:** <YYYY-MM-DD>

--------------------------------------------------------------------------------

## Overview

<!-- A short summary of what the feature is, what problem it solves and where it sits in the system. -->

## The Problem

<!-- The problem in plain words, seen from the user's side, and why the current situation is not enough. -->

## Goals

<!-- What the feature must achieve, each goal specific enough to check. -->

*   <Goal>

## Non-Goals

<!-- What the feature will not do, so that the implementation does not grow into it. -->

*   <Non-goal>

## Terms and sources

<!-- Every project term the doc relies on, defined as in `GLOSSARY.md`, and the files or links the design draws on. -->

## Open Questions

<!-- Questions found while writing, each with a recommended answer; write "None open." if there are none. -->

*   **Q1**: <Question.> Recommended: <answer and reason>.

## Critical User Journeys (CUJs)

<!-- End-to-end journeys the design must support, each with Given, When and Then. -->

### CUJ 1: <Title>

*   **Given**: <Starting state.>
*   **When**: <Action or event.>
*   **Then**: <Observable outcome.>

## Technical Plan (Architecture)

<!-- How the design works: components, data flow and a numbered list of decisions, each with its reason, plus a text diagram if it helps. -->

## Alternatives Considered

<!-- Options that were weighed and rejected, grouped by topic; `resolve` adds the findings the user rejects here as the next A<n>. -->

### <Topic>

#### A1: <Alternative>

*   **Pros**: <Benefits.>
*   **Cons**: <Drawbacks.>
*   **Reason for Rejection**: <Why it was not chosen.>

--------------------------------------------------------------------------------

## Non-Functional Requirements

<!-- Performance, cost, security, rollout and rollback, only where they carry real risk; write "None" if no concern applies. -->

## Risks and Mitigations

<!-- A table of Risk, Impact, Mitigation and Residual risk; each risk names what would go wrong and how it is reduced. -->

| Risk | Impact | Mitigation | Residual risk |
|---|---|---|---|
| <Risk> | <Impact> | <Mitigation> | <What remains> |

--------------------------------------------------------------------------------

## Detailed Implementation Plan

<!-- The exact files to create or modify, with no "TBD" and no decision left to the implementer; end with the Verification Plan. -->

### Target Files to Create/Modify

#### 1. `<path>` (Create | Modify)

*   **Type / Scope**: <What kind of file it is.>
*   **Proposed Changes**: <The behavior, interfaces or content, in enough detail to build from.>

### Verification Plan

<!-- The commands and checks that show the implementation works, including the test command and the type check, or a statement that there is no type check. -->

*   **Build**: <Command, or "none".>
*   **Tests**: <Command, and what the tests cover.>
*   **Type check and linting**: <Command, or "none".>
*   **Journeys**: <How each CUJ is walked.>
```
