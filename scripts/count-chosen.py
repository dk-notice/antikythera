#!/usr/bin/env python3
"""Count the numbers the code marks `chosen`: sizes and places no source gives (CLAUDE.md, "Code
style for this project"). Each step's report and merge message carry its one line, as they carry
check-tests' "Test cost", so a step that adds guesses or removes them shows in a number
(docs/howto.md, "Project additions").

    scripts/count-chosen.py               # the working tree against main, one line
    scripts/count-chosen.py --against REV # against another commit
    scripts/count-chosen.py --detail      # also by module, by file and by class
    scripts/count-chosen.py --list CLASS  # the tagged lines of one class (app, hypothetical, unsorted)

What it counts:
- A tag: a line whose `//` comment (not a `///` doc comment) holds the word "chosen". One tag can
  cover two numbers on its line (`ledgeWidth = 3.0, ledgeDepth = 3.0  // chosen`), so this counts
  tags, not numbers: at commit 7e37bdb it finds 299 where a count by reading found 305 numbers.
  A few such comments are prose, not tags ("the colors chosen", a pointer to a tag elsewhere).
- A doc mention: a `///` line holding "chosen" ("Every size here not tagged is chosen."). Counted
  apart, since one mention may cover any number of values; step 49 reads them.

Its sort by evidence class is only what a script can tell for sure; a class belongs to a part, and
which part a constant draws is read, not matched (step 49 sorts the rest by reading):
- app: the app's own numbers, which draw no part of the machine (APP_OWN below: the renderer,
  labels, the exploded view, the crank's speeds, the layout drawings, the English lettering; and
  any line that names the English).
- hypothetical: a tag on a line that names a hypothetical part (HYPOTHETICAL_WORDS below: the
  planets, the true Sun, the Dragon Hand, the Callippic gearing, the lunar-day pointer) or whose
  comment says "hypothetical", or in a file that holds only such parts (Carman & Di Cocco's device).
- unsorted: the rest, surviving and reconstructed parts mixed with hypothetical ones that the
  line doesn't name.
A line names a part in its comment or in what it declares, not in the expression it is sized from.

Limits: "main" is the local branch (sessions pull it first: CLAUDE.md, "Start from GitHub's
latest"). The `//` is found by tracking double quotes, so a tagged line with a triple-quoted string or a
quote nested in a string's interpolation may be misread; none is tagged today.
"""
import argparse
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXTENSIONS = (".swift", ".metal", ".h")

# Files and folders whose numbers draw no part of the machine.
APP_OWN = (
    "Sources/Renderer/",
    "Sources/Scene/ExplodedView.swift",
    "Sources/Scene/PartLabels.swift",
    "Sources/Scene/DesignManifest.swift",
    "Sources/AntikytheraApp/Running.swift",
    "Sources/AntikytheraApp/LayoutDrawing.swift",
    "Sources/AntikytheraApp/TrainDrawing.swift",
    "Sources/Scene/Cutaway.swift",
    "Sources/AntikytheraApp/ExportCredit.swift",
    "Sources/AntikytheraApp/PictureCaption.swift",
    "Sources/Geometry/GearLabelShape.swift",
    "Sources/Geometry/PartLabelShape.swift",
    "Sources/Mechanism/LetteringLanguage.swift",
)
# A word on a line that marks the number as the app's own wherever it is: the English lettering.
APP_WORDS = re.compile(r"english", re.IGNORECASE)
# Files that hold only hypothetical parts.
HYPOTHETICAL_FILES = ("Sources/Mechanism/MoonPhaseAnomaly.swift",)
# Words on a line that name a hypothetical part (Evidence.swift says which parts are). Not the
# word "hypothetical" in the code: `GearSpec.hypothetical` makes any lost gear, m3 and n3 among
# them, which the surviving trains need; in the comment, it counts.
HYPOTHETICAL_WORDS = re.compile(
    r"planet|mercury|venus|mars|jupiter|saturn|true ?sun|dragon|callippic|lunarday|lunar-day",
    re.IGNORECASE)
CHOSEN = re.compile(r"\bchosen\b")
CLASSES = ("app", "hypothetical", "unsorted")


def comment(line):
    """The part of a line after its `//`, outside string literals; None if it has none."""
    in_string = False
    i = 0
    while i < len(line) - 1:
        c = line[i]
        if c == "\\" and in_string:
            i += 2
            continue
        if c == '"':
            in_string = not in_string
        elif not in_string and line.startswith("//", i):
            return line[i:]
        i += 1
    return None


def named(line, note):
    """What a tagged line names as its own: the comment and, where the line assigns, what it
    declares (left of the first `=`), not the expression it is sized from: the Strap's hole,
    reconstructed, is `tubeRadius(.venus) + 0.3`."""
    code = line[: len(line) - len(note)]
    return (code.split("=", 1)[0] if "=" in code else code) + note


def classify(path, line, note):
    own = named(line, note)
    if path.startswith(APP_OWN) or APP_WORDS.search(own):
        return "app"
    if (path.startswith(HYPOTHETICAL_FILES) or HYPOTHETICAL_WORDS.search(own)
            or "hypothetical" in note.lower()):
        return "hypothetical"
    return "unsorted"


def scan(files):
    """files: (path, text) pairs. Returns the tags as (path, line number, line, class) and the
    doc mentions' count by path."""
    tags, mentions = [], Counter()
    for path, text in files:
        for number, line in enumerate(text.splitlines(), 1):
            if line.lstrip().startswith("///"):
                if CHOSEN.search(line):
                    mentions[path] += 1
                continue
            note = comment(line)
            if note is not None and CHOSEN.search(note):
                tags.append((path, number, line.strip(), classify(path, line, note)))
    return tags, mentions


def git(*args):
    return subprocess.run(["git", "-C", str(ROOT), *args], capture_output=True, text=True, check=True).stdout


def files_at(rev):
    names = git("ls-tree", "-r", "--name-only", rev, "--", "Sources").splitlines()
    return [(n, git("show", f"{rev}:{n}")) for n in names if n.endswith(EXTENSIONS)]


def working_files():
    return [(str(p.relative_to(ROOT)), p.read_text(encoding="utf-8"))
            for p in sorted((ROOT / "Sources").rglob("*")) if p.suffix in EXTENSIONS]


def module(path):
    return path.split("/")[1]


def summary(tags, mentions):
    by_class = Counter(t[3] for t in tags)
    return len(tags), by_class, sum(mentions.values())


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--against", default="main", help="the commit to compare with (default main)")
    parser.add_argument("--detail", action="store_true", help="also by module, file and class")
    parser.add_argument("--list", choices=CLASSES, help="print one class's tagged lines")
    args = parser.parse_args()

    tags, mentions = scan(working_files())
    try:
        old_tags, old_mentions = scan(files_at(args.against))
    except subprocess.CalledProcessError:
        sys.exit(f"count-chosen: no commit '{args.against}'")

    now, now_class, now_mentions = summary(tags, mentions)
    was, was_class, was_mentions = summary(old_tags, old_mentions)
    classes = ", ".join(f"{c} {was_class[c]} -> {now_class[c]}" for c in CLASSES)
    print(f"Chosen numbers: {was} -> {now} tags ({now - was:+d}) against {args.against} "
          f"({classes}); doc mentions {was_mentions} -> {now_mentions}")

    if args.detail:
        print("\nBy module (tags, then doc mentions):")
        mod_tags = Counter(module(t[0]) for t in tags)
        mod_mentions = Counter()
        for path, n in mentions.items():
            mod_mentions[module(path)] += n
        for m in sorted(set(mod_tags) | set(mod_mentions)):
            print(f"  {m:<16} {mod_tags[m]:>4} {mod_mentions[m]:>4}")
        print("\nBy file, tags by class (app, hypothetical, unsorted):")
        per_file = {}
        for path, _, _, c in tags:
            per_file.setdefault(path, Counter())[c] += 1
        for path, counts in sorted(per_file.items(), key=lambda kv: -sum(kv[1].values())):
            print(f"  {sum(counts.values()):>4}  {counts['app']:>3} {counts['hypothetical']:>3} "
                  f"{counts['unsorted']:>3}  {path}")

    if args.list:
        print()
        for path, number, line, c in tags:
            if c == args.list:
                print(f"{path}:{number}: {line}")


if __name__ == "__main__":
    main()
