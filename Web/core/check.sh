#!/bin/bash
# The portable core's check (step 73): builds core.wasm, then compares it in Node (check.mjs) with
# the Mac's results stored in the repository. Run from anywhere; exits 1 if anything differs.
#
#   Web/core/check.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
Web/core/build.sh
node Web/core/check.mjs
