#!/bin/sh
# Send one command to a running Antikythera window started with --control, and print its reply.
#
#   scripts/control.sh date -204-05-12          show that moment (UT; Julian calendar before 1582-10-15)
#   scripts/control.sh date 2026-12-06T18:30
#   scripts/control.sh view front               or back, side
#   scripts/control.sh camera 30 20 400         orbit and zoom: yaw and pitch in degrees, distance in mm
#   scripts/control.sh camera 0 20 200 0 -100 0 the same, panned: the point looked at, mm from b1's center
#   scripts/control.sh plates front,back        which plates to draw: front, back, circular, display, main, case, dome, front-cover, back-cover (any of them, by commas) or none
#   scripts/control.sh capture frame.png        save the window's frame (a relative path is taken
#                                               from the current folder)
#   scripts/control.sh readout                  the moment and every dial's reading
#   scripts/control.sh pointer-reset manual     the spiral pointers' reset: auto or manual
#   scripts/control.sh reset                    under manual, lift the spiral pointers back
#   scripts/control.sh leap-step manual         the calendar ring's leap step: auto or manual
#   scripts/control.sh step-ring                under manual, set the calendar ring right
#   scripts/control.sh moon-phase carman-di-cocco 19   the phase gearing: differential, or
#                                               carman-di-cocco [<sun distance>]
#   scripts/control.sh calendar-ring 354        the calendar ring: 365 (2021) or 354 (lunar)
#   scripts/control.sh video /tmp/a.mp4 from -204-05-12 to -203-05-12   write a movie (a relative
#                                               path is made absolute; quoted, it may hold spaces);
#                                               video status, video cancel
#   scripts/control.sh --socket <path> ...      a window started with --control <path>
#
# The script passes any command on; the window knows them (ControlCommand.swift), and
# docs/features/window-and-commands.md describes each.
#
# Exit code 0 if the window did it; 1 if it refused (the reply starts "error:"), no window is
# listening, or the connection was dropped without a reply. The channel is a Unix-domain socket (ControlChannel.swift), reached with macOS's nc.

# The window's default socket, in macOS's temporary folder for this user (ControlChannel.defaultPath).
folder=$(getconf DARWIN_USER_TEMP_DIR)
socket="${folder%/}/antikythera.sock"
if [ "$1" = --socket ]; then
    if [ -z "$2" ]; then
        echo "usage: scripts/control.sh --socket <path> <command>: the path is missing" >&2
        exit 2
    fi
    socket=$2
    shift 2
fi
if [ $# -eq 0 ]; then
    echo "usage: scripts/control.sh [--socket <path>] date <date> | view front|back|side | crank <turns> | camera <yaw> <pitch> <distance> | plates <list> | capture <file.png> | readout | pointer-reset auto|manual | reset | leap-step auto|manual | step-ring | moon-phase <gearing> | calendar-ring 365|354 | video <path> from <date> to <date> … | video status|cancel | about | … (every command: docs/features/window-and-commands.md)" >&2
    exit 2
fi
if [ ! -S "$socket" ]; then
    echo "No window is listening at $socket: start one with --control." >&2
    exit 1
fi

# The window may run in another folder, so a capture's or a video's file is passed as an
# absolute path (`video status` and `video cancel` name no file).
if { [ "$1" = capture ] || [ "$1" = video ]; } && [ -n "$2" ] && [ "$2" != status ] && [ "$2" != cancel ]; then
    command=$1 file=$2
    shift 2
    case $file in
        /*) ;;
        *) file="$(pwd)/$file" ;;
    esac
    set -- "$command" "$file" "$@"
fi

reply=$(printf '%s\n' "$*" | nc -U "$socket") || {
    echo "Couldn't reach the window at $socket." >&2
    exit 1
}
# Every command has a reply, so none means the connection was dropped (the window quit, or
# refused a line that didn't arrive whole in time).
if [ -z "$reply" ]; then
    echo "No reply from the window at $socket: the connection was dropped." >&2
    exit 1
fi
echo "$reply"
case $reply in
    error:*) exit 1 ;;
esac
