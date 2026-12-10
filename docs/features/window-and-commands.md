# Window, render and commands

## What it does

The app shows the mechanism in a window, lit by a photographed studio, at a chosen moment, with
the date and b1's angle in the bottom left corner. Drag to orbit, shift-drag or right-drag to pan,
scroll or pinch to zoom. A
control bar along the bottom picks the face or the Side, moves the date, turns the crank
([crank.md](crank.md)) and runs the mechanism on by itself, and its Settings
button opens a panel down the window's right side with every reconstruction option, the evidence
view, the labels and the plates (below). What is chosen there, but for one train, the exploded
view and the cutaway, is kept for the next launch (below, "Saved settings").
Everything it does can also be done without the window, or sent to a running window:

- `--render` draws one frame offscreen and saves it as a PNG;
- `--video` writes a movie of a date range, as File → Export Video (⌘E) and the `video` command
  do ([video.md](video.md));
- `--readout` prints the moment, the crank's turns since the epoch, every dial's reading (with the Saros cell's eclipse glyph and the
  next one, and which pointer reset is in use), the mean and true Sun, the Egyptian date on the
  calendar ring, the Moon and its phase, the angles of the Moon's uneven train (`moon train`: k1, k2, e6, e1, b3),
  the five planets and the Dragon Hand, among others (the Julian day, b1's turns and angle, the
  time setting, the phase gearing, the lunar anomaly, the calibration, the ring's kind and leap step);
- `--glyphs` lists every eclipse glyph on the Saros dial with the dates it predicts
  ([eclipse-glyphs.md](eclipse-glyphs.md));
- `--layout` writes a flat drawing of one face as an SVG file, the back or, with `--face front`,
  the front, or with `--train <output>` that one train on the face its gears are on
  ([layout.md](layout.md));
- `--connections` prints what drives and what holds every drawn part, and the known gaps
  ([connections.md](connections.md));
- `--train <output>` on its own prints one output's train from the crank, with each part's teeth
  and turns; with `--render` or `--video` it draws only that train (View → Show Train or the
  Settings panel's One train group in the window) ([one-train.md](one-train.md));
- `--explode <amount>` with `--render` or `--video` draws the parts pulled apart along b1's axis,
  0 assembled to 1 fully apart; `--explode <from>:<to>` comes apart over a movie (View → Exploded
  View or the Settings panel's slider in the window) ([exploded-view.md](exploded-view.md));
- `--cutaway half|quarter` with `--render` or `--video` cuts a wedge out along b1's axis, its
  middle at `--cut-angle <degrees>` clockwise from 12 o'clock seen from the front (90), open by
  `--cut-open <amount>` (1); `--cut-open <from>:<to>` opens over a movie (View → Cutaway or the
  Settings panel's Cutaway group in the window) ([cutaway-view.md](cutaway-view.md));
- `--plates` (and View → Plates or the Settings panel in the window) picks the plates to draw: `front`, `back`
  and `circular` (the Circular Plate on b1), `main` (the Main Plate with b1's brackets and spacers,
  [frame.md](frame.md)), `display`, the front's ring display with everything resting on it, and
  `case`, the wooden case with its battens and rails ([case.md](case.md)), and `dome`, the Earth's
  dome over the Moon pointer's hub ([ring-markings.md](ring-markings.md)); all seven unless the list
  says otherwise. `front-cover` and `back-cover`, the covers over the dials ([case.md](case.md)),
  only when the list names them. A plate list saved in the window before the Main Plate, the case
  or the dome's own entry was drawn shows them
  ([back-dials-3d.md](back-dials-3d.md), [front-dial.md](front-dial.md),
  [circular-plate.md](circular-plate.md));
- `--evidence on|off` and `--hypothetical shown|hidden` (and View → Tint by Evidence and Hide
  Hypothetical Parts, or the Settings panel's Evidence group) tint every part by its evidence and
  hide the hypothetical ones, for the window, `--render` and `--video`
  ([evidence-view.md](evidence-view.md));
- `--labels on|off` (and View → Labels, ⌥⌘L, or the Settings panel's Labels group) stamps
  each gear's name, teeth and source round its rim, and the plates' and brackets' names and
  sources on them, for the window, `--render` and `--video`
  ([labels.md](labels.md));
- `--pointer-reset auto|manual` (with `--last-reset <date>`) picks how the spiral pointers get
  back to the inner end of their slot; View → Reset Spiral Pointers (⇧⌘R) resets them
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
- `--anchor <date>` re-anchors the dials: set up again to the sky on that date (3000 BC to
  AD 3000 only); faithful without
  it or with `--anchor faithful` ([re-anchor.md](re-anchor.md));
- `--settings` opens the window with the Settings panel shown;
- `--no-bar` opens the window with the control bar hidden;
- `--defaults` opens the window from the defaults, ignoring the saved settings, and saves nothing
  it changes (below, "Saved settings");
- `--run <days a second>` starts the window running from `--date` (or now): `1`, `0.5`, `1/24`,
  negative to run backwards, at most 3652.5 (ten years a second) either way;
- `--control` makes the window listen for commands on a local socket, which
  `scripts/control.sh` sends.

### The control bar and keys

| Control | Does | Command |
|---|---|---|
| Front, Back, Side | look at a face, or at the right side where the crank comes out | `view front`, `view back`, `view side` |
| − Year, − Month, − Day, Day +, Month +, Year + | step the date | `step -1 year` … `step 1 year` |
| the date field | type a date in UT and press Return; Escape or a click elsewhere drops it; a date it can't read turns its border red | `date <date>` |
| Now | the clock's moment | `now` |
| Epoch | the epoch, 205 BC May 12 13:21 UT: the first full moon of the Saros dial, where the dials start | `epoch` |
| the crank knob | drag round it, clockwise to go forward: a turn is 78.6 days ([crank.md](crank.md)) | `crank <turns>` |
| ◀ ❚❚ ▶ | run backwards, stop, run forwards | `run -<speed>`, `stop`, `run <speed>` |
| the speed menu | 1 hour, 1 day, 1 week, 30 days or 1 year a second; picking one runs at it, in the last run's direction | `run <days a second>` |
| ←, → (⇧ for a month) | step a day (a month) | `step ±1 day`, `step ±1 month` |
| space | run at the last speed, or stop | `run <last speed>`, `stop` |
| Settings (⌃⌘I, View → Show Settings) | show or hide the Settings panel | none: `--settings` at launch |
| View → Hide Control Bar (⌥⌘B) | hide or show the bar itself; the date label stays at the bottom left, the menus and keys still work, and the bar comes back at the next launch | none: `--no-bar` at launch |

The keys work whatever was clicked last, except while a text field (the date field, the Sun distance, the Export Video sheet's) is being
typed in. A day
step moves exactly one day; a month or year step keeps the day and time, a day the month lacks
becoming its last (31 January + 1 month is 28 or 29 February, `CalendarDate.adding(months:)`).
The date field shows the moment in historians' form, `205 BC May 12 13:21:00`, and reads that or
the command-line form; it also takes `May 12 205 BC`, `BCE`/`CE`, and month names cut to three
letters (`DateEntry`). Dates run from 4713 BC January 1 to AD 999,999 December 31 23:59:59
(`Viewer.earliest`, `Viewer.latest`): a step or crank past either end is refused, and a run stops
there. Far past the latest year the gear trains' 128-bit arithmetic would overflow.

### The Settings panel

One group for each reconstruction option, then the one train shown, the exploded view, the cutaway, the evidence view, the labels and the plates, in this order, each with a line saying what it is and
where it comes from; every control runs the command beside it. The 2021 model's own settings come
first; the groups whose every other choice departs from it are under **Alternative
reconstructions**, a row closed at each launch that opens and closes with a click. While closed, it
names any alternative in use in orange ("In use: 354 ring, re-anchored"), so none is on unseen:

| Group | Choices | Command |
|---|---|---|
| Leap step | Automatic; By hand, with Set Ring Right Now | `leap-step auto\|manual`, `step-ring` |
| Spiral pointers' reset | Automatic; By hand, with Reset Spiral Pointers Now | `pointer-reset auto\|manual`, `reset` |
| Dragon Hand | Fitted (hypothetical) | `dragon-hand on\|off` |
| *Alternative reconstructions:* | | |
| Calendar ring | 365 days, Egyptian (2021 model); 354 days, lunar (correction) | `calendar-ring 365\|354` |
| Moon phase gearing | 2021 differential; Carman & Di Cocco (hypothetical), with the Sun distance (2 to 1000, read on Return) | `moon-phase …` |
| Planet calibration | Pin gears to a whole tooth (2021 model); Pin gears exactly (idealized) | `planet-calibration whole-tooth\|exact` |
| Time | Faithful (2021 model); Re-anchored (modern sky), anchored to the date shown, with the anchor date and Re-anchor to Date Shown; for a date shown outside 3000 BC to AD 3000, Re-anchored greyed out while faithful and Re-anchor to Date Shown greyed out, with a note | `anchor faithful\|<date>` |
| One train | All parts, or one output's train ([one-train.md](one-train.md)); not kept between launches | `train <output>\|all` |
| Exploded view | A slider from Assembled to Exploded ([exploded-view.md](exploded-view.md)); not kept between launches | `explode <0 to 1>` |
| Cutaway | Cut: None, Half or Quarter; Facing, 0° to 360° in 15° steps ([cutaway-view.md](cutaway-view.md)); not kept between launches | `cutaway off\|half\|quarter [<angle> [<0 to 1>]]` |
| Evidence | Tint by evidence; Hide hypothetical parts | `evidence on\|off`, `hypothetical shown\|hidden` |
| Labels | Gear, plate and bracket labels ([labels.md](labels.md)) | `labels on\|off` |
| Show | Front plate, Back plate, Circular Plate, Ring display, Main Plate, Case, Front Cover, Back Cover | `plates …` |
| (last) | Restore Defaults: every setting above back to its default, the saved ones forgotten | `defaults` |

A setting changed over the control channel shows in the panel at once. Switching to Carman & Di
Cocco starts at Aristarchus's 19, and picking it again keeps the distance in use; a Sun distance
outside 2 to 1000 turns the field's border red and isn't used; one typed and left without Return
is dropped, as in the date field.

### Pure 2021 and the alternatives

Every setting's default is the model of Freeth et al. 2021 and its supplement [F2021, F2021-SI]
(sources: [docs/research.md](../research.md#sources)); `ReconstructionOptionsTests/defaultsArePure2021`
fails if one changes. Each other choice departs from that model like this:

| Choice | How it departs from 2021 | Source |
|---|---|---|
| Calendar ring: 354 days | A lunar calendar instead of the Egyptian 365-day year, read by a lunar-day pointer added for it (hypothetical); the hole counts favor it | Budiselic et al. 2020 [BTDR2020], Woan & Bayley 2024 [WB2024] |
| Moon phase: Carman & Di Cocco | A pin-and-slot after the differential, showing the half moon where Aristarchus put it | Carman & Di Cocco 2016 [CDC2016] |
| Planet calibration: exact | Each pin gear set exactly to its planet, which re-meshed gears can't be; 2021 says only that the planets were set to the sky on a chosen date, and whole teeth are what its gearing allows | Idealization (this app); whole teeth from Freeth & Jones 2012 [FJ2012 §3.9] |
| Time: re-anchored | Every pointer set again to the modern sky on a chosen date, not left running from 205 BC | This app, with modern formulas ([re-anchor.md](re-anchor.md)) |
| Dragon Hand: off | The 2021 model is drawn and built with it, though its authors call it "an option" with no physical evidence; off leaves it out | [F2021 Fig. 5b; F2021-SI §6.2.3, §6.2.5] |

Not departures: the leap step and the spiral pointers' reset by hand. The 2021 ring is turned back
by hand every fourth year [F2021-SI §6.4.2], and the spiral pointers' followers are lifted back by
hand [ASCE2014 §2.1]; "automatic" shows the same machine kept up to date,
"by hand" the machine left alone. The epoch, 205 BC, isn't a setting: the 2021 papers don't give
one, and it comes from Freeth 2014 [F2014], the same lead author.

### Saved settings

Each reconstruction option, the evidence view, the labels and the plates are kept for the next
launch, however it was changed (the panel, the View menu or the control
channel). The window opens with them; an option given on the command line replaces its saved
value for that launch only, and isn't saved:

```
.build/release/Antikythera                       # the settings as last left
.build/release/Antikythera --dragon-hand off     # without the Dragon Hand this time; the saved choice stays
.build/release/Antikythera --defaults            # the defaults; nothing changed is saved
scripts/control.sh defaults                      # "settings at their defaults"; the saved ones forgotten
```

Not kept: the date (the window opens at the moment it starts, or `--date`), the camera, running, the one train shown, the exploded view, the cutaway,
whether the panel and the bar are shown, and a Sun distance typed without Return. The manual
spiral pointer reset and leap step are kept as "by hand", but count as set right at the moment
the window opens, as `--pointer-reset manual` does. Only the window reads the saved settings: `--render`, `--video`, `--readout` and the other
command-line outputs never do: each draws or prints what its command line says, on any Mac.

## How to use it

```
.build/release/Antikythera                                   # the window, now, from the front
.build/release/Antikythera --date -204-05-12T13:21 --view back     # at the epoch, from the back
.build/release/Antikythera --date -204-05-12T13:21 --run 365.25    # at the epoch, b1 turning once a second
.build/release/Antikythera --settings --dragon-hand off      # the Settings panel open, the Dragon Hand taken off
.build/release/Antikythera --render out.png --date -204-05-12 [--view front|back|side] [--plates front,back,circular,display,main,case,dome,front-cover,back-cover|none] [--train <output>|all] [--explode <0 to 1>] [--cutaway half|quarter [--cut-angle <degrees>] [--cut-open <0 to 1>]] [--evidence on|off] [--hypothetical shown|hidden] [--labels on|off] [--pointer-reset auto|manual] [--leap-step auto|manual] [--moon-phase differential|carman-di-cocco] [--calendar-ring 365|354] [--planet-calibration whole-tooth|exact] [--dragon-hand on|off] [--anchor faithful|<date>] [--size 1920x1080]
.build/release/Antikythera --video out.mp4 --from -204-05-12 --to -203-05-12 [--duration 10] [--fps 30] [--format h264|hevc|prores|png] [--view …] [--orbit <turns>] [--caption on|off] [--size 1920x1080] [and --render's settings]   # see video.md
.build/release/Antikythera --readout --date -204-05-12 [--pointer-reset auto|manual] [--leap-step auto|manual] [--moon-phase differential|carman-di-cocco] [--calendar-ring 365|354] [--planet-calibration whole-tooth|exact] [--dragon-hand on|off] [--anchor faithful|<date>]
.build/release/Antikythera --glyphs --date -204-05-12
.build/release/Antikythera --layout back.svg --date -204-08-25
.build/release/Antikythera --layout front.svg --face front --date -204-05-12
.build/release/Antikythera --layout moon.svg --train moon --date -204-05-12 [--moon-phase …] [--calendar-ring 365|354] [--dragon-hand on|off]
.build/release/Antikythera --control                         # the window, listening for commands
.build/release/Antikythera --version                         # the version and the credits
.build/release/Antikythera --connections [--moon-phase differential|carman-di-cocco] [--calendar-ring 365|354] [--dragon-hand on|off]
.build/release/Antikythera --train mars [--moon-phase …] [--calendar-ring 365|354] [--dragon-hand on|off]   # one train as text
scripts/make-app.sh && open build/Antikythera.app            # as an ordinary Mac app, with its icon
```

Antikythera → About Antikythera shows the version, what the app is, the credits with links, and
the license, with the app's icon when it runs as `build/Antikythera.app` (the bare program has
none). The version is written once, in `AboutPanel.version`: copied into the app's Info.plist,
and a release's tag is checked against it ([releases.md](releases.md)).

With a window started with `--control`:

```
scripts/control.sh date -204-08-11T20:51     # show that moment
scripts/control.sh date "205 BC May 12 13:21"   # the same form the date field takes
scripts/control.sh step -1 month             # step: a whole number of days, months or years
scripts/control.sh now                       # the clock's moment
scripts/control.sh epoch                     # the epoch, 205 BC May 12 13:21 UT
scripts/control.sh run 30                    # run on at 30 days a second (negative: backwards)
scripts/control.sh stop                      # stop where the run has got to
scripts/control.sh crank 1                   # turn the crank: one turn is 78.6 days ([crank.md](crank.md))
scripts/control.sh view back                 # look at a face: front or back; side looks at the crank
scripts/control.sh camera 30 20 400          # orbit and zoom: yaw°, pitch°, distance in mm
scripts/control.sh camera 0 20 200 0 -100 0  # the same, panned: the point looked at, in mm from b1's center
scripts/control.sh plates back               # which plates to draw: a list of front, back, circular, display, main, case, dome, front-cover, back-cover, or none
scripts/control.sh evidence on               # tint every part by its evidence class: on or off
scripts/control.sh hypothetical hidden       # the hypothetical parts: shown or hidden
scripts/control.sh labels on                 # the labels: on or off ([labels.md](labels.md))
scripts/control.sh train saros               # only one output's train ([one-train.md](one-train.md)); train all shows every part
scripts/control.sh explode 1                 # the parts pulled apart, 0 to 1; the window eases there ([exploded-view.md](exploded-view.md))
scripts/control.sh cutaway quarter 45       # a wedge cut away: off, half or quarter, its angle and amount open; eased ([cutaway-view.md](cutaway-view.md))
scripts/control.sh capture frame.png         # save the window's frame
scripts/control.sh readout                   # as --readout prints it
scripts/control.sh pointer-reset manual      # the spiral pointers' reset: auto or manual (from auto, counts as reset now)
scripts/control.sh reset                     # under manual, reset the spiral pointers now
scripts/control.sh leap-step manual          # the calendar ring's leap step: auto or manual (from auto, counts as set now)
scripts/control.sh step-ring                 # under manual, set the calendar ring right now
scripts/control.sh moon-phase carman-di-cocco 19   # the phase gearing: differential, or carman-di-cocco [<sun distance>]
scripts/control.sh calendar-ring 354         # the calendar ring: 365 (2021) or 354 (lunar)
scripts/control.sh planet-calibration exact  # the planets' pin gears: whole-tooth or exact
scripts/control.sh dragon-hand off           # the Dragon Hand: on (the default) or off
scripts/control.sh anchor 2026-12-07T12:00   # re-anchor the dials to that date's sky; anchor faithful goes back
scripts/control.sh defaults                  # every setting back to its default, the saved ones forgotten
scripts/control.sh video /tmp/a.mp4 from -204-05-12 to -203-05-12   # write a movie; video status, video cancel ([video.md](video.md))
scripts/control.sh about                     # the version and credits, as --version prints them; the window shows its About panel
```

Each prints the window's reply (one line, `date -0204-08-11 20:51:00`, except `readout` and `about`; `step`, `now` and `epoch` answer
as `date` does, `crank` too, `run 30` with `running 30 days a second from <date>`, `stop` with `stopped at
<date>` or `not running; date <date>`; one per reading for `readout`; the reset commands' replies are in [pointer-reset.md](pointer-reset.md), the leap step's in
[sun-and-calendar.md](sun-and-calendar.md), the calendar ring's in [lunar-ring.md](lunar-ring.md), the planets' in [planets.md](planets.md), `evidence on`, `hypothetical hidden`, `labels on`, `train saros` echoed as given, `explode` with its amount (`explode 0.5`), `cutaway` with its kind, angle and amount (`cutaway quarter 45 1`, or `cutaway off`), `anchor`'s in [re-anchor.md](re-anchor.md), `defaults` with `settings at their defaults`, `about` with the text `--version` prints, `video`'s in [video.md](video.md)), or a
line starting `error:` and exits 1. `capture` makes a relative file name absolute: the channel
itself takes only an absolute path ending in `.png`. For a window started with
`--control <path>`, add `--socket <path>` before the command. `--control <path>` refuses a path
that holds anything but a socket nobody is listening on, and leaves it alone. Options a command doesn't use (`--size` without `--render` or `--video`, `--from`, `--to`,
`--duration`, `--fps`, `--format`, `--orbit` or `--caption` without `--video`, `--explode` without `--render` or `--video`, `--explode <from>:<to>` with `--render`, `--cutaway`, `--cut-angle` or `--cut-open` without `--render` or `--video`, `--cut-angle` or `--cut-open` without `--cutaway`, `--cut-open <from>:<to>` with `--render`, `--date` with `--video`, `--view` with
`--readout`, `--glyphs` or `--layout`, `--face` without `--layout`, `--plates`, `--evidence`, `--hypothetical` or `--labels` with `--readout`, `--glyphs` or `--layout`,
`--pointer-reset` with `--glyphs` or `--layout`, `--last-reset` without `--pointer-reset manual`,
`--leap-step`, `--moon-phase`, `--calendar-ring`, `--planet-calibration`, `--dragon-hand` or `--anchor` with `--glyphs` or `--layout` (but `--layout --train` takes `--moon-phase`, `--calendar-ring` and `--dragon-hand`), `--face` or `--train all` with `--layout --train`, `--run`, `--settings`, `--no-bar` or `--defaults` with anything but the window, `--last-leap-step` without `--leap-step manual`, `--sun-distance` without
`--moon-phase carman-di-cocco`, and any option with `--connections`, or with `--train` without `--render`, `--video` or `--layout`, but `--moon-phase`, `--sun-distance`,
`--calendar-ring` and `--dragon-hand`; `--train all` on its own, and `--train nodes` with `--dragon-hand off`), two actions at once (`--render` with `--readout`, `--control`
with `--render`, …) and unknown commands are refused rather than ignored: a bad option prints the usage
and exits 2, a failed `--render`, `--video` or `--layout` exits 1. `--render` draws 1280 × 800 pixels unless `--size`
says otherwise (1 to 16384 a side; `--video`: 1920 × 1080, at most 8192). Without `--date` the window opens at the moment it was
started and stays there; it doesn't follow the clock.

The views `front` and `back` look at a face, and `side` at the right side (yaw 90), from 20° below, 400 mm from b1's center (enough for the whole back gearing), with a 30°
field of view; dragging turns the view about the vertical and tilts it up to straight above or
below; zooming goes from 40 to 1200 mm. Shift-dragging or right-dragging pans: the mechanism
follows the pointer, the point in the middle of the picture moving exactly with it at any zoom, and the view then turns and
zooms about the point panned to. Panning stops 200 mm from b1's center (`OrbitCamera.panLimit`),
so some of the mechanism is always in view. The Front, Back and Side buttons (`view`) look at b1's
center again. In `camera`, yaw 0 is the front and 180 the back; positive pitch puts the camera
below b1, looking up; the three numbers after the distance are the point looked at, in mm from
b1's center (+X right seen from the front, +Y up, +Z towards the front), and the reply adds
`at <x> <y> <z>` once panned. A movie made from the window starts from its camera, panned too,
and orbits about the point panned to.

## How it works

- **Saved settings** (`SavedSettings`): each setting is kept in macOS's preferences
  (`~/Library/Preferences/io.github.dk-notice.antikythera.plist`, the app's bundle identifier,
  so the bare program and the app share it; `defaults read io.github.dk-notice.antikythera`
  shows it) as the command-line option that sets it and its value: `dragon-hand` = `on`,
  `anchor` = `2000-01-01 00:00:00`. At launch, the saved options the command line doesn't name are
  put in front of its own and the whole read by `LaunchOptions.parse`, so a saved value passes the
  same checks as a typed one; one it would refuse is dropped and its default used. `Viewer.perform`
  keeps each settings command that succeeds (`SavedSettings.remember`); `defaults` removes them all.

- **Running** (`Running`): a run keeps where it started, when (on the app's monotonic clock) and
  its speed. Before each frame and each command the window works the moment out afresh as start
  plus speed × time elapsed, timed to the millisecond and rounded to the nearest millisecond of
  the mechanism's time; nothing is added up frame by frame. A date change or step while running
  starts the run again from there at the same speed.

- **One path for every action.** Each thing the window does is a `ControlCommand` run by
  `Viewer.perform`: dragging, panning and scrolling send `camera`, and the control channel sends any of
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
  last line says what the pale and gray parts are.
- **Control channel** (`ControlChannel`): a Unix-domain socket, `antikythera.sock` in macOS's
  temporary folder for the user (`getconf DARWIN_USER_TEMP_DIR`, under `/var/folders/`, which
  no other user can open; not the shared `/tmp`), or the path after `--control`. One connection per command: a line in, a reply out. A
  connection that sends nothing for 5 s is dropped; a client that hangs up early can't stop the
  app; a second window can't take over a socket a window is still listening on.
- **Capture** draws the window's current scene again, offscreen, at the window's size in pixels
  (2560 × 1600 for a 1280 × 800 window on a Retina screen), through the same renderer: the same
  picture as the window, without the date label.

## Files

- `Sources/AntikytheraApp/`: `AntikytheraMain.swift` (entry), `LaunchOptions.swift`,
  `AntikytheraApp.swift` (window, date label), `MechanismView.swift`, `Viewer.swift`,
  `ControlCommand.swift`, `ControlChannel.swift`, `OrbitCamera.swift`, `MechanismScene.swift`, `Plate.swift`,
  `ControlBar.swift` (the bar), `CrankKnob.swift` (its crank knob), `SettingsPanel.swift` (the panel), `SavedSettings.swift` (settings kept between launches), `DateKeys.swift` (the keys), `DateEntry.swift` (typed dates),
  `Running.swift`,
  `Readout.swift`, `LayoutDrawing.swift`, `FrontLayoutDrawing.swift` and `TrainDrawing.swift` (`--layout`),
  `AboutPanel.swift` (the version, the About panel, `--version`), `ConnectionAudit.swift`
  (`--connections`: [connections.md](connections.md))
- `Sources/Renderer/`: `FrameRenderer.swift`, `Shaders.metal`, `MeshShading.h`, `Material.swift`,
  `Camera.swift`, `OffscreenImage.swift`, `RenderScene.swift`, `GPUMesh.swift`, `Cut.swift` (the
  cutaway's cut), and the studio
  light (`StudioEnvironment.swift`, `Environment.metal`, `EnvironmentMapping.h`, the `.hdr` file
  in `Resources/`)
- `scripts/control.sh`, `scripts/make-app.sh` (with `scripts/make-icon.swift`: [releases.md](releases.md))

## How it was checked

- `LaunchOptionsTests/versionStandsAlone`: `--version` alone, refused with any other option; its
  text starts with the version and writes the links out. `ControlChannelTests` checks `about`
  replies with the same text.

- `ControlChannelTests`: over a real socket, `date`, `readout`, `view`, `camera` (held in
  range; panned, the point in the reply, and `view` looking at b1's center again), `capture` (a PNG of the window's size), `plates`, `pointer-reset`, `reset`,
  `leap-step`, `step-ring`, `moon-phase` and `calendar-ring`; bad commands answered `error:` with nothing
  changed; a client that hangs up before its reply leaves the channel working; a second channel
  at a taken path is refused.
- `ControlChannelTests/fileAtThePathIsRefusedAndKept`: `--control` at an ordinary file's path is
  refused and the file kept.
- `ControlChannelTests/crankAndSideView`: `crank` and `view side` ([crank.md](crank.md)).
- `ControlChannelTests/stepsRunsAndStops`: `step`, `now`, `epoch`, `run` and `stop` over the socket with
  the test's own clock: a day a second for 3 s reads three days on, a date change while running
  carries on from it, `epoch` lands exactly on `Epoch.moment` and a run carries on from there, a run backwards stops at 4713 BC January 1, a step before it is refused.
- `ControlChannelTests/computesAtBothEndsAndRefusesPastTheLatest`: at 4713 BC January 1 and at the
  end of AD 999,999 the readout and the whole scene are computed with the default settings, with
  every setting off its default, and re-anchored there; `date`, `step` and `crank` past the
  latest are refused and a run forwards stops there.
- `OrbitCameraTests`: a pan moves the point that was in the middle of the picture exactly as far
  as the pointer, from the front and the back at 400 mm and two odd angles at 60 and 1100 mm;
  the target stops at `panLimit`, set directly too; orbiting and zooming keep the panned target;
  the named views are centered. `MovieTests/orbitTurnsTheCameraEvenlyRoundTheMechanism`: a movie
  orbits about the panned point.
- The live window, panned over the control channel to the lower back dial and captured, then
  orbited about it: the picture moved onto that dial and turned round it; a pan past the limit
  replied with the target at 200 mm (one-off, pan step).
- `DateEntryTests` (both typed forms, the historians' form shown and read back, mistakes
  refused), `RunningTests` (speeds read exactly; 2.5 s at a year a second backwards lands exactly
  2.5 × 365¼ days back; odd speeds stay on the millisecond grid),
  `CalendarDateTests/addingMonthsKeepsTheDayAndTime`.
- `SettingsPanelTests`: every field of `ReconstructionOptions` has a group in the panel (a new
  option fails it until it gets one), and each group's command changes its own option and no
  other; the groups under Alternative reconstructions are exactly the non-2021 ones, after the
  2021 model's, each named on the closed row once in use
  (`alternativesAreTheNon2021Choices`). Adding an option to `ReconstructionOptions` without a
  group made it fail (one-off, step 8b).
- `ReconstructionOptionsTests/defaultsArePure2021`: every default is the 2021 model's, each with
  its source.
- `SavedSettingsTests`: every setting changed in the window comes back at the next launch; an
  option on the command line wins for that launch and the saved one stays; `--defaults`,
  `--readout`, `--render` and `--video` don't read them, and `--defaults` with `--render` is
  refused; `defaults` puts everything back and forgets them; a damaged value is dropped, the rest
  used; commands that aren't settings keep nothing. Each test keeps its settings in a store of its
  own, never the app's.
- Removing the line that keeps the Dragon Hand made `SavedSettingsTests` fail (one-off, step 12).
- The Epoch button in the running window, with computer use (one-off, light session 2026-12-08):
  started with `--control --defaults`, the button sat after Now on the bar; a click moved the
  date field to 205 BC May 12 13:21:00 and the caption to `-0204-05-12 13:21:00 UT`.
- The regrouped panel in the running window, with computer use (one-off, light session
  2026-12-08): started with `--control --defaults --settings`, the panel showed the leap step,
  pointer reset and Dragon Hand (fitted) above a closed Alternative reconstructions row; after
  `calendar-ring 354` and `anchor 2026-12-08` the row read "In use: 354 ring, re-anchored". A first
  version built on a DisclosureGroup didn't open when clicked; rebuilt with a button and started
  again, with `planet-calibration exact` sent, it opened on a click and showed the calendar ring,
  Moon phase, planet calibration (exact) and time groups.
- `build/Antikythera.app` started with `--control`: seven settings changed over the channel, the
  app quit, the preferences file read back with each; started again with `--dragon-hand off`, the
  readout and a capture showed the six others restored (354 ring, Carman & Di Cocco at 12,
  manual reset, re-anchored to AD 2000, tinted, back plate only) and the hand off, and the saved
  value still `on`; started with `--defaults`, the readout showed the defaults and a setting
  changed there wasn't saved; `defaults` then left the preferences empty (one-off, step 12).
- `LaunchOptionsTests` (`--settings` and `--no-bar` too), `ReadoutTests`, `ReferenceImageTests` (four stored frames).
- Removing the SIGPIPE guard made `ControlChannelTests` crash the test run (one-off, step 1).
- `build/Antikythera.app` started with `--control` and driven with `scripts/control.sh`:
  readout, date, view, capture and a refused view all answered as expected, and the captures
  showed b1 turned a quarter from the epoch, from front and back; quitting the app removed the
  socket file (a program stopped with `kill` leaves it, and the next `--control` replaces it). A second copy started with `--control` was refused and the first kept answering; a client
  holding a connection open delayed the next command by 4.5 s, then it was answered (one-off,
  step 1).

- The bar in the running window, with computer use (one-off, step 8a): the app started with
  `--control --date -204-05-12T13:21 --run 1`, one window screenshot showed the bar's buttons, the
  date field and the speed menu, the field reading the same moment as the label while running;
  `step`, `date` in both forms, `run 365.25` (two readouts about four days apart), `stop`, a
  refused `run 0` and `now` answered over the channel. The first look found the field stuck at
  the launch date and holding the typing cursor; fixed, then a second screenshot.

- Used by hand in the window (owner, 2026-12-07): every button, the date field, the keys and
  each speed worked.
- The Settings panel in the running window, with computer use (one-off, step 8b): the app started
  with `--control --settings`; `dragon-hand on`, `calendar-ring 354`, `moon-phase carman-di-cocco
  12`, `leap-step manual` and `pointer-reset manual` sent over the channel and read back in
  `readout`; one read-only window screenshot showed the panel with each of those chosen, the Sun
  distance 12, the Set Ring Right Now and Reset Spiral Pointers Now buttons, and the 354 ring with
  its gray lunar-day pointer on the dial.

## Not checked

- Clicking the Settings panel's controls other than the Alternative reconstructions row, Restore Defaults
  among them, and how it looks and reads: by hand.
- How dragging, shift-dragging, right-dragging, scrolling and pinching feel (the crank knob too), the date label's look ("Reset needed" and
  "Calendar ring off" included), View → Plates, View → Reset Spiral Pointers and View → Step
  Calendar Ring: by hand.
- Whether the bronze and the studio light look right to the eye: by hand.

## Known limits

- One window.
- The Settings panel and the control bar can't be shown or hidden over the control channel, only
  at launch (`--settings`, `--no-bar`) and in the window; `capture` shows neither.
- With the manual pointer reset saved, `--last-reset <date>` on its own is refused: the command
  line is checked alone first, so it still needs `--pointer-reset manual` (`--last-leap-step` the
  same, and `--sun-distance` with Carman & Di Cocco saved still needs `--moon-phase
  carman-di-cocco`).
- `--date` takes only the command-line form (`-204-05-12T13:21`): given at launch through `open
  … --args`, `205 BC May 12 13:21` stopped the window opening (one-off, step 8a).
- The date field reads the historians' form with the year first or last: `5 May 12` is read as
  AD 5 May 12, not 5 May AD 12. An era must stand next to the year, so `5 May 12 BC` is refused
  rather than read as 5 BC May 12 (step 14).
- While running, the label and the date field are redrawn every frame.
- The window draws every display refresh, even when nothing changes.
- `capture` doesn't include the date label.

## Decisions

- Every action runs without the window, from the command line or over the control channel, a
  local socket driven by `scripts/control.sh`; no MCP server (owner, 2026-12-06).
- The Settings panel is a side panel in the window (an inspector), not macOS's separate Settings
  window: these settings change what the machine shows, so it stays in view beside them. The plates
  are in it too, so every switch is in one place (owner, 2026-12-07).
- Settings are kept between launches, the command line winning for one launch and never saved, so
  where a setting came from is always plain: the command line, else the last window. Only the
  window reads them, so `--render`, `--video` and `--readout` give the same result on any Mac
(`SavedSettingsTests/onlyTheWindowReadsThem`);
  `--defaults` and Restore Defaults are the ways back (step 12, owner, 2026-12-08). The manual
  reset and leap step don't keep their last moment: restored, it would often show "Reset needed"
  at once, since the window opens at now (owner, 2026-12-08).
- The defaults are pure 2021, the model of Freeth et al. 2021 and its supplement; every other
  choice is an alternative, grouped under Alternative reconstructions, closed at each launch so the
  panel shows the 2021 model first (owner, 2026-12-08). The leap step, the pointer reset and the
  Dragon Hand stay above it: the first two are ways of running the 2021 machine, the third is part
  of the 2021 model. Opening the row is not a command or a saved setting, as showing the panel isn't.
- Showing or hiding the panel is not a command: it changes how the window looks, not what it shows,
  and every setting inside it is one (step 8b). `--settings` opens it at launch, so the panel can
  be looked at without clicking. Hiding the control bar is the same kind of switch, with
  `--no-bar` at launch; the Settings button stays on the bar, and with the bar hidden the panel
  is reached by View → Show Settings or ⌃⌘I, the shortcut Foldscape uses (owner, 2026-12-07).
- Only Lepine's plain studio-lit drawing is adapted; its ray tracing, ambient occlusion and depth
  of field wait for Part 2 (owner, 2026-12-06).
- Edges smoothed by 4× multisampling rather than Lepine's temporal antialiasing: it needs no
  history between frames, so a still and a window frame are drawn the same way (step 1).
- No keyboard controls for the date in step 1; the control channel was enough until step 8
  (owner, 2026-12-06). Step 8a added ←/→, ⇧←/⇧→ and space (owner, 2026-12-07).
- A run's moment is worked out from its start by `Running.moment(at:)`, never added up, and
  rounded to the millisecond so its fraction's denominator can't grow from run to run until
  Mechanism overflows (`RunningTests`, `ControlChannelTests/stepsRunsAndStops`; step 8a).
- Speeds up to ten years a second either way, so at 120 frames a second b1 moves less than a third
  of a turn a frame (chosen, step 8a). The bar's step "month" is a calendar month, not a lunar one
  (step 8a).
- The keys come through a window-wide key monitor, not the 3D view's own key handling, so they
  work after a click on a bar button; the 3D view takes keyboard focus at launch and on a click,
  or the date field would hold it and stop following the moment (step 8a).
- Panning as in Lepine: shift-drag or right-drag, chosen when the button goes down so pressing
  Shift mid-drag doesn't switch; the view turns about the panned point, and the named views
  recenter it, as the only way back. The limit, 200 mm from b1's center, reaches the back plate's
  bottom corners (about 185 mm) but can't lose the mechanism off screen (chosen; owner asked,
  2026-12-08).
- The named views look from 20° below rather than straight on: straight on, the flat bronze faces
  reflect one patch of the studio and read as a flat disc (step 1).
- The control channel ignores SIGPIPE for the whole process: setting `SO_NOSIGPIPE` on each
  connection didn't stop a hung-up client killing the app (step 1).
- Lepine's studio turn (1.0 rad) and exposure (1.15) are kept as they were chosen there (step 1).
