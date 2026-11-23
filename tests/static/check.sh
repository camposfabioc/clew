#!/usr/bin/env bash
# Static checks for the plugin (design doc, "Verification Plan"). Deterministic, no `claude` needed.
# Usage: tests/static/check.sh      Exit status 0 when every check passes.
set -u
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root" || exit 1
fail=0
bad() { echo "FAIL $*"; fail=1; }

# Manifests are valid JSON.
for f in .claude-plugin/plugin.json .claude-plugin/marketplace.json; do
  python3 -m json.tool "$f" >/dev/null 2>&1 || bad "$f is not valid JSON"
done

# The evaluation files (design doc items 23 and 24) are valid JSON and name fixtures that exist.
for f in skills/*/evals/evals.json; do
  [ -f "$f" ] || continue
  python3 -m json.tool "$f" >/dev/null 2>&1 || { bad "$f is not valid JSON"; continue; }
  dir=$(dirname "$(dirname "$f")")
  for p in $(python3 -c 'import json,sys;[print(x) for e in json.load(open(sys.argv[1]))["evals"] for x in e.get("files",[])]' "$f"); do
    [ -f "$dir/$p" ] || bad "$f names $p, which does not exist"
  done
done

# Every reviewer exists, is listed in plugin.json and carries the isolation fields.
expected="quick-reviewer zoom-out inventive-catalyst comprehension design-critic structural style implementation-readiness codebase-details code-standards code-spec"
for name in $expected; do
  f="agents/$name.md"
  [ -f "$f" ] || { bad "$f is missing"; continue; }
  grep -qF "\"./agents/$name.md\"" .claude-plugin/plugin.json || bad "$f is not listed in plugin.json"
  head -n 12 "$f" | grep -qx 'name: '"$name" || bad "$f: frontmatter name is not $name"
  head -n 12 "$f" | grep -qx 'tools: \[Read, Grep, Glob\]' || bad "$f: tools is not [Read, Grep, Glob]"
  head -n 12 "$f" | grep -qx 'omitClaudeMd: true' || bad "$f: omitClaudeMd is not true"
done

# Every agent file is a registered agent and every registered path exists.
for f in agents/*.md; do
  grep -qF "\"./$f\"" .claude-plugin/plugin.json || bad "$f is not listed in plugin.json"
done
for p in $(python3 -c 'import json;print("\n".join(json.load(open(".claude-plugin/plugin.json")).get("agents",[])))'); do
  [ -f "$p" ] || bad "plugin.json names $p, which does not exist"
done

# Every ../../references/ path named in a SKILL.md exists (relative to the skill's folder).
for skill in skills/*/SKILL.md; do
  dir=$(dirname "$skill")
  for p in $(grep -ohE '\.\./\.\./references/[A-Za-z0-9_./-]+\.md' "$skill" | sort -u); do
    [ -f "$dir/$p" ] || bad "$skill names $p, which does not exist"
  done
done

# The two review standards exist, and the reviewers that use them name them.
for s in zoom-out implementation-readiness; do
  [ -f "references/standards/$s.md" ] || bad "references/standards/$s.md is missing"
done
grep -q 'standards/zoom-out.md' agents/zoom-out.md 2>/dev/null || bad "agents/zoom-out.md does not name standards/zoom-out.md"
for n in implementation-readiness codebase-details; do
  grep -q 'standards/implementation-readiness.md' "agents/$n.md" 2>/dev/null || bad "agents/$n.md does not name standards/implementation-readiness.md"
done

# The banned-word list in agents/style.md is the one in references/tone.md (the reviewer does not receive tone.md).
tone_words=$(grep -F 'Do not use:' references/tone.md | grep -o '"[^"]*"' | sort)
style_words=$(grep -F 'The list is:' agents/style.md | grep -o '"[^"]*"' | sort)
{ [ -n "$tone_words" ] && [ "$tone_words" = "$style_words" ]; } || bad "the banned-word list in agents/style.md differs from references/tone.md"

# The flow skills cannot be invoked by the model; tdd can.
for skill in skills/*/SKILL.md; do
  n=$(basename "$(dirname "$skill")")
  if [ "$n" = tdd ]; then
    grep -q '^disable-model-invocation: true' "$skill" && bad "$skill must stay model-invocable"
  else
    grep -q '^disable-model-invocation: true' "$skill" || bad "$skill must set disable-model-invocation: true"
  fi
done

[ $fail -eq 0 ] && echo "PASS static checks"
exit $fail
