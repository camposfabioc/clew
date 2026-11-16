# clew

An open-source set of agent skills that takes an idea through design, review, tickets and implementation, derived from Google's Elephant-Goldfish Model and Matt Pocock's skills. Decisions stay with the user in the main session; critique comes from fresh eyes.

## Language

### Roles

**Main session**:
The conversation in which the user and the agent explore the problem and the user makes every decision; it holds the full context.
_Avoid_: elephant, main agent, orchestrator

**Fresh eyes**:
A reviewer that runs in a fresh context with no conversation history and sees only a closed list of files; used as a modifier in "fresh-eyes review".
_Avoid_: goldfish, subagent (too generic: subagents are also used for fact-finding), reviewer (unqualified)

### Artifacts

**Feature**:
The unit of work that moves through the flow, identified by a slug, owning one brief, one design doc and its tickets.
_Avoid_: change, project, epic

**Brief**:
The working record of an interview's outcome: the problem, the decisions made and the open risks, written for the design doc to build on.
_Avoid_: discussion summary, concepts brief, notes

**Design doc**:
The durable description of a feature's design, kept in the repo, that fresh-eyes reviews read and that tickets and code are checked against.
_Avoid_: spec, design draft, PRD

**Ticket**:
One thin vertical slice of a feature, kept as a local file with a status and the tickets that block it.
_Avoid_: issue, task, story

**Finding**:
One problem a fresh-eyes reviewer reports about a design doc or code, which the user accepts, rejects or negotiates.
_Avoid_: issue (collides with issue tracker), comment, feedback

### Review

**Quick review**:
A single-pass fresh-eyes review of a design doc by one reviewer; when `resolve` edits the doc afterwards, a recheck follows.
_Avoid_: light review, plan-judger

**Full review**:
A fresh-eyes review of a design doc in four phases (scope, comprehension, design critique, implementation readiness) by several reviewers with distinct lenses, run in one pass; when `resolve` edits the doc afterwards, a recheck follows.
_Avoid_: deep review, egm-review

**Recheck**:
A fresh-eyes review of only the edits that `resolve` made, to a design doc or to code.
_Avoid_: re-review, second pass

**Lens**:
One reviewer's point of view, such as scope, structure or writing quality; a finding records the lens that raised it.
_Avoid_: persona, perspective

**Review report**:
The file holding one review's findings and the status of each.
_Avoid_: review, feedback file

### Navigation

**Feature log**:
The file `.scratch/<feature>/log.md`, with one line for each step that a flow skill ran.
_Avoid_: history, changelog

**Footer**:
The block at the end of a flow skill's reply that names the next command.
_Avoid_: next-step hint, prompt

### Implementation

**Seams**:
The places where a test can replace a dependency; `tdd` confirms them with the user before any test is written.
_Avoid_: boundaries, mock points
