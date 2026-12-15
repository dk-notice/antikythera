#!/bin/bash
# Builds the portable core to WebAssembly with the open-source toolchain pinned in docs/howto.md
# ("WebAssembly toolchain"), then strips the debug information a browser never uses:
# Web/core/core.wasm (ignored by git), which the pages and check.mjs load and the CI publishes.
#
#   Web/core/build.sh
set -euo pipefail
cd "$(dirname "$0")"
VERSION=6.4.2
# On the Mac, swiftly's toolchain by its full path (Xcode's `swift` stays first on the path); on
# Linux (the CI's Swift image, step 76b), the open-source `swift` on the path.
if [ "$(uname)" = Linux ]; then
    TOOLCHAIN="$(dirname "$(readlink -f "$(command -v swift)")")"
else
    TOOLCHAIN="$HOME/Library/Developer/Toolchains/swift-$VERSION-RELEASE.xctoolchain/usr/bin"
fi
SDK="swift-$VERSION-RELEASE_wasm"
if [ ! -x "$TOOLCHAIN/swift" ] || ! "$TOOLCHAIN/swift" --version 2>&1 | grep -q "Swift version $VERSION "; then
    echo "No Swift $VERSION toolchain at $TOOLCHAIN: install it as docs/howto.md says." >&2
    exit 1
fi
"$TOOLCHAIN/swift" build -c release --swift-sdk "$SDK"
"$TOOLCHAIN/llvm-objcopy" --strip-debug .build/release/AntikytheraCore.wasm core.wasm
echo "$(pwd)/core.wasm: $(wc -c < core.wasm | tr -d ' ') bytes, $(gzip -9 -c core.wasm | wc -c | tr -d ' ') gzipped"
