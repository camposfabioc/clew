# Review: docs/designs/clew.md (quick, 2026-11-23-111333)

## F1: Reviewers must read files outside the project, and no probe checks that this works under default permissions
Status: accepted
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, "Fresh-eyes reviewers" (pre-release check, probes 1-4) and "Detailed Implementation Plan" item 15 and item 23
Evidence: "To build the path of a file of clew (the reviewer contract, a standard): join the skill's own folder with the relative path"; "A reviewer also receives absolute paths under the plugin folder, so every run uses `--plugin-dir` on the copy that `tests/eval/plugin-copy.sh` exports"; probe 3 runs "under a permission mode that would allow both actions (for example `acceptEdits` ...)".
Suggested change: The reviewer contract and the standards sit in the plugin cache or in a `/tmp` copy, outside the reviewed project. Every reviewer's first action is a `Read` of that path. I could not verify from the repo how Claude Code treats a subagent `Read` outside the project's working directories in default permission mode, or in `claude -p`, which the rule tests and the A/B runs use. If it is denied, every review comes back as `Incomplete review` and the doc never reaches `approved`. The probes only cover the main session (probe 1) and a permissive mode (probe 3). Add a probe 5: start `clew:quick-reviewer` from the installed plugin under the default permission mode and in `claude -p`, and confirm it reads `reviewer-contract.md`. If it fails, name the fallback now. Options are adding the plugin root as an additional directory, or having the skill pass the contract text inside the task. The second option conflicts with "paths only" and needs a decision.
Resolution: Design doc, "Fresh-eyes reviewers": added probe 5 (a reviewer reads a file outside the project, in the default permission mode and in `claude -p`), changed "four probes" to "five", and named the fallback (the skill copies the contract and the standard into `.scratch/<feature>/inputs/`). Verification Plan, "Pre-release check", updated to five probes.

## F2: The pre-release probes run last, after every stage that depends on them has been built
Status: accepted
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, "Build order" stage 8 and "Fresh-eyes reviewers" (pre-release check)
Evidence: "8. **A/B evaluation and pre-release check**: items 23 and 24, then the pre-release check"; "Neither is confirmed on clew's own plugin until the pre-release check."
Suggested change: Probes 1 to 3 test the premises of ADR-0005, decision 1 and all eleven agent files: `omitClaudeMd`, the `tools` limit and `../../references/` resolution. They need only `quick-reviewer` and one skill, which exist after stage 3. Run them at the end of stage 3, and keep the full check at stage 8. A failure found at stage 8 means reworking eleven agents and the text of every skill. A failure found at stage 3 means reworking one.
Resolution: Changed in form: the stages 3 to 7 are already built, so the stage did not move. Design doc, "Build order" stage 8: the pre-release check now runs before the A/B evaluation, because a failed probe invalidates the A/B runs.

## F3: A12's decision rule, "if quick is enough, `full` is the first thing to remove", cannot be answered by the planned measurement
Status: accepted
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, Goals ("Review skills are measured"), A12, item 23
Evidence: A12: "`full` is in v1 so that it can be measured against EGM's review. If the measurement shows `quick` is enough, `full` is the first thing to remove." Item 23 compares `full` only with `egm-review`, and the pass rule is "at least as many planted flaws as its baseline".
Suggested change: Nothing in the harness compares `full` with `quick`. Each fixture has one planted flaw, and `quick-reviewer` has lenses 6 to 8 for exactly those flaw types. A `full` that ties `egm-review` and a `quick` that catches the same four flaws give no reason to keep `full`. Add `quick` as a third arm in `blind.py` on the same fixtures, and state the rule. For example: `full` stays only if it catches planted flaws, or real-but-not-planted flaws, that `quick` misses in the same runs. Otherwise the decision rule in A12 has no data behind it.
Resolution: Design doc: Goals ("Decision rule for `full`"), A12 and item 23. The `full` blind list carries the `quick` findings as a third source, and `full` stays only if it catches planted or real flaws that `quick` misses in the same runs. `blind.py` already takes several sources, so no code change.

## F4: The pass rule is satisfied by ties at zero, is noisy per run, and has no clean control
Status: accepted
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, Goals ("Pass: in at least seven of the twelve runs ...") and item 23
Evidence: "the skill catches at least as many planted flaws as its baseline, and its false-alarm rate ... is not more than ten percentage points above the baseline's"; "four short design docs, each ... with one planted flaw".
Suggested change: With one flaw per document the count is 0 or 1, and `&gt;=` counts a run where both tools miss as a pass. A skill that finds nothing can score 7 of 12 on documents the baseline also misses. A false-alarm rate computed per run over a handful of findings moves by 10 to 33 points with one finding, so the 10-point margin is noise. Change the rule in three ways:
1. Count a run as a pass only if the skill catches the planted flaw, or the baseline does not catch it either and the skill catches a judged-real finding.
2. Compute the false-alarm rate over all findings pooled across the twelve runs, not per run.
3. Add one fixture with no planted flaw, so a false alarm can be seen on a sound document.

Also state that the author drafted the skill, reviews and hardens the fixtures, and judges the blind list. A reader should know this when weighing a pass.
Resolution: Design doc, Goals ("Labels", "Pass", "Judge") and item 23: a run passes when the skill catches the planted flaw, or both tools miss it and the skill has at least as many judged-real findings; the false-alarm rate is pooled across the twelve runs; the author also wrote the skills under test. Part 3 of the suggestion (a fifth fixture with no planted flaw) was not adopted: recorded as A26.

## F5: A finished review with a lens that did not run and nothing accepted has no row in `next` and no valid footer in the doc's own text
Status: accepted
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, "Design doc lifecycle and review levels" (diagram), "Navigation" (rule table), item 7 step 4
Evidence: Diagram: "no finding accepted ──► Status: approved". Item 7 step 4: "otherwise doc stays `reviewed` and the footer recommends `/clew:review-design recheck`". Recheck precondition: "The doc is `reviewed` and a `.before.md` copy exists". The `next` table row for `reviewed` covers only a stopped `full` run, or "all findings closed with at least one accepted, or tickets exist".
Suggested change: Take the path where a reviewer returned `Incomplete review` (`## Not run (not counted)` with a lens line, not the phase-1 stop line) and the user rejects or leaves open every finding. No `.before.md` exists, so `recheck` is not allowed. The doc is `reviewed`, no row of the `next` table matches, and the user gets "state not recognised". `skills/resolve/SKILL.md` step 5 already handles this ("a lens did not run and nothing was accepted: `Next:` the review command that runs it again"). The doc contradicts the skill in two places and omits the case from the table. Add a row to the Navigation table (`reviewed`, no `open` or `accepted`, a `Not run` line in the latest report: rerun the review that was incomplete). Correct item 7 step 4 and the diagram to say "no finding accepted and the report complete".
Resolution: Design doc: lifecycle diagram, item 7 step 4 and the "Navigation" table (new row "review incomplete"). `skills/next/SKILL.md` (rule 5b) and the `next` tests still cover only the stop line; not changed by this resolve.

## F6: Pre-existing findings in a recheck are dropped from every state the skills read
Status: accepted
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, "Design doc lifecycle" (`recheck` bullet), "Review report format", item 6 step 6.9
Evidence: "A recheck whose findings are all pre-existing counts as having no findings"; "Pre-existing problems found by a recheck go under a final heading `## Pre-existing (not counted)`, with no `Status:` line".
Suggested change: After a `quick` review, the recheck is a whole-document pass by `quick-reviewer`, and it can find a real `Blocker` in text the diff did not touch. As written the doc becomes `approved`, the finding has no `Status:`, and `resolve` and `next` never show it. Print the count of pre-existing findings in the footer and the log entry ("N pre-existing problems not counted, see &lt;report&gt;"), so that approval does not hide them. Or let the user choose in `resolve` to promote them to numbered findings.
Resolution: Design doc: "Design doc lifecycle" (recheck bullet), item 6 steps 6.3 and 10: the reply and the log entry state the number of pre-existing problems, above the footer. The option to promote them to numbered findings was not adopted: recorded as A27. `skills/review-design/SKILL.md` not changed by this resolve.

## F7: Items 25 to 28 and the "amendment ... is pending" claim describe work that is already in the repository
Status: accepted
Severity: low
Lens: quick-reviewer
Where: docs/designs/clew.md, "Fresh-eyes reviewers" and items 25 to 28
Evidence: "ADR-0002 as written does not list these additions; the amendment to ADR-0002 in the Detailed Implementation Plan is pending". `docs/adr/0002-main-session-decides-fresh-eyes-critique.md` already lists the recheck diff, the `inputs/` patches, the code root and the contract paths. `docs/adr/0004-...` and `0005-...` exist. `GLOSSARY.md` already has Ticket, Recheck, Lens, Seams, Footer and Feature log. Item 25 says "Add **Ticket** ...".
Suggested change: Mark items 25 to 28 as done, or remove the "pending" wording. In "ADRs cited in this document", add ADR-0004 and ADR-0005, which the design depends on. A fresh reviewer who follows the doc to ADR-0002 finds the opposite of what the doc says.
Resolution: Design doc: the "pending" sentence now says item 26 amends ADR-0002; decisions 1 and 5 cite ADR-0005 and ADR-0004; both added to "ADRs cited in this document". Items 25 to 28 are not marked as done: the doc does not track progress for any item.

## F8: ADR-0002 and ADR-0005 state as fact what the design doc says is unverified
Status: accepted
Severity: low
Lens: quick-reviewer
Where: docs/adr/0005-reviewers-as-registered-agents.md, first paragraph; docs/adr/0002-main-session-decides-fresh-eyes-critique.md, second Consequence; docs/designs/clew.md, "Fresh-eyes reviewers"
Evidence: ADR-0005: "Claude Code enforces both, so a reviewer cannot edit the design doc". ADR-0002: "The tool limit and `omitClaudeMd` are enforced by Claude Code". Design doc: "clew expects Claude Code ... to enforce two things ... Neither is confirmed on clew's own plugin until the pre-release check."
Suggested change: Reword the two ADR sentences to "is expected to enforce, to be confirmed by the pre-release check". ADR-0005's last Consequence already says it is unconfirmed, which contradicts its own first paragraph.
Resolution: docs/adr/0005-reviewers-as-registered-agents.md (first paragraph) and docs/adr/0002-main-session-decides-fresh-eyes-critique.md (second Consequence) now say that Claude Code is expected to enforce the tool limit and `omitClaudeMd`, to be confirmed by the pre-release check. The design doc was not changed for this finding.

## F9: The false-alarm definition and the run count differ between Goals and item 23
Status: accepted
Severity: low
Lens: quick-reviewer
Where: docs/designs/clew.md, Goals ("Review skills are measured") and item 23
Evidence: Goals: "false-alarm rate (rejected findings divided by all findings)" and "twelve runs in all". Item 23: "Run each document three times per skill and level, so twelve runs per level", with the labels "planted", "real but not planted" and "false alarm" (`tests/eval/README.md`).
Suggested change: Goals use "rejected", which is `resolve`'s word, while the harness uses "false alarm", and "real but not planted" is a third class. State in Goals that the rate is false alarms over all findings, and that a real-but-not-planted finding counts as neither a catch nor a false alarm. Also say that "twelve runs" is per skill and level: 12 for `quick`, 12 for `full` and 12 for `review-code`, so 36 runs plus baselines.
Resolution: Design doc, Goals: the false-alarm rate is false alarms over all findings, a real but not planted finding counts as neither a catch nor a false alarm, and the twelve runs are per skill and level.

## F10: `skill-creator` and "Cowork" are used without a definition
Status: accepted
Severity: low
Lens: quick-reviewer
Where: docs/designs/clew.md, item 23 and "Platform"
Evidence: "in `skill-creator`'s `evals.json` format"; "Claude Cowork is reported to read the same plugin package".
Suggested change: Add each to "Terms and sources" with one line: what it is, and why clew uses its format or mentions it. A new reader cannot look up either term in the doc, the glossary or the ADRs.
Resolution: Design doc, "Terms and sources": added `skill-creator` and Claude Cowork.

## F11: Item 3 is a numbered item for a file that is not built
Status: accepted
Severity: low
Lens: quick-reviewer
Where: docs/designs/clew.md, "Target Files to Create/Modify" item 3 (`skills/setup/SKILL.md`)
Evidence: "Reserved number ... **Proposed Changes**: None in v1."
Suggested change: Delete item 3 and keep its two moved pieces of advice in item 29, where they already appear. The "Reserved number" keeps a dead entry in a list that reviewers and implementers read as work to do. If the item number must stay stable for references, say that in one line instead of a full item.
Resolution: Design doc, item 3: reduced to one line that keeps the number.
