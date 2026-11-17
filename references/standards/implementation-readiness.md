# Implementation readiness standard

The bar for the `implementation-readiness` and `codebase-details` reviewers. A design doc that contains an implementation plan meets it when a competent engineer, new to the project, can carry out the plan and produce the intended change on the first attempt, without guessing, asking questions or taking a design decision of their own.

## The zero-decision rule

The plan leaves no design choice to the implementer. A choice the implementer would have to make is a finding: a format, a name, a signature, an order of steps, a dependency, the handling of an edge case. Each such choice is made in the plan and written there. Words that defer a choice ("as appropriate", "or similar", "TBD", "if needed") are findings unless the same sentence says who decides and when.

## Phases and checkpoints

The plan splits the work into phases. At the end of each phase the project is in a working state that can be tested, and the plan says which command or check shows it.

## What the plan states

Where it applies to the change, the plan states:

*   **File boundary.** Every file to create, modify or delete, by path relative to the repository root, so that a reviewer can tell whether a change falls outside the plan. A directory glob is allowed only for generated output whose names cannot be known in advance. If the plan lists files without saying which are created, modified or deleted, report that once, not once per path.
*   **Steps.** For each file, what changes: the fields, the function contracts, the format of data, the interface of anything external.
*   **Test plan.** The cases to test, including the failure and edge cases, and the command that runs them.

## Claims about existing code

Where the plan names a file, function, option or behavior as existing now, it is true of the code root. A reference to something that does not exist, or a description that the code contradicts, is a finding, and a `Blocker` when later readers would act on the false statement. A file the plan says it will create is not a finding for being absent.
