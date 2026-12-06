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
# The bundle holds the program (Contents/MacOS) and the renderer's resources, its compiled shaders
# and the studio light (Contents/Resources/Antikythera_Renderer.bundle, where SwiftPM's generated
# `Bundle.module` looks first). It is signed ad hoc, for this Mac only. No icon yet.

cd "$(dirname "$0")/.." || exit 1
set -e

swift build -c release --product Antikythera --scratch-path build/spm
products=build/spm/out/Products/Release

app=build/Antikythera.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$products/Antikythera" "$app/Contents/MacOS/Antikythera"
cp -R "$products/Antikythera_Renderer.bundle" "$app/Contents/Resources/"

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
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>27.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
PLIST

codesign --force --sign - "$app" >/dev/null
echo "Made $app"
