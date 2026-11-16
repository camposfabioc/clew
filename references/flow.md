# The clew flow

"Main session" means the conversation where the user decides. "Fresh eyes" means a reviewer subagent with no conversation history that receives a closed list of files. Every arrow between commands is a command the user types; no skill runs the next one.

```text
 IDEA
  │
  ▼
 /clew:interview ........ main session ....► .scratch/<f>/brief.md
  │                                          (+ GLOSSARY.md, docs/adr/)
  ▼
 /clew:design ........... main session ....► docs/designs/<f>.md   Status: draft
  │
  ▼
 /clew:review-design quick | full .. fresh eyes ..► reviews/<date>-<level>.md
  │                                                 Status: reviewed
  ▼
 /clew:resolve .......... main session: user accepts or rejects each finding
  │    ├── nothing accepted ───────────────────────────────► Status: approved
  │    └── doc edited ──► /clew:review-design recheck .. fresh eyes
  │                           ├── nothing found ────────────► Status: approved
  │                           └── findings ──► /clew:resolve again
  ▼
 /clew:tickets .......... main session ....► tickets (ready, Blocked by)
  ▼
 ┌── for each ticket, in a NEW session ─────────────────────────────────┐
 │ /clew:implement <NN> ── runs tdd ──► tests + type check shown,       │
 │                                      commit; ticket: in-review       │
 │ /clew:review-code <NN> .. fresh eyes ..► reviews/<date>-code-<NN>.md │
 │    ├── no findings ───────────────────────────────► ticket: done     │
 │ /clew:resolve (only if findings)                                     │
 │    ├── nothing accepted ──────────────────────────► ticket: done     │
 │    └── code fixed, tests re-run, fix commit                          │
 │          ──► /clew:review-code <NN> recheck .. fresh eyes ..         │
 │                ├── nothing found ─────────────────► ticket: done     │
 │                └── findings ──► /clew:resolve again                  │
 └──────────────────────────────────────────────────────────────────────┘
  ▼
 feature complete

 /clew:next  (any time: reads the files above, says where each feature is
              and which command comes next)
```
