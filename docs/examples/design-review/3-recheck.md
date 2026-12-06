# Review: docs/designs/clew.md (recheck, 2026-11-23-134129)

## F1: The decision rule for `full` is met by almost any run, so it cannot show that `quick` is enough
Status: rejected
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, Goals, "Decision rule for `full`" (also A12 "Reason for Rejection" and item 23)
Hunk: @@ -37,9 +37,9 @@ clew closes that gap. It covers the full cycle, keeps decisions with the user, g
Evidence: "on at least two of the four fixtures, the union of its three runs holds a planted or judged-real finding that the union of the three `quick` runs on that fixture lacks" and "The fixtures plant the flaw types that `quick-reviewer` already covers (item 13)"
Suggested change: Every fixture's planted flaw is a type `quick` covers, so `quick` should catch it in some run. The first criterion therefore reduces to "real but not planted" findings. `full` runs up to eight lenses, including `style` and `structural`, over three runs. Its union will almost always hold a true nit that three `quick` runs lack, on at least two of four fixtures. Count only planted flaws, or real findings rated `high` or `medium` by the reviewer. Or require the extra finding in at least two of the three `full` runs. Also say how the author decides that two findings from different runs are "the same" finding.
Resolution: Rejected by the author to stop the recheck loop. Recorded as A28; the rule is tuned when ticket 08 produces labeled findings.

## F2: A result that removes `full` is drawn from fixtures the doc says cannot show what `full` adds
Status: rejected
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, Goals, "Decision rule for `full`"; A12; Decisions 5 and 10; ADR-0004
Hunk: @@ -37,9 +37,9 @@ clew closes that gap. It covers the full cycle, keeps decisions with the user, g
Evidence: "none about scope, structure or architecture, which are what the other `full` lenses add. A result that removes `full` therefore means that `full` was not shown to add value on these fixtures, not that those lenses add nothing." and "`full` stays in v1 only if both of these hold"
Suggested change: The text says the test cannot see five of the eight `full` lenses, and the rule still removes `full` on its result. Removal would also invalidate ADR-0004, the glossary's "Full review", Decision 5 and eight agent files. Do one of these. Swap one fixture's planted flaw (item 23, 4 files) for a scope or structure flaw, which the author already has to harden before any run. Or state that a failed rule triggers a new test with such a fixture and does not remove `full`.
Resolution: Rejected by the author to stop the recheck loop. Recorded as A29; the author decides at ticket 08 whether a result justifies a new fixture.

## F3: A recheck that cannot approve is still the route after accepted findings when a lens did not run
Status: rejected
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, "Design doc lifecycle and review levels" (diagram and `recheck` bullet); item 7 step 4; item 6 steps 9-10
Hunk: @@ -334,14 +334,15 @@ The design doc carries one state line near the top (the `recheck` bullet), and @@ -759,7 +760,7 @@ (item 7 step 4)
Evidence: "a recheck reads only the diff, so it cannot give that lens the whole doc. Its report copies every `## Not run (not counted)` line of the source report, it never sets `approved`, and the next command is the review at the source level"; item 7 step 4 keeps "At least one finding accepted → doc stays `reviewed` and the footer recommends `/clew:review-design recheck`"
Suggested change: When a report holds a `## Not run` line and the user accepted findings, `resolve` still recommends `recheck`. The doc says that recheck can never approve and ends by sending the user to a source-level review. That review reads the whole doc, including `resolve`'s edits, so the recheck costs a run and settles nothing. Make `resolve` recommend the source-level review directly whenever the report has a `## Not run` line, whether or not findings were accepted. Item 7 step 4 and the footer text in its "Close" step should then name `quick` or `full`. Today they say "the review command that runs that lens again", which for a `recheck` report reads as `recheck`.
Resolution: Rejected, deferred until the case occurs in real use. Recorded as A30.

## F4: A lens that fails every time leaves the doc in an endless rerun loop with no exit
Status: rejected
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, "Navigation" table, row "review incomplete"; item 6 step 9
Hunk: @@ -409,7 +410,7 @@ Setting a ticket `done` means changing its `Status:` line.
Evidence: "`/clew:review-design <level of the latest `quick` or `full` report>` (new session); the latest report may be a `recheck` that copied the line" and "a review with a lens that did not run never sets `approved`"
Suggested change: A lens fails when it cannot read a named file or the doc exceeds its context (the Risks table lists "Scale"). That cause is the same on every rerun. The doc is then never `approved`, and `next` recommends the same review each time. Add one rule: after a second consecutive source-level report with the same lens under `## Not run`, `next` and the review reply say the cause is probably environmental. They name the lens and the reason, and tell the user to fix it or to record in the design doc that the user accepts the doc without that lens. Without such a rule, the one way out is to hand-edit `Status:`.
Resolution: Rejected, no lens has failed so far. Recorded as A31.

## F5: "Changes after build" omits files the new recheck rule affects, and uses the built files' step numbers
Status: rejected
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, Build order, "Changes after build"
Hunk: @@ -1071,7 +1072,14 @@ The items above are files, not tickets: one ticket usually touches several items
Evidence: "`skills/review-design/SKILL.md` and `references/state.md`: step 7 states the number of pre-existing problems after a `recheck`; a `recheck` copies every `## Not run (not counted)` line..." and "`skills/resolve/SKILL.md`: step 5 footer text"
Suggested change: The built `skills/review-design/SKILL.md` has line 63 for the stopped-`full` recheck footer, and line 64 for the incomplete-lens footer. Its footer text `/clew:review-design <level> <feature>` (same session) is wrong for a `recheck`. `references/footer.md` line 120 holds the stopped-`full` recheck footer. `tests/review-design/run.sh` has fixtures only for recheck after a stopped or a completed `full`. The new behaviour (recheck after an incomplete lens) needs a footer example and a fixture. Neither is in the list. Add `references/footer.md` and a `tests/review-design/fixtures/` folder. Also say that "step 7" and "step 5" are the numbers in the built files. In this doc, item 6 step 7 is the task template, and the pre-existing count is in step 10. Say how the rework is done, as the list says it must happen before stage 8.
Resolution: Rejected, the rework list is a starting point. Recorded as A32.

## F6: Probe 5 gives the parallel-reviewer rationale but runs only `quick`, and contradicts the Verification Plan and the probe intro
Status: rejected
Severity: low
Lens: quick-reviewer
Where: docs/designs/clew.md, "Fresh-eyes reviewers", pre-release probe 5; "Verification Plan", Pre-release check
Hunk: @@ -270,7 +270,7 @@ This is context isolation, not file system isolation: a reviewer can still read
Evidence: "a `full` review starts up to four reviewers in parallel, each reading the contract, and `claude -p` cannot answer a prompt" against "run `/clew:review-design quick` on a short design doc three times"; the Verification Plan still says "run on the plugin installed from the cache"
Suggested change: Make one of the three runs a `full` review. It is the A/B path under `claude -p --plugin-dir`, and the only one with parallel readers. Update the Verification Plan line and the probe intro ("install the plugin from the cache") to say that probe 5 also uses the `plugin-copy.sh` copy. Reword "a `## Not run (not counted)` line naming the contract path" to "a line under `## Not run (not counted)`", because the heading is not itself a line with a path.
Resolution: Rejected, the pass rule does not need a `full` run. Recorded as A33.

## F7: Footer and table text for the rerun is inconsistent and uses nested backticks
Status: rejected
Severity: low
Lens: quick-reviewer
Where: docs/designs/clew.md, "Navigation" table row "review incomplete"; item 6 step 10
Hunk: @@ -409,7 +410,7 @@ Setting a ticket `done` means changing its `Status:` line. (and @@ -740,13 +741,13 @@)
Evidence: "`/clew:review-design <level of the latest `quick` or `full` report>` (new session)" against item 6 step 10 "`/clew:review-design <source level>`" (no session named), while the built `skills/review-design/SKILL.md` line 64 says "(same session)"
Suggested change: The backticks around `quick` and `full` end the code span in the table cell. Write `/clew:review-design <source level>` and define "source level" in a sentence. Give the same session marker in the table, in step 10 and in `footer.md`.
Resolution: Rejected, deferred to the rework of the built files. Recorded as A34.

## F8: The pass and decision rules now need hand tallies that the harness does not record
Status: rejected
Severity: low
Lens: quick-reviewer
Where: docs/designs/clew.md, Goals, "Pass" and "Decision rule for `full`"; item 23; tests/eval/blind.py
Hunk: @@ -37,9 +37,9 @@ clew closes that gap. It covers the full cycle, keeps decisions with the user, g
Evidence: "The skill run and the baseline run of one fixture are paired by their order"; `blind.py` writes only `key.json` mapping `B<n>` to a tool, and the author "marks each B<n>" in `blind.md`
Suggested change: The rules need pooled rates, per-run pairing, and unions across three runs and two lists. The `quick` findings sit in both the `quick` list and the `full` list, so they are judged twice and may get different labels. Name a label file format, for example `labels.json` with run, tool and label. Judge the `quick` findings once and reuse their labels. Add a small tally script, or say the author tallies by hand.
Resolution: Rejected, the first evaluation is tallied by hand. Recorded as A35.
