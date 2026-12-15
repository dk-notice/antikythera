#!/usr/bin/env python3
"""What keeping the docs costs, measured per step, for `/workflow-retro`.

    scripts/doc-upkeep.py                 # steps merged since state.md's "Last workflow retro"
    scripts/doc-upkeep.py --since 2026-12-13
    scripts/doc-upkeep.py --reports       # also print each fact-check agent's report

Two tables, so a retro compares the same numbers each time (first used by the 2026-12-14
retro, which wrote these counts by hand):

1. From git, per step merge on main ("Step NN: ..."): files changed outside docs, docs
   changed, feature pages changed, and of those the pages where only the "Files" section
   changed (pure upkeep when code moves).
2. From this project's Claude Code transcripts (~/.claude/projects/, sessions titled
   "Step NN..."), each step session's cost split by phase. Phases are cut at the session's own
   commits: "plan" until the first code edit, then each stretch is named by the commit that
   ends it (code, docs, fixes for "review and fact-check fixes", state for "state.md"),
   "land" after `land.py`. The fact-check and other agents are counted on their own.
   Cost is in units of one fresh input token: a cache write counts 2, a cache read 0.1 and an
   output token 5, roughly their relative prices, so shares compare across sessions. Rough by
   design: a stretch that mixes work is named by its commit.

Sorting the fact-check's findings into mechanical (paths, places, step numbers) and about what
the code does still needs reading them: `--reports` prints them for that. Reads only; changes
nothing. Transcripts stay on this machine and are never committed.
"""
import argparse
import collections
import datetime
import json
import re
import subprocess
from pathlib import Path


def git(*args):
    return subprocess.run(["git", *args], capture_output=True, text=True, cwd=root).stdout


# The main checkout, even from a worktree: transcripts are filed under its path.
root = Path(subprocess.run(["git", "rev-parse", "--path-format=absolute", "--git-common-dir"],
                           capture_output=True, text=True).stdout.strip()).parent
parser = argparse.ArgumentParser()
parser.add_argument("--since", help="YYYY-MM-DD (default: state.md's last workflow retro)")
parser.add_argument("--reports", action="store_true", help="print the fact-check reports")
args = parser.parse_args()
since = args.since
if not since:
    found = re.search(r"Last workflow retro: (\d{4}-\d\d-\d\d)", (root / "state.md").read_text())
    since = found.group(1) if found else "30 days ago"

# 1. Git.
print(f"Steps merged into main since {since}\n")
print(f"{'step':>5} {'code':>5} {'docs':>5} {'pages':>6} {'Files only':>11}")
# Git reads a bare date as that day at the current time: pin it to midnight.
start = f"{since} 00:00" if re.match(r"\d{4}-\d\d-\d\d$", since) else since
merges = git("log", "main", "--first-parent", "--merges", f"--since={start}", "--reverse",
             "--format=%H %s").splitlines()
for line in merges:
    sha, subject = line.split(" ", 1)
    step = re.match(r"Step (\w+):", subject)
    if not step:
        continue
    changed = git("diff", "--name-only", f"{sha}^1", sha).split()
    docs = [f for f in changed if f.endswith(".md")]
    pages = [f for f in docs if f.startswith("docs/features/")]
    files_only = 0
    for page in pages:
        heading, sections = {}, set()
        current = "(top)"
        for no, text in enumerate(git("show", f"{sha}:{page}").splitlines(), 1):
            if text.startswith("## "):
                current = text[3:].strip()
            heading[no] = current
        diff = git("diff", "-U0", f"{sha}^1", sha, "--", page)
        for hunk in re.finditer(r"^@@ -\d+(?:,\d+)? \+(\d+)", diff, re.M):
            sections.add(heading.get(max(int(hunk.group(1)), 1), "?"))
        files_only += sections == {"Files"}
    print(f"{step.group(1):>5} {len(changed) - len(docs):>5} {len(docs):>5} {len(pages):>6} "
          f"{files_only:>11}")

# 2. Transcripts.
folder = Path.home() / ".claude" / "projects" / re.sub(r"[^A-Za-z0-9]", "-", str(root))
if not folder.is_dir():
    raise SystemExit(f"\nNo transcripts at {folder}: only the git table above.")


def cost(usage):
    return (usage.get("input_tokens", 0) + 2 * usage.get("cache_creation_input_tokens", 0)
            + 0.1 * usage.get("cache_read_input_tokens", 0) + 5 * usage.get("output_tokens", 0))


def replies(path):
    """Each reply once, with its tool calls: a reply spans several transcript lines."""
    seen = collections.OrderedDict()
    for line in path.open():
        try:
            entry = json.loads(line)
        except ValueError:
            continue
        if entry.get("type") != "assistant" or entry.get("isSidechain"):
            continue
        message = entry["message"]
        reply = seen.setdefault(message.get("id"), {"usage": message.get("usage") or {},
                                                    "content": []})
        reply["content"] += message.get("content", [])
    return seen.values()


def commit_kind(command):
    text = command.lower()
    if re.search(r"review|fact-check", text):
        return "fixes"
    if re.search(r"step \w+: docs", text):
        return "docs"
    if "state.md" in text:
        return "state"
    return "code"


phases = ["plan", "code", "docs", "fixes", "state", "land", "fact-check", "other agents"]
print(f"\nStep sessions' cost by phase (% of the session; total in millions of units)\n")
print(f"{'session':32} {'total':>6} " + " ".join(f"{p:>12}" for p in phases))
# Local midnight at the start of that day, as for git above.
cutoff = (datetime.datetime.strptime(since, "%Y-%m-%d").timestamp()
          if re.match(r"\d{4}-\d\d-\d\d$", since) else 0)
reports = []
for path in sorted(folder.glob("*.jsonl"), key=lambda p: p.stat().st_mtime):
    if path.stat().st_mtime < cutoff:
        continue
    title_file = path.with_suffix("") / "custom-title.json"
    title = json.loads(title_file.read_text())["customTitle"] if title_file.exists() else ""
    if not title.startswith("Step "):
        continue
    share = collections.Counter()
    stretch, coded = 0.0, False
    for reply in replies(path):
        stretch += cost(reply["usage"])
        for call in (c for c in reply["content"] if c.get("type") == "tool_use"):
            given = call.get("input", {})
            command = given.get("command", "") if call["name"] == "Bash" else ""
            if (not coded and call["name"] in ("Edit", "Write")
                    and not given.get("file_path", "").endswith(".md")):
                share["plan"] += stretch
                stretch, coded = 0.0, True
            if "git commit" in command:
                share[commit_kind(command)] += stretch
                stretch = 0.0
            if "land.py" in command:
                share["state"] += stretch
                stretch = 0.0
    share["land"] += stretch
    for agent in sorted((path.with_suffix("") / "subagents").glob("*.jsonl")):
        meta = agent.with_suffix(".meta.json")
        about = json.loads(meta.read_text()).get("description", "") if meta.exists() else ""
        seen, spent, last = set(), 0.0, ""
        for line in agent.open():
            entry = json.loads(line)
            if entry.get("type") != "assistant":
                continue
            message = entry["message"]
            if message.get("id") not in seen:
                seen.add(message.get("id"))
                spent += cost(message.get("usage") or {})
            for part in message.get("content", []):
                # The report is the last text, or the last tool call's long text field.
                if part.get("type") == "text" and part["text"].strip():
                    last = part["text"]
                elif part.get("type") == "tool_use":
                    long = [v for v in part.get("input", {}).values()
                            if isinstance(v, str) and len(v) > 200]
                    last = long[0] if long else last
        is_fact_check = "fact" in about.lower()
        share["fact-check" if is_fact_check else "other agents"] += spent
        if is_fact_check:
            reports.append((title, last))
    total = sum(share.values())
    print(f"{title[:32]:32} {total / 1e6:6.1f} "
          + " ".join(f"{100 * share[p] / total:11.0f}%" for p in phases))

if args.reports:
    for title, report in reports:
        print(f"\n===== {title}\n{report}")
