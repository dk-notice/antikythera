#!/bin/sh
# Build Antikythera optimized and wrap it as an ordinary Mac app: build/Antikythera.app.
#
#   scripts/make-app.sh                 build, then make build/Antikythera.app
#   open build/Antikythera.app          run it (or double-click it in Finder)
#   open build/Antikythera.app --args --control      with the control channel
#
# Why: a bare program isn't treated by macOS as an app of its own, so tools that drive apps by
# their bundle can't find it; a bundle also gets its own Dock entry. Adapted from Lepine's.
#
# The bundle holds the program (Contents/MacOS), the renderer's resources, its compiled shaders
# and the studio light (Contents/Resources/Antikythera_Renderer.bundle, where SwiftPM's generated
# `Bundle.module` looks first), the guide's cards (Antikythera_AntikytheraApp.bundle, step 80a); the letters' outlines are compiled into the program (step 70). It
# is signed ad hoc, for this Mac only; scripts/make-release.sh signs it for other Macs.
#
# The icon is rendered by the app itself: the front dial at the epoch, cut out as a disc by
# scripts/make-icon.swift and packed into AppIcon.icns by iconutil. The version comes from
# AboutPanel.version, so it is written in one place; the commit, from git, goes in Info.plist's
# AntikytheraCommit for the exports' records. The build number (CFBundleVersion) is the count of
# commits, so each release's is higher than the last's; the copyright line is Credits.copyright
# (in Mechanism since step 77a, shared with the web's About and credits).
#
# Before signing it checks that the program is arm64 only, that the shaders (default.metallib)
# are a 64-bit macOS library, and that neither needs a macOS newer than LSMinimumSystemVersion: an SDK or toolchain update
# can raise either silently, and the app would then refuse to open on an older Mac.

cd "$(dirname "$0")/.." || exit 1
set -e

swift build -c release --product Antikythera --scratch-path build/spm
products=build/spm/out/Products/Release

app=build/Antikythera.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$products/Antikythera" "$app/Contents/MacOS/Antikythera"
cp -R "$products/Antikythera_Renderer.bundle" "$app/Contents/Resources/"
# The guide's cards (step 80a), read at launch through the App module's own bundle.
cp -R "$products/Antikythera_AntikytheraApp.bundle" "$app/Contents/Resources/"
# The labels' outlines are Routed Gothic Narrow's, whose license travels with every copy (OFL 1.1).
cp fonts/routed-gothic-LICENSE.md "$app/Contents/Resources/"

version=$(sed -n 's/.*static let version = "\(.*\)".*/\1/p' Sources/AntikytheraApp/AboutPanel.swift)
[ -n "$version" ] || { echo "No version found in Sources/AntikytheraApp/AboutPanel.swift"; exit 1; }
# XML-escaped, since the line holds an "&".
copyright=$(sed -n 's/.*static let copyright = "\(.*\)".*/\1/p' Sources/Mechanism/Credits.swift \
    | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')
[ -n "$copyright" ] || { echo "No copyright found in Sources/Mechanism/Credits.swift"; exit 1; }
# Without git history (GitHub's "Download ZIP") the build is numbered 1; a shallow clone counts
# only the commits it has. Releases are built from a full checkout's tag, so neither affects them.
build=$(git rev-list --count HEAD 2>/dev/null || echo 1)
if [ "$(git rev-parse --is-shallow-repository 2>/dev/null)" = true ]; then
    echo "Note: a shallow clone, so the build number ($build) counts only the commits it has"
fi
minimum=15.0

# The commit built, which every exported picture records (`ExportRecord`, step 56), marked when
# the checkout had changes not committed.
commit=$(git rev-parse --short=12 HEAD 2>/dev/null || echo unknown)
if [ "$commit" != unknown ] && [ -n "$(git status --porcelain 2>/dev/null)" ]; then commit="$commit+uncommitted"; fi

icon=build/icon
rm -rf "$icon"
mkdir -p "$icon/AppIcon.iconset"
"$products/Antikythera" --render "$icon/render.png" --size 2048x2048 --view front --date -204-05-12T13:21 --credit off >/dev/null
swift scripts/make-icon.swift "$icon/render.png" "$icon/icon.png"
for size in 16 32 128 256 512; do
    sips -z $size $size "$icon/icon.png" --out "$icon/AppIcon.iconset/icon_${size}x${size}.png" >/dev/null
    double=$((size * 2))
    sips -z $double $double "$icon/icon.png" --out "$icon/AppIcon.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$icon/AppIcon.iconset" -o "$app/Contents/Resources/AppIcon.icns"

# Unquoted PLIST so $version, $commit, $build, $copyright and $minimum are filled in: any other $ or backtick added below must be escaped.
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>
    <string>io.github.dk-notice.antikythera</string>
    <key>CFBundleName</key>
    <string>Antikythera</string>
    <key>CFBundleExecutable</key>
    <string>Antikythera</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$version</string>
    <key>AntikytheraCommit</key>
    <string>$commit</string>
    <key>CFBundleVersion</key>
    <string>$build</string>
    <key>NSHumanReadableCopyright</key>
    <string>$copyright</string>
    <key>LSMinimumSystemVersion</key>
    <string>$minimum</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
PLIST

# The program: arm64 only, minimum macOS from its LC_BUILD_VERSION.
archs=$(lipo -archs "$app/Contents/MacOS/Antikythera")
[ "$archs" = arm64 ] || { echo "The program is built for '$archs', not arm64 only"; exit 1; }
needs=$(otool -l "$app/Contents/MacOS/Antikythera" | awk '/LC_BUILD_VERSION/ { found = 1 } found && $1 == "minos" { print $2; exit }')
# The shaders: a 64-bit macOS library whose platform version is the macOS it needs.
library="$app/Contents/Resources/Antikythera_Renderer.bundle/Contents/Resources/default.metallib"
header=$(xcrun metal-readobj --file-headers "$library")
echo "$header" | grep -q "Arch64Bit: Yes" && echo "$header" | grep -q "Platform: METALLIB_PLATFORM_MACOS" \
    || { echo "$library is not a 64-bit macOS shader library"; exit 1; }
shaders=$(echo "$header" | awk '$1 == "PlatformMajor:" { major = $2 } $1 == "PlatformMinor:" { minor = $2 } END { print major "." minor }')
for part in "program $needs" "shaders $shaders"; do
    set -- $part
    # Newer than the minimum when it sorts after it as a version (sort -V).
    if [ -z "$2" ] || [ "$(printf '%s\n%s\n' "$minimum" "$2" | sort -V | tail -1)" != "$minimum" ]; then
        echo "Built for macOS '$2' ($1), newer than LSMinimumSystemVersion $minimum"; exit 1
    fi
done

codesign --force --sign - "$app" >/dev/null
echo "Made $app"
