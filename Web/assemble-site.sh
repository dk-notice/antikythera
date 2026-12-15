#!/bin/bash
# Assembles the published web viewer (step 76b) into a folder: the page, the core and the
# renderer, with the studio image copied in place of its link, and none of the checks or probe
# pages. The CI runs it after Web/core/build.sh and publishes the folder to GitHub Pages; run it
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
rm -rf "$OUT"
mkdir -p "$OUT/core" "$OUT/renderer"
cp index.html "$OUT/"
cp core/core.js core/wasi.js core/core.wasm "$OUT/core/"
cp renderer/*.js renderer/*.wgsl "$OUT/renderer/"
# -L: the image itself, not the link to Sources/Renderer/Resources/.
cp -L renderer/studio_small_09_2k.hdr "$OUT/renderer/"
echo "$OUT: $(find "$OUT" -type f | wc -l | tr -d ' ') files, $(du -sk "$OUT" | cut -f1) KB"
