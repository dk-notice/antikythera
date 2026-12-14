#!/bin/bash
# Builds the readout probe to WebAssembly with the open-source toolchain pinned in docs/howto.md
# ("WebAssembly toolchain"), then strips the debug information a browser never uses:
# Web/readout-probe/.build/probe.wasm, which index.html and compare.mjs load.
#
#   Web/readout-probe/build.sh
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
"$TOOLCHAIN/llvm-objcopy" --strip-debug .build/release/ReadoutProbe.wasm .build/probe.wasm
echo "$(pwd)/.build/probe.wasm: $(wc -c < .build/probe.wasm | tr -d ' ') bytes, $(gzip -9 -c .build/probe.wasm | wc -c | tr -d ' ') gzipped"
