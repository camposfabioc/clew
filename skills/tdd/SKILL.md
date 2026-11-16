---
name: tdd
description: Test-driven development rules: write a failing test first, then the least code that passes it, one slice at a time, with the seams agreed with the user before any test. Use when building a feature or fixing a bug test-first, or when `implement` needs the rules of the loop.
---

# tdd

Test-driven development (TDD) is a loop: **red** (a test fails), then **green** (the least code that makes it pass). This file says what a test worth keeping looks like, where tests go and how the loop runs. It applies on every cycle: read it before the first test and come back to it when a test feels wrong, not after the work.

It names no language and no command. `implement` finds the project's test and type check commands; if you run without `implement`, find them in the project's own files and tell the user which you will use. Every path below is relative to this skill's folder.

Read first:

*   `../../references/tone.md`: how you talk with the user. It applies when you ask for seams and when you report a failure.

Then read `GLOSSARY.md` and `docs/adr/` of the project, if they exist, so that test names and interface names use the project's terms and respect its decisions.

## What a test is for

A test states a behavior that a caller can observe, and goes through the **public interface** that the caller uses. The code under it can be rewritten completely and the test still passes, as long as the behavior holds. A good test name reads as a sentence about a capability ("a user can check out a cart that has items"), not about a mechanism ("the checkout calls the payment service").

[tests.md](tests.md) has examples of good and bad tests. [mocking.md](mocking.md) says when a dependency may be replaced and how to keep the replacement honest.

## Seams

A **seam** is a place where a test can replace a dependency, such as a clock, a network client or a database. A test runs the real code through its public interface and replaces a dependency only at a seam.

**No test is written before the user has confirmed the seams.** You cannot test everything, and agreeing the seams first puts the effort on the paths that matter. Before the first test of a ticket:

1.  Name the public interface the ticket adds or changes.
2.  List the seams you propose, each with one line on what a test there catches and what it misses.
3.  Ask the user to confirm or change the list, under `tone.md`: name the seam you are least sure of.
4.  Write tests only at confirmed seams. If a later slice needs a seam that is not on the list, stop and confirm it first.

If the shape of the interface is itself in doubt (where a boundary belongs, how much it should expose), settle that with the user before you test it; a test fixes the interface in place.

## The loop

*   **Red before green.** Write one failing test. Run it and read the failure: it must fail because the behavior is missing, not because of a typo or a missing import. Then write only enough code to pass it. Add nothing for tests that do not exist yet.
*   **One slice at a time.** One seam, one test, one minimal change per cycle. Each test answers a question that the last cycle left open, so write the next test after you have seen the code from the last one.
*   **Run what you changed.** After each cycle run the new test and the tests near it; run the whole suite when `implement` asks for it.
*   **Do not refactor inside the loop.** Restructuring is left to the code review. If the code you just wrote is awkward, note it for the review and go on with the next slice.

## Anti-patterns

*   **Coupled to internals.** The test replaces the unit's own collaborators, calls private functions, or checks the result through a side channel such as a direct database query. The sign: the test breaks when the code is restructured and the behavior has not changed.
*   **Tautological.** The expected value is computed the same way the code computes it, so the test cannot disagree with the code. Expected values come from outside the code: a literal worked out by hand, an example in the design doc, a documented rule.
*   **All tests first.** Writing every test before any code tests an imagined shape, not the behavior the code ends up having. It also fixes the structure of the tests before you know the structure of the code. Work in slices.
*   **A test that cannot fail.** If you cannot say what change in the code would make it fail, delete it or rewrite it.
