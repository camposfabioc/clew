# Review: .scratch/clew/tickets/07-full-review.md (code-07, 2026-11-17-182931)

## F1: The stop marker line and the phase lists are restated in several files although state.md says to define a format once
Status: accepted
Severity: medium
Lens: code-standards
Where: `skills/review-design/SKILL.md`, step 4 (the "If the source report is `full` and holds the line ..." bullet) and step 5; `references/fresh-eyes.md`, "Running reviewers" bullet and "A `full` review that stops after phase 1"; `references/state.md`, "Not run" bullet
Evidence: Patch, SKILL.md step 4: "holds the line `- phases 2-4: not run, phase 1 reported a Blocker` under `## Not run (not counted)`"; step 5: "copy the line `- phases 2-4: not run, phase 1 reported a Blocker` into this report's ..."; the same literal is in `fresh-eyes.md` and `state.md`. The four-phase membership is written in `fresh-eyes.md` ("`full` has four phases (`zoom-out` and `inventive-catalyst`; `comprehension`; ...") and again in SKILL.md step 3. Rule departed from, `references/state.md` line 3: "The single definition of every path and state marker that clew skills read or write. A skill that needs a path or a format takes it from here and does not restate it."
Suggested change: Keep the literal marker line only in `state.md` (the "Not run" bullet) and have SKILL.md and `fresh-eyes.md` say "the stop line defined in `state.md`". Keep the phase membership in one place (SKILL.md step 3 or `fresh-eyes.md`) and refer to it from the other. This avoids drift in a string that skills match literally.
Resolution: references/fresh-eyes.md, skills/review-design/SKILL.md: the stop line is written only in references/state.md; SKILL.md and fresh-eyes.md refer to it; the phase membership is kept in SKILL.md step 3 and fresh-eyes.md and its merge ordering point to it.

## F2: The four-phase run and the merge criterion have no test
Status: accepted
Severity: medium
Lens: code-spec
Where: tests/review-design/run.sh (the `declare -A prompt=(...)` line) and tests/review-design/fixtures/ (only `full-stopped` and `recheck-after-stopped-full`)
Evidence: Criterion 1: "`/clew:review-design full` runs the four phases and writes one report". Criterion 4: "The merge step records every lens that raised a merged finding." The only `full` fixture is `full-stopped`, whose `files.txt` checks `- phases 2-4: not run, phase 1 reported a Blocker` and `Status: reviewed`. No fixture or check makes phases 2 to 4 run. None produces a merged finding with a `Lens:` line such as `Lens: comprehension, style`. A `full` run that skipped phases 2 to 4 or never merged would pass every test in the patch. The static check covers only criterion 3.
Suggested change: Add a `full` fixture (a draft doc with a few planted flaws and a sound scope) that expects a report with no `Not run` section and a `Lens:` line holding at least two names separated by `, `. Add a fixture with an undefined term that `comprehension` and `style` are likely to both flag, and assert the merged `Lens:` line. State in the fixture that the assertion is model-dependent, as `run.sh` already does.
Resolution: tests/review-design: new fixture full-complete checks that the reply names the reviewers of phases 2 to 4; skills/review-design/SKILL.md step 7 prints the reviewers that ran. Only criterion 1 is covered: the merged Lens: line is not tested, because a fixture cannot force two reviewers to raise the same defect.

## F3: The recheck's choice of reviewers (zoom-out plus accepted lenses) is not tested
Status: accepted
Severity: medium
Lens: code-spec
Where: tests/review-design/fixtures/recheck-after-stopped-full/.scratch/demo/reviews/2026-11-01-100000-full.md; its `files.txt` and `expected.txt`
Evidence: Criterion 2: "`recheck` after `full` always runs `zoom-out` plus the lenses of accepted findings". The fixture's only accepted finding has `Lens: zoom-out`. Its checks are `Next: /clew:`, the copied `Not run` line and `Status: reviewed`. They do not show which reviewers ran. The path that splits a merged `Lens:` line at the commas and starts each reviewer once has no test. Neither does the path where an accepted lens other than `zoom-out` is started.
Suggested change: Add a recheck fixture whose accepted finding has `Lens: design-critic, structural` and whose source report is a completed `full`. Assert in `expected.txt` or the log entry that `clew:design-critic` and `clew:structural` were started alongside `clew:zoom-out`. The skill's step 7 log entry, or its reply, would need to name the reviewers for the test to see them.
Resolution: tests/review-design: new fixture recheck-after-full-lenses (accepted Lens: design-critic, structural) expects clew:zoom-out, clew:design-critic and clew:structural in the reply; the reply names the reviewers that ran (SKILL.md step 7).

## F4: A `reviewed` doc whose latest report is a recheck that stayed `reviewed` because of the `Not run` line has no row in the `next` table, and the design doc says the opposite
Status: accepted
Severity: medium
Lens: code-spec
Where: skills/next/SKILL.md, row 6 of the rule table. docs/designs/clew.md, "Design doc lifecycle and review levels" (the `recheck` branches, "no findings ── Status: approved") and "Detailed Implementation Plan" item 6, step 9. Patch hunk: skills/review-design/SKILL.md `@@ -24,30 +24,41 @@`, step 6.
Evidence: The patch sets, in step 6, "neither does a `recheck` after a stopped `full` review, whatever it finds", and the footer is `Next: /clew:review-design full <feature>`. The design doc lifecycle says "recheck ──► ... ├── no findings ─────────────────────► Status: approved". `skills/next/SKILL.md` row 6 matches a `reviewed` doc only when "every finding of the latest design report is closed with at least one `accepted`, or tickets exist". The new state is a `reviewed` doc whose latest report is a recheck with no findings and a `Not run` line. A second state is a `reviewed` doc whose stopped `full` report was fully rejected. Neither matches any row. `next` answers `state not recognised` instead of recommending `/clew:review-design full`.
Suggested change: Two changes. (a) In the design doc, state that a recheck after a stopped `full` never approves: update the lifecycle diagram, item 6 step 9 and the `next` table with a row for "doc `reviewed`, latest design report has a `- phases 2-4: not run` line and no open finding" mapped to `/clew:review-design full` (new session). The patch is right to follow the ticket; the design doc is incomplete. (b) Add that row to `skills/next/SKILL.md` and a rule test for it, or record that the next ticket covers it. I could not tell from the ticket whether `next` is meant to be in this ticket's scope.
Resolution: Design change and code fix. docs/designs/clew.md: lifecycle diagram, the recheck bullet, the next table and item 6 steps 9 and 10 now say that a recheck after a stopped full never approves and the next command is full. skills/next/SKILL.md: new row 5b, placed before row 6 so that 'tickets exist' in row 6 does not take the state; fixture tests/next/fixtures/05b-stopped-full-no-findings, which failed before the row was added.

## F5: Numbering order is undefined for a recheck after `full`
Status: accepted
Severity: low
Lens: code-standards
Where: `references/fresh-eyes.md`, "From reviewer output to report blocks", the numbering paragraph (hunk `@@ -75,7 +80,7 @@`)
Evidence: "With two reviewers, a block of the first reviewer in the table's order (`code-standards` before `code-spec`) goes before a block of the other at the same severity." The patch adds the ordering rule for eight reviewers only inside "Merging in a `full` review". A `recheck` after `full` starts `zoom-out` plus up to seven accepted lenses (`SKILL.md` step 4) and never merges.
Suggested change: Reword the sentence to cover any number of reviewers ("a block of the reviewer that comes first in the table's order goes first at equal severity"). Alternatively, state in step 4 of SKILL.md that a recheck numbers its blocks in the table's order.
Resolution: references/fresh-eyes.md, numbering paragraph: ties at equal severity follow the phase order of step 3 of review-design for a full review and a recheck after one, and code-standards before code-spec in a code review (phase order instead of the table's order, so that merge and numbering use one order).

## F6: `style.md` copies the banned-word list and tells the reviewer to read a file it does not receive; `tone.md` still says the reviewer reads the list
Status: accepted
Severity: low
Lens: code-standards
Where: `agents/style.md`, "Before you review"; `references/tone.md` line 8 (read in the working tree, not touched by the patch, but now inaccurate); `references/fresh-eyes.md` table row for `style`
Evidence: `style.md`: "The words that `references/tone.md` forbids ... The list is: "seamless", "seamlessly", "robust", ...". The table gives `style` only "the design doc". `tone.md`: "The `style` reviewer reads this list."
Suggested change: Say in `tone.md` that `agents/style.md` carries a copy (and keep the two in step), or put the list in a file under `references/standards/` that `style` receives, as `zoom-out` and `implementation-readiness` do. In `style.md`, do not describe `tone.md` as something the reviewer reads.
Resolution: references/tone.md line 8 says that agents/style.md carries a copy of the list, to be kept in step; agents/style.md no longer describes tone.md as a file the reviewer reads.

## F7: The new `Next:` bullet in `review-design` departs from the format of its sibling bullets and from the footer example
Status: accepted
Severity: low
Lens: code-standards
Where: `skills/review-design/SKILL.md`, step 7, the bullet "no findings, a `recheck` after a stopped `full` review"; `references/footer.md`, new example
Evidence: Patch: "`Next: /clew:review-design full <feature>` (new session), because ..." The sibling bullets put the session marker inside the backticks: "`Next: /clew:resolve (same session)`". The new example in `footer.md` shows `Next: /clew:review-design full (new session)`, with no `<feature>`.
Suggested change: Write `Next: /clew:review-design full <feature> (new session)` inside one pair of backticks, and make the `footer.md` example use the same command text.
Resolution: skills/review-design/SKILL.md step 7: the session marker is inside the backticks. references/footer.md left as is: every example there omits the feature.

## F8: `agents/zoom-out.md` joins two paragraphs with no blank line
Status: accepted
Severity: low
Lens: code-standards
Where: `agents/zoom-out.md`, "Before you review" (hunk `@@ -0,0 +1,35 @@`)
Evidence: "...return the incomplete-review line from the contract and nothing else.\nThe task also names the zoom-out standard, ..." The next line follows directly. In `agents/quick-reviewer.md`, `agents/code-standards.md` and the other new agents, each paragraph is separated by a blank line.
Suggested change: Insert a blank line before "The task also names the zoom-out standard".
Resolution: agents/zoom-out.md: blank line added before 'The task also names the zoom-out standard'.

## F9: `tests/static/check.sh` has a one-item loop and a second hard-coded list of the agents
Status: accepted
Severity: low
Lens: code-standards
Where: `tests/static/check.sh`, the `for n in zoom-out; do ... done` line and the `expected="quick-reviewer zoom-out ..."` line
Evidence: "for n in zoom-out; do grep -q 'standards/zoom-out.md' ...; done"; the comment says "The eleven reviewers exist". The check after it ("Every agent file is a registered agent") already covers `plugin.json` against `agents/*.md`.
Suggested change: Replace the one-item loop with a single `grep` line. Drop the count from the comment, or derive the list from `agents/*.md`, so adding a reviewer does not need an edit in two places. I could not judge whether the ticket meant `tests/static/` to be in scope; it is not in the ticket's scope list.
Resolution: tests/static/check.sh: the one-item loop is one grep and the comment no longer counts the reviewers. The explicit list of reviewers stays: it is what detects a deleted agent file.

## F10: `tests/review-design/run.sh` hard-codes the prompt for each fixture in the script, and the recheck fixture's `expected.txt` is nearly empty
Status: accepted
Severity: low
Lens: code-standards
Where: `tests/review-design/run.sh`, the `declare -A prompt=(...)` line; `tests/review-design/fixtures/recheck-after-stopped-full/expected.txt`
Evidence: `declare -A prompt=( [full-stopped]="/clew:review-design full demo" [recheck-after-stopped-full]="/clew:review-design recheck demo" )`; with `set -u`, a new fixture without an entry aborts the run. `expected.txt` holds only `Next: /clew:`. The existing `tests/next/run.sh` takes everything from the fixture folder, and its `expected.txt` lines are exact.
Suggested change: Put the prompt in a file in each fixture (for example `prompt.txt`) so a new fixture needs no script edit. Make the recheck `expected.txt` line specific, for example `Next: /clew:review-design full`, or say in a comment why the exact command cannot be asserted when the recheck may return findings.
Resolution: tests/review-design: the prompt is in prompt.txt in each fixture and run.sh reads it; the declare -A prompt line is removed.

## F11: The `recheck-after-stopped-full` fixture does not check the footer that the patch specifies
Status: accepted
Severity: low
Lens: code-spec
Where: tests/review-design/fixtures/recheck-after-stopped-full/expected.txt
Evidence: `Next: /clew:` (the whole file). The patch adds a footer rule, "`Next: /clew:review-design full <feature>` (new session)", and a `footer.md` example for it.
Suggested change: Set `expected.txt` to `Next: /clew:review-design full`. A skill that ended with `/clew:resolve` or `/clew:tickets` would otherwise pass this fixture on the footer.
Resolution: tests/review-design/fixtures/recheck-after-stopped-full/expected.txt is now 'Next: /clew:review-design full'. run.sh's header notes that this holds only while the recheck finds nothing in its one-line edit.

## F12: A `full` run stopped after phase 1 is not merged, although the merge section says "after all the phases that ran"
Status: accepted
Severity: low
Lens: code-spec
Where: skills/review-design/SKILL.md `@@ -24,30 +24,41 @@`, step 3 `full` ("After phase 4, merge duplicates once"). references/fresh-eyes.md `@@ -89,10 +94,23 @@`, "Merging in a `full` review" ("After all the phases that ran") and "A `full` review that stops after phase 1".
Evidence: The skill merges only "After phase 4" and sends a stopped run straight to step 5. `fresh-eyes.md` says the merge runs "After all the phases that ran". Phase 1 has two reviewers, `zoom-out` and `inventive-catalyst`, which can both raise the same `Blocker` on one section. In the stopped case it is unclear whether these are merged, and whether `Lens:` then lists both.
Suggested change: Say in the skill, in step 3, that the merge also runs on a stopped run (over phase 1's findings), or say in `fresh-eyes.md` that a stopped run is not merged. Use one wording in both files.
Resolution: skills/review-design/SKILL.md step 3 (item 1) merges duplicates also when the run stops after phase 1; references/fresh-eyes.md says 'phase 4, or phase 1 in a run that stopped there' and the stop section says the phase 1 findings are merged.

## F13: The unchanged "do not drop" rule in `fresh-eyes.md` now conflicts with the merge, which does not show the other blocks of a group
Status: accepted
Severity: low
Lens: code-spec
Where: references/fresh-eyes.md, "Running reviewers", the bullet "Do not edit, reorder, reword or re-rate a reviewer's findings, and do not drop one." The patch added "Merging in a `full` review" below it. The bullet is outside the changed hunks (`@@ -58,11 +63,11 @@`). The patch's merge text is at `@@ -89,10 +94,23 @@`.
Evidence: The merge section says "The other blocks of the group are not shown." The ticket and the design doc say the merge is "without dropping, rewording or re-rating". The bullet still says "do not drop one" with no exception. The `Suggested change:` and `Evidence:` of the shown-less blocks are lost when they differ from the kept block.
Suggested change: Add "except the duplicates that the merge in a `full` review removes" to the bullet. Or have the merge keep the other blocks' `Suggested change:` text in the merged block. The design doc's "drop none" can then be read as "no lens and no finding is lost".
Resolution: references/fresh-eyes.md, 'Running reviewers': the bullet now reads 'and do not drop one, except the duplicates that the merge in a full review removes'.

Fix commit: ffe78e3b052e269ea0e1aa0d830680e3ff8d6ccf
