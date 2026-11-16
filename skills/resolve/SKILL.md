---
name: resolve
description: Walk the open findings of a review report with the user, who accepts or rejects each one. Edits the design doc for accepted findings, records rejected ones in Alternatives Considered, and updates the report. Fourth step of the clew flow.
disable-model-invocation: true
---

# resolve

Settle the open findings of a review report. A reviewer proposed; the user decides. You check each finding against the text it cites, say whether it holds, recommend accept or reject, and carry out what the user decides. Every path below is relative to this skill's folder.

Read first:

*   `../../references/tone.md`: how you talk with the user. It applies to every message in this skill.
*   `../../references/state.md`: the report format, the count check, the design doc `Status:` line and the feature log format.
*   `../../references/domain-modeling.md`: when a finding exposes a term or a decision that belongs in `GLOSSARY.md` or an ADR.

Reply in the user's language. Every file you write is in English.

## Choose the report

*   **Argument.** Optionally a feature slug. An argument that is a ticket number (`<NN>`) refers to a code report; code reports are not built yet (see below).
*   **Without an argument**, use the features that have a report with an `open` finding. If one does, use it; if several do, ask which; if none does, stop and say that no finding is open (recommend `/clew:review-design quick` when the doc is `draft`).
*   **Run the count check** from `state.md` on every report of the feature. If a report is malformed, stop, name the file and the finding, and do not count past it.
*   **Pick the latest report** (the highest file name) that has `open` findings, and list the other reports that still have open findings.
*   **A code report** (level `code-<NN>` or `code-<NN>-recheck`) is not handled in this build: stop and say that resolving code findings arrives in a later build stage.

## Steps

1.  **Read.** Read the report, the design doc, `GLOSSARY.md` and `docs/adr/`. Read the code or text that each finding cites.

2.  **Walk the open findings, in order.** Do not edit any file in this step: record each decision and apply them all in step 3. For each finding:
    *   Quote the finding's claim, severity and lens, and the text it cites.
    *   Say whether the evidence holds. Check it against the file, not against your memory of the conversation.
    *   Recommend **accept** or **reject** with the reason, and say plainly when the reviewer is wrong. Critique first, under `tone.md`.
    *   The user decides: accept, reject, discuss, or **leave open** (the finding stays `open` for a later `resolve`). If they negotiate the wording of the fix, agree the exact edit before you record it.
    *   You may present several findings in one message and take the decisions together. While you wait for decisions, print no footer: the footer belongs to step 5 only.

    Rules for your recommendation:

    *   **A rejection must be checkable.** Cite evidence in a file the reviewer could read (the doc, the glossary, an ADR, the code). "This was intentional" is not evidence.
    *   **Evidence outside the reviewer's files points to a missing line in the doc.** If the reviewer is wrong only because a decision lives in the conversation or the brief, the doc is missing that decision: recommend accept, and the edit adds the decision to the doc (ADR-0002).
    *   **A gap in understanding is not rejected.** If a fresh reader could not follow the text, the text is missing context.
    *   **You do not change a severity.** If you think a `Blocker` is a `Nit`, recommend reject and say why.
    *   **A finding that contradicts an ADR** is raised as such: name the ADR and ask whether to keep it, supersede it or drop the finding (`domain-modeling.md`).

3.  **Apply the decisions.** In this order:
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

4.  **Set the design doc's `Status:`.** Edit the value on the existing `Status:` line and keep the rest of the line as it is.
    *   Recording a rejection in "Alternatives Considered" is not an edit for this rule.
    *   **No finding accepted, none left open and the report has no `## Not run (not counted)` section**: `approved`.
    *   **At least one finding accepted**: the doc stays `reviewed`; it needs a recheck.
    *   **Otherwise** (a finding left open, or a lens did not run): the doc stays `reviewed`.

5.  **Close.**
    *   If `.scratch/<feature>/log.md` does not exist, create it with the line `# Log: <feature>`. Append one entry in the format of `state.md`: the report file name and the counts accepted, rejected and left open, the resulting `Status:`, and the glossary or ADR changes. Its `Pending:` part names what remains.
    *   Read `../../references/footer.md` and end your reply with the footer:
        *   a finding is left open: `Next: /clew:resolve` (same session), so that no open finding is carried past a recheck;
        *   no finding is open and one was accepted: `Next: /clew:review-design recheck <feature>` (new session);
        *   no finding accepted and the doc is `approved`: `Next: /clew:tickets` (same session);
        *   a lens did not run and nothing was accepted: `Next:` the review command that runs it again.
