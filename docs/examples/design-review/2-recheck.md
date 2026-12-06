# Review: docs/designs/clew.md (recheck, 2026-11-23-133119)

## F1: The lens that did not run is lost when a finding was accepted, and when a recheck is re-run
Status: accepted
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, "Design doc lifecycle and review levels" diagram; "Navigation" `next` table (new row); Detailed Implementation Plan item 7, step 4
Hunk: @@ -318,7 +323,10 @@ (also @@ -401,6 +409,7 @@ and @@ -737,7 +759,7 @@)
Evidence: "no finding accepted, a lens did not run ──────► stays reviewed (no .before.md copy exists, so no recheck: run that review again)". The `next` row requires "no `open` and no `accepted` finding". The recheck lens choice, unchanged in item 6, reads: "After a recheck, the next recheck uses the same level and the accepted lenses from the latest `resolve`."
Suggested change: The new handling covers only one case, a report with no accepted finding and a lens that did not run. It has two gaps.
  - **Lens not run, finding accepted.** The report has a `## Not run` lens and `resolve` accepts a finding. The doc goes to `recheck`. Recheck picks only `zoom-out` plus the lenses of accepted findings. The unrun lens never runs, and a clean recheck sets `approved`.
  - **Re-running a recheck.** The new `next` row sends a recheck-level report with a `Not run` lens to `/clew:review-design recheck`. That recheck chooses lenses from the accepted findings of the latest report, which is the recheck report itself. It has none, so the unfinished lens is not selected.
  - **Fix.** State that a lens listed under `## Not run` is added to the reviewer set of the next recheck. Alternatively, say that any `Not run` lens forces a re-run of `quick` or `full` before `approved` can be set.
  - **Wrong reason.** The claim "no `.before.md` copy exists" is also wrong when an earlier `resolve` left a copy. The `recheck` precondition only needs some copy, and the "highest file name" rule would then pick a stale one. Give a reason that does not depend on the copy.
Resolution: Design doc: lifecycle diagram, "Design doc lifecycle" recheck bullet, item 6 (recheck bullets, step 9, step 10) and item 7 step 4, and the "Navigation" row "review incomplete". Option B: a recheck copies every `## Not run (not counted)` line of its source report, never sets `approved` after one, and the next command is the review at the source level; the false reason "no `.before.md` copy exists" is removed. Built skills not changed here; listed in "Changes after build" (Build order).

## F2: The `full` decision rule has no threshold, and the fixtures cannot separate `full` from `quick`
Status: accepted
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, Goals, "Review skills are measured", the "Decision rule for `full`" bullet; A12; item 23
Hunk: @@ -35,9 +35,11 @@
Evidence: "`full` stays in v1 only if it catches planted flaws, or real but not planted flaws, that `quick` misses in the same runs (A12)."
Suggested change: Three decisions are left open, and the rule gates v1 scope.
  - **Quantity.** Say how much counts. The text reads as "at least one", and with nondeterministic runs one lucky catch keeps `full`.
  - **"The same runs".** `quick` and `full` runs on one fixture are separate runs. Say how they are paired, or compare over the pooled runs per fixture.
  - **Discrimination.** The four fixtures are unstated premise, undefined term, decision left open and missing file. Item 13 gives exactly those lenses (decisions left to the implementer, missing files, undefined terms) to `quick-reviewer`. No planted flaw tests what `full` adds, such as scope, structure or architecture. The rule therefore falls back on "real but not planted" findings. Eight lenses will almost always find more of those on a long doc, so the rule says little. At minimum, require a false-alarm cap for `full` against `quick`, and a minimum number of runs in which `full` found something `quick` missed. A fixture with a scope or structure flaw would be better, but A26 and the fixtures already built make that a cost to weigh.
Resolution: Design doc, Goals ("Decision rule for `full`") and A12: `full` stays only if, on at least two of the four fixtures, the union of its three runs holds a planted or judged-real finding that the union of the `quick` runs lacks, and its pooled false-alarm rate is within ten points of `quick`'s. The Goals also state that the fixtures do not test scope, structure or architecture. No fixture added.

## F3: The edits change files that are already built, and no item or stage says to rework them
Status: accepted
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, Goals "Pass" and "Decision rule" bullets; "Navigation" `next` table; item 6 step 10; Build order. Built files: tests/eval/README.md, skills/next/SKILL.md, skills/review-design/SKILL.md
Hunk: @@ -35,9 +35,11 @@ (also @@ -401,6 +409,7 @@ and @@ -737,7 +759,7 @@)
Evidence: The design now says "pooled across the twelve runs", "the `full` blind list also carries the findings of `quick`", a new `next` row for "review incomplete", and "the reply ... and its log entry state how many [pre-existing] problems". The built files still say the opposite:
  - `tests/eval/README.md`, "Pass rule": "the clew skill catches at least as many planted flaws as its baseline, and its false-alarm rate (false alarms divided by all findings) is not more than ten percentage points above the baseline's". It also has no third source for `full`.
  - `skills/next/SKILL.md` has rows up to `5b` and no "review incomplete" row.
  - `skills/review-design/SKILL.md` step 7 prints the finding counts, the report path and the reviewers, with no count of pre-existing problems.
  The design also lists `tests/next/run.sh` as "one fixture folder for each row of the `next` table".
Suggested change: Add the rework to the plan. Name the three built files, the new `next` fixture folder for the new row, and the rule change in `tests/eval/README.md`. A short "Changes after build" list or a ticket reference would do. A26 admits that "ticket 08 has already built" these files, but only as a reason not to add a fixture. Without the rework, the harness will score runs by a rule the Goals no longer state.
Resolution: Design doc, Build order: new list "Changes after build" names `tests/eval/README.md`, `skills/next/SKILL.md` with a new `tests/next/fixtures/` folder, `skills/review-design/SKILL.md`, `references/state.md` and `skills/resolve/SKILL.md`. The built files are not changed by this resolve.

## F4: Probe 5 does not test the path the A/B runs use, and its fail signal does not match what the skill reports
Status: accepted
Severity: medium
Lens: quick-reviewer
Where: docs/designs/clew.md, "Fresh-eyes reviewers", Pre-release check, probe 5 and its fallback
Hunk: @@ -260,20 +264,21 @@
Evidence: "(the plugin cache, or the `--plugin-dir` copy that the A/B runs use). In the scratch repository, run `/clew:review-design quick` ... with the plugin installed from the cache, once in the default permission mode and once with `claude -p`. Pass: the report is a review or `No findings.`, and not `Incomplete review` naming the contract path."
Suggested change: Fix three things.
  - **Missing `--plugin-dir` run.** The A/B harness runs `claude -p ... --plugin-dir "$p"` with the plugin outside the worktree (`tests/eval/README.md`). The probe installs from the cache only, so the reviewer's read of the contract under the `--plugin-dir` copy is never tested. Add a third run with `--plugin-dir`, or drop the parenthetical.
  - **Wrong fail signal.** The reviewer returns `Incomplete review: ...`, but `review-design` does not write that string into the report. Step 5 records the lens under `## Not run (not counted)` and tells the user. Make the pass criterion "no `## Not run` entry and findings or `No findings.`".
  - **Permission prompts.** In the default mode, a permission prompt for a read outside the project that the user accepts passes the probe as written. Eight reviewers would then each prompt in real use. State whether a prompt counts as a pass.
Resolution: Design doc, "Fresh-eyes reviewers", probe 5: three runs (cache in default mode, cache with `claude -p`, `--plugin-dir` copy with `claude -p`); pass means no `## Not run` line naming the contract path and findings or `No findings.`; a permission prompt for the read counts as a fail.

## F5: The pass rule leaves run pairing and an empty-findings case undefined
Status: accepted
Severity: low
Lens: quick-reviewer
Where: docs/designs/clew.md, Goals, the "Pass" bullet
Hunk: @@ -35,9 +35,11 @@
Evidence: "a run passes when the skill catches the planted flaw, or when both the skill and its baseline miss it and the skill has at least as many judged-real findings ... as the baseline"; "false-alarm rate (false alarms divided by all findings, pooled across the twelve runs ...)"
Suggested change: The per-run test compares a skill run with a baseline run. Each side has three runs per fixture, and the doc does not say which skill run is paired with which baseline run (for example, run k with run k). Say so. Also say what the false-alarm rate is when a tool returns no findings in all twelve pooled runs, since the division is then undefined.
Resolution: Design doc, Goals ("Pass"): skill and baseline runs are paired by order within a fixture, and a pool with no findings has a false-alarm rate of 0.

## F6: The Build order mixes creating items 23 and 24 with running them, and "ticket 08" is not defined in the doc
Status: accepted
Severity: low
Lens: quick-reviewer
Where: docs/designs/clew.md, Alternatives Considered A26; Build order stage 8
Hunk: @@ -583,6 +592,20 @@ and @@ -1049,7 +1071,7 @@
Evidence: A26: "which ticket 08 has already built". Stage 8: "the pre-release check ... first, because a failed probe invalidates the A/B runs, then items 23 and 24."
Suggested change: Items 23 and 24 are marked "(Create)", and A26 says they are built. The doc never defines "ticket 08", and tickets are local files that a new reader does not have. Say "built" in stage 8 and reword it as "run the pre-release check, then run the A/B evaluation". Drop the ticket number or say where it is recorded.
Resolution: Design doc, Build order stage 8 now says to run the pre-release check, then the A/B evaluation, and that items 23 and 24 are built; A26 no longer cites ticket 08.

## Pre-existing (not counted)

### The per-lens tally of rejected findings has no step that produces it
Severity: Nit
Where: docs/designs/clew.md, Goals, "Review skills are measured", last bullet; item 7 (`resolve`)
Pre-existing: yes
Evidence: "Findings that `resolve` rejects during real use are tallied per lens as an extra precision signal."
Suggested change: Neither item 7 nor the built `skills/resolve/SKILL.md` records a per-lens count. The log entry holds only counts of accepted, rejected and open. Either add the tally to `resolve`'s log entry, or remove the sentence from the Goals.
