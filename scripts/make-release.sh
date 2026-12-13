#!/bin/sh
# Make a notarized, downloadable Antikythera.app from a tagged version, for a GitHub release.
#
#   scripts/make-release.sh v0.2      makes build/release/Antikythera-v0.2.zip, its .sha256 and
#                                     a .commit file naming the commit it was built from
#
# Why: scripts/make-app.sh signs ad hoc, for this Mac only, so on any other Mac macOS refuses to
# open it. Signed with a Developer ID and notarized (checked by Apple's notary service), it opens
# anywhere, offline too, because Apple's approval is stapled to the app. Adapted from Lepine's.
#
# Steps: a scratch checkout of the tag (a git worktree in build/release/), that tag's own
# scripts/make-app.sh, then a re-sign with the Developer ID and the hardened runtime (which
# notarization requires), the notary's check, stapling, and the zip. Last, the zip is unpacked
# and marked as downloaded, as a browser marks it, and macOS's Gatekeeper must accept the app
# in it. The scratch checkout is removed at the end.
#
# The tag must name the version in Sources/AntikytheraApp/AboutPanel.swift (v0.2 for "0.2"),
# so the About window and the release agree.
#
# Needs, once per Mac:
# - a "Developer ID Application" certificate in the login keychain (Xcode → Settings → Accounts);
# - the notary's login saved in the keychain under the profile "lepine-notary" (the same Apple
#   team as Lepine's, so the same login), or the name in $NOTARY_PROFILE:
#       xcrun notarytool store-credentials lepine-notary
#   It asks for each value in turn: press Return at the key-file question to use an Apple ID and
#   an app-specific password (account.apple.com) and the Team ID instead. Give this exact line,
#   not one with <placeholders>: the shell reads < and > as redirection.
#   No key or password is ever written in this script or the repository.
# $IDENTITY (a certificate's hash, from `security find-identity -v -p codesigning`) picks the
# signing certificate when the keychain holds more than one Developer ID.
#
# Publishing the zip is scripts/publish-release.sh, a separate step.

cd "$(dirname "$0")/.." || exit 1
set -e

tag=$1
[ -n "$tag" ] || { echo "Usage: scripts/make-release.sh <tag>, e.g. v0.2"; exit 1; }
git rev-parse --verify --quiet "refs/tags/$tag" >/dev/null || { echo "No tag $tag"; exit 1; }
version=$(git show "$tag:Sources/AntikytheraApp/AboutPanel.swift" | sed -n 's/.*static let version = "\(.*\)".*/\1/p')
[ "v$version" = "$tag" ] ||
    { echo "Tag $tag doesn't match the version at that tag, \"$version\" (AboutPanel.version)"; exit 1; }

profile=${NOTARY_PROFILE:-lepine-notary}
if [ -z "$IDENTITY" ]; then
    # By the certificate's hash, not its name: a renewed certificate has the same name as the one
    # it replaces, and both stay valid until the old one expires.
    identities=$(security find-identity -v -p codesigning | sed -n 's/^ *[0-9]*) \([0-9A-F]*\) "\(Developer ID Application: .*\)"/\1 \2/p')
    [ -n "$identities" ] || { echo "No Developer ID Application certificate in the keychain"; exit 1; }
    [ "$(echo "$identities" | wc -l)" -eq 1 ] ||
        { echo "Several Developer ID certificates: set IDENTITY to one of these hashes"; echo "$identities"; exit 1; }
    IDENTITY=${identities%% *}
fi
identity=$IDENTITY
xcrun notarytool history --keychain-profile "$profile" >/dev/null 2>&1 ||
    { echo "No notary login saved as \"$profile\" (or Apple's service is unreachable): see the header"; exit 1; }

out=build/release
source="$out/$tag-source"
mkdir -p "$out"
git worktree prune
git worktree remove --force "$source" 2>/dev/null || rm -rf "$source"
git worktree add --detach "$source" "$tag"
# On any exit, also the temporary upload and the Gatekeeper check's copy, if they were made.
trap 'git worktree remove --force "$source" 2>/dev/null; rm -f "${upload:-}"; [ -z "${check:-}" ] || rm -rf "$check"' EXIT

"$source/scripts/make-app.sh"
app="$source/build/Antikythera.app"

# Inside out: the resource bundles (the renderer's, Geometry's font), then the app, which seals everything in it.
for nested in "$app"/Contents/Resources/*.bundle; do
    codesign --force --timestamp --sign "$identity" "$nested"
done
codesign --force --timestamp --options runtime --sign "$identity" "$app"
codesign --verify --strict --deep "$app"
# Notarization refuses an app that allows debuggers to attach (get-task-allow).
if codesign -d --entitlements - "$app" 2>/dev/null | grep -q get-task-allow; then
    echo "The app carries get-task-allow: notarization would refuse it"; exit 1
fi

# The upload has its own name, so a refused or interrupted run never leaves an un-notarized zip
# under the release's name.
zip="$out/Antikythera-$tag.zip"
upload="$out/upload-$tag.zip"
rm -f "$zip" "$zip.sha256" "$zip.commit" "$upload"
ditto -c -k --keepParent "$app" "$upload"
echo "Sending to Apple's notary service (usually a few minutes)…"
result=$(xcrun notarytool submit "$upload" --keychain-profile "$profile" --wait --output-format plist) || true
rm -f "$upload"
submission=$(echo "$result" | plutil -extract id raw - 2>/dev/null) ||
    { echo "The upload failed:"; echo "$result"; exit 1; }
status=$(echo "$result" | plutil -extract status raw - 2>/dev/null) || status=unknown
echo "Notary: $status (submission $submission)"
# Apple's report says why an upload was refused, and lists warnings on an accepted one.
xcrun notarytool log "$submission" --keychain-profile "$profile" || true
[ "$status" = "Accepted" ] || { echo "Not notarized: see the report above"; exit 1; }
xcrun stapler staple "$app"
xcrun stapler validate "$app"

# Zipped only now, so the download carries the stapled approval.
ditto -c -k --keepParent "$app" "$zip"

# The download as a stranger gets it: unpacked from the zip and marked as downloaded from the
# internet (the quarantine flag a browser sets), so Gatekeeper judges it as on first opening.
check="$out/$tag-check"
rm -rf "$check"
mkdir -p "$check"
ditto -x -k "$zip" "$check"
xattr -w -r com.apple.quarantine "0081;$(printf %x "$(date +%s)");Safari;" "$check/Antikythera.app"
assessment=$(spctl --assess --type execute --verbose=2 "$check/Antikythera.app" 2>&1) || true
rm -rf "$check"
echo "$assessment"
echo "$assessment" | grep -q "source=Notarized Developer ID" ||
    { rm -f "$zip"; echo "Gatekeeper doesn't accept the downloaded app: no zip made"; exit 1; }

(cd "$out" && shasum -a 256 "Antikythera-$tag.zip" > "Antikythera-$tag.zip.sha256")
git rev-parse "refs/tags/$tag^{commit}" > "$zip.commit"
echo "Made $zip: notarized, stapled, accepted by Gatekeeper as downloaded"
