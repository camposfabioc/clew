---
name: tickets
description: Split an approved design doc into thin vertical-slice tickets with blocking edges, show the list to the user, and write one local ticket file for each. Step after an approved design review in the clew flow.
disable-model-invocation: true
---

# tickets

Turn an approved design doc into tickets that `implement` builds one at a time. You propose the split; the user decides it, and nothing is written until the user approves the list. Tickets are local files only. Every path below is relative to this skill's folder, except the project paths that start with `.scratch/` or `docs/`, which are relative to the current directory (the project's repository root).

Read first:

*   `../../references/tone.md`: how you talk with the user. It applies to every message in this skill.
*   `../../references/state.md`: the feature slug rule, the design doc `Status:` line, the ticket header lines and the feature log format.

Reply in the user's language. Every file you write is in English.

## Choose the feature

The argument is a feature slug or a path. Without one, use the only feature in `.scratch/` whose design doc is `approved` and that has no tickets; if several qualify, ask which. If none does, stop and name the command that creates the missing state.

*   **No design doc**: stop and recommend `/clew:design` (or `/clew:interview` if there is no brief either).
*   **Design doc `draft`**: stop and recommend `/clew:review-design quick`.
*   **Design doc `reviewed`**: stop. If the latest design report has an `open` finding, recommend `/clew:resolve`; otherwise recommend `/clew:review-design recheck` when a `.before.md` copy exists and `/clew:review-design quick` when not. Do not count findings in a report that fails the count check in `state.md`: name the file and stop.
*   **The feature already has files under `.scratch/<feature>/tickets/`**: stop and say so. Do not write a second set. Recommend `/clew:next`.

## Steps

1.  **Read.** Read the design doc in full, `GLOSSARY.md`, `docs/adr/` and the code that the design's Detailed Implementation Plan names.

2.  **Draft the slices.** Split the design into **thin vertical slices**:
    *   Each ticket delivers one behavior from end to end and can be tested on its own. A slice that cuts through every layer the behavior touches is vertical; a slice that finishes one layer for everything is not, so do not write one.
    *   Each ticket is small enough to build in one fresh session.
    *   A change that must exist before the others (a prefactor) is its own ticket, and it blocks the tickets that need it.
    *   Give each ticket the tickets that **block** it: only those that must be `done` before it can start. A ticket with no blocker says `none`. The blocking edges must form no cycle.
    *   Number the tickets from `01` in dependency order, blockers first.
    *   If the user says a part of the design is already built, leave it out of the list and write no `Blocked by:` entry for it.
    *   Use the glossary's terms and respect the ADRs. Name file paths only where the design doc names them; invent none.

3.  **Show the list and let the user change it.** Print a numbered list before you write any file. For each ticket: its title, its one-line scope and its `Blocked by`. Under `tone.md`, say where the split is weakest: the slice most likely to be too large, the blocking edge most likely to be wrong, the part of the design that no ticket covers. Ask whether the slices are too coarse or too fine, whether each ticket depends only on tickets that really gate it, and whether any should be merged or split. Change the list as the user asks and show it again. Go on only when the user approves.

4.  **Write the tickets.** Create `.scratch/<feature>/tickets/` if needed and write `.scratch/<feature>/tickets/<NN>-<slug>.md` for each ticket. `<NN>` is the two-digit number; `<slug>` is the title in lower case with words joined by hyphens, characters `a-z`, `0-9` and `-` only, at most 40 characters. Layout:

    ```text
    # <title>

    Status: ready
    Blocked by: <NN>, <NN>

    ## Scope

    <the behavior this ticket delivers end to end, in the user's terms>

    ## Acceptance criteria

    *   <a testable statement>

    ## Design doc section

    <a link to the section of the design doc that this ticket implements>
    ```

    *   `Blocked by:` lists numbers, or reads `Blocked by: none`.
    *   Every acceptance criterion is a statement that a test or a command can show true or false. Take them from the design doc: its Critical User Journeys, its Goals and the checks in its Verification Plan.
    *   The `Commit:` line does not exist yet; `implement` adds it.

5.  **Close.**
    *   If `.scratch/<feature>/log.md` does not exist, create it with the line `# Log: <feature>`. Append one entry in the format of `state.md`: the number of tickets written and the number of them with no blocker. Its `Pending:` part names the implementation of the first ticket. The date comes from the shell command `date +%Y-%m-%d`.
    *   Read `../../references/footer.md` and end your reply with the footer. Next: `/clew:implement <first NN with Blocked by: none>` (new session). Add one alternative for each other ticket with no blocker, `when you want to start with that ticket`; write `Alternatives: none` if there is no other.
