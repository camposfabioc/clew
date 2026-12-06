# Review: .scratch/clew/tickets/07-full-review.md (code-07-recheck, 2026-11-18-141307)

## F1: The style agent's `description` carries a maintenance note and points at "the list below", which the description's readers cannot see
Status: accepted
Severity: low
Lens: code-standards
Where: agents/style.md, frontmatter `description:`
Hunk: @@ -1,6 +1,6 @@ (agents/style.md)
Evidence: Patch: "the banned words (the list below, a copy of the one in references/tone.md)". The other seven agent files (for example agents/design-critic.md) state only the lens and the phases in `description:`, e.g. "Fresh-eyes reviewer that stress-tests a design doc for faulty assumptions, failure modes and architecture risks. Phase 3 of /clew:review-design full; ...".
Suggested change: Say "the banned words" in the `description:`, as the other agents do. The fact that the list is a copy of `references/tone.md` is already recorded in `references/tone.md` (line 8) and checked by `tests/static/check.sh`. If it must also appear in the agent file, put it in the body next to "The list is:", where "below" has a meaning.
Resolution: Accepted as a code fix. agents/style.md: the `description:` now says "the banned words" with no note about the list; the note stays in references/tone.md and in tests/static/check.sh.

Fix commit: f033adb4ba4a321e4399775972e5a68aa48d3d8b
