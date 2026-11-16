---
name: design
description: Write the whole design doc for a feature from its brief, after one round of questions on the decisions the brief left open, and ask for one approval. Second step of the clew flow.
disable-model-invocation: true
---

# design

Turn a brief into a design doc at `docs/designs/<feature>.md` with `Status: draft`. You write the doc; the user decides every architectural choice in it. Every path below is relative to this skill's folder.

Read first:

*   `../../references/tone.md`: how you talk with the user. It applies to every message in this skill.
*   `../../references/state.md`: the feature slug rule, the design doc `Status:` line and the feature log format.

Reply in the user's language. Every file you write is in English.

## Choose the feature

The argument is a feature slug or a path. Without one, use the only feature in `.scratch/` whose brief exists and whose design doc is missing or `draft`; if several qualify, ask which. If none does, stop and recommend `/clew:interview`.

*   **No `.scratch/<feature>/brief.md`**: stop and recommend `/clew:interview`.
*   **`docs/designs/<feature>.md` exists and its `Status:` is `reviewed` or `approved`**: stop. Say that a reviewed or approved doc changes only through `/clew:resolve`.
*   **It exists and is `draft`**: ask whether to overwrite it or stop. Go on only if the user says to overwrite.

## Steps

1.  **Read.** Read the brief, `GLOSSARY.md`, `docs/adr/` and the code the brief names.

2.  **Ask one round.** List every architectural decision that the brief leaves open: the entries of its "Left open" list, and every other open decision you find while reading the code. If there are any, ask them all in **one round**. If there are none, skip the round.
    *   Number each question and give each a recommended answer with its reason and its weakest point. Word the question so that "yes" accepts the recommendation:

        ```text
        **Q1 · <short title>**: <the question; add the options when there are several>
        Recommended: <answer>. Reason: <why>. Weakest point: <where it is most likely to fail>.
        ```

    *   Critique the user's answers before you agree with them, under `tone.md`. If an answer conflicts with the glossary, an ADR or the code, say so and ask which one holds.
    *   Keep a **tally** of this round's recommended answers: one **accepted unchanged** when the user's final answer is the recommendation as worded, one **corrected** when it differs.
    *   Ask no second round. A question that comes up later goes to step 4.

3.  **Write the whole doc.** Read `../../references/design-doc-template.md` and write `docs/designs/<feature>.md` from it, creating `docs/designs/` if needed.
    *   `Status: draft`. `Author:` is the output of `git config user.name`; if it is empty, ask the user. `Date:` is the output of the shell command `date +%Y-%m-%d`.
    *   Every decision from the brief and from the round goes into the doc with its reason, and every alternative the user rejected goes into "Alternatives Considered". Fresh-eyes reviewers never see the brief or this conversation, so a decision that lives only there is missing from the review.
    *   Use the glossary's terms and avoid the ones it lists under `_Avoid_`. Respect the ADRs; if the design contradicts one, say so in the doc and in your reply.
    *   Name exact file paths in the Detailed Implementation Plan. A decision that is still open is a question for step 4, not a gap to leave.

4.  **Record questions found while writing.** A question that comes up after the round goes into the doc's "Open Questions" with a recommended answer. Never decide it silently.

5.  **Ask for one approval of the whole doc.**
    *   Give the path of the doc. Then list its Open Questions first, each with its recommended answer, and ask the user to answer them. Add every answer to the tally.
    *   Apply the answers: move each into the sections it affects with its reason, and remove it from "Open Questions". Write "None open." if the list is empty.
    *   Ask the user to approve the doc as it stands, and apply the changes they ask for. The approval closes the step. It does not change `Status:`: the doc stays `draft` until a review.

6.  **Close.**
    *   If `.scratch/<feature>/log.md` does not exist, create it with the line `# Log: <feature>`. Append one entry in the format of `state.md`. Its "what it did" part names the doc and states the tally: `N recommended answers accepted unchanged, M corrected`. Its `Pending:` part names the review.
    *   Read `../../references/footer.md` and end your reply with the footer. Next: `/clew:review-design quick <feature>` (new session). Add `/clew:review-design full <feature>` as an alternative when the design changes several modules, or is expected to be built by several people.
