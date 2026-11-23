# Reviewers are registered agents, one file each

Each fresh-eyes reviewer is one Claude Code agent file in `agents/`, registered in `plugin.json`, with read-only tools (`Read`, `Grep`, `Glob`) and `omitClaudeMd`. Claude Code is expected to enforce both (to be confirmed by the pre-release check), so a reviewer cannot edit the design doc and does not see the project's `CLAUDE.md`. Claude Code does not load `AGENTS.md` by itself, so the skill that starts a reviewer passes its path in the task.

## Considered Options

- Plain persona files run by a general-purpose subagent: one file per reviewer and nothing to register, but that subagent has every tool and loads `CLAUDE.md`, so isolation would rest on the prompt alone and nothing would stop a reviewer from editing the doc.
- A neutral persona file plus a thin Claude adapter per reviewer, as EGM does: the personas can be reused in another harness, but it is two files per reviewer to keep in step (eleven pairs), and v1 supports only Claude Code.

## Consequences

- Splitting each agent file in two later, to support another harness, is a change to every reviewer.
- Neither `tools` nor `omitClaudeMd` is confirmed on clew's own plugin until the pre-release check.
