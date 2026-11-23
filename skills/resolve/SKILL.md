---
name: resolve
description: Walk the open findings of a review report with the user, who accepts or rejects each one. For a design report, edits the design doc and records rejected findings in Alternatives Considered; for a code report, fixes the code, re-runs the tests and commits the fix. Updates the report. Used after review-design and after review-code.
disable-model-invocation: true
---

# resolve

Settle the open findings of a review report, of a design doc or of a ticket's code. A reviewer proposed; the user decides. You check each finding against the text or code it cites, say whether it holds, recommend accept or reject, and carry out what the user decides. Every path below is relative to this skill's folder, except the project paths that start with `.scratch/` or `docs/`, which are relative to the current directory (the project's repository root).

Read first:

*   `../../references/tone.md`: how you talk with the user. It applies to every message in this skill.
*   `../../references/state.md`: the report format, the count check, the design doc `Status:` line, the ticket header lines, the fix commit line and the feature log format.
*   `../../references/domain-modeling.md`: when a finding exposes a term or a decision that belongs in `GLOSSARY.md` or an ADR.

Reply in the user's language. Every file you write is in English.

## Choose the report

*   **Argument.** Optionally a feature slug, or a ticket number (`<NN>`), or both. A ticket number refers to the code reports of that ticket: the ones whose file name ends in `-code-<NN>.md` or `-code-<NN>-recheck.md`. If the number exists in several features and no slug was given, ask which.
*   **Without an argument**, use the features that have a report with an `open` finding. If one does, use it; if several do, ask which; if none does, stop and say that no finding is open (recommend `/clew:review-design quick` when the doc is `draft`).
*   **Run the count check** from `state.md` on every report of the feature. If a report is malformed, stop, name the file and the finding, and do not count past it.
*   **Pick the latest report** (the highest file name) that has `open` findings, restricted to the ticket's code reports when a ticket number was given, and list the other reports that still have open findings.
*   **Design report or code report.** A report whose level is `quick`, `full` or `recheck` is a design report: follow the steps below as written. A report whose level is `code-<NN>` or `code-<NN>-recheck` is a code report: follow the steps below with the changes that the section **Code reports** gives.

## Steps

1.  **Read.** Read the report, the design doc, `GLOSSARY.md` and `docs/adr/`. Read the code or text that each finding cites. For a code report, also read the ticket (`.scratch/<feature>/tickets/<NN>-*.md`) and the patch the reviewers read (`.scratch/<feature>/inputs/code-<NN>.patch` or `code-<NN>-recheck.patch`).

2.  **Walk the open findings, in order.** Do not edit any file in this step: record each decision and apply them all in step 3. For each finding:
    *   Quote the finding's claim, severity and lens, and the text it cites.
    *   Say whether the evidence holds. Check it against the file, not against your memory of the conversation.
    *   Recommend **accept** or **reject** with the reason, and say plainly when the reviewer is wrong. Critique first, under `tone.md`.
    *   The user decides: accept, reject, discuss, or **leave open** (the finding stays `open` for a later `resolve`). If they negotiate the wording of the fix, agree the exact edit before you record it.
    *   You may present several findings in one message and take the decisions together. While you wait for decisions, print no footer: the footer belongs to the last step only (step 5, or step 8 of a code report).

    Rules for your recommendation:

    *   **A rejection must be checkable.** Cite evidence in a file the reviewer could read (the doc, the glossary, an ADR, the code). "This was intentional" is not evidence.
    *   **Evidence outside the reviewer's files points to a missing line in the doc.** If the reviewer is wrong only because a decision lives in the conversation or the brief, the doc is missing that decision: recommend accept, and the edit adds the decision to the doc (ADR-0002).
    *   **A gap in understanding is not rejected.** If a fresh reader could not follow the text, the text is missing context.
    *   **You do not change a severity.** If you think a `Blocker` is a `Nit`, recommend reject and say why.
    *   **A finding that contradicts an ADR** is raised as such: name the ADR and ask whether to keep it, supersede it or drop the finding (`domain-modeling.md`).

3.  **Apply the decisions** (design report; for a code report, see **Code reports**). In this order:
    1.  If any finding was accepted, first copy the design doc to `.scratch/<feature>/reviews/<report-name>.before.md`, where `<report-name>` is the report's file name without `.md`. Do this once per report, before the first edit of the doc.
    2.  **Accepted:** edit the design doc as agreed. Keep the doc consistent: if the edit changes a decision, update every section that states it.
    3.  **Rejected:** add an entry to the doc's "Alternatives Considered" section, under a topic heading that fits, in the doc's own format and with the next free number:

        ```text
        #### A<n>: <the finding's claim>

        *   **Pros**: <what the finding proposed would have gained>
        *   **Cons**: <what it would have cost>
        *   **Reason for Rejection**: <why the user rejected it>. Raised in the <level> review of <date>.
        ```

        If the rejection meets the three criteria in `domain-modeling.md`, offer an ADR and write it only after the user says yes.
    4.  **Report:** for each decided finding, change its `Status:` line to `accepted` or `rejected` and fill `Resolution:` with what changed (the section edited) or why it was rejected. Change nothing else in the block. A finding left open keeps `open`.
    5.  **Glossary:** if a finding exposed a missing or misused term, update `GLOSSARY.md` under `domain-modeling.md`. A changed definition needs the user's agreement before you edit it.

4.  **Set the design doc's `Status:`** (design report). Edit the value on the existing `Status:` line and keep the rest of the line as it is.
    *   Recording a rejection in "Alternatives Considered" is not an edit for this rule.
    *   **No finding accepted, none left open and the report has no `## Not run (not counted)` section**: `approved`.
    *   **At least one finding accepted**: the doc stays `reviewed`; it needs a recheck.
    *   **Otherwise** (a finding left open, or a lens did not run): the doc stays `reviewed`.

5.  **Close** (design report).
    *   If `.scratch/<feature>/log.md` does not exist, create it with the line `# Log: <feature>`. Append one entry in the format of `state.md`: the report file name and the counts accepted, rejected and left open, the resulting `Status:`, and the glossary or ADR changes. Its `Pending:` part names what remains.
    *   Read `../../references/footer.md` and end your reply with the footer:
        *   a finding is left open: `Next: /clew:resolve` (same session), so that no open finding is carried past a recheck;
        *   no finding is open and one was accepted: `Next: /clew:review-design recheck <feature>` (new session);
        *   no finding accepted and the doc is `approved`: `Next: /clew:tickets` (same session);
        *   a lens did not run and nothing was accepted: `Next: /clew:review-design <source level> <feature>` (new session), where the source level is `quick` or `full`, that of the latest report of those two levels (the report you walked may be a `recheck` that copied the line); a recheck reads only a diff, so it cannot give that lens the whole doc.

## Code reports

For a report of level `code-<NN>` or `code-<NN>-recheck`, steps 1 and 2 are as above, with these additions. Steps 3, 4 and 5 are replaced by the steps of this section. Neither the design doc's "Alternatives Considered" nor its `Status:` changes unless a finding below says so.

**In the walk (step 2).**

*   Check the evidence in the code, the ticket and the patch, not in the reviewer's summary of them. For an accepted finding, agree with the user what the fix is before you record it.
*   A rejection of a code finding is checkable when it cites the ticket's scope or criteria, the design doc, an ADR, the code or a test. "It works on my machine" is not evidence.
*   A `code-spec` finding whose claim is that the design doc itself is wrong is a design change. If you think it holds, recommend accept and say that the edit goes to the design doc and not to the code (see 3.6). Tickets already built stay as they are.
*   The rules for your recommendation in step 2 apply as they are, including that you do not change a severity.

**Steps for a code report.** Do not edit any file during the walk; apply the decisions in this order.

1.  **Check the working tree.** Run `git status`. Ignore changes in clew's own paths: `.scratch/`, `docs/designs/`, `docs/adr/` and `GLOSSARY.md`. If a file that a fix would change already has uncommitted changes, say so and ask before you edit it: your edit and the user's would go into one commit.

2.  **Fix the code.** For each finding accepted as a code fix, change the code as agreed and nothing else. If a fix changes behavior, write or change the test for it first, following `../tdd/SKILL.md`. If a fix needs more than the finding names (another file, another behavior), say so and ask first.

3.  **Prove it.** Find the test and type check commands as `implement` does: from the project's own files, and state both before you run them; if the project has no type check, say so; if you find no test command, ask the user for it. Run the whole test suite and the type check, and show each command and its output; you may cut the output of passing tests, but keep each failure and the summary line. If either fails, show the output and stay in `resolve`: fix the cause, or let the user decide, but commit nothing until they do.

4.  **Commit.** This step runs only if at least one finding was accepted as a code fix.
    *   Name the files you changed for the fixes and stage only those, by path: `git add -- <path> ...`. Never `git add -A` or `git add .`. Show `git status` before you commit.
    *   Run `git branch --show-current`. The default branch is the one `git symbolic-ref --short refs/remotes/origin/HEAD` names (without the remote prefix); if that fails, `main` or `master`. If the current branch is the default branch, warn the user and ask before you commit.
    *   One commit for all the fixes of this report, with the message `<feature> <NN> fix: <short claim>`. The short claim is the claim of the accepted finding, or `review findings F1, F3` (the numbers of the accepted ones) when there are several, cut to 72 characters in all. The message never starts with `<feature> <NN>:`, so the commit lookup of `review-code` cannot match it. Run `git commit -m "<message>" -- <path> ...`, so that anything else the user staged stays out.
    *   If a hook or the signing fails, stop. Leave the files in place, show the error and tell the user. Do not retry, skip the hook, turn off signing or amend. The report is still untouched, so after the user clears the cause, `/clew:resolve <NN>` starts the walk again with the fixes already in the tree.
    *   Run `git rev-parse HEAD` for the full sha of the commit.

5.  **Update the report.** For each decided finding, change its `Status:` line to `accepted` or `rejected` and fill `Resolution:`: for a code fix, the file and the change; for a design change, the section of the design doc that was edited and that no code changed; for a rejection, why. Change nothing else in the block. A finding left open keeps `open`. If a commit was made, add a blank line and, as the last line of the report, `Fix commit: <sha>`.

6.  **Design changes and rejected findings.**
    *   **A finding accepted as a design change:** first copy the design doc to `.scratch/<feature>/reviews/<report-name>.before.md` (once per report, before the first edit of the doc), then edit the doc as agreed, keeping every section that states the decision consistent, and set its `Status:` to `reviewed`. The code is not changed for that finding.
    *   **A rejected finding that proposes changing a design decision:** add an entry to the doc's "Alternatives Considered" as in step 3, item 3 of the design steps, and offer an ADR if it meets the three criteria in `domain-modeling.md`. This is not an edit for the `Status:` rule. Any other rejected finding is recorded only in the report's `Resolution:`.
    *   **Glossary:** as in the design steps, item 5.

7.  **Set the ticket's `Status:`.** Edit the value on the existing `Status:` line.
    *   **A fix commit was made:** the ticket stays `in-review`; it needs a recheck.
    *   **No fix commit** (every finding rejected, or accepted only as design changes), **none left open, and the report has no `## Not run (not counted)` section:** `done`. There is no code change for a recheck to review.
    *   **Otherwise** (a finding left open, or a lens did not run): the ticket stays `in-review`.

8.  **Close.**
    *   If `.scratch/<feature>/log.md` does not exist, create it with the line `# Log: <feature>`. Append one entry in the format of `state.md`: the report file name, the counts accepted as code fixes, accepted as design changes, rejected and left open, the fix commit, the ticket's resulting `Status:`, the design doc `Status:` if it changed, and the glossary or ADR changes. Its `Pending:` part names what remains. The date comes from the shell command `date +%Y-%m-%d`.
    *   Read `../../references/footer.md` and end your reply with the footer:
        *   a finding is left open: `Next: /clew:resolve <NN>` (same session), so that no open finding is carried past a recheck;
        *   a fix commit was made and no finding is open: `Next: /clew:review-code <NN> recheck` (new session), `Alternatives: none`; if the design doc was also edited, add the alternative `/clew:review-design recheck <feature>` `when the design doc was edited here, which it needs before the feature is complete`;
        *   no fix commit, the ticket is `done` and the design doc was edited: `Next: /clew:review-design recheck <feature>` (new session);
        *   no fix commit, the ticket is `done` and the design doc was not edited: the footer of `review-code` for a review with no findings, which names the next ticket, `/clew:next`, or that the feature is complete;
        *   a lens did not run and nothing was accepted: `Next:` the review command again, `/clew:review-code <NN>` (or `<NN> recheck` for a recheck report) (new session).
