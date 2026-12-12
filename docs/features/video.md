# Video

## What it does

Makes a movie of the mechanism over any date range: the gearing and every pointer moving as the
dates pass, the camera still or circling the mechanism, the date in the bottom left corner. Four
formats:

| Format | File | For |
|---|---|---|
| `h264` (default) | `.mp4` or `.mov` | playing anywhere |
| `hevc` | `.mp4` or `.mov` | about half H.264's size |
| `prores` | `.mov` | editing (ProRes 422) |
| `png` | a folder of `frame-00001.png`, `frame-00002.png`, … | editing, or exact frames |

All are 8-bit, as the renderer draws. The same movie can be made from the command line, from the
window (File → Export Video, ⌘E) or over the control channel.

## How to use it

From the command line:

```
.build/release/Antikythera --video year.mp4 --from -204-05-12T13:21 --to -203-05-12T13:21
.build/release/Antikythera --video saros.mov --from -204-05-12 --to -186-05-12 --duration 30 --format prores --view back
.build/release/Antikythera --video turn.mp4 --from -204-05-12 --to -203-05-12 --orbit 1 --size 1280x720 --caption off
.build/release/Antikythera --video frames --from -204-05-12 --to -203-05-12 --format png --fps 24
```

Options: `--from` and `--to` (both needed, the command-line date form), `--duration <seconds>`
(10), `--fps <1…120>` (30), `--format h264|hevc|prores|png` (h264), `--size <w>x<h>`
(1920x1080; even for every format but PNG), `--view front|back|side` (front), `--orbit <turns>` (0;
`1/2`, `-1` too), `--caption on|off` (on), and every setting `--render` takes (`--plates`,
`--pointer-reset` with `--last-reset`, `--leap-step` with `--last-leap-step`, `--moon-phase` with `--sun-distance`, `--calendar-ring`, `--planet-calibration`,
`--dragon-hand`, `--moon-cylinder`, `--anchor`, `--train`, `--evidence`, `--hypothetical`, `--labels`, `--lettering greek|english`), and `--explode <amount>` or
`--explode <from>:<to>`: the parts pulled apart, or coming apart over the movie from its first frame to
exactly its last ([exploded-view.md](exploded-view.md)), and `--cutaway half|quarter` with
`--cut-angle <degrees>` and `--cut-open <amount>` or `--cut-open <from>:<to>`: a wedge cut away, or
opening over the movie ([cutaway-view.md](cutaway-view.md)). It prints its progress every tenth of the way. A manual pointer
reset or leap step counts as set right at `--from`. A failed movie exits 1.

Refused, with the reason, before any frame is drawn: equal start and end dates; a date before
4713 BC January 1 or after AD 999,999; fewer than 2 frames or more than 108,000 (in the window's sheet, more than 108,000 seconds is refused at once); more than 8192 pixels a side; an
orbit of more than 100 turns either way; a file name that doesn't fit the format (ProRes needs
`.mov`, H.264 and HEVC `.mp4` or `.mov`, PNG frames a name without an extension); a path that is
a folder, for a movie; for PNG frames, a path that is a file or a folder that already holds files;
a size the encoder can't take. The last three are found when the file is opened: from the window
and the `video` command they show up after the reply `writing …`, as `video status` → `failed …`
(in the sheet, "Failed: …").

In the window, File → Export Video (⌘E) opens a sheet with the dates (filled in with the date
shown and a year later), seconds, frames a second, size, format, camera ("As in the window", panned too, or a
named view), turns round and the date caption; the sheet offers 24, 30 or 60 frames a second and
1280 × 720, 1920 × 1080 or 3840 × 2160 (other rates and sizes: the command line or `video`). Export… asks where to save, then the sheet shows
the frames done and a Cancel button. The window can be used meanwhile; changes made in it don't
reach the movie, which is drawn with the settings, plates, exploded view and cutaway shown when it started.

Over the control channel (a window started with `--control`):

```
scripts/control.sh video /tmp/year.mp4 from 205 BC May 12 13:21 to 204 BC May 12 seconds 20 orbit 1
scripts/control.sh video status        # writing 120/600 frames to …, finished …, cancelled …: nothing kept, failed …: …, or no movie written yet
scripts/control.sh video cancel        # cancelling …, or no movie is being written
```

`video` takes an absolute path (without spaces), then `from` and `to` (any form the date field
takes) and, in any order, `seconds`, `fps`, `format`, `size`, `view`, `orbit`, `caption`, `explode`
(an amount, or `0:1` to come apart over the movie), `cutaway` (`half` or `quarter`, then an angle,
90 if left out, not the window's) and `cut-open` (with `cutaway`: an amount, 1 if left out, or `0:1`
to open over the movie). Without `view` the movie starts from the window's camera;
without `explode` its parts are as far apart as the window is set to, and without `cutaway` cut as
the window is. It replies at once
(`writing 600 frames (20 s at 30 a second), 1920x1080 H.264 to /tmp/year.mp4`) and refuses a
second movie while one is being written.

## How it works

- **Frames' dates** (`Movie.moment(ofFrame:)`): frame *i* of *n* shows the start date plus
  *i* ÷ (*n* − 1) of the range, in exact fractions of a day, so the first frame is exactly the
  start date and the last exactly the end date, over any range. Nothing is added up frame by
  frame. The frame count is the seconds times the frame rate, rounded.
- **Orbit** (`Movie.camera(ofFrame:)`): the camera turns about the vertical by
  *orbit* × *i* ÷ *n* turns, so a whole number of turns loops without repeating a frame. It turns
  about the point the camera looks at: b1's center, or where the window was panned to.
- **Drawing and encoding** (`Movie.write`, `MovieWriter`): each frame is drawn offscreen exactly
  as `--render` draws it, the caption added (`DateCaption`), and handed straight to AVFoundation's
  encoder through macOS 27's pixel-buffer receiver, or written as a PNG. The loop runs on the main
  actor and yields between frames, so the window stays usable. At 1280 × 720 a frame takes a few
  milliseconds: 120 frames in under a second.
- **Color**: frames are sRGB. The movie is tagged Rec.709 primaries and matrix with the sRGB
  transfer curve, as Foldscape found shows the frames' own colors in QuickTime.
- **Whole or absent**: a movie is written to a hidden `.<name>.partial.<ext>` beside its path,
  read back to its end to count its frames, and only then put in place, replacing any file there.
  A failure, `video cancel` or quitting the window mid-way removes the partial file and leaves an
  older file at the path untouched. PNG frames go only into a new folder (its parent must exist)
  or an empty one (hidden files aside); a failure removes the frames written (and the folder, if
  it was made).

## Files

- `Sources/AntikytheraApp/Movie.swift`: a movie's dates, length, size, format, camera and
  caption; each frame's moment and camera; what can't be made; the frame loop.
- `Sources/AntikytheraApp/MovieWriter.swift`: AVFoundation or PNG output, the read-back check.
- `Sources/AntikytheraApp/DateCaption.swift`: the date drawn on a frame.
- `Sources/AntikytheraApp/VideoExport.swift`: a window's movie in progress, for `video status`
  and the sheet.
- `Sources/AntikytheraApp/VideoExportSheet.swift`: File → Export Video.
- `LaunchOptions.swift` (`--video`), `ControlCommand.swift` and `Viewer.swift` (`video`),
  `AntikytheraMain.swift`, `AntikytheraApp.swift` (the menu item, quitting mid-way).

## How it was checked

- `MovieTests`: frames run exactly from the start to the end date (also over 500 BC to AD 2100);
  the frame count rounds, and a duration of 10²⁰ seconds is refused, not trapped; the orbit turns the camera evenly, and round the point the window was panned to; H.264, HEVC and ProRes movies have
  their frames, size, codec (`avc1`, `hvc1`, `apcn`) and length; a PNG frame is byte for byte
  `--render`'s picture at its moment and camera; an H.264 frame decodes to within 3/255 on
  average of `--render`'s and is more than twice as far from another frame's; the caption
  changes only the bottom of the frame; a cancelled movie leaves nothing, and an older file at
  its path untouched; a folder path is refused; PNG frames need an empty folder; the `video`
  command reads its words; the window writes from its own camera and refuses a second movie.
- `LaunchOptionsTests`: `--video` takes its options and defaults, and refuses what it can't
  make.
- Faults planted: tagging the Rec.709 transfer curve, the frames' dates off by one frame, and
  removing the old file before writing each made a test fail (one-off, step 9a).
- From the command line: a 4-second 1280 × 720 H.264 movie of a year (120 frames) written in
  under a second and read by `avmediainfo` as 4.000 s, H.264, 1280 × 720, 30 fps; PNG frames of
  an orbiting back view looked at: the first at the start date, the last at the end date, the
  camera round the side (one-off, step 9a).
- In the window over the control channel: `video` wrote a 90-frame movie while `video status`
  followed it, a second `video` was refused, and `video cancel` part way through a 1,800-frame
  ProRes movie left no file (one-off, step 9a).

- File → Export Video opened in the window at 205 BC May 12 and looked at in one screenshot: the
  dates filled in (205 BC May 12 13:21:00 to 204 BC May 12 13:21:00), 10 seconds, 30, 1920 × 1080,
  H.264, "As in the window", 0 turns, the caption ticked; Close closed it. A scripted quit was
  refused while the sheet was open (one-off, step 9a).

## Not checked

- How the movies play in other players than QuickTime's decoder, and how the sheet feels to use.
- Quitting the window mid-export was not tried by hand; the code path is the same cancel.
- Exporting from the sheet itself (Export…, the save panel, the progress bar and Cancel): only
  the `video` command it runs was driven.

## Known limits

- 8-bit only: no 10-bit HEVC or 16-bit frames until the renderer draws more than 8 bits (Part 2's
  ray tracing).
- The control channel's `video` path can't contain a space.
- Stopping `--video` with Ctrl-C leaves its hidden `.<name>.partial.<ext>` file behind (an older
  file at the path is still untouched).
- The caption shows the date only, not b1's angle or the window label's warnings.
- No keyframed camera or date timeline (`docs/ideas.md`, Video).

## Decisions

- Frames are drawn and encoded directly, without Foldscape's PNG frames in between: ours take
  milliseconds, not seconds (step 9a, owner, 2026-12-07).
- Four formats, all 8-bit (H.264, HEVC, ProRes 422, PNG); Foldscape's 10-bit HEVC and 16-bit
  frames would add nothing to 8-bit frames (step 9a, owner, 2026-12-07).
- The date caption is on by default, `--caption off` to leave frames as `--render` draws them
  (step 9a, owner, 2026-12-07).
- An end date before the start date makes a movie that runs backwards, as the window can run
  backwards; it isn't refused (step 9a).
- The window's movie uses the settings and plates shown when it starts; changing them meanwhile
  doesn't reach it, so a movie is what was asked for (step 9a).
- A movie's frames come only from `Movie.moment(ofFrame:)` and `camera(ofFrame:)` (exact from the
  range, never added up) and are drawn by the same `MechanismScene` as `--render`; a movie is put
  at its path only once read back whole (`MovieTests`).
