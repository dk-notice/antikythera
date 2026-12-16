#!/bin/bash
# Assembles the published web viewer (step 76b) into a folder: the page, the core and the
# renderer, with the studio image copied in place of its link, and none of the checks or probe
# pages: every top-level `.js` beside the page is published, so checks are `.mjs` and probes go
# in a folder of their own. The CI runs it after Web/core/build.sh and publishes the folder to GitHub Pages; run it
# by hand to look at exactly what will be published.
#
#   Web/assemble-site.sh <folder>       e.g. Web/assemble-site.sh build/site
set -euo pipefail
cd "$(dirname "$0")"
OUT="${1:?usage: Web/assemble-site.sh <folder>}"
case "$OUT" in /*) ;; *) OUT="$OLDPWD/$OUT" ;; esac
if [ ! -f core/core.wasm ]; then
    echo "No Web/core/core.wasm: run Web/core/build.sh first." >&2
    exit 1
fi
# Replaces only a site this script assembled (its marker file) or an empty folder: never a
# folder holding anything else, such as the checkout or Web/ itself.
MARKER=.assembled-site
if [ -e "$OUT" ] && [ -n "$(ls -A "$OUT")" ] && [ ! -f "$OUT/$MARKER" ]; then
    echo "$OUT holds something other than an assembled site: give an empty or new folder." >&2
    exit 1
fi
rm -rf "$OUT"
mkdir -p "$OUT/core" "$OUT/renderer"
touch "$OUT/$MARKER"
# Every module beside the page: a new one is published without a change here.
cp index.html ./*.js "$OUT/"
cp core/core.js core/wasi.js core/core.wasm "$OUT/core/"
cp renderer/*.js renderer/*.wgsl "$OUT/renderer/"
# -L: the image itself, not the link to Sources/Renderer/Resources/.
cp -L renderer/studio_small_09_2k.hdr "$OUT/renderer/"
# The guide's cards (step 80b): the Mac app's own file, through its link, so both show one text.
cp -L guide.md "$OUT/"
echo "$OUT: $(find "$OUT" -type f | wc -l | tr -d ' ') files, $(du -sk "$OUT" | cut -f1) KB"
