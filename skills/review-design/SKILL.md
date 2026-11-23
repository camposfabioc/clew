---
name: review-design
description: Review a design doc with fresh eyes. `quick` runs one reviewer; `full` runs four phases of eight lenses; `recheck` reviews only the edits that `resolve` made. Writes a review report and sets the doc's Status. Third step of the clew flow.
disable-model-invocation: true
---

# review-design

Start a fresh-eyes reviewer on a design doc, write its findings into a review report and set the doc's `Status:`. You start the reviewer and write the report; you do not review the doc yourself, and you do not decide anything about the findings. Every path below is relative to this skill's folder.

Read first:

*   `../../references/fresh-eyes.md`: the harness check, the closed input list, the task template and how reviewer output becomes report blocks.
*   `../../references/state.md`: paths, the design doc `Status:` line, the report format and the feature log format.
*   `../../references/footer.md`: the footer you end with.

Reply in the user's language. Every file you write is in English.

## Arguments

`<level> [feature or doc path]`, where `<level>` is `quick`, `full` or `recheck`. If the level is missing, ask the user to choose. The feature is a slug, or the path of a doc `docs/designs/<feature>.md`. Without one, use the only feature whose design doc meets the precondition below; if several do, ask which; if none does, stop and name the command that creates the missing state (`/clew:design` for a missing doc).

*   `quick` and `full` need a doc whose `Status:` is `draft` or `reviewed`.
*   `recheck` needs a doc that is `reviewed` and at least one `.scratch/<feature>/reviews/*.before.md` copy. If either is missing, stop and say which.
*   A doc that is `approved` is not reviewed again: stop and recommend `/clew:tickets`. A `Status:` value outside the three is a malformed doc: stop and name the file.

## Steps

1.  **Check the harness.** Do the harness check from `fresh-eyes.md` for every agent type the level can start: `clew:quick-reviewer` for `quick`; the eight `clew:zoom-out`, `clew:inventive-catalyst`, `clew:comprehension`, `clew:design-critic`, `clew:structural`, `clew:style`, `clew:implementation-readiness` and `clew:codebase-details` for `full`; for `recheck`, the reviewers that step 4 chooses (do the check right after step 4 chooses them and before any reviewer starts). If it fails, print its message and stop; write nothing.

2.  **Choose the feature and read the state.** Apply the rules above. Create `.scratch/<feature>/reviews/` and `.scratch/<feature>/inputs/` if they do not exist. Compute the timestamp **once**, with the shell command `date +%Y-%m-%d-%H%M%S`, and use it for the report and the diff of this run.

3.  **`quick`.** Start `clew:quick-reviewer` with the task template of `fresh-eyes.md`: the contract, `AGENTS.md`, `GLOSSARY.md`, `docs/adr/`, the design doc and the code root. Go to step 5.

    **`full`.** Run the phases in this order, each after the one before it has finished; reviewers of one phase start in parallel, in one step. Every task is built from the template of `fresh-eyes.md` and the table's row for that reviewer (the standard line names `../../references/standards/zoom-out.md` for `zoom-out` and `../../references/standards/implementation-readiness.md` for `implementation-readiness` and `codebase-details`).
    1.  `clew:zoom-out` and `clew:inventive-catalyst`, alone. If either returns a finding with severity `Blocker`, stop here: no later phase starts. Merge duplicates once as "Merging in a `full` review" in `fresh-eyes.md` says, and go to step 5, where the report is written as "A `full` review that stops after phase 1" in `fresh-eyes.md` says.
    2.  `clew:comprehension`.
    3.  `clew:design-critic`, `clew:structural`, `clew:style`.
    4.  `clew:implementation-readiness`, `clew:codebase-details`.

    The phases do not pass findings to each other: a reviewer's task is the same as it would be alone. If a reviewer of a phase did not finish, the later phases still run. After phase 4, merge duplicates once as "Merging in a `full` review" in `fresh-eyes.md` says. Go to step 5.

4.  **`recheck`.**
    *   Find the **source report**: the latest report in `reviews/` whose level is `quick` or `full` (not `recheck`). Count the reports as `state.md` says.
    *   Choose the reviewers.
        *   Source `quick`: `clew:quick-reviewer`.
        *   Source `full`: `clew:zoom-out` always, plus every reviewer named in the `Lens:` line of an `accepted` finding of the **latest report** (split the line at the commas). The latest report is the one with the highest file name, which is the source report or a `recheck` report after it; the lenses are the ones that `resolve` accepted most recently. Start each reviewer once, whatever the number of findings that name it. If the source report has no `accepted` finding, only `clew:zoom-out` runs.
    *   If the source report has any line under `## Not run (not counted)` (the stop line of a stopped `full` run, or a lens that did not finish), tell the user now that this recheck cannot approve the doc: a recheck reads only the diff, so it cannot give that lens, or phases 2 to 4, the whole doc.
    *   Take the `.before.md` copy with the highest file name. Write the diff: `git diff --no-index <before> <doc> > .scratch/<feature>/inputs/design-recheck.diff`. This command exits with status 1 when the files differ; only a status above 1 is an error. If the diff is empty, stop with "nothing changed", write no report and set no status.
    *   Start the reviewers, in one phase and in parallel, each with its own inputs from the table of `fresh-eyes.md` plus the diff file (`zoom-out` also gets its standard, in every recheck). Every finding must cite a changed hunk; findings about text outside the diff are pre-existing (see `fresh-eyes.md`).

5.  **Write the report.** Turn the reviewer's answer into `.scratch/<feature>/reviews/<timestamp>-<level>.md` as `fresh-eyes.md` describes: the title line `# Review: <doc path> (<level>, <timestamp>)`, then numbered blocks with every `Status:` set to `open`, or `No findings.`, then any `## Pre-existing (not counted)` and `## Not run (not counted)` sections. In a `recheck`, copy every line under `## Not run (not counted)` of the source report into this report's `## Not run (not counted)` section, and also add the line of any reviewer of this recheck that did not finish. Tell the user about a reviewer that did not finish.

6.  **Set the doc's `Status:`.** Edit the value on the existing `Status:` line and keep the rest of the line (a bullet or `**`) as it is.
    *   No numbered findings, every reviewer finished and the report has no `## Not run (not counted)` section (`quick`, `full`, or `recheck` whose findings are all pre-existing): `approved`.
    *   Findings, or a reviewer did not finish, or any line under `## Not run (not counted)`: `reviewed`. A review in which a lens did not run, and a `full` review that stopped after phase 1, never set `approved`; neither does a `recheck` whose source report has a line under `## Not run (not counted)`, whatever it finds.

7.  **Close.**
    *   If `.scratch/<feature>/log.md` does not exist, create it with the line `# Log: <feature>`. Append one entry in the format of `state.md`: the level, the report file name, the number of findings by severity, and the resulting `Status:`; for a `full` run that stopped after phase 1, also that phases 2 to 4 did not run; after a `recheck`, the number of pre-existing problems in the report. Its `Pending:` part names `resolve` when findings exist, and the review at the source level again when a lens or phases 2 to 4 did not run.
    *   Print the number of findings by severity, the report path and the reviewers that ran (their `clew:` names). After a `recheck`, also print how many pre-existing problems the report holds, so that an `approved` doc does not hide them. Then end with the footer from `footer.md`:
        *   findings: `Next: /clew:resolve (same session)`;
        *   no findings and `approved`: `Next: /clew:tickets (same session)`;
        *   no findings, a `recheck` after a stopped `full` review: `Next: /clew:review-design full (new session)`, because phases 2 to 4 never ran on this doc;
        *   no findings, a `recheck` whose source report has a lens that did not finish: `Next: /clew:review-design <source level> (new session)`, where the source level is that of the source report (`quick` or `full`), because that lens has not read the whole doc;
        *   no findings, a reviewer of a `quick` or `full` run did not finish: `Next:` the same command again, `/clew:review-design <level> <feature>` (new session), because a doc with a lens that did not run is not approved.
