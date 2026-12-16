# The web viewer

## What it does

The mechanism in a web browser, full-window on a dark ground, with floating frosted-glass
controls and no page chrome. It opens at today, Live (following the clock), re-anchored to
today's sky ([re-anchor.md](re-anchor.md)), at a gentle three-quarter angle that shows the whole
case. Every gear, pointer and dial is where the Mac
app puts it, drawn and lit the same way ([web-renderer.md](web-renderer.md)), in the Mac's
default look: all bronze, the inscriptions' restored letters drawn
([evidence-view.md](evidence-view.md)), until the Views drawer picks another.

- **Top left:** the title, a line saying how the dials are set ("Set to the sky of AD 2026 Dec
  15", or "As the 2021 model sets them: geared on from 205 BC, drifting from the sky" when
  Faithful), and the look's key, the Mac's corner text ("Hypothetical parts shown in bronze"),
  or By Evidence's three colors while it is on. While one train is shown, a pill naming it, whose
  ✕ shows every part again.
- **Top right:** Guide, Views and Settings, each opening a drawer on the right.
- **The Guide drawer:** a card for each dial, front and back, and General help, as on the Mac
  ([guide-mode.md](guide-mode.md)): picking one lights its dial, dims the rest, turns to its
  face and shows its paragraph and live reading.
- **The Views drawer:** Explode, with a slider for how far apart while apart; Dial text (Greek
  or English); Layers, three presets (Whole, No case, Gears) over the plates one by one, folded;
  Evidence (Bronze, Mark Hypothetical, By Evidence, Hide hypothetical parts, and By Evidence's
  key: Survives, Reconstructed, Hypothetical); Cutaway (None, Half, Quarter, with a Facing
  slider in 15° steps while cut; [cutaway-view.md](cutaway-view.md)); One train; Part stamps
  (the Mac's labels). The words are the Mac's View menu's (`Plate`, `EvidenceView`, `Trains`).
- **The Settings drawer:** the reconstruction (calendar ring, Moon phase gearing with the Sun's
  distance while Carman & Di Cocco is picked, Moon phase cylinder, Dragon Hand, crank knob),
  each with its plain line; Display (Shadows, Ambient occlusion); then folded, Calibration and
  resets (Time, planet calibration, the spiral pointers' reset and the leap step, b1's angle),
  its summary naming what is away from the default; About and credits; at the foot, Copy Link
  and Restore Defaults. The words are the Mac's Settings drawer's, from Mechanism (`Setting`,
  `Credits`). The browser keeps every choice for the next visit, as the Mac keeps its own.
- **Bottom left:** Front | Back, Explode, Greek | English. No Side button: orbit to it.
- **Bottom center:** the time bar: Live, the date, Play/Pause, the crank knob, the speed slider
  and Moments. ⌄ folds it to a pill with the date.
- **Moments:** a popover of dates worth seeing, each found one with its day: Today; the next
  full moon and new moon (front); the next lunar and solar eclipse (back); 205 BC, the epoch
  (front, the time set Faithful); the next Olympic Games (back); Mars turning retrograde (front,
  a month before, running at 1 week a second); the Moon's fast and slow motion (back, with the
  back plate and case off, running at 1 day a second); Pick a date… at the foot opens the date
  popover. Each "next" counts from the date shown, so a second click goes to the one after. The
  dates are the mechanism's own ([Decisions](#decisions)), and a line says so.
- **Bottom right:** the readings card: the Moon's phase, the Sun's sign and degree, the Metonic
  year and month, the Games year and festivals, the Saros cell and the next eclipse glyph's
  date, and b1's angle when switched on in Settings. ⌄ folds it to a pill.

At 1440 px wide or less, the bottom-left controls and the readings card step up above the time bar; with a drawer open, the bottom-left controls step up at 1792 px or less, as the drawer's 352 px move the bar left.
On a portrait window 600 px wide or less (a phone): Settings at top right; a two-line readings strip with
Live; a dock of Front/Back, Time, Views and Guide, each at least 44 px tall. Time opens the time bar as
a low sheet with a strip of Moments (no crank: dragging a small knob on a phone isn't usable); the drawers open as
half-height sheets.

The viewer in Chrome at 1200 × 750, as it opens (taken before step 78b added Moments to the time bar):

![The web viewer](web-viewer.png)

## How to use it

Open **https://dk-notice.github.io/antikythera/** in a browser with WebGPU (checked in Chrome).
It is published from `main` by the Linux CI ([ci-and-site.md](ci-and-site.md)).

To run it from a checkout instead: build the core once (`Web/core/build.sh`; toolchain: [howto.md](../howto.md#webassembly-toolchain)),
serve `Web/` on this Mac only and open `http://127.0.0.1:8765/` in a browser with WebGPU (checked
in Chrome):

```
python3 -m http.server 8765 --bind 127.0.0.1 --directory Web
```

It says "Downloading the mechanism and the studio light…", then "Building the mechanism…", and
opens at now, Live. Stop the server when done.

| To | Do |
|---|---|
| Follow the clock | Live (on by default; the red dot shows it). Any other move of the date ends it |
| Pick a date | Click the date: year, month (its name or number) and day each with − and + or typed (Return), BC or AD, Today, 205 BC, or type a whole date in the field below them (`-204-05-12`, `205 BC May 12 13:21`, `2026-12-06T18:30`, UT). Refused, the field is outlined red. A click outside or Escape closes it (twice while typing in a field: the first leaves the field) |
| Step | ←/→ a day, ⇧←/⇧→ a month; or the popover's − and + |
| Run | Play/Pause or space; the slider picks the speed, 1 day, 1 week, 30 days or 1 year a second either way, Paused in the middle. Play starts at 1 week a second forward, or the last speed picked, in its direction. A run at another speed (`run 1/24` from the console) leaves the slider in the middle, reading "Running" |
| Jump to a moment | Moments, then a line; on a phone, the strip of moments in the Time sheet (swipe it sideways). Today goes Live, and re-anchors to now when the time is re-anchored. A line grayed out has none to go to ("None until the pointer is reset", with the pointer reset by hand). A click outside, Escape or the date popover closes it. Nothing a moment changes is kept for the next visit |
| Turn the crank | Drag round the knob, clockwise to go forward: one turn is 78.6 days. Focused (Tab), ←/→ or ↑/↓ turn it a quarter |
| Look | Front or Back (a portrait window steps back so the face's width fits); drag to orbit; shift-drag or right-drag to pan; scroll or pinch to zoom. On a touch screen one finger orbits, two pinch and pan |
| Pull it apart | Explode, here or in Views: the layers ease apart along b1's axis over a second, and back. From a face seen straight on, the camera also turns 35° towards the crank's side, so the layers read. Views' slider, shown while apart, sets how far |
| Peel it back | Views → Layers: Whole; No case; Gears, which also takes away what covers the gearing on the face in view (from the front the dial plate, the ring display, the Moon phase cylinder with the Earth's dome and the Circular Plate; from the back the back plate). Plates one by one lists them from the face in view inwards, the covers among them |
| See what is evidence | Views → Evidence: Mark Hypothetical draws the guesses pale; By Evidence colors each part survives, reconstructed or hypothetical, with the key under the title; Hide hypothetical parts leaves only what the evidence supports |
| Cut it open | Views → Cutaway: Half or Quarter eases a wedge out along b1's axis over a second, the cut faces in hatched red; Facing turns it round the axis; None closes it. From a face seen straight on, the camera turns 35° towards the cut, as for Explode |
| Follow one train | Views → One train: only the parts that turn one pointer or ring, from the crank; the pill under the title names it, and its ✕ shows every part again. The nodes' train is offered only with the Dragon Hand fitted, and goes when it is taken off |
| Read a dial | Guide, then a card: its dial lit, the rest dimmed, the view turned to its face, and its paragraph with the reading, which follows the date. Pick it again, close the drawer or open another to turn it off. On a phone the face is fitted above the sheet |
| Read the parts' names | Views → Part stamps: each gear's name, teeth and source, and each plate's, engraved as a modern maker's mark; zoom in to read them |
| Read the dials in English | Greek | English, here or in Views: the dials' words and the four long inscriptions |
| Close a drawer | Its ✕, its word again, or Escape. The mechanism still turns beside it |
| Change the reconstruction | Settings: pick a choice; the mechanism redraws at once. Carman & Di Cocco shows a field for the Sun's distance, 2 to 1000 Moon distances (Return; refused, it is outlined red) |
| Set the dials to the sky | Settings → Calibration and resets → Time: Re-anchored sets them to the date shown, Re-anchor to Date Shown again on a later date, Faithful runs on from 205 BC. Outside 3000 BC to AD 3000 they are grayed out, with a note |
| Run the machine by hand | Calibration and resets: the spiral pointers' reset and the leap step By hand, then Reset Spiral Pointers Now or Set Ring Right Now when the date has moved on; the line beside says when it was last done |
| Draw faster | Settings → Display: Shadows off (its 192 MB of shadow maps let go until it is on again) or Ambient occlusion off |
| Keep the settings | Nothing to do: the browser keeps each choice in the Settings drawer, the dial text and the plates, look, hidden hypotheticals and part stamps, as the Mac keeps them, for the next visit; not the guide card, one train, Explode or the cutaway. The time is kept only as Faithful: left re-anchored, each visit is set to that day's sky |
| Share what you see | Settings → Copy Link: a link with every setting that changes the dials, the dial text, the views kept (plates, look, hidden hypotheticals, part stamps) and the time, b1's angle if shown, the date unless Live, Front or Back if one was pressed, and the guide card shown; not Shadows or Occlusion (see "Links" below). Where copying is refused, the link is shown below the button, selected |
| Start again | Settings → Restore Defaults: everything as a first visit opens it, re-anchored to the date shown, and nothing kept |

A step, crank or date past 4713 BC or AD 999,999 is refused and the date stays; a run stops at
either end.

## Links

A link's settings are named as the Mac's command-line options without their dashes, with the
same values (`Web/kept-settings.js`): `?dragon-hand=off&lettering=english&date=205+BC+May+12&view=back`.
They set the mechanism for that visit only: the settings the opener's browser keeps don't
change unless they then change one, as an option on the Mac's command line lasts one launch.
The page takes them out of its address once read, so a reload keeps what was changed since.
Unknown names are ignored; a name absent, or its value refused, leaves the opener's kept
setting, or the default.

| Name | Values |
|---|---|
| `calendar-ring` | `365`, `354` |
| `moon-phase`, `sun-distance` | `differential`, `carman-di-cocco`; with it, the Sun's distance, 2 to 1000 Moon distances |
| `moon-cylinder` | `2021`, `wright` |
| `dragon-hand` | `on`, `off` |
| `knob` | `wood`, `bronze` |
| `planet-calibration` | `whole-tooth`, `exact` |
| `pointer-reset`, `leap-step` | `auto`, `manual` (by hand, counting as set right at the date opened) |
| `anchor` | `faithful`, or a date to re-anchor to (absent: the opener's kept time, else re-anchored to the date opened) |
| `lettering` | `greek`, `english` |
| `plates` | The plates shown, as the Mac's `--plates` takes them: `back,main`, `none` (names: `front`, `back`, `circular`, `display`, `main`, `case`, `front-cover`, `back-cover`, `dome`, `cylinder`) |
| `colors` | `bronze`, `marked` (Mark Hypothetical), `evidence` |
| `hypothetical` | `shown`, `hidden` |
| `labels` | `on`, `off`: the part stamps |
| `shadows` | `on`, `off`: off, the shadow maps (192 MB) aren't made unless Shadows is turned on |
| `occlusion` | `on`, `off` |
| `b1` | `on`, `off`: b1's angle in the readings (the page's own; the Mac has no option for it) |
| `date` | Any date the date field takes (`2026-12-06T18:30`, `205 BC May 12 13:21`); absent, Live |
| `view` | `front`, `back`; absent, the opening three-quarter view |
| `guide` | A guide card's name, as the Mac's `--guide` takes it (`saros`, `moon`, …: [guide-mode.md](guide-mode.md)): the Guide drawer opens with it, turned to its face, after `view` |

## Measuring its speed

Testing aids, read from the page's address (`Web/bench.js`); nothing changes without them.
`?shadows=off` and `?occlusion=off`, testing aids until step 77b, are links' settings now
(above): the benchmark starts from them, as from the kept settings.

| Address | Effect |
|---|---|
| `?dpr=1.5` | Caps the pixel density (0.5 to 4) |
| `?msaa=1`, `?msaa=4` | Draws without multisampling, or with 4×, instead of letting the page decide from its first frames ([web-renderer.md](web-renderer.md#how-it-works)) |
| `?blur=panel` / `?blur=none` | Adds a drawer-sized frosted-glass panel over the canvas / removes all blur: every panel becomes plain dark glass |
| `?bench` | Runs the date at 1 week a second through each setup in turn (one per switch, the densities below the screen's own, then the cheapest combined: eight on this Mac), each warmed up 1 s and measured 6 s, then shows a table |

The table gives, for each setup, the canvas's pixels, frames a second, the slowest 5% of frames,
and "unpaced": the milliseconds a frame takes drawn off screen back to back, a day apart, the
page's own work included: whichever of the processor or the GPU is slower, without the
display's 60 or 120 Hz cap. Browsers report a frame's GPU work done only at the next display
refresh, so the GPU's own time isn't measured apart. A setup during which the tab went to the
back is marked "(interrupted)": its numbers mean nothing. A browser that slows a page it isn't
showing without calling it hidden (the Claude app's browser pane, folded away) gives low fps
with a normal unpaced time, unmarked: run it in view. Above the table, the GPU the browser
gave (WebGPU's adapter information) and the multisampling, with the frame times that decided it:
a user agent says "Intel Mac OS X" on every Mac, Apple silicon included.

Step 76d's results (fps, unpaced ms). The Mac: a MacBook Pro, M4 Max, macOS 27, a full-screen
window (4080 × 2316). The iPhone: an iPhone 18 Pro on battery, Low Power Mode off, Safari 27.2
(1206 × 2142).

| Setup | Mac, Chrome 156 | Mac, Safari 27 | Mac, Safari, `?msaa=1` | iPhone | iPhone, `?msaa=1` |
|---|---|---|---|---|---|
| As opened | 120, 6.4 | 18, 65.4 | 60, 7.2 | 14, 76.7 | 60, 14.9 |
| Frosted panel | 120, 6.3 | 15, 68.8 | 60, 7.2 | 13, 76.3 | 60, 14.9 |
| No blur | 120, 6.5 | 15, 68.5 | 60, 7.2 | 13, 76.7 | 60, 15.0 |
| Shadows off | 103, 5.8 | 47, 22.1 | 60, 4.6 | 35, 30.5 | 60, 6.8 |
| Occlusion off | 120, 6.3 | 16, 63.8 | 60, 6.0 | 14, 74.2 | 60, 12.6 |
| Density 2 | | | | 25, 41.2 | 60, 8.8 |
| Density 1.5 | 120, 6.3 | 25, 43.3 | 60, 5.1 | 36, 27.8 | 60, 6.5 |
| Density 1 | 120, 6.3 | 40, 26.4 | 60, 5.0 | 58, 18.4 | 60, 5.1 |
| Shadows off, density 1.5, panel | 120, 6.0 | 60, 13.8 | 60, 4.7 | 60, 10.2 | 60, 3.0 |

- Safari shades every sample of a multisampled pass, four times a pixel (WebKit bug 326660,
  measured the same way by [NiiVue](https://github.com/niivue/niivue/issues/1619)), where
  Chrome and Firefox shade once a pixel. That is all of Safari's slowness: without
  multisampling it is 9× faster on the Mac, level with Chrome, and 5× faster on the iPhone,
  which then runs at 60 fps with shadows at full density. Since step 76f the page draws
  without multisampling where its first frames show it is slow
  ([web-renderer.md](web-renderer.md#how-it-works)).
- Step 76f, Safari 27 on the Mac as it now opens: the check measured 46 ms a frame at 4× and
  7 ms without, so it draws without; every setup above at 60 fps, unpaced 7.1 ms as opened,
  4.7 to 7.2 across them. The iPhone wasn't benchmarked again; with step 76e's interface it felt
  smooth, at least 60 fps (the owner, 2026-12-15, by eye).
- With multisampling, the shadows were two thirds of Safari's frame (about 240 shadow-map
  reads a pixel, done four times); without it they cost 2.6 ms on the Mac.
- Chrome is held by the page's own work, the same 6.3 ms at every size.
- The frosted blur costs nothing measurable anywhere (its rows are within the runs' scatter).
- Safari holds a page to 60 frames a second, even on the Mac's 120 Hz screen; the GPU line
  reads "apple, apple, apple" in Safari, which keeps the GPU's name back.
- The iPhone drew with the 192 MB of shadow maps; `?shadows=off` was not needed.

## How it works

- **Every move sends a command.** Each control that moves the date, runs, turns the view,
  explodes or changes the lettering calls the page's `perform` with the Mac's command words (`ControlCommand`): `date`, `step 1 day`, `now`, `epoch`,
  `run 7`, `run 1461/4`, `stop`, `crank 5/720`, `view back`, `explode 1`, `lettering english`,
  `moment full-moon` (the next one after the date shown), `jump moon-motion` (a whole line of the Moments list), `view three-quarter` (the opening view),
  and the Views drawer's `plates back,main`, `colors evidence`, `hypothetical hidden`,
  `train saros` (`train all`) and `labels on`.
  Live is the core's now, then a run at 1/86400 days a second (web only for now; the Mac takes it up in a later step (owner, 2026-12-15)).
  The settings send theirs too: `dragon-hand off`, `moon-phase carman-di-cocco 40`,
  `anchor AD 2026 Dec 15 13:21:00`, `reset`, `step-ring`, `shadows off`, `occlusion off`.
  The drawers, the folds and Settings' b1 switch only change the page. So what a click does is what a typed
  command or a link does. `window.viewer.perform` runs one from the browser's console.
- **The date lives in the core.** WebCore's `ShownMoment` holds the moment shown as an exact
  fraction, and every move goes through it, using the same Mechanism calls as the Mac's
  commands: `DateEntry` for typed dates, `CalendarDate.adding(months:)` for the steps,
  `Crank.moment` for the crank, `Run.moment` for a run, `ShownDates` for the range. JavaScript's
  numbers would round the moment; this way the web can't drift from the gearing any more than the
  Mac can. Each move answers with the date's text, b1's and a1's angles, and whether a run
  stopped. Then the page asks for the parts there and the readings ([web-core.md](web-core.md)).
- **The settings live in the core** (`ShownSettings`, [web-core.md](web-core.md)), as the date
  does: a by-hand reset keeps the moment it was made and a re-anchoring its anchor as the date
  moves. The page builds the drawer once from the core's words and, while it is open, shows the
  settings again after each change or move of the date (whether the date shown can be an anchor
  changes with it). The first open sends `anchor` with the moment it opens.
- **The readings card's words come from Mechanism** (`Readings`), worded once for both apps,
  not picked out of the readout's text: the same numbers as the readout (`ReadingsTests`).
- **Explode is the Mac's**: the core places the parts at the amount (`ExplodedView`, laid out
  once at the epoch so nothing jumps as the date runs), and the page eases the amount with the
  Mac's smoothstep over a second a whole amount.
- **The views are the Mac's**: the page holds the plates, the look, hidden hypotheticals, one
  train and the stamps, and passes them with each call for the parts; the core draws them with
  the Mac's own `MechanismScene.shownParts` and `EvidenceView`, each stamp a part of its own
  after its gear, so the renderer needed no change ([web-core.md](web-core.md)). After each
  setting the page asks for the drawer's words again: the trains offered follow the Dragon Hand.
- **Camera moves ease** (Front, Back, Explode's turn) over 0.6 s with the same smoothstep; a
  drag, a pinch or the wheel stops one where it has got to. A visit opening at a link's face
  goes straight there.
- **A run is timed by the page.** It reads its own clock (`performance.now()`) and passes the
  milliseconds since the run started; the core works the moment out from the run's start each
  frame, never adding steps up. Any other move during a run starts it again from the new date,
  as on the Mac.
- **The crank knob** turns the crank by whole 720ths of a turn, keeping what is left over for the
  next bit of the drag, as the Mac's `CrankKnob` does; its grip and dot are drawn at a1's angle,
  so it turns whatever moves the date. Every part of the time bar has a fixed width: the bar is
  centered, and a date whose text changed width would slide the knob out from under the pointer.
- **The camera** (`camera.js`) is `OrbitCamera`'s orbit, pan and zoom, with its limits: 40 to
  1200 mm away, pitch to straight above or below, the point looked at within 200 mm of b1's
  center. Pointer Events give mouse, pen and touch through one interface; CSS pixels stand for
  the Mac's points.
- **Drawing on demand:** a frame is drawn when something changed, every frame while running or
  easing, and once a second while Live.
- **Kept and shared settings are commands too.** The browser keeps the settings as a link
  names them (`localStorage`), updated after each of the visitor's setting commands is taken.
  A visit opens at now, moves to a link's date if it has one, re-anchors there as a first visit
  does, then runs the kept settings' commands, then the link's (so a link's refused value leaves
  the kept one), then its face; nothing is kept while it does. Copy Link turns the core's
  choices back into names through the same table of commands the drawer sends.
- **Moments are commands too.** A line runs the commands a visitor could give (`moment
  lunar-eclipse` then `view back`; `epoch`, `anchor faithful`, `view front`), with keeping
  turned off while they run. The list and each line's commands are the core's (Scene's
  `MomentLine`, step 79b), so the Mac's Moments menu runs the same lines; Today's line is
  `live` (step 79c), which the page also takes as a command; re-anchoring Today to now is
  not in the shared line, and both apps add it. The core finds each next date with Mechanism's `NotableMoment`,
  which runs the mechanism forward a few days to a month at a time and halves the step the event fell in,
  to the minute: the Moon phase sphere passing full or new, the Games dial entering year 1, the
  Mars pointer turning westward; the eclipses are the Saros glyphs' days as the readings card
  reckons them. Finding all six took about 17 ms in Chrome on this Mac, so the list is worked
  out when it is opened, after each move or setting while it is in view, and at most twice a
  second during a run.
- **No Web Worker.** Building the scene took 0.17 s and each later date about 4 ms (Node, this
  Mac), so there was nothing slow to move off the page's thread.

## Files

- The page, `Web/index.html` (its commands in `perform`, the Settings drawer in `buildSettings`
  and `showSettings`, the Views drawer in `buildViews` and `showViews`, the Guide drawer in `buildGuide` and `showGuide`, Copy Link in `copyLink`); the settings kept and shared, `Web/kept-settings.js`,
  checked by `Web/check-kept-settings.mjs`; the benchmark and test settings,
  `Web/bench.js`; the camera, `Web/renderer/camera.js` (the opening view in `opening`); the
  core's calls in `core.js`.
- `ShownMoment`, `ShownSettings`, `ShownView`, `ShownGuide` and their exports, in WebCore; `Setting` and `Credits`, in
  Mechanism, shared with the Mac's panels; `Readings`, `DateEntry`, `ShownDates`, `Run` and
  `NotableMoment` (the moments), in Mechanism, and the Moments list, `MomentLine`, and the Layers
  presets' plates (`Plate.Layers`, `Plate.fromFront`), in Scene, shared with the Mac; `Plate`, `EvidenceView` and `Trains.Output`'s words, shared
  with the Mac's View menu.
- Tests: `ShownMomentTests` (each move lands where the Mac's command does; refusals leave the
  date), `NotableMomentTests` (each moment lands on its event, and the next is the one after), `ShownSettingsTests` (a by-hand reset and an anchor stay as the date moves; refusals
  change nothing), `ShownViewTests` (the views' codes and refusals), `ShownGuideTests` (the guide's words and codes), `CutWordsTests` (the cut's codes and refusals), `ReadingsTests`, `DateEntryTests`, `OrbitCameraTests` (the views and limits `camera.js`
  copies). The core check (`Web/core/check.sh`) runs the moves, the exploded parts, the
  readings, the views and the guide in WebAssembly.

## Known limits

- No video: the web version does everything the Mac app does but write a movie (owner,
  2026-12-10).
- The plates' list and the Gears preset follow the face the camera looks at when the drawer is
  shown or a drag ends, not while dragging.
- The evidence key's swatches are colors picked by eye, not the materials as drawn: under the
  studio light the hypothetical parts read whiter than their swatch.
- A visit is re-anchored to the moment it opens, so a page left open overnight stays anchored
  to the day before.
- The settings are kept per browser: another browser, a private window, or one that refuses
  storage opens at the defaults (and keeps nothing, with no message).
- A link's refused value is ignored without a word; a link's date refused opens Live.
- A link carries Front or Back, not the angle the visitor orbited to, and not Explode, one
  train or the cutaway.
- Kept settings, links, Copy Link and Restore Defaults checked in the in-app browser (Chrome) at
  desktop and phone sizes; copying to the clipboard only by its fallback there (the pane refuses
  it); not in Safari or on a phone.
- Settings checked in the in-app browser (Chrome) at desktop and phone sizes, each control
  driven and read back; not in Safari or on a phone. Views likewise (step 78): each section
  driven, kept views read back after a reload, a link's views opened and Restore Defaults. The
  cutaway (step 78c): Half, Quarter, Facing and None driven at desktop and phone sizes, the
  easing seen part-way, the camera's turn seen.
- A cut facing 12 or 6 o'clock turns the camera towards the crank's side, which shows little
  of a cut plane lying across the face: orbit, or tip the view, to see it.
- Checked in Chrome on this Mac, with a mouse, keys and simulated touches and pointer drags, at
  1400 × 860, 1200 × 750, 1100 × 720 and a 375 × 812 phone. Step 76e's interface reported
  working in Chrome and Safari on a MacBook and on an iPhone (the owner, 2026-12-15), by hand,
  not measured. Reported working well in Firefox with WebGPU turned on, on CachyOS
  Linux with an Intel i9-12900K and an NVIDIA RTX 4090 (the owner, 2026-12-15; not benchmarked).
- A landscape phone gets the desktop layout, cramped.
- Moments checked in the in-app browser (Chrome) at desktop and phone sizes, each line clicked
  and the date, face, time setting and run read back; not in Safari or on a phone.
- A moment's dates are the mechanism's: Faithful, they drift days from the real sky; re-anchored
  they come near it (the next Mars station, 2027 Jan 30, against the real sky's mid-January).
  The eclipses are possibilities, as the glyphs are [F2014-SI Note S5].
- The Moments popover closes on a resize or when a drawer opens, rather than following its
  button.
- No page test runs in `scripts/test.sh`: the controls, keys and gestures were checked by hand
  in the browser.
- A mouse wheel's notch is held to the Mac's one-line zoom step; a browser that reports wheels
  in other units may zoom a little faster or slower than the Mac.
- The moment is set from the page's clock to the second, as the Mac's Now; Live shows the
  seconds but redraws only once a second.

## Decisions

- **The web interface** (agreed 2026-12-15, step 76e; recommended, owner OK'd, but the speed
  slider's stops, owner): a museum instrument, full-window, floating frosted panels; words, not
  icons; no modal dialogs, drawers that never block the mechanism; the layout under "What it
  does". Its later steps filled it: Settings (77a, 77b), Views (78, 78c), Moments (78b), Guide (80b). Age stays Used and Finishes on, with no switch
  on the web.
- **Explode and the dial text in the Views drawer from 76e** (recommended, owner OK'd,
  2026-12-15): on a phone they have no other place, and step 78 puts them there anyway, so no
  drawer opens empty.
- **The look's key stays under the title** (recommended, owner OK'd, 2026-12-15; following
  the look since step 78): the plan shows the evidence legend only while in use, but the bronze
  look hides which parts are guesses, and the Mac always says so. The line is the Mac's corner
  text (`EvidenceView.legend`); By Evidence shows its three colors instead. Mark Hypothetical's
  text no longer names a menu path ("View → Colors → By Evidence"), so both apps share it.
- **The drawers' words** (recommended, owner OK'd, 2026-12-15): words that describe the
  reconstruction (an option's name, its plain line, its source) come from Mechanism, shared
  with the Mac, as the readings do; the interface's own words (Close, Views) stay in each app.
- **Live is web-only** (step 76e): the Mac opens at the moment it starts, not following the
  clock (owner, 2026-12-15). The first open's three-quarter camera is the Mac window's too since
  step 79b; the command line and `--render` keep the front.
- **A portrait window's face views step back** (step 76e): Front and Back from 400 mm fill a
  phone with half a face; narrower than 3:4, the distance grows until the face's width fits.
- **No crank on a phone** (step 76e): a 30 px knob is too small to drag round with a finger; the
  date popover and the speeds move the date there.
- **No Web Worker** (recommended, owner OK'd, 2026-12-14): measured above; a worker would make
  every date change wait on a message between threads for nothing.
- **The date's arithmetic in the core, not JavaScript** (step 76a): exact fractions on the
  Mac's grid, through the same Mechanism functions; `DateEntry`, the range and a run's moment
  moved from the App into Mechanism so both sides share them.
- **Test settings only from the address** (step 76d): the benchmark and its switches have no
  control on the page, so a visitor never meets them; each value is checked and anything else
  ignored, as `CLAUDE.md`'s "Exposure" asks of URL parameters. Shadows and occlusion became
  visitors' settings, in the drawer (step 77a) and in links (step 77b).
- **A wheel notch capped at the Mac's one line** (step 76a): browsers send a notch as about 100
  pixels, and five notches at 0.01 a pixel zoomed from the default all the way in; a trackpad's
  small deltas pass unchanged.
- **The Settings drawer's order** (planned, recommended, owner OK'd, 2026-12-15; built step 77a):
  what the machine is first (the alternatives with the Dragon Hand and the knob), Display, then
  folded how it was set (Time, planet calibration, the two by-hand choices, b1's angle), so a
  visitor meets the reconstruction's choices before its calibration. The Mac's drawer takes the
  same order since step 79d.
- **The first open re-anchored to the moment it opens** (planned, 2026-12-15; built step 77a), on
  the web only: the Mac, the command line and the tests keep opening Faithful (Pure 2021)
  (owner, 2026-12-15).
- **The drawer refreshed on each move of the date only while open** (step 77a): whether the date
  shown can be an anchor changes as it moves, but a run would otherwise ask the core for the
  settings every frame with no one looking.
- **A new reconstruction setting reaches the web in four places** (steps 77a, 77b): its words
  in Mechanism's `Setting`, its command words in WebCore's `ShownSettings`, its commands and
  place in `Web/index.html`'s `SETTING_COMMANDS` and `MACHINE` or `CALIBRATION`, and its link
  name in `Web/kept-settings.js`'s `SETTINGS`. Missing from the page, it shows "Settings not
  shown: …" on load; missing from `SETTINGS`, it is neither kept nor linked, and no test fails.
- **The views kept and linked as the Mac keeps them** (step 78, in the plan the owner
  approved, 2026-12-15): the plates, the look, hidden hypotheticals and the part stamps, the
  Mac's `SavedSettings`, named as its options (`plates`, `colors`, `hypothetical`, `labels`);
  not one train or Explode, which the Mac doesn't keep either. Copy Link writes all four, as it
  writes every dial setting.
- **Explode turns the camera 35° from a face seen straight on** (recommended, owner OK'd,
  2026-12-15; the Mac's window too since step 79b): straight on, the layers hide one another.
  Within 15° of a face, so the opening three-quarter view stays; towards the crank's side.
- **Opening a cut turns the camera the same way** (recommended, owner OK'd, 2026-12-15, step
  78c): seen straight on, the cut plane is edge-on. Towards the side the wedge faces (the
  crank's side for Facing 0° to 180°, the other side past it); only when a cut opens, not when
  Facing moves. The Mac's window too since step 79b.
- **Moments count from the date shown** (recommended, owner OK'd, 2026-12-15, step 78b): a
  second click goes to the one after, and they work at any date, not only from today. Each line
  shows the day it goes to (Mars: the day it turns).
- **205 BC sets the time Faithful** (owner, 2026-12-15): at the epoch Faithful is how the
  machine was set. The other moments keep the time setting; Today re-anchors to now when the
  time is re-anchored, as a first visit opens.
- **Mars starts a month before its station** (recommended, owner OK'd, 2026-12-15): at 1 week a
  second the pointer slows, stops and turns back in about four seconds; starting on the day it
  turns would show nothing. Already within that month, the line goes to the station itself, and
  from a month before, asked again, to the station, so it never passes over one to the next.
- **Found by the mechanism, in Mechanism** (in the step-78b plan the owner approved, 2026-12-15): no eclipse table or
  ephemeris ships, and the Mac uses the same search (its Moments menu, step 79b).
- **The eclipse moments and the readings card count the glyph in the current cell** while its
  full or new moon is still to come (step 78b; the card since step 79): skipping it would send
  "next lunar eclipse" past one a week away (`ReadingsTests`).
- **Nothing a moment changes is kept** (step 78b): the Moon's motion takes the back plate off and
  205 BC sets Faithful, but a jump is not a choice, so the next visit opens as the visitor left
  their own settings.
- **The cutaway is neither kept nor linked** (step 78c), as the Mac keeps none of it: each visit
  opens uncut, as it opens assembled.
- **The Gears preset follows the face in view** (step 78): from the front it takes the dial
  plate, the ring display, the Moon phase cylinder with the Earth's dome and the Circular Plate
  (which covers b1's gearing); from the back only the back plate, as the back gearing sits in
  front of the Main Plate. Each preset starts from the default plates: No case takes away only
  the case, and a cover or plate switched by hand goes back to its default.
- **A new plate reaches the web through `core.js`'s `PLATES`** (step 78), held to
  `Plate.allCases` by `CoreLayoutTests`; its place from the outside in is Scene's
  `Plate.fromFront` (since step 79b), held to every plate by `PlateLayersTests`.
- **A stamp crosses as a part of its own** (step 78): the Mac's window draws each label as a
  draw item after its gear (`EvidenceView.items`), and the core does the same, so the renderer
  draws it with no new code; a stamp's name is its part's plus " stamp".
- **A link carries the date and the face** (owner, 2026-12-15, step 77b): the date unless Live
  (a live link opens live at the opener's now), Front or Back once one was pressed, and the
  time as Faithful or as its anchor's date, so the opener sees the same dials. Not
  Explode or the orbited angle: the Mac doesn't keep them either.
- **A link lasts one visit; the browser keeps only the visitor's own choices** (in the plan
  the owner approved, 2026-12-15, step 77b), as the Mac's command line and `SavedSettings` work.
  The date and the face are never kept: each visit opens at now, Live.
- **Settings named as the Mac's command-line options** (step 77b): `dragon-hand=off` is
  `--dragon-hand off`, so a link reads like the Mac's command line and both apps share one
  vocabulary.
- **Copy Link writes every dial setting, not only those changed** (step 77b): the opener's
  kept settings are applied first and a link replaces only what it names, so a link of changes
  alone showed the opener's own choices for the rest (the fact-check found it). Shadows and
  Occlusion are left out: they suit the opener's device, not the dials.

