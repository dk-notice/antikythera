#!/bin/sh
# Put a release made by scripts/make-release.sh on GitHub, as a draft.
#
#   scripts/publish-release.sh v0.2     a draft release "Antikythera 0.2" for tag v0.2, with
#                                       build/release/Antikythera-v0.2.zip and its .sha256, its
#                                       notes from CHANGELOG.md's "## v0.2" section
#
# A draft is seen only by people with write access to the repository until it is published, so
# the notes and the download can be looked at first. Publish it on GitHub (the release's Edit button), or:
#
#   gh release edit v0.2 --draft=false
#
# The tag must already be on GitHub (git push origin v0.2): --verify-tag stops gh from making a
# tag of its own from the newest commit. Needs `gh`, signed in.

cd "$(dirname "$0")/.." || exit 1
set -e

tag=$1
[ -n "$tag" ] || { echo "Usage: scripts/publish-release.sh <tag>, e.g. v0.2"; exit 1; }
zip="build/release/Antikythera-$tag.zip"
[ -f "$zip" ] && [ -f "$zip.sha256" ] || { echo "No $zip and $zip.sha256: run scripts/make-release.sh $tag first"; exit 1; }
# The tag on GitHub must name the commit the zip was built from (make-release.sh writes it in
# the .commit file), and so must the tag here. An annotated tag's commit is listed as <tag>^{},
# a lightweight tag's as the tag itself.
built=$(cat "$zip.commit" 2>/dev/null) || { echo "No $zip.commit: run scripts/make-release.sh $tag again"; exit 1; }
here=$(git rev-parse "refs/tags/$tag^{commit}")
[ "$built" = "$here" ] || { echo "The zip was built from $built, but tag $tag names $here: run scripts/make-release.sh $tag again"; exit 1; }
remote=$(git ls-remote origin "refs/tags/$tag^{}" | cut -f1)
[ -n "$remote" ] || remote=$(git ls-remote origin "refs/tags/$tag" | cut -f1)
[ -n "$remote" ] || { echo "Tag $tag isn't on GitHub: git push origin $tag"; exit 1; }
[ "$here" = "$remote" ] || { echo "Tag $tag names $remote on GitHub but $here here"; exit 1; }
version=${tag#v}
# The version's own notes: its section of the tagged CHANGELOG.md, from its "## v0.2" heading to
# the next. From the tag, not the working copy, so the notes are what the release's commit says.
changes=$(git show "refs/tags/$tag:CHANGELOG.md" 2>/dev/null | awk -v h="## $tag" '$0 == h { on = 1; next } /^## / { on = 0 } on')
[ -n "$(printf %s "$changes" | tr -d '[:space:]')" ] || { echo "No \"## $tag\" section in CHANGELOG.md at tag $tag: write one, commit it, and tag that commit"; exit 1; }

notes=$(cat <<NOTES
Antikythera $version, for Macs with Apple silicon (M3 or later) on macOS 27 or later.
$changes

Download **Antikythera-$tag.zip**, open it, and move **Antikythera.app** to Applications. It is
signed and notarized by Apple: macOS asks once, the first time, whether to open an app from the
internet, and then opens it like any other.

SHA-256: \`$(cut -d' ' -f1 "$zip.sha256")\`
NOTES
)

gh release create "$tag" "$zip" "$zip.sha256" --draft --verify-tag \
    --title "Antikythera $version" --notes "$notes"
echo "Draft made: gh release view $tag --web shows it; gh release edit $tag --draft=false publishes it"
