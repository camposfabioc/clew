---
name: review-code
description: Review the commit of one ticket with fresh eyes. Two reviewers, Standards and Spec, read its patch; `recheck` reviews only the fix commit that `resolve` made. Writes a code review report and sets the ticket to done when nothing is found. Used after implement.
disable-model-invocation: true
---

# review-code

Start two fresh-eyes reviewers on the commit of one ticket, write their findings into a review report and set the ticket's `Status:` when nothing is found. You write the patch the reviewers read, start them and write the report; you do not review the code yourself, and you do not decide anything about the findings. Every path below is relative to this skill's folder, except the project paths that start with `.scratch/` or `docs/`, which are relative to the current directory (the project's repository root).

Read first:

*   `../../references/fresh-eyes.md`: the harness check, the closed input list, the task template and how reviewer output becomes report blocks.
*   `../../references/state.md`: paths, the ticket header lines, the report format and its count check, the fix commit line and the feature log format.
*   `../../references/footer.md`: the footer you end with.

Reply in the user's language. Every file you write is in English.

## Arguments

`<NN> [recheck] [feature]`, in any order: the ticket number (`03`), the word `recheck`, and a feature slug. The number is the only required part.

*   **Without a number**, use the only ticket that meets the precondition below, in any feature. If several do, ask which; if none does, stop and say why (below).
*   **Without a feature**, look for `.scratch/*/tickets/<NN>-*.md`. If the number exists in several features, ask which.
*   **Precondition for a review.** The ticket's `Status:` is `in-review`.
*   **Precondition for `recheck`.** The ticket is `in-review` and its latest code report has a `Fix commit:` line (step 4 has the one exception). A report is a code report of ticket `<NN>` when its file name ends in `-code-<NN>.md` or `-code-<NN>-recheck.md`; the latest is the one with the highest file name.
*   **If the precondition fails, stop** and name the command that fixes it, without running it:
    *   no such ticket: `/clew:tickets`, or `/clew:next` if the feature has tickets;
    *   `ready` or `in-progress`: `/clew:implement <NN>` (new session);
    *   `done`: say so and recommend `/clew:next`;
    *   `recheck` with no fix commit to review: say so and recommend `/clew:resolve <NN>` if the latest code report has an `open` finding, otherwise `/clew:review-code <NN>`.
*   A ticket whose `Status:` is outside `ready`, `in-progress`, `in-review` and `done` is malformed: stop and name the file and the value.
*   The feature needs a design doc, `docs/designs/<feature>.md`, because `code-spec` reads it. If it is missing, stop and recommend `/clew:design`.

## Steps

1.  **Check the harness.** Do the harness check from `fresh-eyes.md` for `clew:code-standards` and for `clew:code-spec`. If either is missing, print its message and stop; write nothing.

2.  **Choose the ticket and read the state.** Apply the rules above. Run the **count check** from `state.md` on the code reports of this ticket; if one is malformed, stop, name the file and the finding, and do not go on. Create `.scratch/<feature>/reviews/` and `.scratch/<feature>/inputs/` if they do not exist. Compute the timestamp **once**, with the shell command `date +%Y-%m-%d-%H%M%S`, and use it for the report and the patch of this run. If an earlier code report of this ticket exists, tell the user which one; the new report does not replace it, and the latest report is the one with the highest file name.

3.  **Review: find the commit and write the patch.** (For `recheck`, go to step 4.)
    *   Read the ticket's `Commit:` line. Check that it names a commit: `git cat-file -e <sha>^{commit}`.
    *   If `Commit:` is missing, or the command fails (after a rebase or an amend the sha changes), look for the commit by its message: `git log --format=%H --grep='^<feature> <NN>:'`. Use the commit if exactly one matches. If none matches or several do, stop, say which, and ask the user for the sha; do not choose one. If a commit was found this way, tell the user that the ticket's `Commit:` line is out of date and that you left it as it is.
    *   Write the patch: `git diff <commit>^ <commit> > .scratch/<feature>/inputs/code-<NN>.patch`. If the command fails (a commit with no parent, for one), show its error and stop. If the patch is empty, stop with "nothing changed"; write no report and set no status.
    *   The reviewers are `clew:code-standards` and `clew:code-spec`, level `code-<NN>`. Go to step 5.

4.  **`recheck`: find the fix commit and write the patch.**
    *   Take the latest code report of this ticket. Its last line must be `Fix commit: <sha>`; that sha is the fix commit. The one exception is an incomplete recheck: if the latest report is a `-recheck` report that has a `## Not run (not counted)` section and no `Fix commit:` line, skip it and take the report before it, whose fix commit was never fully rechecked. Check the sha as in step 3.
    *   Write the patch: `git diff <fix>^ <fix> > .scratch/<feature>/inputs/code-<NN>-recheck.patch`, with the same error and empty-patch rules as step 3.
    *   The reviewers are the same two, level `code-<NN>-recheck`.

5.  **Start both reviewers in parallel**, in one step, each with the task template of `fresh-eyes.md` and the inputs in its table row: for a review, the ticket, the patch of the commit and the code root (`code-standards`), plus the design doc (`code-spec`); for a recheck, the same with the patch of the fix commit. Name `AGENTS.md`, `GLOSSARY.md` and `docs/adr/` for both, as the closed input list says. Wait for both.

6.  **Write the report.** Turn the two answers into `.scratch/<feature>/reviews/<timestamp>-<level>.md` as `fresh-eyes.md` describes: the title line `# Review: .scratch/<feature>/tickets/<NN>-<slug>.md (<level>, <timestamp>)`, then numbered blocks with every `Status:` set to `open`, or `No findings.`, then any `## Pre-existing (not counted)` and `## Not run (not counted)` sections. Do not write `Fix commit:` in the report; `resolve` does. Tell the user about a reviewer that did not finish.

7.  **Set the ticket's `Status:`.** Edit the value on the existing `Status:` line.
    *   No numbered findings and both reviewers finished (a recheck whose findings are all pre-existing counts as none): `done`.
    *   Findings, or a reviewer did not finish: the ticket stays `in-review`. A review in which a lens did not run never sets `done`.

8.  **Close.**
    *   If `.scratch/<feature>/log.md` does not exist, create it with the line `# Log: <feature>`. Append one entry in the format of `state.md`: the level, the ticket, the commit reviewed, the report file name, the number of findings by severity, the ticket's resulting `Status:`, and the commit found by message if step 3 did that. Its `Pending:` part names `resolve` when findings exist. The date comes from the shell command `date +%Y-%m-%d`.
    *   Print the number of findings by severity and the report path, then end with the footer from `footer.md`:
        *   findings: `Next: /clew:resolve <NN> (same session)`, `Alternatives: none`;
        *   a reviewer did not finish: `Next:` the same command again, `/clew:review-code <NN>` (or `<NN> recheck`) (new session), because a ticket with a lens that did not run is not done;
        *   no findings and the ticket `done`: if another ticket is `ready` and every ticket in its `Blocked by:` is `done` (or says `none`), `Next: /clew:implement <that NN> (new session)`, the lowest such number, with `/clew:next` as the alternative `when you want to see the state of every feature`. If tickets remain that are not `done` and none qualifies, `Next: /clew:next (same session)` and `Alternatives: none`. If every ticket of the feature is `done`, `Next: none (feature complete)` and `Alternatives: none`.
