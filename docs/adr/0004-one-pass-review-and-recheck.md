# One-pass full review, with a recheck after `resolve`

The full review runs all its phases in one pass, with no `resolve` between phases, and a phase 1 finding about scope or premise can stop it. EGM corrects the doc between its five phases and re-runs its zoom-out at the fourth; clew moves that re-run to a recheck after `resolve`, so the doc is reviewed once whole, corrected once, and the corrections are reviewed. The same recheck applies to a `quick` review and to code fixes: a fresh-eyes review of only the edits `resolve` made.

## Considered Options

- A full review that stops between phases, keeping EGM's five phases: each phase sees the corrected doc, but a full review takes about ten commands (a review and a `resolve` per phase), and a skipped `resolve` makes the next phase repeat findings.
- A one-pass review with no recheck: two commands per review, but the edits made in the main session are never seen by fresh eyes, which is the gap ADR-0002 exists to close.
- Code fixes checked by tests only, or by a second full code review: tests do not catch a fix that breaks an ADR or exceeds the ticket, and a second full review costs a whole review per round of fixes and repeats findings already rejected.

## Consequences

- The recheck reads the design doc and a diff of the edits, and every recheck finding must cite a changed hunk (see ADR-0002 for the added input).
- Text that `resolve` adds to "Alternatives Considered" for a rejected finding is a decision the user already made, so it does not reset `Status`.
