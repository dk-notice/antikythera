#!/bin/bash
# The portable core's check (step 73): builds core.wasm and the Mac app (release), then compares
# them in Node (check.mjs). Run from anywhere; exits 1 if anything differs.
#
#   Web/core/check.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
Web/core/build.sh
xcrun swift build -c release --product Antikythera 2>&1 | tail -1
node Web/core/check.mjs
