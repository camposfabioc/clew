# Fresh eyes: how a skill starts reviewers

Rules for the skills that start fresh-eyes reviewers (`review-design` and `review-code`). The reviewers themselves follow `reviewer-contract.md`. The principle is ADR-0002: a reviewer sees only a closed list of files and never the conversation.

## Harness check

Before anything else, check that the harness can start an isolated `clew:` agent: the agent type you are about to start (for example `clew:quick-reviewer`) must be in the list of agent types you can start. If it is not, or if you have no way to start an agent at all, stop with exactly this message and do nothing else:

> This review needs a harness that can start an isolated `clew:` agent. clew does not review in the main session, so it stops here.

Never review the document yourself as a fallback: a reviewer that has seen the conversation is not fresh eyes.

## Absolute paths

A reviewer's task names absolute paths. To build the path of a file of clew (the reviewer contract, a standard): join the skill's own folder with the relative path (`../../references/reviewer-contract.md`), check that the file can be read, and use the result. If it cannot be read, stop and say which path failed. A file of the project (`AGENTS.md`, the design doc) is joined to the repository root.

## Closed input list

Every reviewer receives:

*   `AGENTS.md`, `GLOSSARY.md` and `docs/adr/` of the project. Claude Code does not load `AGENTS.md` by itself, so it is named in the task. Name only the ones that exist; naming a missing file makes the reviewer return an incomplete review.
*   The files in the table below.

Never name the brief, the feature log, a review report or any file under `.scratch/` other than the ones in the table (the ticket and the patch files of a code review).

| Reviewer | Also receives |
|---|---|
| `quick-reviewer` | the design doc and the code root |
| `zoom-out` | the design doc, `references/standards/zoom-out.md` and the code root |
| `inventive-catalyst`, `comprehension`, `design-critic`, `structural`, `style` | the design doc |
| `implementation-readiness` | the design doc and `references/standards/implementation-readiness.md` |
| `codebase-details` | the design doc, `references/standards/implementation-readiness.md` and the code root |
| `code-standards` | the ticket, the patch of its commit and the code root |
| `code-spec` | the ticket, the patch of its commit, the design doc and the code root |
| `code-standards` in a code recheck | the ticket, the patch of the fix commit and the code root |
| `code-spec` in a code recheck | the ticket, the patch of the fix commit, the design doc and the code root |

In a design `recheck`, each reviewer receives what it normally receives plus `.scratch/<feature>/inputs/design-recheck.diff`. In a code recheck, the patch of the fix commit replaces the patch of the ticket's commit; it is not added to it.

The ticket is `.scratch/<feature>/tickets/<NN>-<slug>.md`; the patch is `.scratch/<feature>/inputs/code-<NN>.patch`, or `code-<NN>-recheck.patch` for a recheck. Reviewers cannot run `git`, so `review-code` writes the patch before it starts them.

The code root is the repository root, named as a directory.

## Task template

The task is this text with the paths filled in. It contains file paths only: add no summary, hint, question or opinion, and name no file that the table does not list.

```text
You are starting a review. Read these files before anything else, in this order, and read no other file.

Reviewer contract: <absolute path of reviewer-contract.md>
Project instructions: <absolute path of AGENTS.md>
Glossary: <absolute path of GLOSSARY.md>
Architecture decision records (every file in the directory): <absolute path of docs/adr/>
Design doc: <absolute path of the design doc>
Standard: <absolute path of the standard, for the reviewers that receive one>
Ticket: <absolute path of the ticket file>
Patch of the commit: <absolute path of code-<NN>.patch>
Patch of the fix commit (code recheck only): <absolute path of code-<NN>-recheck.patch>
Diff of the edits to review (design recheck only): <absolute path of design-recheck.diff>
Code root (every file under it, except .scratch/): <absolute path of the repository root>

Return your answer in the format of the reviewer contract.
```

Delete the lines that do not apply: a missing project file; the ticket and the patch lines for a design review; the design doc for `code-standards`; the standard line for a reviewer that receives none; the diff of a design recheck outside a design recheck; the code root for a reviewer that does not receive it. A code recheck keeps one patch line only, `Patch of the fix commit`, and drops `Patch of the commit`.

## Running reviewers

*   Reviewers of one phase start in parallel, in one step. Phases run in order, each after the previous one finishes. `quick` and `recheck` after `quick` have one reviewer and one phase. `full` has four phases, listed in step 3 of `review-design`, and phase 1 runs alone: the later phases start only if it reports no `Blocker`. A `recheck` after `full` has one phase: `zoom-out` and the accepted lenses, in parallel. `review-code` has one phase of two reviewers, `code-standards` and `code-spec`, for a review and for a recheck.
*   A reviewer returns text. Only the main session writes reports.
*   Do not edit, reorder, reword or re-rate a reviewer's findings, and do not drop one, except the duplicates that the merge in a `full` review removes. If you disagree with a finding, that is for `resolve`.

## From reviewer output to report blocks

For each reviewer, read its answer:

*   `No findings.`: no blocks from this reviewer.
*   `Incomplete review: <reason>`: no blocks. Tell the user, and add the line `- <lens>: <reason>` under the report's final heading `## Not run (not counted)`. `<lens>` is the reviewer's name.
*   A list of findings: one block each.
*   Anything else (text that is neither of these, or a finding without `Severity:`): treat it as an incomplete review with the reason `unreadable output`. Do not repair it.

Number the blocks `F1`, `F2`, … across the whole report, most severe first, and keep the reviewer's order within a severity. With several reviewers, at the same severity the block of the reviewer that comes first goes first: in a `full` review and in a `recheck` after one, the order of the phases and, within a phase, the order in which step 3 of `review-design` lists its reviewers; in a code review, `code-standards` before `code-spec`. Only a `full` review merges findings (next section); in every other review, two findings that cite the same line stay two blocks, each with its own lens. Write each block like this:

```text
## F1: The recheck reviewer is not named
Status: open
Severity: medium
Lens: design-critic
Where: "Design doc lifecycle", the recheck bullet
Evidence: "the reviewers read the current design doc"
Suggested change: Name the reviewers for each review level.
Resolution:
```

*   `Severity:` is the reviewer's severity mapped `Blocker` → `high`, `Major` → `medium`, `Nit` → `low`.
*   `Lens:` is the name of the reviewer that raised it (`code-standards` and `code-spec` in a code report). A merged finding lists every reviewer that raised it.
*   `Where:`, `Evidence:` and `Suggested change:` are the reviewer's own lines, unchanged. In a recheck the `Hunk:` line stays after `Where:`.
*   `Resolution:` is empty; `resolve` fills it.
*   In a recheck (design or code), a finding with `Pre-existing: yes` does not become a numbered block. It goes under the final heading `## Pre-existing (not counted)` as a plain block with no `Status:` line. A recheck whose findings are all pre-existing counts as a review with no findings.
*   `## Pre-existing (not counted)` comes before `## Not run (not counted)` when both are present.

A report with no numbered findings has the line `No findings.` under the title (and any `Not run` heading below it).

## Merging in a `full` review

After all the phases that ran (phase 4, or phase 1 in a run that stopped there), and before you number the blocks, merge duplicates once. The merge does not drop, reword or re-rate a finding: it removes a block only when another block says the same thing.

*   Two findings are duplicates only when they cite the same section in `Where:` and describe the same defect. If you are not sure, they are not duplicates: leave both.
*   The merged block **is** the block of the finding with the highest severity, unchanged: its claim, `Severity:`, `Where:`, `Evidence:` and `Suggested change:` are the reviewer's own words. On equal severity it is the block of the reviewer that comes first in phase order and, within a phase, in the order that step 3 of `review-design` lists its reviewers. The other blocks of the group are not shown.
*   `Lens:` of the merged block lists every reviewer in the group, in that same order, separated by `, `. No lens that raised the defect is lost, because `recheck` reads the line to choose its reviewers.
*   Number the blocks as above, most severe first; the order at equal severity is the one given there.

## A `full` review that stops after phase 1

If `zoom-out` or `inventive-catalyst` returns a finding with severity `Blocker`, no later phase starts. A `Blocker` from these two lenses means a scope or premise problem by definition (their files say so; see the reviewer contract), so every phase 1 `Blocker` stops the run and you do not classify it yourself. Write the report with the findings of phase 1 only, merged as in the previous section, then, under `## Not run (not counted)`, the stop line defined in `state.md` (after the line of any reviewer that did not finish). Tell the user that the later phases did not run and that the doc is not approved.
