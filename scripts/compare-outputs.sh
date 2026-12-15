#!/bin/bash
# Record what the app produces, and compare two recordings byte for byte: the check that a cleanup
# changed no behavior (docs/howto.md, "Checking a cleanup").
#
#   scripts/compare-outputs.sh record <folder>             the checkout as it is now
#   scripts/compare-outputs.sh record <folder> <commit>    that commit, built in build/compare-src
#   scripts/compare-outputs.sh compare <before> <after>    every output the same, or which differ
#
# A typical cleanup: `record build/before main` before starting, `record build/after` when done,
# then `compare build/before build/after`.
#
# What is recorded: 14 `--render` pictures (the three views, other dates, exploded, cutaway,
# labels, English, By Evidence, one train, light off, polished, the 354-day ring), 4 `--readout`s,
# `--design-manifest`, `--glyphs`, `--connections`, one `--train`, and three `--layout` drawings.
# Pictures and drawings use `--credit off`: their embedded record names the app's version, which
# a version bump changes and a cleanup must not be blamed for.
#
# Every output that depends on the date names it: without --date the app draws the clock's
# moment, which moves between runs.
#
# Every output is made twice. Text must come out the same both times, or the recording stops: it
# would change from run to run on unchanged code, and no comparison could be trusted. A picture
# may not: the GPU's rounding noise (docs/features/lighting.md, "Known limits") leaves a few
# pixels one level out about once in 200 to 700 renders. So when a picture's two renders differ,
# a third is made and every distinct version is kept (name.png, name.2.png, ...), and `compare`
# counts a picture the same when the two recordings share a byte-identical version. A real
# change never matches byte for byte.
#
# A commit is built in a git worktree, build/compare-src (ignored by git, reused, so a later
# build is quicker), and never touches the checkout you work in.

set -eu
# Folders given as arguments are taken from where the script was run, before moving to the root.
absolute() { case "$1" in /*) echo "$1" ;; *) echo "$(pwd)/$1" ;; esac; }
args=()
for arg in "$@"; do args+=("$arg"); done
[ $# -ge 2 ] && args[1]=$(absolute "$2")
[ $# -ge 3 ] && [ "$1" = compare ] && args[2]=$(absolute "$3")
set -- "${args[@]+"${args[@]}"}"
cd "$(dirname "$0")/.."
root=$(pwd)

# Runs the app with the output's options, saying which output failed if it does.
run() {
    local name=$1
    shift
    if ! "$app" "$@"; then
        echo "The app failed on $name ($*): an option this commit doesn't have, or a crash" >&2
        exit 1
    fi
}

usage() {
    sed -n '5,7p' "$root/scripts/compare-outputs.sh" | sed 's/^# *//' >&2
    exit 2
}

# The app built from the checkout, or from <commit> in the reused worktree; prints its path.
build() {
    local commit=${1:-}
    local source=$root
    if [ -n "$commit" ]; then
        source=$root/build/compare-src
        if [ ! -d "$source" ]; then
            git worktree add --quiet --detach "$source" "$commit" >&2
        else
            git -C "$source" checkout --quiet --detach "$commit" >&2
        fi
    fi
    echo "Building ${commit:-the checkout} (log: build/compare-build.log)..." >&2
    if ! swift build -c release --package-path "$source" > "$root/build/compare-build.log" 2>&1; then
        echo "The build failed: see build/compare-build.log" >&2
        exit 1
    fi
    echo "$source/.build/release/Antikythera"
}

# Each picture: a name and its options.
pictures() {
    cat <<'EOF'
front-epoch       --view front --date -204-05-12T13:21
back-epoch        --view back --date -204-05-12T13:21
side-epoch        --view side --date -204-05-12T13:21
front-2026        --view front --date 2026-12-06T18:30
back-100bc        --view back --date -99-01-01
exploded-side     --view side --explode 1 --date -204-05-12T13:21
cutaway-front     --view front --cutaway half --date -204-05-12T13:21
labels-back       --view back --labels on --date -204-08-25
english-front     --view front --lettering english --date -204-05-12T13:21
evidence-back     --view back --colors evidence --date -204-08-25
moon-train-front  --view front --train moon --date -204-05-12T13:21
light-off-back    --view back --occlusion off --shadows off --finishes off --date -204-08-25
polished-front    --view front --age polished --date -204-05-12T13:21
ring354-front     --view front --calendar-ring 354 --date -204-08-25
EOF
}

# Each text output: a name and its options.
texts() {
    cat <<'EOF'
readout-epoch     --readout --date -204-05-12T13:21
readout-2026      --readout --date 2026-12-06T18:30
readout-100bc     --readout --date -99-01-01
readout-ring354   --readout --date -204-08-25 --calendar-ring 354
design-manifest   --design-manifest
glyphs            --glyphs --date -204-05-12T13:21
connections       --connections
train-moon        --train moon
EOF
}

# Each drawing: a name and its options (written to the file the name gives).
drawings() {
    cat <<'EOF'
layout-back       --face back --date -204-08-25
layout-front      --face front --date -204-05-12
layout-moon       --train moon --date -204-05-12
EOF
}

record() {
    local folder=$1 commit=${2:-}
    if [ -e "$folder" ] && [ -n "$(ls -A "$folder")" ]; then
        echo "$folder isn't empty: give a new folder" >&2
        exit 1
    fi
    mkdir -p "$folder" "$root/build"
    app=$(build "$commit")  # global, for run
    scratch=$(mktemp -d)  # global, for the trap
    trap 'rm -rf "$scratch"' EXIT

    echo "Recording into $folder..." >&2
    local name options
    while read -r name options; do
        # shellcheck disable=SC2086  # the options are words on purpose
        run "$name" $options > "$folder/$name.txt"
        run "$name" $options > "$scratch/$name.txt"
        if ! cmp -s "$folder/$name.txt" "$scratch/$name.txt"; then
            echo "$name came out differently on a second run of the same code: fix that first" >&2
            exit 1
        fi
    done < <(texts)

    while read -r name options; do
        # shellcheck disable=SC2086
        run "$name" --layout "$folder/$name.svg" $options --credit off > /dev/null
        run "$name" --layout "$scratch/$name.svg" $options --credit off > /dev/null
        if ! cmp -s "$folder/$name.svg" "$scratch/$name.svg"; then
            echo "$name came out differently on a second run of the same code: fix that first" >&2
            exit 1
        fi
    done < <(drawings)

    local noisy=0
    while read -r name options; do
        # shellcheck disable=SC2086
        run "$name" --render "$folder/$name.png" $options --size 640x400 --credit off > /dev/null
        run "$name" --render "$scratch/$name.png" $options --size 640x400 --credit off > /dev/null
        if ! cmp -s "$folder/$name.png" "$scratch/$name.png"; then
            # The GPU's rounding noise: keep both, and a third if it differs from both.
            noisy=$((noisy + 1))
            mv "$scratch/$name.png" "$folder/$name.2.png"
            run "$name" --render "$scratch/$name.png" $options --size 640x400 --credit off > /dev/null
            if ! cmp -s "$scratch/$name.png" "$folder/$name.png" && ! cmp -s "$scratch/$name.png" "$folder/$name.2.png"; then
                mv "$scratch/$name.png" "$folder/$name.3.png"
            fi
        fi
    done < <(pictures)

    local from
    if [ -n "$commit" ]; then
        from="$commit ($(git -C "$root/build/compare-src" rev-parse --short HEAD))"
    else
        from="the checkout ($(git rev-parse --short HEAD)"
        [ -n "$(git status --porcelain)" ] && from="$from, with uncommitted changes"
        from="$from)"
    fi
    echo "$from" > "$folder/RECORDED-FROM"
    local count
    count=$(find "$folder" -type f ! -name RECORDED-FROM | wc -l | tr -d ' ')
    echo "Recorded $count files in $folder; $noisy picture(s) showed the GPU's rounding noise and keep more than one version." >&2
}

# Whether two recordings share a byte-identical version of the output `name`.
shares_version() {
    local before=$1 after=$2 name=$3 a b
    for a in "$before/$name" "$before/${name%.png}".[23].png; do
        [ -f "$a" ] || continue
        for b in "$after/$name" "$after/${name%.png}".[23].png; do
            [ -f "$b" ] || continue
            cmp -s "$a" "$b" && return 0
        done
    done
    return 1
}

compare() {
    local before=$1 after=$2
    [ -d "$before" ] && [ -d "$after" ] || { echo "both folders must be recordings" >&2; exit 2; }
    echo "Before: $(cat "$before/RECORDED-FROM" 2>/dev/null || echo unknown)"
    echo "After:  $(cat "$after/RECORDED-FROM" 2>/dev/null || echo unknown)"
    local differ=0 same=0 file name
    # The outputs' main names: name.2.png and name.3.png are versions of name.png.
    for file in $( (ls "$before"; ls "$after") | grep -v -E '^RECORDED-FROM$|\.[23]\.png$' | sort -u); do
        name=$file
        if [ ! -f "$before/$name" ] || [ ! -f "$after/$name" ]; then
            echo "only in one recording: $name"
            differ=$((differ + 1))
        elif shares_version "$before" "$after" "$name"; then
            same=$((same + 1))
        else
            echo "differs: $name"
            differ=$((differ + 1))
        fi
    done
    if [ "$differ" -eq 0 ]; then
        echo "All $same outputs are the same."
    else
        echo "$differ output(s) differ, $same the same."
        exit 1
    fi
}

case "${1:-}" in
    record) [ $# -ge 2 ] && [ $# -le 3 ] || usage; record "$2" "${3:-}" ;;
    compare) [ $# -eq 3 ] || usage; compare "$2" "$3" ;;
    *) usage ;;
esac
