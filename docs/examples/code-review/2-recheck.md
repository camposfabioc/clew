# Review: .scratch/clew/tickets/07-full-review.md (code-07-recheck, 2026-11-17-194801)

## F1: The patch makes tone.md say the `style` reviewer does not read the banned-word list, which contradicts the design doc, and the design doc needs the change
Status: accepted
Severity: medium
Lens: code-spec
Where: references/tone.md, "No promotional words" bullet; agents/style.md, "Before you review" paragraph. Design doc: "Detailed Implementation Plan" item 18 and the item 13 table row for `style.md`.
Hunk: references/tone.md `@@ -5,7 +5,7 @@`; agents/style.md `@@ -12,7 +12,7 @@`
Evidence: The patch writes in tone.md "The `style` reviewer does not receive this file: `agents/style.md` carries a copy of the list, which must be kept in step with this one." The design doc, item 18, says "The `style` reviewer reads this list." The item 13 row says "the banned words in `references/tone.md`". The "Fresh-eyes reviewers" table gives `style` only the design doc (plus `AGENTS.md`, `GLOSSARY.md` and `docs/adr/`), so it cannot read `tone.md` under ADR-0002's closed input list. The frontmatter `description` of agents/style.md still says "the banned words of references/tone.md". That line is outside the diff, and the patch now makes it inconsistent with the body.
Suggested change: The patch is right to copy the list into `style.md`: the design doc cannot hold as written, because item 18 contradicts the reviewer input table and ADR-0002. Change item 18 and the item 13 row to say that `agents/style.md` carries a copy of the list and `tone.md` names that copy. Reword the `style.md` frontmatter `description` the same way. Without these edits the design doc and `tone.md` disagree, and the next design review will report it.
Resolution: Accepted as a code fix and a design change. agents/style.md: `description` says the banned list is a copy of the one in references/tone.md. docs/designs/clew.md: item 18 (tone.md) says `style` does not receive the file and `agents/style.md` carries a copy; the item 13 row for `style.md` says the same. No code behavior changed. Design doc stays `reviewed`.

## F2: The banned-word list is now copied into agents/style.md with no check that keeps it in step
Status: accepted
Severity: low
Lens: code-standards
Where: agents/style.md, "Before you review"; references/tone.md, "No promotional words"
Hunk: @@ -12,7 +12,7 @@ You are a reviewer with fresh eyes (agents/style.md); @@ -5,7 +5,7 @@ Rules for every skill that talks with the user (references/tone.md)
Evidence: tone.md now reads "`agents/style.md` carries a copy of the list, which must be kept in step with this one." Nothing enforces this. `tests/static/check.sh` already guards other cross-file duplications, for example `grep -q 'standards/zoom-out.md' agents/zoom-out.md`.
Suggested change: Add one line to `tests/static/check.sh` that fails when the quoted list in `agents/style.md` differs from the one in `references/tone.md`. Otherwise the "kept in step" rule is a comment only. The `description:` line of `agents/style.md` still says "the banned words of references/tone.md", a file the reviewer does not receive. It can stay as the source of the list, but consider saying so.
Resolution: Accepted as a code fix. tests/static/check.sh: new check that fails when the quoted list in agents/style.md differs from the one in references/tone.md. The `description` of agents/style.md now names the list as a copy (see F1).

## F3: The recheck footer in review-design names `<feature>`, but footer.md and the sibling bullets do not
Status: accepted
Severity: low
Lens: code-standards
Where: skills/review-design/SKILL.md, step 7 "Close", the bullet "no findings, a `recheck` after a stopped `full` review"
Hunk: @@ -57,8 +57,8 @@ Reply in the user's language. Every file you write is in English.
Evidence: Patch line: "`Next: /clew:review-design full <feature> (new session)`". The footer.md example for the same case reads "Next: /clew:review-design full (new session)". The sibling bullets are "`Next: /clew:resolve (same session)`" and "`Next: /clew:tickets (same session)`", with no feature slug.
Suggested change: Drop `<feature>` from the patched bullet so it matches `references/footer.md`. Alternatively, put the slug in the footer.md example. The static fixture `recheck-after-stopped-full` checks only the prefix `Next: /clew:review-design full`, so it passes either way. The last bullet of the same list (`/clew:review-design <level> <feature>` (same session)) keeps the command outside the code span. I did not judge it, because the patch does not touch it.
Resolution: Accepted as a code fix. skills/review-design/SKILL.md, step 7: `<feature>` dropped from the footer `Next: /clew:review-design full (new session)`, as in references/footer.md.

## F4: Grammar slip in a comment of tests/static/check.sh
Status: accepted
Severity: low
Lens: code-standards
Where: tests/static/check.sh, the comment above `expected=`
Hunk: @@ -12,7 +12,7 @@ for f in .claude-plugin/plugin.json .claude-plugin/marketplace.json; do
Evidence: "# Every reviewer exists, are listed in plugin.json, and carry the isolation fields."
Suggested change: Write "Every reviewer exists, is listed in plugin.json and carries the isolation fields." The ticket asks for `tools: [Read, Grep, Glob]` and `omitClaudeMd: true` on every agent file; the comment's wording should match.
Resolution: Accepted as a code fix. tests/static/check.sh: comment now reads "Every reviewer exists, is listed in plugin.json and carries the isolation fields."

## F5: The tie-break rule for numbering a merged report is given only as "the one given there"
Status: accepted
Severity: low
Lens: code-standards
Where: references/fresh-eyes.md, "Merging in a `full` review", last bullet
Hunk: @@ -104,13 +104,13 @@ A report with no numbered findings has the line `No findings.` under the title (
Evidence: "Number the blocks as above, most severe first; the order at equal severity is the one given there."
Suggested change: "There" has no clear referent (the previous bullet or the numbering paragraph above). Either delete the bullet, because the numbering paragraph in "From reviewer output to report blocks" already covers a `full` review, or write "the order at equal severity is the one in 'From reviewer output to report blocks'".
Resolution: Accepted as a code fix. references/fresh-eyes.md: the last bullet of "Merging in a `full` review" is deleted; the numbering paragraph in "From reviewer output to report blocks" already covers a `full` review.

## F6: The patch adds "the reviewers that ran" to the reply of `review-design`, and neither the ticket nor the design doc asks for it
Status: accepted
Severity: low
Lens: code-spec
Where: skills/review-design/SKILL.md, step 7 "Close", the "Print ..." bullet
Hunk: `@@ -57,8 +57,8 @@`
Evidence: The patch adds "Print the number of findings by severity, the report path and the reviewers that ran (their `clew:` names)". The design doc, item 6 step 10, lists only "Log entry; footer ...". The ticket scope lists the `full` branch, the eight agents and the two standards. The comment in tests/review-design/run.sh gives the reason: "The reply names the reviewers that ran, so `expected.txt` can check which ones started".
Suggested change: Either keep it and add the line to item 6 of the design doc (the reply names the reviewers that ran), or take it out and have the tests read the report instead. The change is small, but a skill's output was changed so that a test could pass, and the design doc does not record it.
Resolution: Accepted; the line is kept and the design doc records it. docs/designs/clew.md, "Detailed Implementation Plan" item 6 step 10: the reply names the reviewers that ran (their `clew:` names), so that a rule test can check which ones started. Design doc stays `reviewed`; no code changed.

## F7: The `full-complete` test never checks that phase 1 ran
Status: accepted
Severity: low
Lens: code-spec
Where: tests/review-design/fixtures/full-complete/expected.txt
Hunk: `@@ -0,0 +1,6 @@` (new file)
Evidence: The file lists `clew:comprehension`, `clew:design-critic`, `clew:structural`, `clew:style`, `clew:implementation-readiness` and `clew:codebase-details`. `clew:zoom-out` and `clew:inventive-catalyst` are missing. The criterion is "`/clew:review-design full` runs the four phases and writes one report". The test passes even if phase 1 is skipped.
Suggested change: Add `clew:zoom-out` and `clew:inventive-catalyst` to `expected.txt`. `recheck-after-full-lenses` already asserts `clew:zoom-out` the same way.
Resolution: Accepted as a code fix. tests/review-design/fixtures/full-complete/expected.txt: added `clew:zoom-out` and `clew:inventive-catalyst`.

## F8: The `recheck-after-full-lenses` test passes if the recheck starts more reviewers than the criterion allows
Status: accepted
Severity: low
Lens: code-spec
Where: tests/review-design/fixtures/recheck-after-full-lenses/expected.txt, with run.sh
Hunk: `@@ -0,0 +1,3 @@` (new file)
Evidence: The criterion says "`recheck` after `full` always runs `zoom-out` plus the lenses of accepted findings". The fixture's only accepted finding has `Lens: design-critic, structural`. `expected.txt` lists `clew:zoom-out`, `clew:design-critic` and `clew:structural`, and `run.sh` can only assert that a line is present. A recheck that starts all eight lenses would pass.
Suggested change: Add a way to assert absence, for example a `forbidden.txt` that `run.sh` greps for, with `clew:comprehension`, `clew:inventive-catalyst`, `clew:style`, `clew:implementation-readiness` and `clew:codebase-details`.
Resolution: Accepted as a code fix. tests/review-design/run.sh reads an optional `forbidden.txt`; new tests/review-design/fixtures/recheck-after-full-lenses/forbidden.txt lists the five lenses that must not start.

Fix commit: 99b4d26ea8fc954f77f8ba969f4a3eb8e44552de
