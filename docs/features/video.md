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
`1/2`, `-1` too), `--caption on|off` (on), `--credit on|off` (on: the credit under the date
and the record in the file, [export-credit.md](export-credit.md)), and every setting `--render` takes (`--plates`,
`--pointer-reset` with `--last-reset`, `--leap-step` with `--last-leap-step`, `--moon-phase` with `--sun-distance`, `--calendar-ring`, `--planet-calibration`,
`--dragon-hand`, `--moon-cylinder`, `--knob`, `--anchor`, `--train`, `--colors`, `--hypothetical`, `--labels`, `--lettering greek|english`, `--occlusion on|off`, `--shadows on|off`, `--finishes on|off`, `--age polished|toned|used`), and `--explode <amount>` or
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
named view), turns round, the date caption and the credit line; the sheet offers 24, 30 or 60 frames a second and
1280 × 720, 1920 × 1080 or 3840 × 2160 (other rates and sizes: the command line or `video`). Export… asks where to save, then the sheet shows
the frames done and a Cancel button. The window can be used meanwhile; changes made in it don't
reach the movie, which is drawn with the settings, plates, exploded view and cutaway shown when it started.

Over the control channel (a window started with `--control`):

```
scripts/control.sh video /tmp/year.mp4 from 205 BC May 12 13:21 to 204 BC May 12 seconds 20 orbit 1
scripts/control.sh video status        # writing 120/600 frames to …, finished …, canceled …: nothing kept, failed …: …, or no movie written yet
scripts/control.sh video cancel        # canceling …, or no movie is being written
```

`video` takes an absolute path (it runs to the first of the words below, so it may hold spaces but
not one of those words on its own: `video /tmp/my movie.mp4 from …`; `scripts/control.sh` makes a
relative one absolute; quote it if it has spaces), then `from` and `to` (any form the date field
takes) and, in any order, `seconds`, `fps`, `format`, `size`, `view`, `orbit`, `caption`, `credit`, `explode`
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
  as `--render` draws it (8 shifted passes averaged, with ambient occlusion unless `--occlusion off` and shadows unless `--shadows off`:
  [lighting.md](lighting.md)), then the date caption and the credit added (`PictureCaption`), and handed straight to AVFoundation's
  encoder through a pixel-buffer adaptor (`MovieWriter.append` waits until the encoder is ready for each frame), or written as a PNG. The loop runs on the main
  actor and yields between frames, so the window stays usable. At 1280 × 720, eight passes with
  shadows, a frame takes about 10 ms: 300 frames in 3.7 s for the whole run, launch included (an M4
  Max, 2026-12-14).
- **Color**: frames are sRGB. The movie is tagged Rec.709 primaries and matrix with the sRGB
  transfer curve, as Foldscape found shows the frames' own colors in QuickTime.
- **Whole or absent**: a movie is written to a hidden `.<name>.partial.<ext>` beside its path,
  read back to its end to count its frames, and only then put in place, replacing any file there.
  A failure, `video cancel` or quitting the window mid-way removes the partial file and leaves an
  older file at the path untouched; a cancel that comes with the last frame or while the movie
  finishes still cancels, checked again just before the file is put in place. PNG frames go only into a new folder (its parent must exist)
  or an empty one (hidden files aside); a failure removes the frames written (and the folder, if
  it was made).

## Files

- `Sources/AntikytheraApp/Movie.swift`: a movie's dates, length, size, format, camera and
  caption; each frame's moment and camera; what can't be made; the frame loop.
- `Sources/AntikytheraApp/MovieWriter.swift`: AVFoundation or PNG output, the read-back check.
- `Sources/AntikytheraApp/DateCaption.swift`: the date's text; `PictureCaption.swift` draws it
  with the credit ([export-credit.md](export-credit.md)).
- `Sources/AntikytheraApp/VideoExport.swift`: a window's movie in progress, for `video status`
  and the sheet.
- `Sources/AntikytheraApp/VideoExportSheet.swift`: File → Export Video.
- `LaunchOptions.swift` (`--video`), `ControlCommand.swift` and `Viewer.swift` (`video`),
  `AntikytheraMain.swift`, `AntikytheraApp.swift` (the menu item, quitting mid-way).

- Tests: `MovieTests` (frames exact from the start to the end date, the frame count, the orbit,
  each format's frames, size and codec, a frame against `--render`'s, the caption, a canceled or
  unfinished movie, one canceled with its last frame, PNG frames needing an empty folder, the `video` command and a path with spaces, the window's movie,
  the explode, cut, occlusion and options reaching its frames),
  `LaunchOptionsTests` (`--video`'s options, defaults and refusals).

## Known limits

- 8-bit only: no 10-bit HEVC or 16-bit frames until the renderer draws more than 8 bits.
- The control channel's `video` path can't hold one of the command's own words (`from`, `to`,
  `fps`, …) standing alone between spaces.
- Stopping `--video` with Ctrl-C leaves its hidden `.<name>.partial.<ext>` file behind (an older
  file at the path is still untouched).
- The caption shows the date only, not b1's angle or the window label's warnings.
- No keyframed camera or date timeline (planned: `docs/plan.md`, step 86).
- Not verified: how the movies play in players other than QuickTime's decoder, and how the sheet
  feels to use. Quitting the window mid-export wasn't tried by hand (the code path is the same
  cancel). Exporting from the sheet itself (Export…, the save panel, the progress bar and Cancel)
  isn't tested: only the `video` command it runs is.

## Decisions

- Frames are drawn and encoded directly, without Foldscape's PNG frames in between: ours take
  milliseconds, not seconds (step 9a, owner, 2026-12-07).
- Four formats, all 8-bit (H.264, HEVC, ProRes 422, PNG); Foldscape's 10-bit HEVC and 16-bit
  frames would add nothing to 8-bit frames (step 9a, owner, 2026-12-07).
- The date caption is on by default, `--caption off` to leave it out (step 9a, owner,
  2026-12-07). The credit is a switch of its own, `--credit` (step 56).
- An end date before the start date makes a movie that runs backwards, as the window can run
  backwards; it isn't refused (step 9a).
- The window's movie uses the settings and plates shown when it starts; changing them meanwhile
  doesn't reach it, so a movie is what was asked for (step 9a).
- A movie's frames come only from `Movie.moment(ofFrame:)` and `camera(ofFrame:)` (exact from the
  range, never added up) and are drawn by the same `MechanismScene` as `--render`; a movie is put
  at its path only once read back whole (`MovieTests`).
