#!/usr/bin/env python3
r"""Shuffle the findings of several tools into one unlabeled list, for the author to judge.

  blind.py --out DIR [--seed N] [--split NAME=REGEX ...] NAME=FILE [NAME=FILE ...]

Each FILE is the findings text of one tool for one document or diff. A finding starts at a line
that matches the tool's REGEX; the default is the clew report format, `## F<n>: ...`. Give
`--split NAME=REGEX` for a tool whose findings look different, for example
`--split baseline='^###\s+[a-z]+-[0-9]+-[0-9]+'` for the EGM consolidated report. The clew headings
`## Pre-existing (not counted)` and `## Not run (not counted)` end a finding and are never one;
nor is any line that matches no REGEX. The tool's own finding id and the clew-only lines
`Status:`, `Lens:` and `Resolution:` are dropped from the blind list, so that the format does not
give the tool away; the author still sees the wording, which may. Writes
DIR/blind.md (findings B1, B2, ... in random order, no tool names) and DIR/key.json (B<n> -> tool).
The author marks each B<n> as a planted flaw, a real flaw that was not planted, or a false alarm,
and only then opens key.json.
"""
import argparse, json, pathlib, random, re, sys

ap = argparse.ArgumentParser()
ap.add_argument("--out", required=True)
ap.add_argument("--seed", type=int, default=0)
ap.add_argument("--split", action="append", default=[], metavar="NAME=REGEX")
ap.add_argument("pairs", nargs="+")
a = ap.parse_args()
default = re.compile(r"^##\s+F[0-9]+\b")
ends = re.compile(r"^##\s+(Pre-existing|Not run)\b")
pats = {}
for s in a.split:
    n, _, rx = s.partition("=")
    if not rx:
        sys.exit(f"expected NAME=REGEX, got {s!r}")
    pats[n] = re.compile(rx)

blocks = []
for pair in a.pairs:
    name, _, path = pair.partition("=")
    if not path:
        sys.exit(f"expected NAME=FILE, got {pair!r}")
    cur = None
    pat = pats.get(name, default)
    for line in pathlib.Path(path).read_text().splitlines():
        if ends.match(line):
            cur = None
        elif pat.match(line):
            cur = [name, [line]]
            blocks.append(cur)
        elif cur is not None:
            cur[1].append(line)
if not blocks:
    sys.exit("no finding matched the split pattern; check --split for each tool")

random.Random(a.seed).shuffle(blocks)
out = pathlib.Path(a.out); out.mkdir(parents=True, exist_ok=True)
key, text = {}, []
for i, (name, lines) in enumerate(blocks, 1):
    key[f"B{i}"] = name
    head = re.sub(r"^#+\s*", "", lines[0])
    head = head.split(": ", 1)[1] if ": " in head else head      # drop the tool's own finding id
    body = [l for l in lines[1:] if not re.match(r"^(Status|Lens|Resolution):", l)]   # clew-only lines
    text.append(f"## B{i}: {head}\n\n" + "\n".join(body).strip() + "\n")
(out / "blind.md").write_text("\n".join(text))
(out / "key.json").write_text(json.dumps(key, indent=2) + "\n")
print(f"{len(blocks)} findings -> {out}/blind.md (key in {out}/key.json)")
