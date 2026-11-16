# Standalone skillset, derived from EGM and Matt Pocock's skills

We write our own skills, adapted from google/elephant-goldfish-model and mattpocock/skills with attribution, instead of a thin orchestration layer that calls both plugins installed side by side. Orchestrating would tie us to two upstreams that change independently and to file conventions (such as `discussion_summary.md`) that neither promises to keep; owning the text lets us change the flow freely.

## Consequences

- Upstream improvements do not reach us automatically; we port them by hand when we want them.
- License obligations of both sources apply to the derived files.
