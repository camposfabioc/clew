---
name: review-design
description: Review a design doc with fresh eyes. `quick` runs one reviewer; `recheck` reviews only the edits that `resolve` made. Writes a review report and sets the doc's Status. Third step of the clew flow.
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

`full` is not built yet. If the level is `full`, stop and say that the full review arrives in a later build stage and that `quick` is available.

## Steps

1.  **Check the harness.** Do the harness check from `fresh-eyes.md` for `clew:quick-reviewer`. If it fails, print its message and stop; write nothing.

2.  **Choose the feature and read the state.** Apply the rules above. Create `.scratch/<feature>/reviews/` and `.scratch/<feature>/inputs/` if they do not exist. Compute the timestamp **once**, with the shell command `date +%Y-%m-%d-%H%M%S`, and use it for the report and the diff of this run.

3.  **`quick`.** Start `clew:quick-reviewer` with the task template of `fresh-eyes.md`: the contract, `AGENTS.md`, `GLOSSARY.md`, `docs/adr/`, the design doc and the code root. Go to step 5.

4.  **`recheck`.**
    *   Find the latest report in `reviews/` whose level is `quick` or `full` (not `recheck`). If it is `full`, stop and say that a recheck after a full review arrives in a later build stage. If it is `quick`, the reviewer is `clew:quick-reviewer`.
    *   Take the `.before.md` copy with the highest file name. Write the diff: `git diff --no-index <before> <doc> > .scratch/<feature>/inputs/design-recheck.diff`. This command exits with status 1 when the files differ; only a status above 1 is an error. If the diff is empty, stop with "nothing changed", write no report and set no status.
    *   Start the reviewer with the same task template plus the diff file. Every finding must cite a changed hunk; findings about text outside the diff are pre-existing (see `fresh-eyes.md`).

5.  **Write the report.** Turn the reviewer's answer into `.scratch/<feature>/reviews/<timestamp>-<level>.md` as `fresh-eyes.md` describes: the title line `# Review: <doc path> (<level>, <timestamp>)`, then numbered blocks with every `Status:` set to `open`, or `No findings.`, then any `## Pre-existing (not counted)` and `## Not run (not counted)` sections. Tell the user about a reviewer that did not finish.

6.  **Set the doc's `Status:`.** Edit the value on the existing `Status:` line and keep the rest of the line (a bullet or `**`) as it is.
    *   No numbered findings and the reviewer finished (`quick`, or `recheck` whose findings are all pre-existing): `approved`.
    *   Findings, or the reviewer did not finish: `reviewed`. A review in which a lens did not run never sets `approved`.

7.  **Close.**
    *   If `.scratch/<feature>/log.md` does not exist, create it with the line `# Log: <feature>`. Append one entry in the format of `state.md`: the level, the report file name, the number of findings by severity, and the resulting `Status:`. Its `Pending:` part names `resolve` when findings exist.
    *   Print the number of findings by severity and the report path, then end with the footer from `footer.md`:
        *   findings: `Next: /clew:resolve (same session)`;
        *   no findings and `approved`: `Next: /clew:tickets (same session)`;
        *   the reviewer did not finish: `Next:` the same command again, `/clew:review-design <level> <feature>` (same session), because a doc with a lens that did not run is not approved.
