#!/bin/sh
# Build Antikythera and run its tests (Swift Testing, through SwiftPM), printing only a short summary.
#
#   scripts/test.sh                       all tests
#   scripts/test.sh <Suite>               one suite, e.g. scripts/test.sh ArchitectureTests
#   scripts/test.sh <Suite>/<test>        one test,  e.g. scripts/test.sh ArchitectureTests/mechanismNeverReadsTheClock
#   scripts/test.sh --debug [<filter>]    build without optimization: slower tests, but a crash
#                                         points at the exact line
#
# Tests are built optimized (`-c release`): in Lepine, whose test setup this is, the geometry and
# rendering tests took about 20 s optimized against about five minutes unoptimized. `-enable-testing` lets `@testable import` see inside
# the modules, and `-assert-config Debug` keeps `assert` and `assertionFailure` checks, which an
# optimized build would otherwise drop.
#
# The filter argument is passed to `swift test --filter`, so it is a regular expression matched
# against "<Module>.<Suite>/<test>()".
#
# Full output: build/test.log. Exit code 0 only when the build succeeded, at least one test ran,
# and every test passed.
#
# Pass marker: a full run (no arguments) deletes build/tests-passed first, and after every test
# passed on a checkout with no uncommitted changes writes the commit hash there.
# scripts/guard.py refuses a push to main without it. The lines that do it are marked
# "pass marker".
#
# Traps it guards against:
# - Running from the wrong folder: it always runs from the repository root.
# - A filter that matches nothing: `swift test` then reports success with zero tests run. Here
#   that is a failure.
# - Mixed XCTest and Swift Testing summaries ("Executed 0 tests" next to a real result): XCTest is
#   switched off; the project uses Swift Testing only.
# - Build products scattered outside build/: SwiftPM's scratch folder is build/spm (ignored by git).

cd "$(dirname "$0")/.." || exit 1
mkdir -p build
log=build/test.log
[ $# -eq 0 ] && rm -f build/tests-passed                          # pass marker

if [ ! -f Package.swift ]; then
    echo "No Package.swift: run from a checkout of the repository." >&2
    exit 1
fi

debug=
if [ "$1" = --debug ]; then
    debug=1
    shift
fi

if [ $# -gt 1 ]; then
    echo "usage: scripts/test.sh [--debug] [<Suite> | <Suite>/<test>]" >&2
    exit 2
fi

filter=$1
set --
if [ -z "$debug" ]; then
    set -- -c release -Xswiftc -enable-testing -Xswiftc -assert-config -Xswiftc Debug
fi
if [ -n "$filter" ]; then
    set -- "$@" --filter "$filter"
fi
# NO_COLOR keeps terminal color codes out of the log, so grep can read it.
NO_COLOR=1 swift test --scratch-path build/spm --disable-xctest "$@" >"$log" 2>&1
status=$?

# Swift Testing ends each run with a line such as
#   "✔ Test run with 12 tests in 3 suites passed after 0.031 seconds."
#   "✘ Test run with 12 tests in 3 suites failed after 0.031 seconds with 2 issues."
# SwiftPM runs each test target as a separate run, so there is one such line per target: add
# them up, or an early target's result is hidden behind the last one's.
runs=$(grep -E 'Test run with [0-9]+ tests?' "$log")

# A test that crashes (a failed assert or precondition, say) takes its whole run with it: that
# run prints no summary line, only SwiftPM's "exited with unexpected signal".
crashed() { grep -q 'exited with unexpected signal' "$log"; }
report_crash() {
    echo "A test crashed:"
    # Swift's own message names the file and line ("…/X.swift:12: Fatal error: …").
    grep -E 'Fatal error|failed: file|Precondition failed|Assertion failed' "$log" | head -n 5
    [ -z "$debug" ] && echo "For the exact line: scripts/test.sh --debug${filter:+ $filter}"
    return 0
}

if [ -z "$runs" ]; then
    if grep -q 'No matching test cases were run' "$log"; then
        echo "No tests matched '$filter': counted as a failure."
    elif crashed; then
        report_crash
        echo "Full log: $log"
    else
        echo "Build failed. Errors:"
        # Compiler errors start with a file path; package errors with "error:".
        grep -E '^(/.*: )?error:' "$log" | sed "s|^$(pwd)/||" | sort -u | head -n 20
        echo "Full log: $log"
    fi
    exit 1
fi

# Each failed expectation, one line each.
grep -E '^✘ Test .* recorded an issue' "$log" | head -n 20
if crashed; then report_crash; status=1; fi
count=$(printf '%s\n' "$runs" | sed -nE 's/.*Test run with ([0-9]+) tests?.*/\1/p' | awk '{n += $1} END {print n + 0}')
failed_runs=$(printf '%s\n' "$runs" | grep -c ' failed after')
if [ "$failed_runs" -gt 0 ] || [ $status -ne 0 ]; then
    echo "✘ $count tests in $(printf '%s\n' "$runs" | wc -l | tr -d ' ') runs: FAILED."
else
    echo "✔ $count tests in $(printf '%s\n' "$runs" | wc -l | tr -d ' ') runs: all passed."
fi
if [ "$count" = 0 ]; then
    echo "No tests ran: counted as a failure."
    exit 1
fi
if [ "$failed_runs" -gt 0 ] && [ $status -eq 0 ]; then status=1; fi
[ $status -ne 0 ] && echo "Full log: $log"
if [ $status -eq 0 ] && [ -z "$filter" ] && [ -z "$debug" ] && git diff --quiet HEAD; then   # pass marker
    git rev-parse HEAD > build/tests-passed                                                 # pass marker
fi                                                                                          # pass marker
exit $status
