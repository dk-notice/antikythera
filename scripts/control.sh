#!/bin/sh
# Send one command to a running Antikythera window started with --control, and print its reply.
#
#   scripts/control.sh date -204-05-12          show that moment (UT; Julian calendar before 1582-10-15)
#   scripts/control.sh date 2026-12-06T18:30
#   scripts/control.sh view front               or back
#   scripts/control.sh capture frame.png        save the window's frame (a relative path is taken
#                                               from the current folder)
#   scripts/control.sh readout                  the moment and every dial's reading
#   scripts/control.sh --socket <path> ...      a window started with --control <path>
#
# Exit code 0 if the window did it; 1 if it refused (the reply starts "error:") or no window is
# listening. The channel is a Unix-domain socket (ControlChannel.swift), reached with macOS's nc.

socket="/tmp/antikythera-$(id -u).sock"
if [ "$1" = --socket ]; then
    socket=$2
    shift 2
fi
if [ $# -eq 0 ]; then
    echo "usage: scripts/control.sh [--socket <path>] date <date> | view front|back | capture <file.png> | readout" >&2
    exit 2
fi
if [ ! -S "$socket" ]; then
    echo "No window is listening at $socket: start one with --control." >&2
    exit 1
fi

# The window may run in another folder, so a capture's file is passed as an absolute path.
if [ "$1" = capture ] && [ -n "$2" ]; then
    case $2 in
        /*) file=$2 ;;
        *) file="$(pwd)/$2" ;;
    esac
    set -- capture "$file"
fi

reply=$(printf '%s\n' "$*" | nc -U "$socket") || {
    echo "Couldn't reach the window at $socket." >&2
    exit 1
}
echo "$reply"
case $reply in
    error:*) exit 1 ;;
esac
