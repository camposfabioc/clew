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

**Finding**:
One problem a fresh-eyes reviewer reports about a design doc or code, which the user accepts, rejects or negotiates.
_Avoid_: issue (collides with issue tracker), comment, feedback

### Review

**Quick review**:
A single-pass fresh-eyes review of a design doc by one reviewer.
_Avoid_: light review, plan-judger

**Full review**:
A multi-phase fresh-eyes review of a design doc by several reviewers with distinct lenses.
_Avoid_: deep review, egm-review
