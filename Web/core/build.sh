#!/bin/bash
# Builds the portable core to WebAssembly with the open-source toolchain pinned in docs/howto.md
# ("WebAssembly toolchain"), then strips the debug information a browser never uses:
# Web/core/.build/core.wasm, which the page and check.mjs load.
#
#   Web/core/build.sh
set -euo pipefail
cd "$(dirname "$0")"
VERSION=6.4.2
TOOLCHAIN="$HOME/Library/Developer/Toolchains/swift-$VERSION-RELEASE.xctoolchain/usr/bin"
SDK="swift-$VERSION-RELEASE_wasm"
if [ ! -x "$TOOLCHAIN/swift" ]; then
    echo "No Swift $VERSION toolchain at $TOOLCHAIN: install it as docs/howto.md says." >&2
    exit 1
fi
"$TOOLCHAIN/swift" build -c release --swift-sdk "$SDK"
"$TOOLCHAIN/llvm-objcopy" --strip-debug .build/release/AntikytheraCore.wasm .build/core.wasm
echo "$(pwd)/.build/core.wasm: $(wc -c < .build/core.wasm | tr -d ' ') bytes, $(gzip -9 -c .build/core.wasm | wc -c | tr -d ' ') gzipped"
