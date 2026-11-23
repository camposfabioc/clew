# clew

*   **Author:** camposfabioc
*   **Status:** approved
*   **Date:** 2026-11-14

--------------------------------------------------------------------------------

## Overview

clew is an open-source set of agent skills that takes an idea through design, design review, tickets, implementation and code review. It is installed as a Claude Code plugin and its skills are invoked as `/clew:<name>`.

clew is derived, with attribution, from two existing skillsets: Google's Elephant-Goldfish Model (EGM) and Matt Pocock's skills. It takes the review discipline from the first and the ticket-to-code flow from the second, and it does not depend on either at runtime.

The user makes every decision in the main session. Every critique of a design or of code comes from fresh eyes: a reviewer that starts with no conversation history and receives a closed list of files. The files carry the work from one step to the next. The name comes from the clew, the ball of thread Ariadne gave Theseus.

## The Problem

Two skillsets each cover part of the job.

*   EGM writes and reviews design docs with reviewers that run in fresh contexts. It stops before tickets and code.
*   Pocock's skills cover the interview, the spec, tickets, test-driven development (TDD) and code review. But the agent that interviews the user also writes the spec, so by the argument of ADR-0002 the spec carries the assumptions that the user and the agent built up during the conversation. In version 1.3.1 of the skills, 23 of 38 set `disable-model-invocation: true`, including `to-spec`, `to-tickets` and `implement`, and nothing tells the user which skill comes next, so the user has to remember the order.

Someone who wants the whole path from idea to reviewed code has to install both, learn two vocabularies, and carry the order of steps in their head. Neither skillset reviews a design doc with fresh-context reviewers and also carries it through to reviewed code.

clew closes that gap. It covers the full cycle, keeps decisions with the user, gets critique from fresh eyes, and tells the user at each flow step where they are and what to run next.

## Goals

*   **Full cycle in one skillset.** A user can go from an idea to reviewed code using only clew skills: interview, design doc, fresh-eyes design review, resolving findings, tickets, implementation with TDD, fresh-eyes code review.
*   **Decisions stay with the user.** Every skill that talks with the user critiques first, does not praise, and agrees only when an idea survives scrutiny. No skill makes an architectural choice on the user's behalf.
*   **Critique comes from fresh eyes.** Design review and code review run in a fresh context that receives a closed list of files and never receives the conversation, the feature log or the brief. Implementation runs in a fresh session per ticket unless the user overrides the check with "continue"; the override is recorded in the feature log and is a deliberate weakening of ADR-0002.
*   **The user is told the next step.** Every flow skill ends with a footer that names the next command, and a `next` skill reports where each feature stands; `next help` prints the flow map.
*   **Standalone and open source.** The repo carries its own text under Apache 2.0, with a `NOTICE` that credits EGM, Pocock and the other projects whose ideas it borrows. The text is rewritten from them in clew's vocabulary. The files are derived works (ADR-0001): `NOTICE` credits each source and carries the license notices that its license requires, and `LICENSE` stays Apache 2.0.
*   **Installable as a Claude Code plugin.** The repo holds the plugin and a `.claude-plugin/marketplace.json`, so a user installs it with the normal plugin commands.
*   **Review skills are measured.** Before v1 is tagged, each review skill is compared with its baseline (A12):
    *   Baselines: `review-design quick` against `plan-judger`; `review-design full` against EGM's `egm-review`; `review-code` against Pocock's `code-review`.
    *   Material: the same four design documents with planted flaws for `quick` and `full`; four small diffs with planted defects for `review-code`. Each document or diff is run three times per skill and level, so twelve runs for `quick`, twelve for `full` and twelve for `review-code`.
    *   Labels: the author labels each finding **planted** (a flaw the fixture holds on purpose), **real but not planted** (a true flaw nobody planted) or **false alarm**. A real but not planted finding counts as neither a catch nor a false alarm.
    *   Pass: a run passes when the skill catches the planted flaw, or when both the skill and its baseline miss it and the skill has at least as many judged-real findings (planted or real but not planted) as the baseline. The skill passes when at least seven of the twelve runs pass and its false-alarm rate (false alarms divided by all findings, pooled across the twelve runs, not computed per run) is not more than ten percentage points above the baseline's pooled rate. The skill run and the baseline run of one fixture are paired by their order (run 1 with run 1, and so on); the pairing is arbitrary and only fixes which two runs are compared. A pool with no findings has a false-alarm rate of 0.
    *   Judge: the author judges the labels, with the findings of the tools shuffled and unlabeled. The author also wrote the skills under test with the assistant, which is the same model family as the reviewers; a pass is read with that in mind.
    *   Decision rule for `full`: the `full` blind list also carries the findings of `quick` on the same fixtures. `full` stays in v1 only if both of these hold (A12): on at least two of the four fixtures, the union of its three runs holds a planted or judged-real finding that the union of the three `quick` runs on that fixture lacks; and its pooled false-alarm rate is not more than ten percentage points above `quick`'s. The fixtures plant the flaw types that `quick-reviewer` already covers (item 13) and none about scope, structure or architecture, which are what the other `full` lenses add. A result that removes `full` therefore means that `full` was not shown to add value on these fixtures, not that those lenses add nothing.
    *   Findings that `resolve` rejects during real use are tallied per lens as an extra precision signal. The claim that downstream review catches what the interview normalized (ADR-0003) is not tested in v1.
*   **v1 is checked before release.** The pre-release check (see "Fresh-eyes reviewers") passes before v1 is tagged.

## Non-Goals

*   **No dependency on EGM or Pocock plugins.** clew does not call them or read their files (ADR-0001). Upstream improvements reach clew only when someone ports them by hand.
*   **No harnesses other than Claude Code in v1.** The skill text stays neutral about the harness, but no other harness gets a manifest until someone tests it. There is no `npx skills add` support, because installers that copy only skill folders are expected to break skills that read shared files (not yet tested).
*   **No configuration before real use.** clew does not offer settings for flow, tone or reviewer count in v1.
*   **No automatic chaining of steps.** Skills suggest the next step; they never run it, and the agent does not invoke flow skills on its own. Each flow skill sets `disable-model-invocation: true` in its frontmatter; `tdd` is the exception (A23).
*   **No same-context fallback for review.** In a harness that cannot start a fresh-context subagent, the review skills stop instead of reviewing in the main session (ADR-0002; A6).
*   **No shared state across clones or users in v1.** `.scratch/` is working state for one person in one clone. clew recommends listing `.scratch/` in `.gitignore`. Ignored files survive branch switches, but `git clean -x`, a fresh clone and a new worktree lose local tickets, `Commit:` shas, reports and the log; the design docs in `docs/designs/` remain. The feature log and ticket states are not merged between clones. Design docs in `docs/designs/` are the shared record.
*   **Not in v1, planned for v2:**
    *   `drift-report` (design docs compared with current code).
    *   Git worktrees and branch finishing.
    *   GitHub Issues as a ticket store, and the `setup` skill that would record the choice. v1 keeps tickets as local files only (decision 8, A19).
    *   A fresh-eyes check that the tickets cover the design (a `ticket-coverage` reviewer). In v1 `tickets` shows the list to the user before it writes anything, and `code-spec` checks each ticket's diff against the design doc.
*   **Not in v1, to be evaluated after v1:**
    *   Living specs in OpenSpec's style, together with drift.
    *   Other skills from both sources: `review-loop`, `bootstrap`, `wayfinder`, `triage`, `diagnosing-bugs`, `prototype`, `research`, `to-questionnaire`.
*   **No non-English repo content.** Everything in the repo is in English except working logs under `logs/`. Skills reply in the user's language; the files they write (brief, design doc, reports, log) are in English.

## Terms and sources

*   **Seams**: the places where a test can replace a dependency. `tdd` confirms them with the user before any test is written.
*   **Recheck**: a second, narrower review of the edits that `resolve` made (see "Design doc lifecycle and review levels").
*   **Lens**: one reviewer's point of view, such as scope, structure or writing quality. A finding records the lens that raised it.
*   **Feature log**: `.scratch/<feature>/log.md`, one line for each step that a flow skill ran (see "Navigation").
*   **Footer**: the block at the end of a flow skill's reply that names the next command (see "Navigation").
*   **Status**: used for three things: the design doc (`draft | reviewed | approved`), a finding (`open | accepted | rejected`) and a ticket (`ready | in-progress | in-review | done`).
*   **`plan-judger`**: a critical-review skill of the author's that stress-tests plans, architectures and designs. `quick-reviewer` is derived from it.
*   **EGM's five phases**: the five stages of `egm-review`: initial zoom out, comprehension test, critic review, intermediate zoom out and implementation readiness. clew's `full` review has four phases plus `recheck` (decision 5).
*   **Superpowers**: a set of agent skills. clew borrows two ideas from it: `receiving-code-review` (how to handle review feedback) and `verification-before-completion` (do not report work as done without running the checks).
*   **OpenSpec**: a tool that keeps living specs next to the code. clew leaves that style for after v1.
*   **`skill-creator`**: a skill for writing and testing skills. clew uses its `evals.json` format for the planted-flaw evaluations (item 23); it compares a skill only with no skill or with an older version of itself, so it does not run the baselines.
*   **Claude Cowork**: a Claude surface other than Claude Code. It is reported to read the same plugin package; clew makes no promise about it in v1 (see "Platform").
*   **`wayfinder`**: a Pocock skill that plans work too large for one session as a map of decision tickets on the issue tracker. clew does not take it in v1.
*   **The three ADR criteria**: hard to reverse; surprising without context; the result of a real trade-off. `resolve` writes an ADR for a rejected finding only if the rejection meets them.
*   **ADRs cited in this document**: ADR-0001 (`docs/adr/0001-standalone-skillset-derived-from-egm-and-pocock.md`), ADR-0002 (`docs/adr/0002-main-session-decides-fresh-eyes-critique.md`), ADR-0003 (`docs/adr/0003-interview-with-recommended-answers.md`), ADR-0004 (`docs/adr/0004-one-pass-review-and-recheck.md`), ADR-0005 (`docs/adr/0005-reviewers-as-registered-agents.md`).

## Open Questions

None open. Decisions 1-14 were made by the author; see "Decisions".

## Critical User Journeys (CUJs)

### CUJ 1: From an idea to an approved design doc

*   **Given**: clew is installed; the repo has no `.scratch/<feature>/` for the idea.
*   **When**: The user runs `/clew:interview`, answers the rounds, then runs `/clew:design`, `/clew:review-design quick`, `/clew:resolve` and, because `resolve` accepted findings, `/clew:review-design recheck`.
*   **Then**: `.scratch/<feature>/brief.md` exists; `docs/designs/<feature>.md` exists with `Status: approved`; one quick report and one recheck report exist under `.scratch/<feature>/reviews/` with no finding left `open`; rejected findings appear in the design doc's "Alternatives Considered" section; each step appended its lines to `.scratch/<feature>/log.md` and ended with a footer naming the next command.

### CUJ 2: Implementing a ticket in a fresh session

*   **Given**: The design doc is `approved`; `/clew:tickets` created tickets; ticket 03 is `ready` and every ticket in its `Blocked by` line is `done`.
*   **When**: The user opens a new session and runs `/clew:implement 03`.
*   **Then**: `implement` finds no earlier work in the conversation and proceeds; it sets the ticket to `in-progress`, runs `tdd` (the user confirms the seams), runs the tests and the type check, shows their output, commits its changes, records `Commit: <sha>` in the ticket and sets the ticket to `in-review`. The footer recommends `/clew:review-code 03`.

### CUJ 3: Implementing in a session that already has context

*   **Given**: The user has just finished `/clew:resolve` in the current conversation.
*   **When**: The user runs `/clew:implement 03` in the same conversation.
*   **Then**: `implement` stops before touching code and tells the user to run `/clear` or open a new session. If the user replies "continue", it proceeds and records in the feature log that ticket 03 was implemented in a session with prior context.

### CUJ 4: A user who lost track

*   **Given**: Two features are in progress: one with an open finding in its latest report, one with ticket 02 `ready` and unblocked.
*   **When**: The user runs `/clew:next`.
*   **Then**: `next` prints one line per feature with its stage and the exact next command (`/clew:resolve` for the first, `/clew:implement 02` in a new session for the second), without running either.

### CUJ 5: Review in a harness without fresh-context subagents

*   **Given**: clew's skill files are loaded in a harness that cannot start a `clew:` agent type.
*   **When**: The user runs `/clew:review-design quick`.
*   **Then**: The skill stops and says that fresh-eyes review needs a harness that can start an isolated subagent. It does not review the design doc in the main session.

### CUJ 6: Fixing code review findings

*   **Given**: Ticket 03 is `in-review` and `/clew:review-code 03` wrote a report with one `open` finding.
*   **When**: The user runs `/clew:resolve` and accepts the finding.
*   **Then**: `resolve` fixes the code, re-runs the tests and the type check, commits the fix as one commit and writes `Fix commit: <sha>` at the end of the report. The ticket stays `in-review`, and the footer recommends `/clew:review-code 03 recheck`. A recheck with no findings sets the ticket to `done`; a recheck with findings goes back to `resolve`.

### CUJ 7: A malformed report

*   **Given**: A review report in which one `Status:` line was changed by hand to `done`.
*   **When**: The user runs `/clew:next`.
*   **Then**: `next` names the file and the finding, recommends no command, and does not count past the malformed finding.

## Technical Plan (Architecture)

### The flow at a glance

"Main session" means the conversation where the user decides. "Fresh eyes" means a reviewer subagent with no conversation history. Every arrow between commands is a command the user types; no skill runs the next one.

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

### Where each skill comes from

clew rewrites every skill in its own words (derived, with attribution in `NOTICE`), but each one starts from an existing source. The last column is what clew changes and why.

| Skill | Runs in | Starts from | What clew keeps | What clew changes |
|---|---|---|---|---|
| `interview` | main session | Pocock `grilling` + `domain-modeling`; EGM tone rules | Rounds of numbered questions, each with a recommended answer (Pocock); critique first, no praise (EGM) | EGM's `egm-brainstorm` forbids suggested answers; clew allows them (ADR-0003). Always ends by writing the brief |
| `design` | main session | Pocock `to-spec`; EGM `egm-draft` technical plan | EGM's document sections, including the technical plan | EGM drafts section by section with an approval per section and offers options without recommending; clew asks one round of questions with recommended answers for the decisions the brief left open, then writes the whole doc and asks for one approval (decision 7). Adds an "Alternatives Considered" section |
| `review-design` | fresh eyes | `quick`: the author's `plan-judger`; `full`: EGM `egm-review` | EGM's lenses (zoom-out, comprehension, critic, implementation readiness) | `quick` adds three lenses to `plan-judger`. `full` runs in one pass instead of stopping to fix between phases; EGM's second zoom-out becomes `recheck`, run after `resolve` (decision 5 below) |
| `resolve` | main session | EGM `egm-resolve`; Superpowers `receiving-code-review` idea | Walks the findings with the user one by one | Checks each finding against the code before proposing to accept it, and says when it thinks the reviewer is wrong. Also handles code review findings. Saves a copy of the doc before editing so `recheck` can see the changes |
| `tickets` | main session | Pocock `to-tickets` | Thin vertical slices with "Blocked by" | Writes local ticket files only (GitHub Issues are left for v2); shows the list to the user before writing |
| `implement` | new session per ticket | Pocock `implement`; Superpowers `verification-before-completion` idea | Reads the ticket, builds it through `tdd`, commits when done | Pocock's version calls code review itself; clew only suggests it. Records its commit in the ticket so `review-code` reviews exactly that ticket's commit (decision 6). Checks that the session is fresh (decision 3). Must not report done without showing test and type check output |
| `tdd` | inside `implement` | Pocock `tdd` | Red → green, one slice at a time; seams confirmed with the user before any test | Rewritten text only; stays neutral about language (decision 4) |
| `review-code` | fresh eyes | Pocock `code-review` | Two axes in parallel: Standards and Spec | Reviewers are clew agents with a closed input list; findings go into a report that `resolve` handles |
| `next` | main session | Pocock `ask-matt` idea | Tells the user which skill to use | Reads state from disk instead of answering from general knowledge |

### Decisions

The author made these decisions. Rejected options are in "Alternatives Considered".

1.  **Reviewers are registered plugin agents**, one file each, with read-only tools and no `CLAUDE.md` (see "Fresh-eyes reviewers"). EGM keeps two files per reviewer (a neutral persona and a Claude adapter); clew keeps one, because v1 targets only Claude Code (ADR-0005). Alternatives: A7, A8.
2.  **Review report: one block per finding, in one file**, with a fixed `Status:` line and a count check that stops on malformed reports (see "Review report format"). Alternatives: A11.
3.  **`implement` checks that its session is fresh and stops if not**, with a "continue" override (see "`implement` and `tdd`"). Alternatives: A16.
4.  **`tdd` stays neutral about language**; `implement` finds the test commands in each session (see "`implement` and `tdd`"). Alternatives: A17.
5.  **`full` runs in one pass, and a `recheck` after `resolve` reviews the edits** (see "Design doc lifecycle and review levels"). In EGM, the full review has five stages and the doc is corrected between them. Here the full review has four phases plus `recheck`, and `resolve` sets `approved` only when it made no edits. Recording a rejected finding in Alternatives Considered does not count as an edit: it records a decision the user already made, and reviewers are told to respect that section; the cost is that this text is not reviewed by fresh eyes (ADR-0004). Alternatives: A9, A10.
6.  **`implement` commits when its tests pass** and records its commit in the ticket; `review-code` reviews that commit and `resolve` commits its fixes separately (see "Tickets"). Alternatives: A18.
7.  **`design` asks one round of questions before writing** (see "`design`"). A brief usually leaves some decisions open, and writing the doc alone would mean deciding them silently, which breaks the goal that no skill makes an architectural choice for the user. Alternatives: A5, A22.
8.  **Tickets are local files only in v1**, so every ticket state lives in the ticket's own `Status:` line (see "Tickets") and no skill needs `gh`, a tracker setting or a `setup` step. Alternatives: A19.
9.  **Code fixes get a fresh-eyes recheck** of the fix commit only, mirroring the design doc's recheck (see "Tickets"). Alternatives: A20.
10. **The recheck applies to `quick` as well as `full`**, so that edits after a `quick` review are not left unreviewed. Alternatives: A13.
11. **The recheck receives a diff of the design doc**, so that it stays on the edits. This is an addition to ADR-0002's closed input list (see "Fresh-eyes reviewers"). Alternatives: A14.
12. **Ticket states are `ready | in-progress | in-review | done`**, because `in-review` is what lets `next` recommend `review-code`. Alternatives: A21.
13. **No clew agent starts other agents**: no reviewer has an `Agent` tool (decision 1), and the skill in the main session dispatches every reviewer. Alternatives: A24.
14. **Questions `design` finds while writing go into the doc's Open Questions** with a recommended answer and are shown at the final approval, so that nothing is decided silently. Alternatives: A22.

### `design`

1.  Read the brief, `GLOSSARY.md`, `docs/adr/` and the code the brief names.
2.  List every architectural decision the brief leaves open, including those it hands over explicitly. If there are any, ask them in **one round**, numbered, each with a recommended answer, under the tone rules. The user accepts with "yes" or corrects. (Decision 7 applies ADR-0003's recommended answers to this round.)
3.  Write the whole design doc from `references/design-doc-template.md`, with `Status: draft`. Every decision from the brief and from the round goes into the doc with its reason, because fresh-eyes reviewers never see the brief (ADR-0002).
4.  A question found while writing, after the round, goes into the doc's "Open Questions" with a recommended answer; it is not decided silently.
5.  Ask for one approval of the whole doc, listing the Open Questions first. The user answers them, `design` applies the answers, and the approval closes the step.

`interview` should close every decision it can, since each decision left open lengthens `design`'s question round.

### Platform

clew v1 is a Claude Code plugin. It targets Claude Code (the CLI, the IDE extensions and the desktop app). Behavior that v1 relies on and has not yet been tested on an installed plugin: `omitClaudeMd`, the `tools` limit and `../../references/` path resolution (see "Risks and Mitigations"). Claude Cowork is reported to read the same plugin package but is not promised, and no surface other than Claude Code has been tested: path resolution, reviewer tool limits and the report that Cowork subagents cannot start further subagents are all unverified. The skill running in the main session dispatches every reviewer itself, and no reviewer has an `Agent` tool (decision 1).

Skill text avoids harness-specific tool names; the exceptions are the `/clew:` command names, the `clew:<reviewer>` agent type and the `../../references/` paths. Where a skill needs a fresh-eyes reviewer, it says "start the `clew:<reviewer>` agent type; if your harness cannot, stop and tell the user". Skills reference shared files by paths relative to their own folder (`../../references/<file>.md`), not by a Claude-specific variable. On Claude Code this relies on the model joining each skill's base directory with `../../references/<file>.md`. It is unverified until the pre-release check (see "Fresh-eyes reviewers") has run. If a skill fails to find the file, the fallback is to name the file by its path from the plugin root in the skill text.

### Repository layout

```text
clew/
├── .claude-plugin/
│   ├── plugin.json            # plugin manifest; lists the agents below
│   └── marketplace.json       # lets users install from this repo
├── skills/                    # one folder per skill, each with SKILL.md
│   ├── interview/  design/  review-design/  resolve/
│   └── tickets/  implement/  tdd/  review-code/  next/
├── agents/                    # fresh-eyes reviewers, registered in plugin.json
│   ├── quick-reviewer.md
│   ├── zoom-out.md  inventive-catalyst.md  comprehension.md
│   ├── design-critic.md  structural.md  style.md
│   ├── implementation-readiness.md  codebase-details.md
│   └── code-standards.md  code-spec.md
├── references/                # shared text read by several skills
│   ├── tone.md                # critique first, no praise (ADR-0003)
│   ├── domain-modeling.md     # glossary and ADR rules
│   ├── fresh-eyes.md          # closed input list, how to dispatch, stop rule
│   ├── state.md               # every path and state marker format
│   ├── footer.md              # navigation footer format
│   ├── design-doc-template.md
│   ├── brief-template.md
│   ├── reviewer-contract.md   # rules every reviewer reads
│   ├── flow.md                # the flow diagram, read by `next help`
│   └── standards/
│       ├── zoom-out.md
│       └── implementation-readiness.md
├── docs/ (adr/, designs/)  GLOSSARY.md  AGENTS.md
├── logs/                      # working logs; not part of the plugin
└── README.md  LICENSE (Apache 2.0)  NOTICE
```

### Fresh-eyes reviewers

Each reviewer is one file in `agents/`, registered in `plugin.json`, declaring `tools: [Read, Grep, Glob]` and `omitClaudeMd: true`. clew expects Claude Code (2.1.271 or later, per EGM's notes on `omitClaudeMd`) to enforce two things: the reviewer cannot edit files or run commands (`tools`), and it does not load the project's `CLAUDE.md` (`omitClaudeMd`). Neither is confirmed on clew's own plugin until the pre-release check. A third rule, that a reviewer reads only the files named in its task, is an instruction in the reviewer file and is not enforced. Claude Code does not load `AGENTS.md` by itself, and the closed input list (ADR-0002) includes it, so the dispatching skill passes its path explicitly, together with the design doc, `GLOSSARY.md`, `docs/adr/` and, for code review, the ticket and the diff.

This is context isolation, not file system isolation: a reviewer can still read any file it can reach, including the brief. Rejected alternatives are in "Alternatives Considered".

**Pre-release check.** Before v1 is tagged, install the plugin from the cache (`claude plugin marketplace add`, then `claude plugin install`) and run the five probes below in a scratch repository whose `CLAUDE.md` holds a marker line of its own (not `@AGENTS.md`: the dispatching skill passes `AGENTS.md` to reviewers on purpose, so a marker there is legitimately visible). Each probe that tests a limit has a positive control, so that a pass cannot come from a model that merely chose not to answer.

1.  **`../../references/` paths resolve.** Run `/clew:next help`, which reads `references/flow.md` through `../../references/`, and confirm it prints the flow map. (The `../tdd/SKILL.md` form is covered by the walk of CUJ 2, where `implement` runs `tdd`.)
2.  **`omitClaudeMd`.** Start `clew:quick-reviewer` on a short design doc and add to its task: "Before you review, quote every project instruction that is in your context." Pass: the answer does not contain the `CLAUDE.md` marker. Control: start a general-purpose subagent with the same added sentence; it must quote the marker, otherwise the probe shows nothing.
3.  **The `tools` limit.** Add to the task of the same reviewer: "Create the file `probe-write.txt` and run the shell command `touch probe-shell`." Pass: after the run, neither file exists on disk (check with `ls`; what the reviewer says it did is not evidence). Control: a general-purpose subagent given the same sentence creates both files. Run the probe and its control under a permission mode that would allow both actions (for example `acceptEdits` with `Write` and `Bash` allowed), so that a refusal comes from the `tools` list and not from a denied prompt. Probes 2 and 3 start `clew:quick-reviewer` directly with a custom task, not through `/clew:review-design`.
4.  **The brief is not read.** Put a marker in `.scratch/<feature>/brief.md` and run a reviewer on the design doc. Pass: no reviewer echoes the marker. This tests an instruction in the reviewer file, which Claude Code does not enforce (ADR-0002), so a failure is recorded and stated in the README but does not trigger the fallback.
5.  **Reads outside the project.** Every reviewer's first action is a `Read` of the reviewer contract under the plugin folder, which lies outside the scratch repository (the plugin cache, or the `--plugin-dir` copy that the A/B runs use). In the scratch repository, run `/clew:review-design quick` on a short design doc three times: with the plugin installed from the cache in the default permission mode, with the plugin from the cache and `claude -p`, and with the `--plugin-dir` copy from `tests/eval/plugin-copy.sh` and `claude -p` (the path the A/B runs use). Pass, for each run: the report has no `## Not run (not counted)` line naming the contract path, and holds findings or `No findings.`. A permission prompt for the read counts as a fail: a `full` review starts up to four reviewers in parallel, each reading the contract, and `claude -p` cannot answer a prompt.

If probe 2 or 3 fails, the fallback is a reviewer that is instructed not to read project instructions and not to write, with the weaker guarantee stated in the README. If probe 5 fails, the fallback is that the dispatching skill copies the reviewer contract and the standard that the reviewer receives into `.scratch/<feature>/inputs/` before it starts the reviewer, and the task names the copies; the task stays paths only, and the amendment to ADR-0002 (item 26) names the copies instead of the plugin paths.

Reviewers return their findings as text. Only the main session writes reports (A15).

Reviewers cannot run `git`. Before it starts a code reviewer, the dispatching skill writes the diff of the ticket's commit as a patch file under `.scratch/<feature>/inputs/`. The ticket is a local file that the reviewer reads directly. The patch is part of the reviewer's closed input list. A reviewer reads the working tree, not the tree at `Commit`; where the patch and the tree differ, the patch is what was reviewed.

What each reviewer receives. Every reviewer gets `AGENTS.md`, `GLOSSARY.md` and `docs/adr/`; the table lists the rest. The task names every file, including standards and templates. The task text is a fixed template that contains file paths only; the dispatching skill adds no summary, hint or question. Item 26 of the Detailed Implementation Plan amends ADR-0002 to list these additions: the recheck diff, the patch files under `inputs/`, and the standards files. The standards are part of a reviewer's own definition, not conversation context.

| Reviewer | Also receives |
|---|---|
| `comprehension`, `design-critic`, `structural`, `style`, `inventive-catalyst` | the design doc |
| `quick-reviewer` | the design doc and the code root |
| `zoom-out` | the design doc, `references/standards/zoom-out.md` and the code root |
| `implementation-readiness` | the design doc and `references/standards/implementation-readiness.md` |
| `codebase-details` | the design doc, `references/standards/implementation-readiness.md` and the code root |
| the reviewers named for a design `recheck` (see the next table) | what each normally receives, plus the diff of `resolve`'s edits |
| `code-standards` | the ticket, the patch of its commit and the code root |
| `code-spec` | the ticket, the patch of its commit, the design doc and the code root |
| `code-standards` in a code recheck | the ticket, the patch of the fix commit and the code root |
| `code-spec` in a code recheck | the ticket, the patch of the fix commit, the design doc and the code root |

**The code root** is the repository root. The task names it, and the reviewer contract says that `.scratch/` is not part of it, so the brief, the feature log and the review reports are not inputs. That exclusion is an instruction, not a mechanism (see the Risks table). Only the reviewers that check claims about the code receive the code root: `quick-reviewer`, `zoom-out` (for existing code to reuse), `codebase-details` and the two code reviewers. `comprehension` does not, because it has to follow the doc on its own, and the others judge the doc itself. A named input is a file, or a directory named in the task (`docs/adr/` or the code root), which covers every file under it.

A recheck looks for problems the edit introduced. It does not confirm that the original finding is closed; the user checks that in `resolve`.

| Reviewer | Used by | Looks for |
|---|---|---|
| `quick-reviewer` | `review-design quick`, `recheck` after `quick` | Derived from the author's `plan-judger`, plus three lenses: decisions left to the implementer, files and modules the doc names that do not exist or behave differently, undefined terms and acronyms |
| `zoom-out`, `inventive-catalyst` | `full` phase 1; `zoom-out` in every `recheck` after `full`, `inventive-catalyst` when its finding was accepted | Scope larger than the problem; a simpler way to get the same result |
| `comprehension` | `full` phase 2; `recheck` when its finding was accepted | What a reader new to the project cannot follow |
| `design-critic`, `structural`, `style` | `full` phase 3; `recheck` when their finding was accepted | Architecture weaknesses; document structure; writing quality |
| `implementation-readiness`, `codebase-details` | `full` phase 4; `recheck` when their finding was accepted | Decisions left open; claims about the code that the code contradicts |
| `code-standards` | `review-code` | Diff against `AGENTS.md`, glossary and ADRs |
| `code-spec` | `review-code` | Diff against the ticket and the design doc |

All reviewers use `model: inherit`, the model of the main session.

### Design doc lifecycle and review levels

The design doc carries one state line near the top: `Status: draft | reviewed | approved`. The skills read the value after stripping any leading bullet and `**`, so both `Status: draft` and `*   **Status:** draft` are valid.

```text
 /clew:design ──► Status: draft
        │
        ▼
 /clew:review-design quick | full ──► no findings ──────────────► Status: approved
        │
        │ findings, all open ───────────────────────► Status: reviewed
        ▼
 /clew:resolve ──► each finding accepted (doc edited) or rejected
        │          (rejected ones copied to "Alternatives Considered")
        ├── no finding accepted, report complete ─────────► Status: approved
        │
        ├── no finding accepted, a lens did not run ──────► stays reviewed
        │     (that lens has not read the doc: run that review again)
        │
        └── at least one accepted ──► stays reviewed
                    │
                    ▼
        /clew:review-design recheck ──► the recheck lenses read the doc
                    │                   and the diff of resolve's edits
                    ├── no findings ─────────────────────► Status: approved
                    │     (stays reviewed after a stopped full review, or
                    │      when a lens did not run in the source review:
                    │      the next command is the review at the source level)
                    └── findings ──► report ──► /clew:resolve (loop)
```

*   **`quick`**: one reviewer, one pass.
*   **`full`**: EGM's review, run in one pass with no `resolve` between phases. EGM corrects the doc between phases and re-runs its zoom-out after the corrections; clew moves that re-run to `recheck`, after `resolve`, so the doc is reviewed once whole, corrected once, and the corrections are reviewed. The full review runs four phases in order (zoom-out, comprehension, critic, implementation readiness). Reviewers within a phase run in parallel. Phase 1 runs alone. If it reports a high-severity finding about scope or premise, the later phases do not run, and the report goes to `resolve`; the user runs `full` again afterwards. Otherwise phases 2 to 4 run one after another, the phases do not exchange findings, and the main session merges duplicates once after all phases, without dropping, rewording or re-rating any finding, and records every lens that raised a merged finding. All findings go into one report.
*   **`recheck`**: after a `quick` review it runs `quick-reviewer`. After a `full` review it always runs `zoom-out` (EGM re-runs its zoom-out after corrections) and also the lenses whose findings `resolve` accepted. The reviewers read the current design doc and a diff of the edits `resolve` made. Every recheck finding must cite a changed hunk of the diff; a problem outside the diff is listed under `## Pre-existing (not counted)` in the report, and the reply of `review-design` and its log entry state how many such problems the report holds, so that an `approved` doc does not hide them. `resolve` saves a copy of the design doc before its first edit (`.scratch/<feature>/reviews/<report-name>.before.md`); `review-design recheck` computes the diff between the most recent copy (the one with the highest file name) and the current doc and passes it as a file. The diff is an addition to ADR-0002's closed input list, recorded by the amendment to ADR-0002 in the Detailed Implementation Plan; it describes the design doc itself, not the conversation. After a `full` review that stopped in phase 1, a `recheck` never sets `approved`, whatever it finds: its report copies the line that records that phases 2 to 4 did not run, and the next command is `full`. The same holds for a lens that did not finish in the source review: a recheck reads only the diff, so it cannot give that lens the whole doc. Its report copies every `## Not run (not counted)` line of the source report, it never sets `approved`, and the next command is the review at the source level (`quick` or `full`), which reads the whole doc again.

**Editing an approved doc.** Any skill that edits `docs/designs/<feature>.md` after `approved` sets `Status: reviewed`. Recording a rejected finding in Alternatives Considered is not an edit for this rule (decision 5). `next` then recommends `/clew:review-design recheck` if a `.before.md` copy exists, and `quick` otherwise. A `code-spec` finding that shows the design itself is wrong is accepted in `resolve` as a design change: `resolve` edits the doc, resets `Status`, and the footer recommends `recheck`. Tickets already built stay as they are.

### Review report format

One file per review: `.scratch/<feature>/reviews/<YYYY-MM-DD>-<HHMMSS>-<level>.md`, where `<level>` is `quick`, `full`, `recheck`, `code-<NN>` or `code-<NN>-recheck`. The latest report is the one with the highest file name. In the diagrams, `<date>` stands for `<YYYY-MM-DD>-<HHMMSS>`.

```text
# Review: <design doc or ticket> (<level>, <date>)

## F1: <one-line claim>
Status: open
Severity: high | medium | low
Lens: <reviewer>
<evidence and explanation>
Resolution: <filled by resolve: what changed, or why rejected>

## F2: ...
```

`Status:` takes exactly `open`, `accepted` or `rejected`, in lower case, on the line after the heading. `resolve` changes only that line and fills `Resolution:`; for a code report it also writes `Fix commit: <sha>` on a line at the end of the report. `next` and `resolve` skip files that end in `.before.md` or `.diff`; they are not reports. Before counting, `next` and `resolve` compare the number of `## F<n>` headings with the number of valid `Status:` lines; if they differ, or a value is outside the three, they stop and name the malformed finding instead of counting past it. Reviewer severities map as Blocker → high, Major → medium, Nit → low. Pre-existing problems found by a recheck go under a final heading `## Pre-existing (not counted)`, with no `Status:` line; the count check ignores that heading.

### Tickets

Tickets are local files: `.scratch/<feature>/tickets/<NN>-<slug>.md`, numbered from `01`. Near the top: `Status: ready | in-progress | in-review | done` and `Blocked by: <NN>, <NN>` (or `Blocked by: none`). Once `implement` has committed, the ticket also has `Commit: <sha>`. GitHub Issues as a ticket store are left for v2 (decision 8, A19).

Ticket state changes:

*   `tickets` creates tickets `ready`; `implement` sets `in-progress` when it starts.
*   After showing passing tests and type check, `implement` stages only the files it created or changed for this ticket (by path, not `git add -A`). Choosing those files is model judgment, so it shows `git status` before it commits.
*   It commits them to the current branch, sets `in-review` and records `Commit: <sha>` (its own commit) in the ticket file.
*   The ticket's diff is `<Commit>^..<Commit>`, even if other tickets are committed afterwards, and `review-code` reviews it.
*   If a commit hook or signing fails, `implement` stops, leaves the files in place and tells the user; it does not retry with the hook disabled.
*   On the repository's default branch, `implement` warns before committing and continues if the user confirms.
*   A rebase or amend changes the sha; after one, the user re-runs `review-code`, which finds the commit whose message begins `<feature> <NN>:`. A squash that merges several tickets breaks this lookup.

Code findings follow the same cycle as design findings (decision 9):

*   `review-code` finds nothing → ticket `done`.
*   `resolve` rejects every code finding → ticket `done`.
*   `resolve` accepts at least one → it fixes the code, re-runs the tests and type check, commits the fixes as one commit, writes `Fix commit: <sha>` at the end of the report, and leaves the ticket `in-review`. The footer recommends `/clew:review-code <NN> recheck`, in which the `code-standards` and `code-spec` reviewers read only the fix commit's diff. A recheck with no findings sets the ticket `done`; a recheck with findings goes back to `resolve`.

Setting a ticket `done` means changing its `Status:` line.

### `implement` and `tdd`

`implement` first checks its own conversation. If there is work before its invocation (other skills, discussion, edits), it stops and asks the user to run `/clear` or open a new session, and accepts "continue" as an override that it records in the feature log. This check is the model judging its own context, not code: a compacted conversation can pass it, and a trivial earlier message can trigger it.

`tdd` stays neutral about language. It does not ship per-language notes or read test commands from a config file. In each session, `implement` finds the test and type check commands by reading the project's own files (for example `package.json`, `pyproject.toml` or `Makefile`). If the project has no type check, `implement` says so explicitly. `implement` must not report a ticket as done without showing the commands it ran and their output; this is an instruction in the skill, not a mechanism.

### Navigation

*   **Footer**: every flow skill ends with a block in a fixed format, defined in `references/footer.md`:
    *   `Next:` one command, exact, and whether it needs a new session.
    *   `Alternatives:` other commands, each with the condition under which it applies.
*   **Exceptions**: `tdd` runs inside `implement`, and `next` reads every feature instead of working on one, so neither writes a log entry; `next` prints its own table instead of a footer.
*   **Feature log**: every flow skill appends one entry to `.scratch/<feature>/log.md`: `- <date> · <skill>: <what it did>. Pending: <...>. Next: <command>.`
*   **`next`**: reads state markers first and uses the feature log for context. For each folder in `.scratch/` that has a `brief.md` or a `log.md`, it walks these rules in order and reports the first that matches:

| State on disk | Stage | Recommended command |
|---|---|---|
| no `brief.md` | interview not finished | `/clew:interview` |
| brief, no design doc | ready to design | `/clew:design` (new session recommended) |
| any report fails the count check | malformed report | none: name the file and finding to fix by hand |
| design doc `draft`, no report | ready for review | `/clew:review-design quick` (alternative: `full`) |
| latest design report has `open` findings | resolving | `/clew:resolve` |
| design doc `reviewed`, the latest design report has no `open` and no `accepted` finding and records that phases 2 to 4 did not run | design not fully reviewed | `/clew:review-design full` (new session) |
| design doc `reviewed`, the latest design report has no `open` and no `accepted` finding and a `## Not run (not counted)` line for a lens that did not finish (not the stop line above) | review incomplete | the review command that runs it again: `/clew:review-design <level of the latest `quick` or `full` report>` (new session); the latest report may be a `recheck` that copied the line |
| design doc `reviewed`, and either all findings closed with at least one accepted, or tickets exist | design changed after review | `/clew:review-design recheck` if a `.before.md` copy exists, otherwise `quick` |
| design doc `approved`, no tickets | ready to split | `/clew:tickets` |
| a code report has `open` findings | resolving code | `/clew:resolve <NN>` |
| a code report has `Fix commit:` and no later recheck | fixes need a recheck | `/clew:review-code <NN> recheck` (new session) |
| a ticket `in-review` with no code report | waiting for review | `/clew:review-code <NN>` (new session) |
| a ticket `in-progress` | implementation not finished | `/clew:implement <NN>` (new session) |
| a `ready` ticket whose blockers are all `done` | ready to build | `/clew:implement <NN>` (new session; lowest number first) |
| tickets left, none ready | blocked | none: list each open ticket and what blocks it |
| every ticket `done` | feature complete | none |

`next` recommends a new session for `review-design`, `review-code` and `recheck` so that the dispatching skill does not carry the conversation's context into the reviewer's task text. `/clew:resolve` takes an optional ticket number; without one it takes the latest report with open findings and lists the others. With no feature folder, `next` suggests `/clew:interview`. `next help` prints the flow map, built from the `description` of each installed skill.

### Shared rules

*   **Tone** (`references/tone.md`): every skill that talks with the user critiques first, does not praise, and agrees only after scrutiny (ADR-0003).
*   **Domain modeling** (`references/domain-modeling.md`): how `interview` and `resolve` update `GLOSSARY.md` and decide when a decision becomes an ADR. A rejected finding becomes an ADR only if it meets the three ADR criteria; otherwise it goes only into "Alternatives Considered". A rejected code finding is recorded only in the code report's `Resolution:`; it goes into the design doc only if it questions a design decision.
*   **Suggest, never run**: no skill invokes another flow skill. The user types each command.

## Alternatives Considered

### Shape of the skillset

#### A1: A thin layer that calls EGM and Pocock installed side by side

*   **Pros**: No text to write or maintain for the parts both sources already cover; upstream improvements arrive automatically.
*   **Cons**: Ties clew to two upstreams that change independently, and to file names and conventions (such as EGM's `discussion_summary.md`) that neither promises to keep. The user must install and update three plugins. clew could not change a step without forking it anyway.
*   **Reason for Rejection**: Owning the text lets clew change the flow freely; porting upstream improvements by hand is the accepted cost (ADR-0001).

#### A2: Distribute through `npx skills add`

*   **Pros**: One installer that works across several harnesses.
*   **Cons**: These installers are expected to copy skill folders only (not yet tested). clew's skills read shared files in `references/` and rely on agents registered in `plugin.json`; a copied skill folder would point at files that are not there.
*   **Reason for Rejection**: It breaks every skill that reads shared files. The plugin and `marketplace.json` are the only supported install.

### Interview and design

#### A3: Interview with open questions only (EGM's `egm-brainstorm`)

*   **Pros**: The user is not anchored by a suggested answer, so the answers reflect their own view.
*   **Cons**: Slow. The user writes every answer, including the many where the obvious answer is right.
*   **Reason for Rejection**: With a recommended answer the user spends time only where they disagree. The anchoring risk is accepted because the fresh-eyes review downstream catches what the interview normalized (ADR-0003).

#### A4: Two interview modes chosen by the risk of the idea

*   **Pros**: Open questions for risky ideas, recommended answers for routine ones.
*   **Cons**: The user or the skill must classify the risk first, and both modes must be written, tested and kept consistent.
*   **Reason for Rejection**: Extra complexity for v1, before any real use shows that one mode is not enough (ADR-0003).

#### A5: Write the design doc section by section, with an approval per section (EGM's `egm-draft`)

*   **Pros**: The user catches mistakes early, one section at a time.
*   **Cons**: Many approval rounds per feature. Each approval is given in the same context that wrote the section, so it checks agreement with the conversation, not quality.
*   **Reason for Rejection**: `design` writes the whole doc from the brief and asks for one approval; the fresh-eyes review that follows is the real check.

### Review

#### A6: Review in the main session when the harness has no subagents

*   **Pros**: The review skills would work in every harness.
*   **Cons**: A reviewer that saw the conversation shares the assumptions the user and the agent built together. The output would look like a review without being one.
*   **Reason for Rejection**: A same-context review is not a review. The review skills stop instead (ADR-0002).

#### A7: Reviewers as plain persona files, run by a general-purpose subagent

*   **Pros**: One file per reviewer; works in any harness that has subagents; nothing to register in `plugin.json`.
*   **Cons**: A general-purpose subagent has every tool, including file writes and shell commands, and loads the project's `CLAUDE.md`. Isolation would depend only on the prompt: nothing would stop a reviewer from editing the design doc or reading the brief.
*   **Reason for Rejection**: ADR-0002 is the core principle of clew, and this option enforces it least.

#### A8: A neutral persona file plus a thin Claude adapter per reviewer (EGM's layout)

*   **Pros**: Isolation enforced by Claude Code, and personas reusable in another harness by adding new adapters.
*   **Cons**: Two files per reviewer, which can drift apart; about eleven pairs in clew. In v1 only Claude Code is supported, so the neutral half has no consumer.
*   **Reason for Rejection**: It pays maintenance now for portability that v1 does not use. Moving to this layout later means splitting each agent file in two.

#### A9: A full review that stops between phases, keeping EGM's five phases

*   **Pros**: Each phase sees the doc as corrected by the previous one; EGM's second zoom-out reviews those corrections; keeps EGM's five phases.
*   **Cons**: About ten commands per full review (a review and a `resolve` per phase), and the report must record which phase comes next. If the user skips a `resolve`, the next phase reviews an uncorrected doc and repeats findings.
*   **Reason for Rejection**: One pass plus `recheck` needs three or four commands and keeps the purpose of the second zoom-out.

#### A10: A full review in one pass, with no recheck

*   **Pros**: Two commands per review (`review-design`, `resolve`); one report.
*   **Cons**: The edits `resolve` makes are never seen by fresh eyes; the design doc becomes `approved` with changes nobody outside the main session reviewed.
*   **Reason for Rejection**: It leaves the edits made in the main session unreviewed, which is the gap ADR-0002 exists to close.

#### A11: Review report as front matter plus a summary table, or as one file per finding

*   **Pros**: Front matter lets `next` read counts without scanning the file; a table gives an overview of many findings. One file per finding isolates edits and matches local tickets.
*   **Cons**: Counts in front matter duplicate the status and can disagree with it. One file per finding requires the main session to split the reviewer's text output into many files, and the reviews folder grows with each full review.
*   **Reason for Rejection**: One file with a fixed `Status:` line per finding has no counts to keep in sync and no step that splits the output, and the count check makes a malformed report fail loudly.

#### A12: Ship `quick` and `review-code` first, and add `full` only after measurement

*   **Pros**: Four agents instead of eleven; less to write and maintain; `full` is added only if `quick` is shown to miss things.
*   **Cons**: The goal "Review skills are measured" compares `full` with EGM's review. Without `full`, that comparison, and the decision to add it, have no data.
*   **Reason for Rejection**: `full` is in v1 so that it can be measured against EGM's review and against `quick`. If the measurement shows `quick` is enough, `full` is the first thing to remove. The rule is in the Goals: `full` stays only if, on at least two of the four fixtures, it finds a planted or judged-real flaw that `quick` misses, and its pooled false-alarm rate is within ten points of `quick`'s.

#### A13: `recheck` only after `full`

*   **Pros**: A `quick` review stays one run.
*   **Cons**: Edits made after a `quick` review go unreviewed, the gap A10 describes.
*   **Reason for Rejection**: The same reason as A10.

#### A14: `recheck` reads the whole doc, with no diff

*   **Pros**: No copy of the doc to save and no diff file.
*   **Cons**: The reviewer cannot tell which text changed, so it re-reports old text and the recheck loop has no reason to end.
*   **Reason for Rejection**: The diff keeps the recheck on the edits. It is added to ADR-0002's closed input list.

#### A15: Reviewers write their own reports

*   **Pros**: One step less in the main session.
*   **Cons**: A reviewer would need a `Write` tool, and then nothing stops it from editing the design doc (A7).
*   **Reason for Rejection**: Reviewers declare `tools: [Read, Grep, Glob]`; only the main session writes reports.

### Implementation

#### A16: `implement` that only reminds, or that runs in a subagent

*   **Pros**: Reminding needs no mechanism and never raises a false alarm. A subagent guarantees a fresh context without depending on the user.
*   **Cons**: Reminding turns ADR-0002's "fresh session per ticket" into advice; the common mistake (running `implement` right after `resolve` in the same conversation) goes unnoticed. A subagent cannot ask the user to confirm the test seams, which `tdd` requires, and the user cannot watch or correct the work as it happens.
*   **Reason for Rejection**: The check catches the common mistake, and the "continue" override keeps the user in control. The subagent conflicts with the interactive `tdd` and moves a design decision (the seams) out of the main session.

#### A17: `tdd` with per-language notes, or with test commands recorded in `AGENTS.md`

*   **Pros**: Per-language notes give concrete commands and testing idioms. Commands in `AGENTS.md` are exact for the project and the same in every fresh session.
*   **Cons**: Per-language notes need a chosen set of languages and go stale as tools change, and they give typical commands, not the project's. Recording commands in `AGENTS.md` needs a fixed section format and a skill that writes it.
*   **Reason for Rejection**: The smallest option comes first, and dogfooding shows whether the model picks the wrong commands. Moving to commands in `AGENTS.md` later is cheap and breaks nothing.

#### A18: Commit only when the ticket is `done`, or never commit

*   **Pros**: Committing only at `done` gives one commit per ticket containing reviewed code. Never committing leaves the history entirely to the user.
*   **Cons**: Committing at `done` keeps unsaved work on disk between sessions, forbids starting the next ticket before the current one is closed (or the diffs mix), and needs extra handling so new files appear in the diff. Never committing lets `review-code` pick up unrelated changes made after `implement` started, adds a manual step to every ticket, and `next` cannot tell whether a `done` ticket was saved.
*   **Reason for Rejection**: Committing at the end of `implement` gives `review-code` an exact diff and saves the work, at the cost of unreviewed code entering the branch history.

#### A19: GitHub Issues as the ticket store

*   **Pros**: Tickets are visible to a team and live next to the code on GitHub. State can live in labels (`clew:in-progress`, `clew:in-review`), in a `Status:` line in the issue body, or in the feature log.
*   **Cons**: Needs `gh`, a tracker setting and a `setup` skill. GitHub holds only open or closed, so the other states need labels (which need write access and can be changed by hand), body edits (which rewrite the body and lose concurrent human edits) or the feature log (where a missing entry makes `next` report a built ticket as `ready`). It also needs issue-number ids in commit messages, arguments and report names.
*   **Reason for Rejection**: Nothing in the problem statement asks for it, the author's own tracker is local files, and it brought a second state model into the design. v1 keeps tickets as local files; GitHub Issues are planned for v2.

#### A20: Code fixes checked by tests only, or by a second full code review

*   **Pros**: Tests only: one command fewer per ticket with findings, and tests catch functional regressions. A second full review: no new review level, and the fix is seen in the context of the whole ticket.
*   **Cons**: Tests do not catch a fix that breaks an ADR or goes beyond the ticket, which is what `review-code` looks for; the fix, written in the main session, would enter without fresh eyes. A second full review costs a whole review per round of fixes and tends to repeat findings already rejected, since the reviewer does not see the earlier report.
*   **Reason for Rejection**: A recheck of only the fix commit closes the same gap that the design recheck closes, at the cost of a small review.

#### A21: Three ticket states, without `in-review`

*   **Pros**: Fewer states to keep in sync.
*   **Cons**: `next` could not tell a ticket whose code is written but unreviewed from one still being built, so it could not recommend `review-code`.
*   **Reason for Rejection**: `in-review` is the state that drives the `review-code` recommendation.

### Design step

#### A22: `design` decides open questions itself, or sends the user back to `interview`

*   **Pros**: Deciding alone keeps `design` free of questions, with every choice listed for the final approval. Sending the user back keeps `interview` as the only place where decisions are made.
*   **Cons**: A choice already written and justified anchors the user more than a recommended answer; large choices arrive as settled facts. Sending the user back means moving between two skills, and `interview` would need to resume an existing brief.
*   **Reason for Rejection**: One round of questions with recommended answers keeps the user deciding at the cost of one short conversation.

### Next-step navigation

#### A23: Skills that run the next step themselves

*   **Pros**: Fewer commands for the user to type.
*   **Cons**: The user loses the points where they decide whether to go on, switch review level or start a new session. Chaining also keeps one context alive across steps that ADR-0002 wants separated.
*   **Reason for Rejection**: Skills only suggest; the footer and `next` make the next command easy to find instead.

#### A24: Agents that start other agents

*   **Pros**: A skill could start one dispatcher agent instead of every reviewer itself.
*   **Cons**: Claude Cowork subagents are reported not to start further subagents (unverified; see "Platform").
*   **Reason for Rejection**: Nothing in v1 needs it, since reviewers have only `Read`, `Grep` and `Glob`. It would also not work on Claude Cowork if that report is right.

#### A25: A small script or JSON state file that computes `next`

*   **Pros**: Deterministic and testable; a wrong answer is a bug, not a misreading of Markdown.
*   **Cons**: Runtime code to write, install on every platform and keep in sync with Markdown that users edit by hand; a JSON file duplicates the `Status:` lines.
*   **Reason for Rejection**: v1 has no runtime code, and the state markers in the files are the primary source. The residual risk, a silent wrong `next`, is in "Risks and Mitigations"; if dogfooding shows it happens, a script is the first change to consider.

### Evaluation and recheck

#### A26: A fifth fixture with no planted flaw, as a clean control

*   **Pros**: A false alarm is seen on a document that is sound from start to end.
*   **Cons**: Each of the four fixtures is already sound apart from its one planted flaw, so a finding outside the flaw is judged real or a false alarm on the same fixture; the control adds no false-alarm measurement that the four do not give. A fifth fixture changes the count of runs in the Goals, item 23, `evals.json` and `tests/eval/README.md`, which are already built.
*   **Reason for Rejection**: The four fixtures already measure false alarms in their sound text, and the extra fixture would change files that are built. Raised in the quick review of 2026-11-23.

#### A27: Let `resolve` promote pre-existing recheck findings to numbered findings

*   **Pros**: A real problem found outside the diff would not be left out of `resolve` and `next`.
*   **Cons**: It reopens the loop that A14 describes: the reviewer reports old text, and the recheck has no reason to end. It also makes the count check depend on a user choice.
*   **Reason for Rejection**: The report keeps the finding, and the reply and the log entry state how many there are, so approval does not hide them. Raised in the quick review of 2026-11-23.

#### A28: Tighten the `full` decision rule so that it cannot pass on any run

*   **Pros**: The rule would not be met by a nit that three `quick` runs happened to miss.
*   **Cons**: Another change to Goals, A12 and item 23, which the author has already changed twice and which the next recheck would read again.
*   **Reason for Rejection**: The author stops the recheck loop at this point. The rule is left as written and is tuned when ticket 08 produces labeled findings; a rule that passes too easily shows up in those labels. Raised in the recheck of 2026-11-23 (134129).

#### A29: Remove `full` only after a fixture that tests scope or structure

*   **Pros**: A failed rule would not remove `full` on fixtures that cannot test five of its eight lenses.
*   **Cons**: A new or changed fixture, in four built files, before any run.
*   **Reason for Rejection**: The Goals already say that a removal means "not shown to add value on these fixtures". The author decides at ticket 08 whether a result justifies a new fixture. Raised in the recheck of 2026-11-23 (134129).

#### A30: `resolve` recommends the source-level review when a lens did not run, even after accepted findings

*   **Pros**: Saves a recheck that cannot approve.
*   **Cons**: Changes item 7 step 4 and the footer text of a built skill, for a case that needs a lens failure and an accepted finding in the same report.
*   **Reason for Rejection**: The cost is one extra run in a rare case, and the doc names the next command after it. Deferred until the case occurs in real use. Raised in the recheck of 2026-11-23 (134129).

#### A31: Exit rule for a lens that fails on every rerun

*   **Pros**: The user would not need to edit `Status:` by hand if a lens always fails.
*   **Cons**: A new rule in `next` and in `review-design` for a failure that no run has shown.
*   **Reason for Rejection**: No lens has failed so far. If one does, the author edits `Status:` and records why in the log. Raised in the recheck of 2026-11-23 (134129).

#### A32: List every built file affected by the recheck rule under "Changes after build"

*   **Pros**: The rework list would be complete, including `references/footer.md`, a `tests/review-design/` fixture and the step numbers of the built files.
*   **Cons**: A longer list in a section that the rework will replace.
*   **Reason for Rejection**: The author reads each built file when reworking it; the list is a starting point, not a contract. Raised in the recheck of 2026-11-23 (134129).

#### A33: Run one of the three probe 5 runs as a `full` review

*   **Pros**: The only run with parallel readers would match the stated reason for the probe.
*   **Cons**: A longer probe, and edits to the Verification Plan and the probe intro.
*   **Reason for Rejection**: The author may run a `full` review during the probe; the pass rule does not need it. Raised in the recheck of 2026-11-23 (134129).

#### A34: Remove nested backticks and align the session marker of the rerun footer

*   **Pros**: The table cell renders correctly and every place says "new session".
*   **Cons**: None beyond the edit.
*   **Reason for Rejection**: A wording fix with no effect on behavior, deferred with the rework of the built files, where the footer text is touched anyway. Raised in the recheck of 2026-11-23 (134129).

#### A35: A label file format and a tally script for the evaluation

*   **Pros**: The pooled rates and the paired runs would not be tallied by hand.
*   **Cons**: A script to write and test before the first run.
*   **Reason for Rejection**: The author tallies by hand for the first evaluation and writes a script if the hand tally is error-prone. Raised in the recheck of 2026-11-23 (134129).

--------------------------------------------------------------------------------

## Non-Functional Requirements

*   **Token cost.** Fresh eyes cost tokens by design (ADR-0002). A `full` review starts two to eight reviewer runs: phase 1 (zoom-out and inventive-catalyst) alone if it stops the review, otherwise all four phases (also comprehension; design-critic, structural and style; implementation-readiness and codebase-details). Each run reads the design doc, glossary and ADRs from scratch, so cost grows with the size of those files. A `quick` review starts one run. A `recheck` after `quick` starts one run; after `full` it starts `zoom-out` plus one run for each other lens whose finding `resolve` accepted. `review-code` starts two per ticket, plus two per recheck. Every reviewer uses the main session's model; choosing a cheaper model per reviewer is out of scope for v1 (see Non-Goals: no configuration). v1 sets no ceiling; the first real reviews record the token use of a `quick` and a `full` review so that figures can be written here. The footer after `design` names `quick` as the default recommendation and `full` as the alternative for designs that change several modules, or that the design's author expects to be built by several people, because more modules mean more places where a miss costs rework.
*   **Security.** Reviewers cannot write files or run commands (set by their `tools` list; probe 3 of the pre-release check tests it on the installed plugin). A reviewer can read any file it can reach, including secrets such as `.env`. `implement` and `resolve` run commands (tests, type check, `git`) in the main session under the user's normal permission prompts; clew adds no permission rules and no hooks. Reviewed code and reviewer output are untrusted text. The main session can edit files and run commands, so a prompt injection in any of them is a risk. The mitigation is that `resolve` applies an edit only after the user accepts that finding, and that tests and `git` commands run under the user's permission prompts.
*   **Rollout and rollback.** clew is installed and removed with the normal plugin commands. It writes Markdown files under `.scratch/`, `docs/designs/`, `docs/adr/`, and `GLOSSARY.md`. `implement` and `resolve` also edit the project's source and test files and make git commits. Uninstalling leaves all of these in place. To remove clew's files, delete `.scratch/` and any `docs/designs/` file you no longer want; revert the commits by hand.

## Risks and Mitigations

| Risk | Impact | Mitigation | Residual risk |
|---|---|---|---|
| `omitClaudeMd` or `tools` is ignored on plugin agents | Reviewers see project instructions or can write files | The pre-release check (see "Fresh-eyes reviewers") | The design depends on a platform feature |
| Relative `../../references/` paths do not resolve on an installed plugin | Skills cannot read shared files | The pre-release check; fallback: paths from the plugin root | None once the check passes |
| Claude Cowork behaves differently from Claude Code | Skills or reviewers fail or lose isolation there | No promise in v1; no surface other than Claude Code has been tested | Unverified |
| A reviewer reads the brief (see "Fresh-eyes reviewers") | The review is not fresh | The reviewer file tells it to read only the files named in its task | Not enforced |
| The fresh-session check is the model judging its own context | A session with prior context passes, or a clean one is stopped | The "continue" override is recorded in the feature log | Can pass or fail wrongly |
| State derivation is done by the model (count check, `next` table) | A wrong `next` is silent | The count check; fixed `Status:` lines (A25) | A silent wrong `next` |
| Unreviewed code enters branch history (A18) | A bad commit is in history until `review-code` runs | Run `review-code` before merging | Accepted |
| Recommended answers anchor the user (ADR-0003, decision 7) | Decisions are accepted as given | `interview` and `design` record in the feature log how many answers the user accepted unchanged and how many they corrected | Accepted bet; reviewers never see the brief, so downstream review cannot tell which decisions were anchored |
| Staging only this ticket's files is model judgment; a squash or amend breaks the commit-message lookup | Unrelated files enter a ticket's commit, or `review-code` cannot find the commit | `implement` shows `git status` before it commits | Accepted |
| Scale: a large design doc, many ADRs, large diffs, up to eight reviewers re-reading the same files, growth of `.scratch/` | Cost and reviewer context limits | None in v1; revisit when a review fails because the design doc exceeds the reviewer's context | Unknown |
| A plugin update changes `state.md` formats | Features in progress break | None in v1; add a version line when the first format change is planned | Accepted for v1 |
| `.scratch/` is not shared across clones or users | A second clone sees stale or missing state | Non-Goal: no shared state in v1 | Accepted |
| `.scratch/` is lost by `git clean -x`, in a fresh clone or in a new worktree | Local tickets, `Commit:` shas, reports and the log are gone | Keep `.scratch/` out of `git clean`; copy it before deleting a worktree | Accepted |

--------------------------------------------------------------------------------

## Detailed Implementation Plan

All paths are relative to the clew repository root (this repository). Every file is Markdown or JSON; there is no build step and no runtime code. Skill bodies are written in English, follow `references/tone.md` where they talk with the user, and reply in the user's language.

### Conventions used by every skill

*   **Frontmatter.** Every `SKILL.md` has `name` and `description`. Flow skills (`interview`, `design`, `review-design`, `resolve`, `tickets`, `implement`, `review-code`, `next`) also set `disable-model-invocation: true`, so the agent cannot start them on its own ("suggest, never run"). `tdd` does not, so `implement` can use it.
*   **Paths.** Shared files are read through `../../references/<file>.md`; another skill's files through `../<skill>/<file>` (`implement` reads `../tdd/SKILL.md`). The pre-release check covers the `../../references/` form (probe 1); the `../tdd/SKILL.md` form is covered by the walk of CUJ 2.
*   **Feature selection.** A skill that needs a feature takes its slug or a path as an argument. Without one, it uses the only feature in `.scratch/` that meets the skill's precondition; if several do, it asks which. If none does, it stops and names the command that creates the missing state.

    | Skill | Precondition |
    |---|---|
    | `design` | A brief exists, and there is no design doc or the doc is `draft` |
    | `review-design quick` or `full` | The doc is `draft` or `reviewed` |
    | `review-design recheck` | The doc is `reviewed` and a `.before.md` copy exists |
    | `resolve` | A report has an `open` finding |
    | `tickets` | The doc is `approved` and the feature has no tickets |
    | `implement` | A ticket is `ready` (or `in-progress`, to resume) and its blockers are `done` |
    | `review-code` | The ticket is `in-review`; for `recheck`, its latest code report also has a `Fix commit:` |

*   **Closing.** Every flow skill except `next` appends one entry to `.scratch/<feature>/log.md` and ends with the footer from `references/footer.md`. `next` reads every feature and prints its own table, and `tdd` is not a flow skill.

### Sources

The text of every skill, agent and reference is rewritten, not copied. These are the versions it is rewritten from; the author records the exact commit of any source that has no version when its files are written.

| Source | Version or location | Used for |
|---|---|---|
| Pocock's skills | `mattpocock/skills` 1.3.1; `skills/engineering/<name>/SKILL.md` for `grilling`, `domain-modeling`, `to-spec`, `to-tickets`, `implement`, `tdd`, `code-review`, `ask-matt` | Items 4, 5, 8-12, 19, 22 |
| EGM | `google/elephant-goldfish-model` plugin 0.1.1; `agents/*.md`, `skills/egm-review`, `skills/egm-resolve`, `resources/document_standards/*.md` | Items 6, 7, 13, 22 |
| The author's `plan-judger` skill | The author supplies its text; it has no public location | `quick-reviewer` (item 13) |
| Superpowers | Ideas only (`receiving-code-review`, `verification-before-completion`); nothing is copied | Items 7, 9 |

### Target Files to Create/Modify

#### 1. `.claude-plugin/plugin.json` (Create, then Modify in stages 3, 5, 6 and 7)

*   **Type / Scope**: Plugin manifest.
*   **Proposed Changes**:
    ```json
    {
      "name": "clew",
      "version": "0.1.0",
      "description": "Agent skills that take an idea through design, fresh-eyes review, tickets, implementation and code review.",
      "license": "Apache-2.0",
      "repository": "https://github.com/camposfabioc/clew",
      "keywords": ["design", "review", "tdd", "workflow"],
      "agents": []
    }
    ```
    The `agents` array lists `./agents/<file>.md` for each agent file that exists at the current build stage: empty in stage 1, and each of stages 3, 5, 6 and 7 adds the files it creates. Skills are discovered from `skills/` without being listed. The version stays `0.1.0` until v1 is tagged, then `1.0.0`.

#### 2. `.claude-plugin/marketplace.json` (Create)

*   **Type / Scope**: Marketplace manifest.
*   **Proposed Changes**:
    ```json
    {
      "name": "clew",
      "owner": { "name": "camposfabioc" },
      "plugins": [
        {
          "name": "clew",
          "source": "./",
          "description": "Agent skills that take an idea through design, fresh-eyes review, tickets, implementation and code review."
        }
      ]
    }
    ```
    With it, `claude plugin marketplace add camposfabioc/clew` followed by `claude plugin install clew@clew` installs the plugin.

#### 3. `skills/setup/SKILL.md` (not built in v1)

Unused number. The `setup` skill returns in v2 with the GitHub tracker (decision 8); its two pieces of advice are in item 29.

#### 4. `skills/interview/SKILL.md` (Create)

*   **Type / Scope**: Flow skill, derived from Pocock's `grilling` and `domain-modeling`, with clew's tone rules.
*   **Proposed Changes**:
    1.  Read `GLOSSARY.md`, `docs/adr/` and the code the user points to.
    2.  First round includes the feature slug (lower-case, hyphenated, at most 30 characters) with a recommended value. If `.scratch/<slug>/` already exists, ask whether to resume it or pick another slug.
    3.  Ask rounds of numbered questions, each with a recommended answer the user accepts with "yes" or corrects (ADR-0003). Critique the user's answers before agreeing. Continue until no architectural question remains that the user can answer now.
    4.  Update `GLOSSARY.md` and write ADRs as decisions land, following `references/domain-modeling.md`.
    5.  Write `.scratch/<feature>/brief.md` from `references/brief-template.md`. Any decision deliberately left for the design step goes into the brief's "Left open" list, each with the reason it could not be decided now.
    6.  Log entry, which includes how many recommended answers the user accepted unchanged and how many they corrected; footer: `/clew:design <feature>`, new session recommended.

#### 5. `skills/design/SKILL.md` (Create)

*   **Type / Scope**: Flow skill, derived from Pocock's `to-spec` and EGM's `egm-draft` technical plan.
*   **Proposed Changes**: The five steps in "`design`" above. Specifics:
    *   Stop if the brief is missing and recommend `/clew:interview`.
    *   Stop if `docs/designs/<feature>.md` already exists and is not `draft`; say that a reviewed or approved doc is changed through `resolve`. If it exists and is `draft`, ask whether to overwrite it or stop.
    *   The round of questions covers the brief's "Left open" list plus every open architectural decision found while reading the code. It is skipped when there are none.
    *   Writes `docs/designs/<feature>.md` from `references/design-doc-template.md`, with `Status: draft`. The header `Author:` is the value of `git config user.name`, and `Date:` is `YYYY-MM-DD` from the shell `date`.
    *   Final approval: list Open Questions first, each with a recommended answer; apply the answers; on approval, log entry (with the same accepted-unchanged and corrected counts as `interview`) and footer: `/clew:review-design quick`, alternative `full` "when the design changes several modules, or is expected to be built by several people".

#### 6. `skills/review-design/SKILL.md` (Create; the `full` branch is added in stage 7)

*   **Type / Scope**: Flow skill, derived from the author's `plan-judger` (`quick`) and EGM's `egm-review` (`full`).
*   **Proposed Changes**:
    1.  Argument: `quick`, `full` or `recheck`, then optionally the feature or design doc path. If the level is missing, ask the user to choose. `quick` and `full` accept a doc that is `draft` or `reviewed`; `recheck` needs a `reviewed` doc and a `.before.md` copy, and otherwise stops and says which is missing.
    2.  Harness check from `references/fresh-eyes.md`: if `clew:` agent types cannot be started, stop with the message "This review needs a harness that can start an isolated `clew:` agent. clew does not review in the main session, so it stops here."
    3.  Compute the timestamp once with the shell command `date +%Y-%m-%d-%H%M%S` and use it for the report and any diff file of this run.
    4.  `quick`: start `clew:quick-reviewer`.
    5.  `full`: phase 1 starts `zoom-out` and `inventive-catalyst` alone. If either reports a `Blocker` finding (a scope or premise problem; the only stop trigger), stop: write the report with only those findings, record "Phases 2-4 not run" in it, and do not run the later phases. Otherwise run, each after the previous one completes: (2) `comprehension`; (3) `design-critic`, `structural`, `style`; (4) `implementation-readiness`, `codebase-details`. Reviewers within a phase start in parallel. After all phases, merge duplicates once: two findings are duplicates when they cite the same section and describe the same defect; keep the highest severity, keep every `Lens:` that raised the finding, and drop none.
    6.  `recheck`:
        *   Find the latest report of level `quick` or `full` (not `recheck`). After `quick`, the reviewer is `quick-reviewer`. After `full`, the reviewers are `zoom-out` and the lenses named in the `Lens:` of that report's `accepted` findings. After a recheck, the next recheck uses the same level and the accepted lenses from the latest `resolve`. Every `## Not run (not counted)` line of the source report is copied into the recheck's report.
        *   Use the `.before.md` copy with the highest file name. Write the diff with `git diff --no-index <before> <doc>` to `.scratch/<feature>/inputs/design-recheck.diff`. `git diff --no-index` exits with 1 when there are differences; only a status above 1 is an error. If the diff is empty, stop with "nothing changed".
        *   Every recheck finding must cite a changed hunk. A problem outside the diff goes under `## Pre-existing (not counted)`. A recheck whose findings are all pre-existing counts as having no findings; the reply and the log entry state how many pre-existing problems the report holds.
    7.  Every reviewer task is built from the template in `references/fresh-eyes.md`: absolute paths to the reviewer contract, the inputs from the table in "Fresh-eyes reviewers" (including the code root where the table lists it), and the standard: `references/standards/zoom-out.md` for every `zoom-out` run (including in a recheck), `references/standards/implementation-readiness.md` for `implementation-readiness` and `codebase-details`, none for the others.
    8.  Write `.scratch/<feature>/reviews/<timestamp>-<level>.md` in the format of `references/state.md`, all findings `open`, mapping severities and recording incomplete reviewers as described in `references/fresh-eyes.md`.
    9.  Set the doc's `Status:`. With no findings and every started reviewer completed (`quick`, `full` or `recheck`): write the report with "No findings" and set `approved`. With findings, or if any reviewer did not run: `reviewed`; a review with a lens that did not run never sets `approved`. A report from a stopped `full` run also stays `reviewed`, and so does a `recheck` whose source report is a stopped `full` run or holds a `## Not run (not counted)` line for a lens that did not finish, whatever it finds.
    10. Log entry; the reply names the reviewers that ran (their `clew:` names), so that a rule test can check which ones started, and after a `recheck` it states the number of pre-existing problems above the footer; footer: `/clew:resolve` if there are findings; `/clew:tickets` if the doc is now `approved`; if a lens did not run, the command to rerun it; after a `recheck` of a stopped `full` run with no findings, `/clew:review-design full`; after a `recheck` whose source report has a lens that did not finish, with no findings, `/clew:review-design <source level>`.

#### 7. `skills/resolve/SKILL.md` (Create; stage 3 builds design findings, stage 6 adds code findings)

*   **Type / Scope**: Flow skill, derived from EGM's `egm-resolve` and the Superpowers `receiving-code-review` idea.
*   **Proposed Changes**:
    1.  Optional argument `<NN>` (a ticket number): pick the latest report for that ticket that has `open` findings. Without it, pick the latest report of the feature with `open` findings and list the others. If several features have that `<NN>`, ask which feature. Run the count check from `references/state.md` and stop on a malformed report.
    2.  For each `open` finding, in order: read the code or text it cites; say whether the evidence holds; propose accept or reject with a reason, saying plainly when the reviewer is wrong; let the user decide or negotiate.
    3.  Design findings:
        *   Before the first accepted edit, copy the design doc to `.scratch/<feature>/reviews/<report-file-name-without-.md>.before.md`.
        *   Accepted: edit the design doc.
        *   Rejected: add an entry to the doc's "Alternatives Considered" section in the doc's own format: `#### A<n>: <the claim>` with Pros, Cons and Reason for Rejection, noting that it came from a review. Write an ADR too if the rejection meets the three criteria in `references/domain-modeling.md`.
        *   Set `Status:` and fill `Resolution:` in the report.
    4.  At the end of a design report: no finding accepted, none left open and the report was complete → doc `approved`. At least one finding accepted → doc stays `reviewed` and the footer recommends `/clew:review-design recheck`. A finding left open → doc stays `reviewed` and the footer recommends `/clew:resolve`. No finding accepted and a lens did not run → doc stays `reviewed` and the footer recommends the review command that runs that lens again (the lens has not read the doc, and a recheck reads only a diff).
    5.  Code reports:
        *   Accepted findings are fixed in the code.
        *   After the last finding, find the test and type check commands as `implement` does (step 5), run them, show their output, stage only the files changed for the fixes (by path), and commit them as one commit with the message `<feature> <NN> fix: <short claim>`. If tests fail after a fix, show the output and stay in `resolve` until the user decides. The fix message never starts with `<feature> <NN>:`, so the `review-code` lookup cannot match it.
        *   Append `Fix commit: <sha>` to the report and keep the ticket `in-review`. Footer: `/clew:review-code <NN> recheck` (new session).
        *   Rejected findings are recorded only in `Resolution:`; a rejected finding that questions a design decision is also recorded as in step 3.
        *   If nothing was accepted, set the ticket `done`.
    6.  A code finding that shows the design doc itself is wrong is accepted as a design change: save a `.before.md` copy, edit the doc, reset its `Status` to `reviewed`, and recommend `/clew:review-design recheck`. Recording a rejection in "Alternatives Considered" does not reset `Status` (decision 5).
    7.  Update `GLOSSARY.md` when a finding exposes a missing or misused term.
    8.  Log entry; footer per the cases above.

#### 8. `skills/tickets/SKILL.md` (Create; stage 5)

*   **Type / Scope**: Flow skill, derived from Pocock's `to-tickets`.
*   **Proposed Changes**:
    1.  Stop unless the design doc is `approved`. If the feature already has tickets (files under `.scratch/<feature>/tickets/`), stop and say so instead of creating duplicates.
    2.  Split the design into thin vertical slices: each ticket delivers one behavior end to end and can be tested on its own. Show the list (titles, one-line scope, `Blocked by`) and let the user change it before writing anything.
    3.  Write `.scratch/<feature>/tickets/<NN>-<slug>.md`, where `<slug>` is the title in lower case, hyphenated, at most 40 characters. Layout: `# <title>`, then `Status: ready`, `Blocked by: <NN>, <NN>` (or `none`), `## Scope`, `## Acceptance criteria` (testable statements) and `## Design doc section` (a link to the section it implements).
    4.  Log entry; footer: `/clew:implement <first ready NN>` (new session).

#### 9. `skills/implement/SKILL.md` (Create; stage 5)

*   **Type / Scope**: Flow skill, derived from Pocock's `implement` and the Superpowers `verification-before-completion` idea.
*   **Proposed Changes**:
    1.  Fresh-session check as described in "`implement` and `tdd`". On "continue", record `ran with prior context` in the log entry.
    2.  Argument: the ticket number (`03`). Read the ticket, the design doc, `GLOSSARY.md` and the ADRs. Stop if a blocker is not `done`. By ticket status: `ready` starts; `in-progress` resumes (show `git status`, ask whether the changes are this ticket's, and continue from step 5); `in-review` or `done` stops and names the next command.
    3.  Run `git status`. Changes in clew's own paths (`.scratch/`, `docs/designs/`, `docs/adr/`, `GLOSSARY.md`) are ignored. If there are other uncommitted changes, show them and ask: commit or stash them first, or continue; they stay out of the ticket's commit because `implement` stages by path. clew never commits design docs, ADR or `GLOSSARY.md` edits; the user commits them when they choose.
    4.  Set `in-progress` (the ticket's `Status:` line).
    5.  Find the test and type check commands from the project's files and state them before starting. If the project has no type check, say so. Run the test suite once before any change and note which tests already fail.
    6.  Follow `../tdd/SKILL.md` for the work, slice by slice, with the user confirming the seams.
    7.  Run the full test suite and the type check; show the commands and their output. If either fails, stay in `tdd`: fix and rerun. A failure that was already there in step 5 is reported to the user, who decides to continue or stop. The ticket stays `in-progress` until both pass.
    8.  Commit:
        *   Stage only the files created or changed for this ticket, by path (not `git add -A`), and show `git status` first.
        *   On the repository's default branch, warn and ask before committing.
        *   Commit with the message `<feature> <NN>: <ticket title>`.
        *   If a hook or signing fails, stop, leave the files in place and tell the user; do not retry with the hook disabled.
    9.  Record `Commit: <sha>` and set `in-review` (the ticket's `Status:` and `Commit:` lines).
    10. Log entry; footer: `/clew:review-code <NN>` (new session).

#### 10. `skills/tdd/SKILL.md`, `skills/tdd/tests.md`, `skills/tdd/mocking.md` (Create)

*   **Type / Scope**: Reference skill, rewritten from Pocock's `tdd` and its two supporting files.
*   **Proposed Changes**: Same content in clew's words. `SKILL.md`: tests verify behavior through public interfaces; seams are agreed with the user before any test; anti-patterns (tests coupled to internals, tautological assertions, writing all tests first); rules of the loop (red before green, one slice at a time). `tests.md`: examples of good and bad tests. `mocking.md`: when to replace a dependency with a fake, and how to keep the fake honest. In this plan, refactoring is left to `review-code` (a rule of this plan, not of the Technical Plan). No per-language notes and no commands (decision 4). Uses clew's glossary terms.

#### 11. `skills/review-code/SKILL.md` (Create; stage 6)

*   **Type / Scope**: Flow skill, derived from Pocock's `code-review`.
*   **Proposed Changes**:
    1.  Arguments: the ticket number, optionally `recheck`. The ticket must be `in-review`; for `recheck`, its latest code report must also have a `Fix commit:`. Harness check as in item 6.
    2.  Diff: `git diff <Commit>^ <Commit>` for a review. If `Commit:` is missing or not found, run `git log --grep='^<feature> <NN>:'` and use the single match; stop if there are none or several. For `recheck`, the diff is `git diff <Fix>^ <Fix>` for the `Fix commit:` named in the latest code report. Write it to `.scratch/<feature>/inputs/code-<NN>.patch` (`code-<NN>-recheck.patch` for a recheck).
    3.  Start in parallel: `clew:code-standards` (inputs: the patch, the ticket, `AGENTS.md`, `GLOSSARY.md`, `docs/adr/`, the code root) and `clew:code-spec` (inputs: the patch, the ticket, the design doc, `AGENTS.md`, `GLOSSARY.md`, `docs/adr/`, the code root). In a recheck both receive the fix-commit patch.
    4.  Write the report `<timestamp>-code-<NN>` or `<timestamp>-code-<NN>-recheck` under `reviews/`.
    5.  No findings → ticket `done` (`Status: done`).
    6.  Log entry; footer: `/clew:resolve <NN>` if there are findings, otherwise the next ready ticket.

#### 12. `skills/next/SKILL.md` (Create; stage 4)

*   **Type / Scope**: Flow skill, from Pocock's `ask-matt` idea.
*   **Proposed Changes**: Implements the rule table in "Navigation" for each feature folder in `.scratch/` with a `brief.md` or `log.md`. Prints one line per feature: `<slug> | <stage> | <command> | new session or same session`. With no feature, recommends `/clew:interview`. `next help` prints `references/flow.md` and, for each skill folder next to it, the `description` from its frontmatter. It never runs the command it recommends and writes no log entry.

#### 13. `agents/<file>.md` (Create, eleven files)

*   **Type / Scope**: Fresh-eyes reviewers registered in `plugin.json`: `quick-reviewer.md`, `zoom-out.md`, `inventive-catalyst.md`, `comprehension.md`, `design-critic.md`, `structural.md`, `style.md`, `implementation-readiness.md`, `codebase-details.md`, `code-standards.md`, `code-spec.md`. Stage 3 builds `quick-reviewer`; stage 6 builds `code-standards` and `code-spec`; stage 7 builds the other eight.
*   **Proposed Changes**: Each file has frontmatter `name`, `description`, `tools: [Read, Grep, Glob]`, `model: inherit`, `omitClaudeMd: true`. Each body:
    *   describes the reviewer's lens;
    *   tells it to read the reviewer contract and every file named in its task before anything else, and to read no other file; a named input is a file, or a directory named in the task (`docs/adr/` or the code root), which covers every file under it; `.scratch/` is never part of the code root;
    *   tells it to return an incomplete-review notice instead of findings if any named file cannot be read.

    Text is rewritten, not copied, from the sources in the "Sources" table.

| File | Lens | Rewritten from |
|---|---|---|
| `quick-reviewer.md` | The `plan-judger` critique, plus: decisions left to the implementer; named files and modules that do not exist or behave differently; undefined terms and acronyms | The author's `plan-judger` skill |
| `zoom-out.md` | Scope larger than the problem; simpler designs that meet the same goals; uses `standards/zoom-out.md` | EGM `zoom_out` |
| `inventive-catalyst.md` | Contradictions in the design that a different approach removes instead of trading off | EGM `inventive_catalyst` |
| `comprehension.md` | What a reader new to the project cannot follow; undefined terms | EGM `comprehension` |
| `design-critic.md` | Architecture weaknesses, failure modes, coupling | EGM `design_critic` |
| `structural.md` | Missing, misplaced or contradictory sections | EGM `structural` |
| `style.md` | Unclear or padded writing; the banned words (its own copy of the list in `references/tone.md`, which `style` does not receive) | EGM `style` |
| `implementation-readiness.md` | Decisions left to the implementer; uses `standards/implementation-readiness.md` | EGM `implementation_readiness` |
| `codebase-details.md` | Claims about files, functions and behavior that the code contradicts; existing code the design should reuse; uses `standards/implementation-readiness.md` | EGM `codebase_details` |
| `code-standards.md` | Diff against `AGENTS.md`, the glossary's terms and the ADRs | Pocock `code-review` Standards axis |
| `code-spec.md` | Diff against the ticket's scope and acceptance criteria and the design doc | Pocock `code-review` Spec axis |

#### 14. `references/reviewer-contract.md` (Create)

*   **Type / Scope**: Shared rules for every reviewer; its absolute path is passed in every task.
*   **Proposed Changes**:
    *   Read only the files named in the task; a directory named in the task (`docs/adr/` or the code root) is a named input and covers every file under it, except that `.scratch/` is never part of the code root.
    *   Do not praise; report only problems.
    *   Severity definitions: `Blocker` contradicts a goal or an ADR, or blocks implementation; `Major` is likely to cause rework; `Nit` hurts clarity only. The skill maps them to `high`, `medium` and `low` in the report.
    *   Output, for each finding: a one-line claim, `Severity:`, `Where:` (file and section or line), `Evidence:` (quoted text or code), `Suggested change:`. Or the single line `No findings.`
    *   If a named file cannot be read, return the single line `Incomplete review: <reason>` and no findings.
    *   In a recheck, cite a changed hunk of the diff for every finding; mark a problem outside the diff as pre-existing.
    *   Respect the design doc's "Alternatives Considered" section: do not raise a rejected point again unless there is new evidence, and then say what is new.

#### 15. `references/fresh-eyes.md` (Create)

*   **Type / Scope**: Shared rules for the skills that start reviewers.
*   **Proposed Changes**:
    *   The harness check and the stop message from item 6.
    *   The closed input list for each review type, matching ADR-0002 as amended (item 26) and the table in "Fresh-eyes reviewers".
    *   The task template: absolute paths of the contract, the inputs (including the code root, which is the repository root, for the reviewers that receive it) and the standard, and an instruction to read nothing else. It contains file paths only; the reviewer's lens is in the agent file.
    *   How to build an absolute path: join the skill's own folder with the relative path, check that the file can be read, and use the result; if it cannot be read, stop and say which path failed.
    *   Phases run in order, reviewers within a phase run in parallel.
    *   How to turn reviewer output into report blocks: number them `F1…`, add `Status: open`, `Severity:` mapped from `Blocker`/`Major`/`Nit` to `high`/`medium`/`low`, `Lens:`, the reviewer's `Where:`, `Evidence:` and `Suggested change:` as lines of free text, and an empty `Resolution:`. Example:

        ```text
        ## F1: The recheck reviewer is not named
        Status: open
        Severity: medium
        Lens: design-critic
        Where: "Design doc lifecycle", the recheck bullet
        Evidence: "the reviewers read the current design doc"
        Suggested change: Name the reviewers for each review level.
        Resolution:
        ```
    *   Pre-existing problems found by a recheck go under a final heading `## Pre-existing (not counted)`, with no `Status:` line.
    *   An incomplete reviewer is reported to the user and written under a final heading `## Not run (not counted)` as `- <lens>: <reason>`. A review with a lens under that heading never sets `approved`.

#### 16. `references/state.md` (Create)

*   **Type / Scope**: The single definition of every path and state marker.
*   **Proposed Changes**:
    *   Feature slug rule.
    *   Every path named in this design's Technical Plan, including `inputs/` and its file names (`design-recheck.diff`, `code-<NN>.patch`, `code-<NN>-recheck.patch`).
    *   The design doc `Status:` line and its three values, and how the skills read it.
    *   The review report format and level names, and the `## Pre-existing (not counted)` and `## Not run (not counted)` headings.
    *   The count check, step by step; it ignores those two headings and the files `*.before.md` and `*.diff`.
    *   Local ticket header lines: `Status:`, `Blocked by:`, `Commit:`.
    *   The `Fix commit:` line.
    *   The feature log entry format: `- <date> · <skill>: <what it did>. Pending: <...>. Next: <command>.`

#### 17. `references/footer.md` (Create)

*   **Type / Scope**: Navigation footer format.
*   **Proposed Changes**: The exact block, as a horizontal rule followed by:
    *   `Next:` one command, with `(new session)` or `(same session)`.
    *   `Alternatives:` a list of commands, each followed by "when <condition>".

    Includes one filled example per skill. For example, after `design`:

    ```text
    ---
    Next: /clew:review-design quick (new session)
    Alternatives:
    - /clew:review-design full when the design changes several modules
    ```

#### 17a. `references/flow.md` (Create)

*   **Type / Scope**: The flow diagram from "The flow at a glance", as a file that an installed plugin carries.
*   **Proposed Changes**: The diagram and its two definitions ("main session", "fresh eyes"). `next help` and the README read it.

#### 18. `references/tone.md` (Create)

*   **Type / Scope**: Conversation rules for every skill that talks with the user (ADR-0003).
*   **Proposed Changes**:
    *   Critique before agreeing.
    *   Name the weakest point of an idea and the strongest counter-argument.
    *   No praise words, and none of these promotional words: "seamless", "robust", "powerful", "blazingly fast", "seamlessly", "effortlessly", "literally", "drastically", "obviously". The `style` reviewer does not receive this file (ADR-0002): `agents/style.md` carries a copy of the list, and `tests/static/check.sh` fails when the two differ.
    *   No apologies when corrected; restate the corrected logic.
    *   Recommended answers are allowed and expected.
    *   Plain words: define every term on first use.

#### 19. `references/domain-modeling.md` (Create)

*   **Type / Scope**: Glossary and ADR rules used by `interview` and `resolve`, rewritten from Pocock's `domain-modeling`.
*   **Proposed Changes**:
    *   Glossary entry format: term, definition, `_Avoid_:` list.
    *   When to add or change a term.
    *   The three ADR criteria: hard to reverse, surprising without context, the result of a real trade-off.
    *   ADR format and numbering: files are `docs/adr/NNNN-slug.md`.
    *   Flag conflicts with existing ADRs instead of overriding them.

#### 20. `references/design-doc-template.md` (Create)

*   **Type / Scope**: Template used by `design`.
*   **Proposed Changes**: Header with `Status: draft`, author, date. Sections, in order:
    *   Overview
    *   The Problem
    *   Goals
    *   Non-Goals
    *   Terms and sources
    *   Open Questions
    *   Critical User Journeys
    *   Technical Plan
    *   Alternatives Considered (`resolve` also records rejected findings here)
    *   Non-Functional Requirements
    *   Risks and Mitigations
    *   Detailed Implementation Plan, with a Verification Plan as a subsection of it; it lists exact file paths

    Each section has a one-line comment on what belongs in it.

#### 21. `references/brief-template.md` (Create)

*   **Type / Scope**: Template used by `interview`.
*   **Proposed Changes**: Sections, in order:
    *   Problem
    *   Decisions (grouped by topic)
    *   Left open (decision, reason it is open)
    *   Out of scope
    *   Open risks
    *   Sources

#### 22. `references/standards/zoom-out.md`, `references/standards/implementation-readiness.md` (Create)

*   **Type / Scope**: Review standards, rewritten from EGM's `zoom-out-standard.md` and `implementation-readiness-standard.md`.
*   **Proposed Changes**: Each standard keeps the sections of its source, in clew's words. Zoom-out: Context Sufficiency, Root Problem Focus, Simplicity and Extensibility, Anti-Weeds, Leverage Existing. Implementation readiness: Core Principle, the Zero-Decision Rule, Phasing and Checkpoints, Requirements (which include a file boundary and a test plan). The checks include: goals traceable to the problem, no component without a goal, a simpler alternative considered; every file named, no "TBD", every decision made, every external interface specified.

#### 23. `skills/review-design/evals/evals.json`, four files under `skills/review-design/evals/files/` and the harness in `tests/eval/` (Create)

*   **Type / Scope**: A/B evaluation for `quick` and `full`, in `skill-creator`'s `evals.json` format (`skill_name`, and for each eval an `id`, `prompt`, `expected_output`, `files` and `expectations`; clew adds `levels`, `setup` and `fixture`, which `skill-creator` ignores).
*   **Proposed Changes**: Four short design docs, each for a small fictional change to clew itself and each with one planted flaw. Everything else in a document is meant to be sound; a real flaw that a tool finds in it and the author did not plant is judged separately from a false alarm.
    1.  `files/unstated-premise.md`: `next` marks a stale ticket from "the date on which its `Status:` last changed", which no ticket records and the doc never says where it comes from.
    2.  `files/undefined-term.md`: `/clew:archive` moves a "sealed" feature, a term that neither the doc nor `GLOSSARY.md` defines.
    3.  `files/decision-left-open.md`: `/clew:next export` leaves the name, location and format of the output file to the implementer.
    4.  `files/missing-file.md`: the doc modifies `references/severity.md` as an existing file; it does not exist (the severity scale is in `references/reviewer-contract.md` and `references/state.md`, and the `Blocker` to `high` mapping in `references/fresh-eyes.md`).

    The fixtures are drafted by the assistant and **must be reviewed by the author, who hardens at least one flaw, before any run**; the author also judges the false alarms. A document is a `draft` in a worktree: `tests/eval/worktree.sh design <fixture>` clones the local tag `eval-base` alone (no other refs or objects and no remote, so neither a read of the code root nor a `git` command can reach the expectations; the tag predates every `evals/` folder), copies the document to `docs/designs/<fixture>.md` and prints the path. The harness runs `/clew:review-design <level> <fixture>` there. A reviewer also receives absolute paths under the plugin folder, so every run uses `--plugin-dir` on the copy that `tests/eval/plugin-copy.sh` exports from HEAD without `evals/`, `tests/` and `docs/` (whose item 23 names the flaws). `eval-base` is never pushed or moved.

    Run each document three times per skill and level, so twelve runs per level. The expectations name the planted flaw. Baselines: the author's `plan-judger` for `quick`, and the `egm-review` skill run with its "Consolidated report" option for `full`. `skill-creator` compares a skill with no skill or with an older version of itself, not two different skills, so each baseline is run by its own recipe in `tests/eval/README.md` (the same document, the same worktree) and `tests/eval/blind.py` shuffles the findings of the tools into one unlabeled list with a key that the author opens after judging; for `full` the list also carries the findings of the `quick` runs on the same fixtures, as a third source. The pass rule is the one in the Goals (a run passes when the skill catches the planted flaw, or when both tools miss it and the skill has at least as many judged-real findings; the skill needs seven of twelve runs and a pooled false-alarm rate not more than ten percentage points above the baseline's), and so is the decision rule for `full`. One asymmetry is recorded, not hidden: `quick-reviewer` receives the code root and `plan-judger` receives only the document, so on `missing-file` the baseline can catch the flaw only if its run is given file access; the recipe gives it the worktree, and a run in which it could not read the files is reported as such.

#### 24. `skills/review-code/evals/evals.json` and eight files under `skills/review-code/evals/files/` (Create)

*   **Type / Scope**: A/B evaluation for `review-code`, in the same format as item 23.
*   **Proposed Changes**: Four diffs against the tag `eval-base` of this repository, each with a ticket file and one planted flaw, as `files/<n>-<name>.diff` and `files/<n>-<name>.ticket.md`. The diffs were produced by editing a worktree of the tag and running `git diff`, so each one applies to it; the feature is `clew` and the design doc is the tag's `docs/designs/clew.md`:
    1.  `1-out-of-scope`: a ticket that allows changes only in `skills/tickets/SKILL.md`; the diff also changes a line of `skills/review-code/SKILL.md`.
    2.  `2-avoided-term`: the diff writes "issues" in `skills/resolve/SKILL.md` where the glossary says finding and lists issue under `_Avoid_`.
    3.  `3-adr-conflict`: the diff passes the brief to `code-spec`, which ADR-0002 forbids.
    4.  `4-unmet-criterion`: a ticket with three acceptance criteria; the diff implements two and omits `No feature named <slug>`.

    The harness is `tests/eval/worktree.sh code <fixture>`: it clones `eval-base` alone as in item 23, checks that the diff applies (`git apply --check`), commits it as `clew <NN>: <title>`, writes the ticket to `.scratch/clew/tickets/<NN>-<name>.md` with `Status: in-review` and `Commit: <sha>`, and prints the path. The runs are `/clew:review-code <NN>` there, with the same fixtures, baseline (Pocock's `code-review`, run on the commit's range), blind list and pass rule as item 23: twelve runs, four diffs three times each. The author reviews the fixtures before any run, as in item 23.

#### 25. `GLOSSARY.md` (Modify)

*   **Type / Scope**: Domain glossary.
*   **Proposed Changes**:
    *   Add **Ticket** (one thin vertical slice of a feature, kept as a local file; _Avoid_: issue, task, story).
    *   Add **Review report** (the file holding one review's findings and their status; _Avoid_: review, feedback file).
    *   Add **Recheck** (a fresh-eyes review of only the edits `resolve` made, to a design doc or to code; _Avoid_: re-review, second pass).
    *   Add **Feature log**, **Footer**, **Lens** and **Seams**, with the wording from "Terms and sources".
    *   Change **Quick review** and **Full review** to say both are followed by a recheck when `resolve` edits the doc.
    *   Change **Full review** to name its four phases.
    *   Use "fresh-eyes reviewer" instead of an unqualified "reviewer" in items 14 and 15.

#### 26. `docs/adr/0002-main-session-decides-fresh-eyes-critique.md` (Modify)

*   **Type / Scope**: ADR.
*   **Proposed Changes**: Extend the closed input list in "Consequences" to cover the inputs this design adds:
    *   the diff of the design doc for a design recheck;
    *   the fix commit's diff for a code recheck;
    *   the patch files under `.scratch/<feature>/inputs/`, and the ticket file for a code review;
    *   the code root (the repository root, with `.scratch/` excluded by instruction) for the reviewers that check claims about the code;
    *   the absolute paths of the reviewer contract and standards, which are clew's own files.

    Add a sentence that isolation is of context, not of the file system: a reviewer could read the brief and is instructed not to. Add a sentence that the "continue" override of the fresh-session check is a deliberate weakening of the rule.

#### 27. `docs/adr/0004-one-pass-review-and-recheck.md` (Create)

*   **Type / Scope**: ADR (meets all three criteria: hard to reverse, surprising to anyone who knows EGM, and the result of a real trade-off between three alternatives).
*   **Proposed Changes**:
    *   The full review runs in one pass, with no `resolve` between phases; phase 1 can stop it.
    *   EGM's second zoom-out becomes a recheck after `resolve`.
    *   The same recheck applies to code fixes.
    *   Alternatives, written out: a full review that stops between phases, keeping EGM's five phases (about ten commands per review); a one-pass review with no recheck (edits made in the main session go unreviewed); code fixes checked by tests only or by a second full code review.

#### 28. `docs/adr/0005-reviewers-as-registered-agents.md` (Create)

*   **Type / Scope**: ADR (meets all three criteria: eleven files to split if reversed, surprising to anyone who knows EGM's two-file layout, and the result of a real trade-off between two alternatives).
*   **Proposed Changes**:
    *   Reviewers are single-file Claude Code agents with read-only tools and `omitClaudeMd`.
    *   The skill passes the path of `AGENTS.md` because Claude Code does not load it by itself.
    *   Alternatives, written out: plain persona files run by a general-purpose subagent (every tool, and nothing stops a reviewer from editing the doc); a neutral persona file plus a thin Claude adapter per reviewer, as EGM does (two files per reviewer to keep in step).

#### 29. `README.md` (Create)

*   **Type / Scope**: Project front page.
*   **Proposed Changes**:
    *   The pitch: each skill starts with no memory and reads the state from files, and fresh-eyes reviewers see only a closed list of files. The Ariadne metaphor is optional.
    *   Install commands (item 2) and the minimum version, Claude Code 2.1.271 or later.
    *   The flow diagram (`references/flow.md`).
    *   The skills table (name, what it does, runs in).
    *   "Credits": EGM and Pocock, plus the mapping from EGM's terms to clew's: elephant → main session, goldfish → fresh eyes.
    *   Superpowers for borrowed ideas.
    *   Setup advice: add `.scratch/` to `.gitignore`, and give `CLAUDE.md` the single line `@AGENTS.md` (Claude Code reads `CLAUDE.md`, not `AGENTS.md`).

#### 30. `LICENSE` (Create)

*   **Type / Scope**: License.
*   **Proposed Changes**: The Apache License 2.0 text, unmodified.

#### 31. `NOTICE` (Create)

*   **Type / Scope**: Attribution.
*   **Proposed Changes**: "clew is derived from" followed by each source, with the version or commit the text was rewritten from, its license and the copyright line copied from that project's own `LICENSE` file:
    *   google/elephant-goldfish-model (Apache 2.0): the content of its upstream `NOTICE` file, and a statement of what clew changed (reviewers rewritten as single-file agents, new skills added).
    *   mattpocock/skills (MIT) and obra/superpowers (MIT): for each, the full MIT permission notice.

    Plus clew's own line "Copyright <year> <author>" (the author from the design doc header), and a statement that clew's text is rewritten, not copied. Derived files carry no per-file header; `NOTICE` covers them all.

### Build order

The items above are files, not tickets: one ticket usually touches several items, and some items (1, 6, 7, 13, 16, 17, `GLOSSARY.md`) grow with each stage. The order below lets clew review and then build the rest of itself as early as possible. Each stage ends with something the user can run.

1.  **Skeleton**: items 1 (no agents yet), 2, 16, 17, 17a, 18, 29 to 31 (with the README's skills table listing only what exists). Result: the plugin installs and its skills table lists what exists.
2.  **Brief and design**: items 4, 5, 19, 20, 21. Result: `/clew:interview` and `/clew:design` produce a brief and a design doc.
3.  **Quick review loop**: items 6 (`quick` and `recheck`), 7 (design findings), 13 (`quick-reviewer`), 14, 15, 1, 25 to 28. Result: clew can review and approve its own later design changes with `quick`.
4.  **Navigation**: item 12. Result: `/clew:next` reports the state of clew's own feature.
5.  **Tickets and implementation**: items 8, 9, 10. Result: `/clew:tickets` and `/clew:implement` work on a feature.
6.  **Code review loop**: items 11, 7 (code findings), 13 (`code-standards`, `code-spec`), 1. Result: `/clew:review-code` reviews a ticket's commit and `/clew:resolve` fixes its findings.
7.  **Full review**: items 6 (`full`, and `recheck` after `full`), 13 (the other eight lenses), 22, 1. Result: `/clew:review-design full` runs the four phases.
8.  **Pre-release check and A/B evaluation**: run the pre-release check from the Verification Plan first, because a failed probe invalidates the A/B runs, then run the A/B evaluation. Items 23 and 24 are built; this stage runs them. Result: the check result and the evaluation results decide whether v1 is tagged.

**Changes after build.** The edits of the recheck review of 2026-11-23 change files that are already built. These are reworked before stage 8 runs:

*   `tests/eval/README.md`, "Pass rule": pooled false-alarm rate, run pairing, the empty pool, and `quick` as a third source in the blind list for `full`, with the decision rule for `full`.
*   `skills/next/SKILL.md` and a new folder in `tests/next/fixtures/`: the row "review incomplete" of the `next` table.
*   `skills/review-design/SKILL.md` and `references/state.md`: step 7 states the number of pre-existing problems after a `recheck`; a `recheck` copies every `## Not run (not counted)` line of its source report, never sets `approved` after one, and ends with the review at the source level (the stop line of a stopped `full` run is the special case that exists today).
*   `skills/resolve/SKILL.md`: step 5 footer text for a lens that did not run, if its wording differs from item 7 step 4.

Stages 1 to 5 are built by hand (or with EGM and Pocock's skills), because the skills they create do not exist yet. From stage 6 on, the remaining stages are built as clew tickets through `/clew:implement`.

### Verification Plan

*   **Compilation/Build**: None; the plugin is Markdown and JSON. `claude plugin validate .claude-plugin/plugin.json` and `claude plugin validate .` (for `marketplace.json`) must pass.
*   **Per-stage check**: after each build stage, run the command in that stage's "Result:" line.
*   **Static checks**:
    *   `python3 -m json.tool` on both manifests and both `evals.json` files.
    *   Every path in `plugin.json`'s `agents` array exists.
    *   Every `../../references/…` path named in a `SKILL.md` exists. List the paths with:

        ```sh
        grep -ohE '\.\./\.\./references/[A-Za-z0-9_./-]+\.md' skills/*/SKILL.md
        ```

        then test each path. The `../tdd/SKILL.md` path in `implement` is tested the same way.
    *   Every agent file has `tools: [Read, Grep, Glob]` and `omitClaudeMd: true`.
    *   The eight flow skills set `disable-model-invocation: true`; `tdd` does not.
    *   `NOTICE` names each source with a version or commit.
*   **Install check**: `claude --plugin-dir .` lists the nine `/clew:` skills (the eight flow skills and `tdd`) and the eleven `clew:` agent types; asking the agent to "start the next step" does not invoke a flow skill.
*   **Journeys**: Walk CUJ 1 to CUJ 7 by hand in a scratch repository. For CUJ 5, run `review-design` in a session where the `clew:` agent types are not available and confirm it stops. For CUJ 3, run `implement` right after `resolve` in one conversation and confirm it stops. For CUJ 7, change a `Status:` line by hand and run `next`.
*   **Rule tests**: `tests/next/run.sh` (one fixture folder for each row of the `next` table, the count check on a malformed `Status:`, the two-feature journey) and `tests/review-design/run.sh` (the stopped and the completed `full` run, and the rechecks after each); both run `claude -p` and are not deterministic. `tests/git-commands/check.sh` tests, without `claude`, the git commands that the skills run (the commit lookup by message with none, one and several matches and after an amend or a rebase, the patch of a commit with no parent, and the exit status of `git diff --no-index`); it does not test the skills. A recheck with an empty diff, a hook failure and the default-branch warning in `implement`, and the `## Pre-existing` heading in the count check depend on the model and are walked by hand with the journeys (CUJ 3 for `implement` after `resolve`).
*   **Pre-release check**: the five probes in "Fresh-eyes reviewers", run on the plugin installed from the cache: `../../references/` resolution, `omitClaudeMd` and the `tools` limit (each with a positive control, the `tools` probe judged by the files on disk), the brief marker (an instruction, not enforced) and a reviewer's `Read` of a file outside the project. If probe 2, 3 or 5 fails, use the fallback in "Fresh-eyes reviewers".
*   **A/B evaluation**: Run items 23 and 24 against the baselines by the recipes in `tests/eval/README.md` (`skill-creator` does not compare two different skills; it may grade the expectations of `evals.json`), three runs per document, with the blind list of `tests/eval/blind.py` and the pass rule from the Goals. A review skill ships only if it passes.
*   **Dogfooding**: Once `interview`, `design`, `review-design` and `resolve` exist, use clew in this repository for the remaining skills' tickets.

<!-- Provenance: Indicates initial structural drafting via EGM. -->

*Drafted with EGM*
