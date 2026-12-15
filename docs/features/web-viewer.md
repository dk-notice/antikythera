# The web viewer

## What it does

The mechanism in a web browser, with the Mac window's control bar: Front, Back and Side; the
date field with its year, month and day steps, Now and Epoch; the crank knob; running backwards
or forwards at the bar's speeds. The date, b1's angle and "Hypothetical parts shown in bronze"
sit above the bar's left end, as on the Mac. It draws the Mac's default look, all bronze, the
inscriptions' restored letters drawn ([evidence-view.md](evidence-view.md)). Dragging, the wheel and a trackpad or touch screen move the camera. It draws what the Mac app
draws, lit the same way ([web-renderer.md](web-renderer.md)). The Settings panel and the views
(plates, evidence, labels, cutaway and the rest) come in steps 77 and 78.

The viewer in Chrome at 1200 × 750, as it opens, at today's date:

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
opens at now, as the Mac window does.
Stop the server when done.

| To | Do |
|---|---|
| Type a date | Click the date field, type `-204-05-12`, `205 BC May 12 13:21` or `2026-12-06T18:30` (UT), press Return. Refused, it's outlined red; Escape or clicking away puts the shown date back |
| Step | − Year, − Month, − Day, Day +, Month +, Year +; or ←/→ a day, ⇧←/⇧→ a month |
| Turn the crank | Drag round the knob on the bar, clockwise to go forward: one turn is 78.6 days. With the knob focused (Tab), ←/→ or ↑/↓ turn it a quarter |
| Run | ▶ and ◀ run forwards and backwards, ❚❚ stops, space runs or stops; picking a speed in the menu, from 1 hour to 1 year a second, runs at it, keeping the direction |
| Look | Front, Back, Side; drag to orbit; shift-drag or right-drag to pan; scroll or pinch to zoom. On a touch screen one finger orbits, two pinch and pan |

A step, crank or date past 4713 BC or AD 999,999 is refused and the date stays; a run stops at
either end.

## How it works

- **The date lives in the core.** WebCore's `ShownMoment` holds the moment shown as an exact
  fraction, and every move goes through it, using the same Mechanism calls as the Mac's
  commands: `DateEntry` for the date field, `CalendarDate.adding(months:)` for the steps,
  `Crank.moment` for the crank, `Run.moment` for a run, `ShownDates` for the range. JavaScript's
  numbers would round the moment; this way the web can't drift from the gearing any more than the
  Mac can. Each move answers with what the page shows: the date field's text, the label, b1's
  and a1's angles, and whether a run stopped. Then the page asks for the parts there
  ([web-core.md](web-core.md)).
- **A run is timed by the page.** It reads its own clock (`performance.now()`) and passes the
  milliseconds since the run started; the core works the moment out from the run's start each
  frame, never adding steps up. Any other move during a run starts it again from the new date,
  as on the Mac.
- **The crank knob** turns the crank by whole 720ths of a turn, keeping what is left over for the
  next bit of the drag, as the Mac's `CrankKnob` does; its grip and dot are drawn at a1's angle,
  so it turns whatever moves the date.
- **The camera** (`camera.js`) is `OrbitCamera`'s orbit, pan and zoom, with its limits: 40 to
  1200 mm away, pitch to straight above or below, the point looked at within 200 mm of b1's
  center. Pointer Events give mouse, pen and touch through one interface; CSS pixels stand for
  the Mac's points.
- **Drawing on demand:** a frame is drawn when something changed, and every frame while running.
- **No Web Worker.** Building the scene took 0.17 s and each later date about 4 ms (Node, this
  Mac), so there was nothing slow to move off the page's thread.

## Files

- The page, `Web/index.html`; the camera, `Web/renderer/camera.js`; the core's moves in
  `core.js` (`show`, `step`, `crank`, `epoch`, `now`, `shown`, `runStart`, `runTo`,
  `speeds`, `shownParts`).
- `ShownMoment` and its exports, in WebCore; `DateEntry`, `ShownDates` and `Run`, in Mechanism,
  shared with the Mac's window.
- Tests: `ShownMomentTests` (each move lands where the Mac's command does; refusals leave the
  date), `DateEntryTests`, `OrbitCameraTests` (the views and limits `camera.js` copies). The
  core check (`Web/core/check.sh`) runs the moves in WebAssembly.

## Known limits

- No Settings (step 77) and no views beyond Front, Back and Side (step 78); occlusion and shadows
  always on, and the look always Bronze.
- Checked in Chrome on this Mac, with a mouse, keys and simulated touches; never on a real touch
  screen, a phone, Safari or Firefox. Laid out for the desktop: at 1200 px wide the bar takes two
  lines, at 840 three.
- No page test runs in `scripts/test.sh`: the bar's buttons, keys and gestures were checked by
  hand in the browser.
- A mouse wheel's notch is held to the Mac's one-line zoom step; a browser that reports wheels
  in other units may zoom a little faster or slower than the Mac.
- The moment is set from the page's clock to the second, as the Mac's Now.

## Decisions

- **The whole Mac bar but Settings** (recommended, owner OK'd, 2026-12-14): steps, Now, Epoch and
  running joined the plan's date field, crank and views, so the bar matches the Mac's.
- **No Web Worker** (recommended, owner OK'd, 2026-12-14): measured above; a worker would make
  every date change wait on a message between threads for nothing.
- **The date's arithmetic in the core, not JavaScript** (step 76a): exact fractions on the
  Mac's grid, through the same Mechanism functions; `DateEntry`, the range and a run's moment
  moved from the App into Mechanism so both sides share them.
- **A wheel notch capped at the Mac's one line** (step 76a): browsers send a notch as about 100
  pixels, and five notches at 0.01 a pixel zoomed from the default all the way in; a trackpad's
  small deltas pass unchanged.
