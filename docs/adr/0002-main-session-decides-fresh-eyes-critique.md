# The main session decides, fresh eyes critique

Every decision is made by the user in the main session, and every critique of a design or of code comes from fresh eyes: a reviewer in a fresh context that sees only files on disk. Implementation also runs in a fresh session per ticket. A reviewer that saw the conversation shares the assumptions the user and the agent normalised together, so a same-context review is not a review; we accept the extra token cost of fresh contexts to get it. (This is the core idea of Google's Elephant-Goldfish Model; we use our own plain terms so readers need not know EGM.)

## Consequences

- A fresh-eyes reviewer receives a closed list of inputs: the design doc, the glossary, the ADRs, `AGENTS.md` and the code (plus the ticket and diff when reviewing code). It never receives the conversation, the feature log or the brief. Excluding the brief is deliberate: a decision that lives only in the brief is missing from the design doc, and the reviewer flagging it is the point.
- Anything a reviewer needs to judge a choice must therefore be written into the design doc, the glossary or the ADRs, never left only in the conversation or the brief.
- A harness with no way to spawn a fresh-context subagent cannot run the review skills; they stop rather than fall back to a same-context review.
