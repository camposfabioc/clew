# clew

[![CI](https://github.com/camposfabioc/clew/actions/workflows/ci.yml/badge.svg)](https://github.com/camposfabioc/clew/actions/workflows/ci.yml)
[![License: Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

Agent skills for [Claude Code](https://claude.com/claude-code) that take an idea through design, fresh-eyes review, tickets, implementation and code review.

**The problem.** An agent that interviews you and then writes the design reviews its own work with the same assumptions it built up in the conversation. That is not a review. And once a task spans several sessions, nothing tells you which step comes next.

**What clew does about it.**

*   **Decisions stay with you.** Every choice is made in the main session. A reviewer only reports; you accept or reject each finding.
*   **Critique comes from fresh eyes.** Each review runs in a read-only subagent that has no conversation history and receives a closed list of files ([ADR-0002](docs/adr/0002-main-session-decides-fresh-eyes-critique.md)).
*   **The files carry the state.** Briefs, design docs, review reports and tickets are plain Markdown. Every skill starts with no memory and reads where you are from them, and `/clew:next` tells you the command to run.

The name comes from the clew, the ball of thread Ariadne gave Theseus.

## What a review looks like

A finding from a real review of clew by its own `code-standards` reviewer, shortened with `...` (full reports in [docs/examples](docs/examples/README.md)):

```text
## F1: The stop marker line and the phase lists are restated in several files although state.md says to define a format once
Status: accepted
Severity: medium
Lens: code-standards
Where: skills/review-design/SKILL.md, step 4 ...; references/fresh-eyes.md ...; references/state.md ...
Evidence: Patch, SKILL.md step 4: "holds the line `- phases 2-4: not run, phase 1 reported a Blocker` ..."
Suggested change: Keep the literal marker line only in `state.md` (the "Not run" bullet) and have SKILL.md and `fresh-eyes.md` say "the stop line defined in `state.md`". ...
Resolution: references/fresh-eyes.md, skills/review-design/SKILL.md: the stop line is written only in references/state.md ...
```

Each finding quotes the evidence and proposes one change. `Status` and `Resolution` are written later by `/clew:resolve`, after you decide.

## Install

Requires Claude Code 2.1.271 or later, the minimum version named in EGM's notes on `omitClaudeMd`. See [Status](#status) for what has not been tested on clew's own plugin.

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

## Status

Version 0.1.0. All nine skills and eleven reviewers are built. The author used clew's own review skills on its design doc and on the code of its `full` review ([examples](docs/examples/README.md)).

What is checked:

*   `tests/static/check.sh` and `tests/git-commands/check.sh` are deterministic and run in CI on every push.
*   `tests/next/run.sh` and `tests/review-design/run.sh` run the skills through the `claude` CLI, so they cost tokens and depend on the model. They are not in CI.

What is not done yet:

*   **The A/B evaluation.** The harness and eight fixtures with planted flaws are in [tests/eval](tests/eval/README.md), with a pass rule written before any run. No run has been made, so clew has not been shown to catch more than its baselines (the author's `plan-judger`, EGM's `egm-review`, Pocock's `code-review`).
*   **The pre-release probes.** The design assumes that Claude Code enforces `tools` and `omitClaudeMd` on plugin agents and lets a reviewer read the plugin's own files. The design doc lists probes for these, and they have not been run on clew's plugin.
*   **The walk of the seven user journeys** (CUJs) in a scratch project.

The author is using clew on new projects before running these, so v1.0.0 is not tagged. The reviewers and the author are the same model family, and the author wrote the skills; read any future pass with that in mind.

## How it's built

*   [docs/designs/clew.md](docs/designs/clew.md): the design doc, drafted with EGM and reviewed with clew's own `review-design`. It holds the problem, goals, user journeys, architecture, the alternatives considered with the reason each was rejected, and the build order.
*   [docs/adr](docs/adr): five decisions, among them why critique comes from fresh eyes (0002), why the interview gives recommended answers (0003) and why reviewers are registered agents (0005).
*   [GLOSSARY.md](GLOSSARY.md): the project's terms; skills and reviewers use them and avoid their synonyms.
*   `skills/`: one `SKILL.md` per command, each under 125 lines. Shared rules live once in `references/`, for example the file formats in [references/state.md](references/state.md).
*   `agents/`: the eleven reviewers, each with a read-only tool list (`Read`, `Grep`, `Glob`).
*   [docs/examples](docs/examples/README.md): the real review reports of clew's own development.

## Development

```sh
bash tests/static/check.sh
bash tests/git-commands/check.sh
```

`.scratch/` holds the working state of one clone (briefs, reports, tickets) and is git-ignored. The local tag `eval-base` is used by the evaluation harness and must not be pushed; push branches by name, never with `--tags`.

## Credits

clew is derived, with attribution, from:

*   [Elephant-Goldfish Model](https://github.com/google/elephant-goldfish-model) (EGM) by Google, Apache 2.0: the review discipline. EGM's terms map to clew's: elephant → main session, goldfish → fresh eyes.
*   [Matt Pocock's skills](https://github.com/mattpocock/skills), MIT: the interview and the ticket-to-code flow.
*   [Superpowers](https://github.com/obra/superpowers), MIT: two borrowed ideas, how to handle review feedback and not reporting work as done without running the checks.

The text is rewritten, not copied. [NOTICE](NOTICE) lists each source, its version and its license.

## License

Apache License 2.0. See [LICENSE](LICENSE).
