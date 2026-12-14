#!/bin/sh
# Bake the letters' outlines (step 70): read the fonts in fonts/ with our own TrueType reader
# (scripts/fonts/) and write the outlines Geometry draws from, as Swift files of plain numbers.
#
#   scripts/bake-fonts.sh           write Sources/Geometry/AegeanOutlines.swift and
#                                   Sources/Geometry/AntikytheraLabelsOutlines.swift
#   scripts/bake-fonts.sh --check   bake into build/ and say whether the committed files match
#
# Run it after changing a font in fonts/ or the characters baked (scripts/fonts/main.swift), then
# scripts/test.sh: the font tests read the baked outlines. Neither font file ships with the app or
# the website, and the reader never runs in either (CLAUDE.md, "Exposure").

cd "$(dirname "$0")/.." || exit 1
set -e

mkdir -p build/bake-fonts
xcrun swiftc -O -swift-version 6 scripts/fonts/main.swift scripts/fonts/TrueTypeFont.swift -o build/bake-fonts/bake-fonts

if [ "$1" = "--check" ]; then
    mkdir -p build/bake-fonts/out
    build/bake-fonts/bake-fonts . build/bake-fonts/out
    status=0
    for file in AegeanOutlines.swift AntikytheraLabelsOutlines.swift; do
        if cmp -s "build/bake-fonts/out/$file" "Sources/Geometry/$file"; then
            echo "$file matches the fonts."
        else
            echo "$file differs from a fresh bake: run scripts/bake-fonts.sh." >&2
            status=1
        fi
    done
    exit $status
fi

build/bake-fonts/bake-fonts . Sources/Geometry
