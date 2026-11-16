---
name: implement
description: Build one ticket test-first with the tdd skill, show the test and type check output, commit the work by path and set the ticket to in-review. Run it in a fresh session, once for each ticket.
disable-model-invocation: true
---

# implement

Build one ticket. The user decides the seams; you write the tests and the code, prove that both pass and commit them. You do not review your own work: `/clew:review-code` does that with fresh eyes. Every path below is relative to this skill's folder, except the project paths that start with `.scratch/` or `docs/`, which are relative to the current directory (the project's repository root).

Read first:

*   `../../references/tone.md`: how you talk with the user. It applies to every message in this skill.
*   `../../references/state.md`: the ticket header lines (`Status:`, `Blocked by:`, `Commit:`) and the feature log format.

Reply in the user's language. The ticket and the log entry are in English; code, tests and commit messages follow the project's conventions.

## Steps

1.  **Check that this session is fresh.** Look at this conversation. If anything came before the invocation of `/clew:implement` (another skill, a discussion, an edit), stop before you touch anything. Tell the user to run `/clear` or open a new session, because work built in a conversation that has already seen the design and its review carries that conversation's assumptions (ADR-0002). If the user answers "continue", go on and write `ran with prior context` in the log entry of step 10. This check is your own judgment of your context, not a mechanism; apply it in good faith.

2.  **Choose and read the ticket.**
    *   The argument is the ticket number (`03`), optionally followed by a feature slug. Without a number, take the lowest-numbered ticket that is `in-progress`, else the lowest-numbered `ready` ticket whose blockers are all `done`, and ask the user to confirm it. If several features have that number or qualify, ask which. If no ticket qualifies, stop and recommend `/clew:next`.
    *   State the ticket's number and title. Read the ticket, the feature's design doc, `GLOSSARY.md` and `docs/adr/`.
    *   If a ticket named in `Blocked by:` is not `done` (or has no file), stop and name it.
    *   By the ticket's `Status:`:
        *   `ready`: start at step 3.
        *   `in-progress`: **resume**. A session that stopped earlier left changes in the working tree. Run `git status` and show it, ask the user whether the changes are this ticket's, and continue from step 5. Skip steps 3 and 4. The baseline run in step 5 now includes the changes already made, so a failing test may belong to this ticket; say so when you report it.
        *   `in-review`: stop. The ticket is built. Recommend `/clew:review-code <NN>` (new session) if no code report exists for it, and `/clew:next` otherwise.
        *   `done`: stop and say so; recommend `/clew:next`.

3.  **Check the working tree.** Run `git status`. Ignore changes in clew's own paths: `.scratch/`, `docs/designs/`, `docs/adr/` and `GLOSSARY.md`. clew never commits those; the user commits them when they choose. If other files have uncommitted changes, show them and ask the user to commit or stash them first, or to continue. If they continue, those changes stay out of the ticket's commit, because you stage by path. If the ticket needs a change in a file that already has uncommitted changes, say so and ask before you edit it: your edit and the user's would go into one commit.

4.  **Set `in-progress`.** Edit the value of the ticket's `Status:` line.

5.  **Find the commands and take a baseline.**
    *   Find the test command and the type check command from the project's own files (`package.json`, `pyproject.toml`, `Makefile`, `AGENTS.md` and the like). State both before you start. If the project has no type check, say so explicitly. If you find no test command, ask the user for it; do not guess.
    *   Run the whole test suite once before any change and note which tests already fail.

6.  **Build it with `tdd`.** Read `../tdd/SKILL.md` and follow it for the work, slice by slice. The user confirms the seams before any test is written. While you work, run the type check regularly and single test files often; run the whole suite at step 7, not after every cycle. Build only what the ticket's scope and acceptance criteria ask for. Edit no design doc, ADR or glossary file; if the work shows that one is wrong, tell the user and leave it to `/clew:resolve` or `/clew:interview`.

7.  **Prove it.** Run the whole test suite and the type check. Show every command you ran and its output; you may cut the output of passing tests, but keep each failure and the summary line. Do not report the ticket as built without this output.
    *   If either fails, stay in `tdd`: fix the cause and run both again.
    *   A failure that was already in the baseline of step 5 is reported to the user, who decides to continue or stop. If they continue, name those tests in the log entry.
    *   The ticket stays `in-progress` until both pass.

8.  **Commit.**
    *   Name the files you created or changed for this ticket and stage only those, by path: `git add -- <path> ...`. Never `git add -A` or `git add .`. Show `git status` before you commit.
    *   Run `git branch --show-current`. The default branch is the one `git symbolic-ref --short refs/remotes/origin/HEAD` names (without the remote prefix); if that fails, `main` or `master`. If the current branch is the default branch, warn the user and ask before you commit; continue only if they confirm.
    *   Commit with the message `<feature> <NN>: <ticket title>`, `<title>` being the heading of the ticket file. Commit only your paths, so that anything else the user staged stays out: `git commit -m "<message>" -- <path> ...`.
    *   If a hook or the signing fails, stop. Leave the files in place, show the error and tell the user. Do not retry, do not skip the hook, do not turn off signing and do not amend. The ticket stays `in-progress`; running `/clew:implement <NN>` again resumes it.

9.  **Record the commit.** Run `git rev-parse HEAD`. Add the line `Commit: <sha>` directly below the `Blocked by:` line of the ticket and set its `Status:` to `in-review`.

10. **Close.**
    *   Append one entry to `.scratch/<feature>/log.md` in the format of `state.md` (create the file with the line `# Log: <feature>` if it is missing). It names the ticket, its commit, and that the tests and the type check passed (or that the project has no type check); it adds `ran with prior context` after an override in step 1 and the pre-existing failures from step 7. Its `Pending:` part names the code review. The date comes from the shell command `date +%Y-%m-%d`.
    *   Read `../../references/footer.md` and end your reply with the footer. Next: `/clew:review-code <NN>` (new session). Add `/clew:implement <NN>` for another ticket as an alternative, `when you want to build it before reviewing this one`, only if some other ticket is `ready` with every blocker `done`; otherwise write `Alternatives: none`.
