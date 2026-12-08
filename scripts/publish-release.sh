#!/bin/sh
# Put a release made by scripts/make-release.sh on GitHub, as a draft.
#
#   scripts/publish-release.sh v0.2     a draft release "Antikythera 0.2" for tag v0.2, with
#                                       build/release/Antikythera-v0.2.zip and its .sha256
#
# A draft is seen only by the repository's owners until it is published, so the notes and the
# download can be looked at first. Publish it on GitHub (the release's Edit button), or:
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
# The zip is made from the tag here, so the tag on GitHub must name the same commit. An annotated
# tag's commit is listed as <tag>^{}, a lightweight tag's as the tag itself.
local=$(git rev-parse "refs/tags/$tag^{commit}")
remote=$(git ls-remote origin "refs/tags/$tag^{}" | cut -f1)
[ -n "$remote" ] || remote=$(git ls-remote origin "refs/tags/$tag" | cut -f1)
[ -n "$remote" ] || { echo "Tag $tag isn't on GitHub: git push origin $tag"; exit 1; }
[ "$local" = "$remote" ] || { echo "Tag $tag names $remote on GitHub but $local here"; exit 1; }
version=${tag#v}

notes=$(cat <<NOTES
Antikythera $version, for Macs with Apple silicon on macOS 27 or later.

Download **Antikythera-$tag.zip**, open it, and move **Antikythera.app** to Applications. It is
signed and notarized by Apple, so it opens without warnings.

SHA-256: \`$(cut -d' ' -f1 "$zip.sha256")\`
NOTES
)

gh release create "$tag" "$zip" "$zip.sha256" --draft --verify-tag \
    --title "Antikythera $version" --notes "$notes"
echo "Draft made: gh release view $tag --web shows it; gh release edit $tag --draft=false publishes it"
