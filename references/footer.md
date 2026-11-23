# Navigation footer

Every flow skill except `next` ends its reply with this block. `next` prints its own table instead. `tdd` runs inside `implement` and writes no footer.

## Format

A horizontal rule, then:

```text
---
Next: <one command> (new session | same session)
Alternatives:
- <command> when <condition>
```

*   `Next:` names exactly one command, written as the user would type it, followed by `(new session)` or `(same session)`.
*   `Alternatives:` lists other commands, one per line, each followed by `when` and the condition under which it applies. If there is none, write `Alternatives: none`.
*   When no command applies (the feature is complete, or the user must fix a file by hand), write `Next: none` followed by the reason in the same line, for example `Next: none (feature complete)`.
*   The footer is the last thing in the reply. It carries no praise and no summary of what was done; that goes above it and in the feature log.
*   Recommend `(new session)` for `design`, `review-design`, `review-code`, `recheck` and `implement`, so that the next skill does not carry this conversation into a reviewer's task text or into the build.

## One example per skill

After `interview`:

```text
---
Next: /clew:design (new session)
Alternatives:
- /clew:interview when a decision is still open that you can answer now
```

After `design`:

```text
---
Next: /clew:review-design quick (new session)
Alternatives:
- /clew:review-design full when the design changes several modules
```

After `review-design`, findings reported:

```text
---
Next: /clew:resolve (same session)
Alternatives:
- /clew:review-design full when the review was quick and the design changes several modules
```

After `review-design`, no findings:

```text
---
Next: /clew:tickets (same session)
Alternatives:
- /clew:next when you want to see the state of every feature
```

After `resolve`, a design finding was accepted:

```text
---
Next: /clew:review-design recheck (new session)
Alternatives:
- /clew:resolve when a finding in the report is still open
```

After `resolve`, no design finding was accepted:

```text
---
Next: /clew:tickets (same session)
Alternatives: none
```

After `tickets`:

```text
---
Next: /clew:implement 01 (new session)
Alternatives:
- /clew:implement 02 when ticket 01 is blocked and 02 is not
```

After `implement`:

```text
---
Next: /clew:review-code 01 (new session)
Alternatives:
- /clew:implement 02 when you want to build the next ticket before reviewing this one
```

After `review-code`, findings reported:

```text
---
Next: /clew:resolve 01 (same session)
Alternatives: none
```

After `review-code`, no findings:

```text
---
Next: /clew:implement 02 (new session)
Alternatives:
- /clew:next when you want to see the state of every feature
```

After `resolve`, code fixed and committed:

```text
---
Next: /clew:review-code 01 recheck (new session)
Alternatives: none
```

After a `review-design recheck` that follows a `full` review stopped in phase 1, with no findings:

```text
---
Next: /clew:review-design full (new session)
Alternatives: none
```

After a `review-design recheck` whose source report has a lens that did not finish, with no findings (the source level is `quick` or `full`):

```text
---
Next: /clew:review-design quick (new session)
Alternatives: none
```

After the last ticket is `done`:

```text
---
Next: none (feature complete)
Alternatives: none
```
