# Window, render and commands

## What it does

The app shows the mechanism in a window, lit by a photographed studio, at a chosen moment, with
the date and b1's angle in the bottom left corner. Drag to orbit, scroll or pinch to zoom.
Everything it does can also be done without the window, or sent to a running window:

- `--render` draws one frame offscreen and saves it as a PNG;
- `--readout` prints the moment, every dial's reading (with the Saros cell's eclipse glyph and the
  next one, and which pointer reset is in use), the mean and true Sun, the Egyptian date on the
  calendar ring, the Moon and its phase, the angles of the Moon's uneven train (`moon train`: k1, k2, e6, e1, b3),
  the five planets and the Dragon Hand;
- `--glyphs` lists every eclipse glyph on the Saros dial with the dates it predicts
  ([eclipse-glyphs.md](eclipse-glyphs.md));
- `--layout` writes a flat drawing of one face as an SVG file, the back or, with `--face front`,
  the front ([layout.md](layout.md));
- `--plates` (and View → Plates in the window) picks the plates to draw: `front`, `back`
  and `circular` (the Circular Plate on b1), all three unless the list says otherwise
  ([back-dials-3d.md](back-dials-3d.md), [front-dial.md](front-dial.md),
  [circular-plate.md](circular-plate.md));
- `--pointer-reset auto|manual` (with `--last-reset <date>`) picks how the spiral pointers get
  back to the inner end of their slot; View → Reset Spiral Pointers resets them
  ([pointer-reset.md](pointer-reset.md));
- `--leap-step auto|manual` (with `--last-leap-step <date>`) picks how the calendar ring gets its
  extra day every fourth year, or the 354 ring its month at each intercalation; View → Step
  Calendar Ring sets it right ([sun-and-calendar.md](sun-and-calendar.md),
  [lunar-ring.md](lunar-ring.md));
- `--calendar-ring 365|354` picks the 2021 Egyptian ring (the default) or Budiselic et al.'s
  354-day lunar ring with its lunar-day pointer ([lunar-ring.md](lunar-ring.md));
- `--moon-phase differential|carman-di-cocco` (with `--sun-distance <n>`) picks what turns the
  Moon's phase sphere ([moon.md](moon.md));
- `--planet-calibration whole-tooth|exact` and `--dragon-hand on|off` pick how the planets were set
  at the epoch and whether the Dragon Hand is fitted ([planets.md](planets.md));
- `--control` makes the window listen for commands on a local socket, which
  `scripts/control.sh` sends.

## How to use it

```
.build/release/Antikythera                                   # the window, now, from the front
.build/release/Antikythera --date -204-05-12T13:21 --view back     # at the epoch, from the back
.build/release/Antikythera --render out.png --date -204-05-12 [--view front|back] [--plates front,back,circular|none] [--pointer-reset auto|manual] [--leap-step auto|manual] [--moon-phase differential|carman-di-cocco] [--calendar-ring 365|354] [--planet-calibration whole-tooth|exact] [--dragon-hand on|off] [--size 1920x1080]
.build/release/Antikythera --readout --date -204-05-12 [--planet-calibration whole-tooth|exact] [--dragon-hand on|off]
.build/release/Antikythera --glyphs --date -204-05-12
.build/release/Antikythera --layout back.svg --date -204-08-25
.build/release/Antikythera --layout front.svg --face front --date -204-05-12
.build/release/Antikythera --control                         # the window, listening for commands
scripts/make-app.sh && open build/Antikythera.app            # as an ordinary Mac app
```

With a window started with `--control`:

```
scripts/control.sh date -204-08-11T20:51     # show that moment
scripts/control.sh view back                 # look at a face: front or back
scripts/control.sh camera 30 20 400          # orbit and zoom: yaw°, pitch°, distance in mm
scripts/control.sh plates back               # which plates to draw: a list of front, back, circular, or none
scripts/control.sh capture frame.png         # save the window's frame
scripts/control.sh readout                   # as --readout prints it
scripts/control.sh pointer-reset manual      # the spiral pointers' reset: auto or manual (from auto, counts as reset now)
scripts/control.sh reset                     # under manual, reset the spiral pointers now
scripts/control.sh leap-step manual          # the calendar ring's leap step: auto or manual (from auto, counts as set now)
scripts/control.sh step-ring                 # under manual, set the calendar ring right now
scripts/control.sh moon-phase carman-di-cocco 19   # the phase gearing: differential, or carman-di-cocco [<sun distance>]
scripts/control.sh calendar-ring 354         # the calendar ring: 365 (2021) or 354 (lunar)
scripts/control.sh planet-calibration exact  # the planets' pin gears: whole-tooth or exact
scripts/control.sh dragon-hand on            # the Dragon Hand: on or off
```

Each prints the window's reply (one line, `date -0204-08-11 20:51:00`; one per reading for `readout`; the reset commands' replies are in [pointer-reset.md](pointer-reset.md), the leap step's in
[sun-and-calendar.md](sun-and-calendar.md), the calendar ring's in [lunar-ring.md](lunar-ring.md), the planets' in [planets.md](planets.md)), or a
line starting `error:` and exits 1. `capture` makes a relative file name absolute: the channel
itself takes only an absolute path ending in `.png`. For a window started with
`--control <path>`, add `--socket <path>` before the command. Options a command doesn't use (`--size` without `--render`, `--view` with
`--readout`, `--glyphs` or `--layout`, `--face` without `--layout`, `--plates` with `--readout`, `--glyphs` or `--layout`,
`--pointer-reset` with `--glyphs` or `--layout`, `--last-reset` without `--pointer-reset manual`,
`--leap-step`, `--moon-phase`, `--calendar-ring`, `--planet-calibration` or `--dragon-hand` with `--glyphs` or `--layout`, `--last-leap-step` without `--leap-step manual`, `--sun-distance` without
`--moon-phase carman-di-cocco`) and unknown commands are refused rather than ignored: a bad option prints the usage
and exits 2, a failed `--render` or `--layout` exits 1. `--render` draws 1280 × 800 pixels unless `--size`
says otherwise (1 to 16384 a side). Without `--date` the window opens at the moment it was
started and stays there; it doesn't follow the clock.

The views `front` and `back` look at a face from 20° below, 400 mm from b1's center (enough for the whole back gearing), with a 30°
field of view; dragging turns the view about the vertical and tilts it up to straight above or
below; zooming goes from 40 to 1200 mm. In `camera`, yaw 0 is the front and 180 the back;
positive pitch puts the camera below b1, looking up.

## How it works

- **One path for every action.** Each thing the window does is a `ControlCommand` run by
  `Viewer.perform`: dragging and scrolling send `camera`, and the control channel sends any of
  them. `--render` and the window draw through the same `MechanismScene` and `FrameRenderer`.
- **Drawing** (`FrameRenderer`, adapted from Lepine): each part is lit by the studio image alone,
  as image-based lighting with Filament's material model, into a high-range image with 4 samples
  a pixel; the samples are averaged, tone-mapped (Khronos PBR Neutral) and blended over a dark
  gray background by how much of the pixel the parts cover. No part shadows or reflects another.
  Lepine's ray tracing, ambient occlusion and depth of field were left out (Part 2).
- **Bronze** (`Material.bronze`): a metal of sRGB base color (0.74, 0.52, 0.30), roughness 0.3,
  chosen by eye. Hypothetical parts are `Material.paleBronze`, sRGB (0.70, 0.66, 0.60), roughness
  0.45, also chosen by eye; hypothetical front pointers over the pale rings are
  `Material.darkPaleBronze`, a gray of sRGB (0.36, 0.34, 0.31), roughness 0.4; the date label's
  third line says what the pale and gray parts are.
- **Control channel** (`ControlChannel`): a Unix-domain socket at `/tmp/antikythera-<user id>.sock`
  (or the path after `--control`). One connection per command: a line in, a reply out. A
  connection that sends nothing for 5 s is dropped; a client that hangs up early can't stop the
  app; a second window can't take over a socket a window is still listening on.
- **Capture** draws the window's current scene again, offscreen, at the window's size in pixels
  (2560 × 1600 for a 1280 × 800 window on a Retina screen), through the same renderer: the same
  picture as the window, without the date label.

## Files

- `Sources/AntikytheraApp/`: `AntikytheraMain.swift` (entry), `LaunchOptions.swift`,
  `AntikytheraApp.swift` (window, date label), `MechanismView.swift`, `Viewer.swift`,
  `ControlCommand.swift`, `ControlChannel.swift`, `OrbitCamera.swift`, `MechanismScene.swift`, `Plate.swift`,
  `Readout.swift`, `LayoutDrawing.swift` and `FrontLayoutDrawing.swift` (`--layout`)
- `Sources/Renderer/`: `FrameRenderer.swift`, `Shaders.metal`, `MeshShading.h`, `Material.swift`,
  `Camera.swift`, `OffscreenImage.swift`, `RenderScene.swift`, `GPUMesh.swift`, and the studio
  light (`StudioEnvironment.swift`, `Environment.metal`, `EnvironmentMapping.h`, the `.hdr` file
  in `Resources/`)
- `scripts/control.sh`, `scripts/make-app.sh`

## How it was checked

- `ControlChannelTests`: over a real socket, `date`, `readout`, `view`, `camera` (held in
  range), `capture` (a PNG of the window's size), `plates`, `pointer-reset`, `reset`,
  `leap-step`, `step-ring`, `moon-phase` and `calendar-ring`; bad commands answered `error:` with nothing
  changed; a client that hangs up before its reply leaves the channel working; a second channel
  at a taken path is refused.
- `LaunchOptionsTests`, `ReadoutTests`, `ReferenceImageTests` (three stored frames).
- Removing the SIGPIPE guard made `ControlChannelTests` crash the test run (one-off, step 1).
- `build/Antikythera.app` started with `--control` and driven with `scripts/control.sh`:
  readout, date, view, capture and a refused view all answered as expected, and the captures
  showed b1 turned a quarter from the epoch, from front and back; quitting the app removed the
  socket file (a program stopped with `kill` leaves it, and the next `--control` replaces it). A second copy started with `--control` was refused and the first kept answering; a client
  holding a connection open delayed the next command by 4.5 s, then it was answered (one-off,
  step 1).

## Not checked

- How dragging, scrolling and pinching feel, the date label's look ("Reset needed" and
  "Calendar ring off" included), View → Plates, View → Reset Spiral Pointers and View → Step
  Calendar Ring: by hand.
- Whether the bronze and the studio light look right to the eye: by hand.

## Known limits

- One window; no date picker or crank yet (step 8). The window's date changes only through the
  control channel.
- The window draws every display refresh, even when nothing changes.
- `capture` doesn't include the date label.

## Decisions

- Only Lepine's plain studio-lit drawing is adapted; its ray tracing, ambient occlusion and depth
  of field wait for Part 2 (owner, 2026-12-06).
- Edges smoothed by 4× multisampling rather than Lepine's temporal antialiasing: it needs no
  history between frames, so a still and a window frame are drawn the same way (step 1).
- No keyboard controls for the date in step 1; the control channel is enough until step 8
  (owner, 2026-12-06).
- The named views look from 20° below rather than straight on: straight on, the flat bronze faces
  reflect one patch of the studio and read as a flat disc (step 1).
- The control channel ignores SIGPIPE for the whole process: setting `SO_NOSIGPIPE` on each
  connection didn't stop a hung-up client killing the app (step 1).
- Lepine's studio turn (1.0 rad) and exposure (1.15) are kept as they were chosen there (step 1).
