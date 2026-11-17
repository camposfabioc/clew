# clew

Agent skills that take an idea through design, fresh-eyes review, tickets, implementation and code review. The name comes from the clew, the ball of thread Ariadne gave Theseus: the files on disk carry you from one step to the next.

Each skill starts with no memory and reads the state from files. Decisions stay with you, in the main session. Critique comes from fresh eyes: a reviewer that starts with no conversation history and sees only a closed list of files.

## Install

Requires Claude Code 2.1.271 or later.

```sh
claude plugin marketplace add camposfabioc/clew
claude plugin install clew@clew
```

## The flow

"Main session" means the conversation where you decide. "Fresh eyes" means a reviewer subagent with no conversation history. Every arrow between commands is a command you type; no skill runs the next one. The source of this diagram is [references/flow.md](references/flow.md).

```text
 IDEA
  │
  ▼
 /clew:interview ........ main session ....► .scratch/<f>/brief.md
  │                                          (+ GLOSSARY.md, docs/adr/)
  ▼
 /clew:design ........... main session ....► docs/designs/<f>.md   Status: draft
  │
  ▼
 /clew:review-design quick | full .. fresh eyes ..► reviews/<date>-<level>.md
  │                                                 Status: reviewed
  ▼
 /clew:resolve .......... main session: user accepts or rejects each finding
  │    ├── nothing accepted ───────────────────────────────► Status: approved
  │    └── doc edited ──► /clew:review-design recheck .. fresh eyes
  │                           ├── nothing found ────────────► Status: approved
  │                           └── findings ──► /clew:resolve again
  ▼
 /clew:tickets .......... main session ....► tickets (ready, Blocked by)
  ▼
 ┌── for each ticket, in a NEW session ─────────────────────────────────┐
 │ /clew:implement <NN> ── runs tdd ──► tests + type check shown,       │
 │                                      commit; ticket: in-review       │
 │ /clew:review-code <NN> .. fresh eyes ..► reviews/<date>-code-<NN>.md │
 │    ├── no findings ───────────────────────────────► ticket: done     │
 │ /clew:resolve (only if findings)                                     │
 │    ├── nothing accepted ──────────────────────────► ticket: done     │
 │    └── code fixed, tests re-run, fix commit                          │
 │          ──► /clew:review-code <NN> recheck .. fresh eyes ..         │
 │                ├── nothing found ─────────────────► ticket: done     │
 │                └── findings ──► /clew:resolve again                  │
 └──────────────────────────────────────────────────────────────────────┘
  ▼
 feature complete

 /clew:next  (any time: reads the files above, says where each feature is
              and which command comes next)
```

## Skills

| Skill | What it does | Runs in |
|---|---|---|
| `/clew:interview` | Asks rounds of numbered questions with recommended answers, keeps the glossary and ADRs, and writes the brief | main session |
| `/clew:design` | Writes the whole design doc from the brief after one round of questions, and asks for one approval | main session |
| `/clew:review-design` | `quick`: one fresh-eyes reviewer stress-tests the design doc. `full`: eight reviewers in four phases (scope, comprehension, design critique, implementation readiness), run in one pass; a scope or premise `Blocker` in phase 1 stops it. `recheck`: reviewers read only the edits that `resolve` made. Writes a review report and sets the doc's `Status:` | fresh eyes |
| `/clew:resolve` | Walks the open findings of a review report; you accept or reject each one. For a design report it edits the doc and records rejections in "Alternatives Considered"; for a code report it fixes the code, re-runs the tests and the type check, and commits the fixes as one commit | main session |
| `/clew:tickets` | Splits an approved design doc into thin vertical-slice tickets with blocking edges, shows you the list, and writes one local ticket file for each | main session |
| `/clew:implement` | Builds one ticket test-first through `tdd`, shows the test and type check output, commits by path and sets the ticket to `in-review`. Run it in a fresh session | new session |
| `/clew:review-code` | Two fresh-eyes reviewers, Standards and Spec, read the patch of one ticket's commit. `recheck`: they read only the fix commit that `resolve` made. Writes a code review report and sets the ticket to `done` when nothing is found | fresh eyes |
| `/clew:tdd` | The rules of the red → green loop and of seams (where a test may replace a dependency); `implement` follows it, and the agent may also use it when you ask for test-first work | inside `implement` |
| `/clew:next` | Reads the files of every feature in `.scratch/` and prints, one line each, the stage and the command that comes next, without running it. `next help` prints the flow map and the skill list | main session |

## Setup in your project

*   Add `.scratch/` to `.gitignore`. It holds working state for one person in one clone: briefs, reports, tickets and the feature log.
*   Give `CLAUDE.md` the single line `@AGENTS.md`. Claude Code reads `CLAUDE.md` and does not read `AGENTS.md`.

## Credits

clew is derived, with attribution, from:

*   [Elephant-Goldfish Model](https://github.com/google/elephant-goldfish-model) (EGM) by Google, Apache 2.0: the review discipline. EGM's terms map to clew's: elephant → main session, goldfish → fresh eyes.
*   [Matt Pocock's skills](https://github.com/mattpocock/skills), MIT: the interview and the ticket-to-code flow.
*   [Superpowers](https://github.com/obra/superpowers), MIT: two borrowed ideas, how to handle review feedback and not reporting work as done without running the checks.

The text is rewritten, not copied. [NOTICE](NOTICE) lists each source, its version and its license.

## License

Apache License 2.0. See [LICENSE](LICENSE).
