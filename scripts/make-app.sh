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
# `Bundle.module` looks first), and the engraved letters' font (Antikythera_Geometry.bundle). It is signed ad hoc, for this Mac only; scripts/make-release.sh
# signs it for other Macs.
#
# The icon is rendered by the app itself: the front dial at the epoch, cut out as a disc by
# scripts/make-icon.swift and packed into AppIcon.icns by iconutil. The version comes from
# AboutPanel.version, so it is written in one place; the commit, from git, goes in Info.plist's
# AntikytheraCommit for the exports' records.

cd "$(dirname "$0")/.." || exit 1
set -e

swift build -c release --product Antikythera --scratch-path build/spm
products=build/spm/out/Products/Release

app=build/Antikythera.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$products/Antikythera" "$app/Contents/MacOS/Antikythera"
cp -R "$products/Antikythera_Renderer.bundle" "$products/Antikythera_Geometry.bundle" "$app/Contents/Resources/"

version=$(sed -n 's/.*static let version = "\(.*\)".*/\1/p' Sources/AntikytheraApp/AboutPanel.swift)
[ -n "$version" ] || { echo "No version found in Sources/AntikytheraApp/AboutPanel.swift"; exit 1; }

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

# Unquoted PLIST so $version and $commit are filled in: any other $ or backtick added below must be escaped.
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
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>15.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
PLIST

codesign --force --sign - "$app" >/dev/null
echo "Made $app"
