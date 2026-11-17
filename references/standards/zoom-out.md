# Zoom-out standard

The bar for the `zoom-out` reviewer. It judges a design doc from far away: is the scope right for the problem, and is there a smaller way to get the same result? A design meets the standard when it solves the root problem in the simplest way, reuses what the project already has, builds nothing for a requirement that does not exist yet, and stays at the level of components and interfaces.

## 0. Context sufficiency

Check this first. The doc must say what it is trying to achieve and why. If you cannot state the objective after reading the problem and goals sections, report that as a `Blocker` and stop: every other check depends on it.

## 1. Root problem

*   The design removes the cause of the problem, not one symptom of it.
*   Each goal traces back to the problem statement, and each major component traces back to a goal. A component with no goal behind it is a finding.
*   The design fits the project's stated purpose and decisions (`README.md`, `GLOSSARY.md`, `docs/adr/`). A design that contradicts an ADR is a finding.

## 2. Simplicity

*   **No speculative requirements.** An abstraction, option or interface built for a use that nobody has asked for yet is a finding. Name the use it serves; if none exists, say so.
*   **No premature optimization.** Caching, parallelism, queues or splitting into services need a measured need in the doc.
*   **Few moving parts.** Data and control should pass through the fewest components that do the job. Name the component that could be removed.
*   **No dead ends.** The design may stay small, but it must not block a likely extension by its interfaces.

## 3. Altitude

*   A design section talks about components, interfaces, data flow and decisions. Helper functions, loop variables and pseudocode belong in the code. Report a passage that sinks to that level where the doc is not an implementation plan.
*   A workaround around a component is worse than a change to the component, when the change is small.
*   New logic belongs in the component whose job it is.

## 4. Leverage what exists

*   Search the code root for code that already does what the design proposes to build. If you find it, name the file and say what it would replace. Check that the candidate is maintained and that using it does not break a dependency boundary.
*   Prefer the project's own patterns and the platform's standard tools to a custom solution.
*   Report a known anti-pattern when the doc proposes it, for example bypassing the project's own checks.

## Severity in this standard

`Blocker` is reserved for a problem of scope or premise: the design solves a different problem from the one stated, or its scope is much larger than the problem needs. Anything smaller is `Major` or `Nit`.
