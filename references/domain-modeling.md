# Domain modeling

Rules for the glossary and the ADRs. `interview` uses them while it asks questions; `resolve` uses them when a finding exposes a missing term or a rejected finding might deserve an ADR. Write both files down when a decision lands, not in a batch at the end.

## Files

*   `GLOSSARY.md` at the repository root holds the project's terms. clew v1 uses one glossary per repository.
*   `docs/adr/` holds the architecture decision records, one file `NNNN-slug.md` each.

Create each file when there is something to put in it. If `GLOSSARY.md` does not exist, create it when the first term is settled; if `docs/adr/` does not exist, create it when the first ADR is written.

## Keeping the glossary

### Entry format

```text
**<Term>**:
<One or two sentences: what it is.>
_Avoid_: <synonym>, <synonym>
```

A new glossary starts with `# <project name>`, one or two sentences on what the project is, and a `## Language` heading. Terms go under it, in groups (`### <Group>`) when clusters appear.

*   Pick one word for each concept and list the rivals under `_Avoid_`.
*   Define what the thing is, not what it does. Two sentences at most.
*   Keep only terms that belong to this project. General programming words (timeout, retry, error type) stay out.
*   Keep implementation details out. The glossary is not a spec and not a scratch pad.

### When to add or change a term

*   **A term settles.** The user and you agree on a word for a concept: add the entry now and tell the user.
*   **A term conflicts with the glossary.** The user uses a word that the glossary defines differently or lists under `_Avoid_`: say so at once and ask which meaning holds.
*   **A term is fuzzy or overloaded.** The user uses one word for two things, or two words for one: propose a single precise term and ask.
*   **A claim about the domain may not match the code.** Read the code. If it contradicts the user, show the contradiction and ask which one is right.
*   **A relationship is unclear.** Make up a concrete scenario that probes the boundary between two concepts and ask what should happen. Scenarios expose edges that definitions hide.

A changed definition needs the user's agreement before the entry is edited.

## Writing ADRs

An ADR records a decision and the reason for it. Offer one only when all three of these are true:

1.  **Hard to reverse.** Changing the decision later costs real effort.
2.  **Surprising without context.** A future reader would wonder why it was done this way.
3.  **The result of a real trade-off.** There were genuine alternatives, and one was chosen for specific reasons.

If one is missing, write no ADR. The decision goes into the brief or the design doc instead. Offer the ADR to the user and write it after the user says yes: the decision is the user's, and so is the choice to record it.

### Format

File `docs/adr/NNNN-slug.md`. `NNNN` is the highest number in `docs/adr/` plus one, with four digits; the slug is lower case with hyphens.

```text
# <Short title of the decision>

<One to three sentences: the context, what was decided, and why.>
```

That is a complete ADR. Add a section only when it carries something that the paragraph cannot:

*   `## Considered Options`: the rejected alternatives, when they are worth remembering.
*   `## Consequences`: downstream effects that are not obvious.
*   A `Status:` line (`proposed | accepted | deprecated | superseded by ADR-NNNN`) when a decision is being revisited.

### Conflicts with existing ADRs

Before relying on an ADR, read it. If the user's decision, or a finding, contradicts one, name the ADR and say what conflicts, in a form such as: "This contradicts ADR-0002 (fresh eyes critique), which says X." Ask whether to keep the ADR, supersede it or drop the new idea. Never override an ADR silently.
