---
name: interview
description: Interview the user about an idea in rounds of numbered questions, each with a recommended answer, then write the feature brief. First step of the clew flow.
disable-model-invocation: true
---

# interview

Turn an idea into a brief by asking the user the questions that only the user can answer. You ask; the user decides. Every path below is relative to this skill's folder.

Read first:

*   `../../references/tone.md`: how you talk with the user. It applies to every message in this skill.
*   `../../references/domain-modeling.md`: how you keep `GLOSSARY.md` and the ADRs while you ask.
*   `../../references/state.md`: the feature slug rule and the feature log format.

Reply in the user's language. Every file you write is in English.

## Steps

1.  **Read the context.**
    *   Read `GLOSSARY.md` and `docs/adr/` if they exist; if they do not, go on without them.
    *   If the user passed the idea as an argument, take it from there. If not, ask what they want to build before anything else.
    *   Read the code the user points to. A fact that the repository can answer is yours to look up; ask the user only for decisions.

2.  **Ask round 1.** It holds the first questions of the design tree (see step 3) and one more: the **feature slug**, with your recommended value, following the slug rule in `state.md`.
    *   When the user answers, check whether `.scratch/<slug>/` exists. If it does, ask whether to **resume** it or **pick another slug**.
    *   To resume, read the existing `brief.md` and `log.md`. Treat every decision in the brief as settled, ask only about what is still open or what the user wants to change, and update the brief in place in step 5.

3.  **Ask rounds until the frontier is empty.**
    *   The questions form a design tree: each decision leads to others that hang off it. The **frontier** is every decision whose prerequisites are already settled. Ask the whole frontier in one round, and no question that depends on another question of the same round.
    *   Number each question, and give each a recommended answer with its reason and its weakest point. Word the question so that "yes" accepts the recommendation, and so that the user can correct it in one line:

        ```text
        **Q1 · <short title>**: <the question; add the options when there are several>
        Recommended: <answer>. Reason: <why>. Weakest point: <where it is most likely to fail>.
        ```

    *   Critique every answer before you agree with it, under `tone.md`. If an answer conflicts with the glossary, an ADR or the code, say so and ask which one holds.
    *   Recompute the frontier after each round and ask the next one.
    *   Keep a **tally** of the recommended answers (the slug does not count): one **accepted unchanged** when the user's final answer is the recommendation as worded, one **corrected** when the final answer differs.
    *   Close every decision that the user can make now, because each decision left open lengthens the question round of `design`. Only a decision that the user cannot make now (it needs a prototype, a measurement or someone else's answer) goes to the brief's "Left open" list, with that reason. A decision you have not yet asked about is a question for the next round, not an entry in that list.
    *   The step is done when the frontier is empty: every branch of the tree has been asked, and each decision is either settled or in "Left open" for a reason the user accepted. Check the branches that the idea touches (data and storage, interfaces, failure and error behavior, testing) before you say the frontier is empty. Then ask whether anything is missing, and go on when the user says no.

4.  **Keep the glossary and the ADRs as decisions land**, following `domain-modeling.md`. Update `GLOSSARY.md` the moment a term settles. Offer an ADR only when the three criteria hold, and write it after the user says yes.

5.  **Write the brief.** Read `../../references/brief-template.md` and write `.scratch/<slug>/brief.md` from it, creating the folder if needed. Every decision carries its reason and the alternative the user rejected, because `design` reads the brief and fresh-eyes reviewers never do. A brief written from a resumed interview replaces the old one and keeps its settled decisions.

6.  **Close.**
    *   Get the date with the shell command `date +%Y-%m-%d`. If `.scratch/<slug>/log.md` does not exist, create it with the line `# Log: <slug>`. Append one entry in the format of `state.md`. Its "what it did" part states the tally: `N recommended answers accepted unchanged, M corrected`. Its `Pending:` part names the decisions in "Left open", or says `none`.
    *   Read `../../references/footer.md` and end your reply with the footer. Next: `/clew:design <slug>` (new session). Add `/clew:interview <slug>` as an alternative when a decision is still open that the user can answer now.
