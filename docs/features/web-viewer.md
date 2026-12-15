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

## Measuring its speed

Testing aids, read from the page's address (`Web/bench.js`); nothing changes without them.

| Address | Effect |
|---|---|
| `?shadows=off` | Starts without shadows; the shadow maps (192 MB) are never made |
| `?occlusion=off` | Draws without the ambient occlusion |
| `?dpr=1.5` | Caps the pixel density (0.5 to 4) |
| `?msaa=1` | Draws without multisampling (4× otherwise): Safari shades every sample of a multisampled pass, four times a pixel (WebKit bug 326660) |
| `?blur=panel` / `?blur=none` | Adds a drawer-sized frosted-glass panel over the canvas / removes all blur: the bar becomes plain dark glass |
| `?bench` | Runs the date at 1 week a second through each setup in turn (one per switch, the densities below the screen's own, then the cheapest combined: eight on this Mac), each warmed up 1 s and measured 6 s, then shows a table |

The table gives, for each setup, the canvas's pixels, frames a second, the slowest 5% of frames,
and "unpaced": the milliseconds a frame takes drawn off screen back to back, a day apart, the
page's own work included: whichever of the processor or the GPU is slower, without the
display's 60 or 120 Hz cap. Browsers report a frame's GPU work done only at the next display
refresh, so the GPU's own time isn't measured apart. A setup during which the tab went to the
back is marked "(interrupted)": its numbers mean nothing. A browser that slows a page it isn't
showing without calling it hidden (the Claude app's browser pane, folded away) gives low fps
with a normal unpaced time, unmarked: run it in view. Above the table, the GPU the browser
gave (WebGPU's adapter information) and the multisampling: a user agent says "Intel Mac OS X" on every Mac, Apple
silicon included.

Step 76d's results, at the same canvas (4080 × 2316, a full-screen window on this MacBook Pro,
M4 Max, macOS 27):

| Setup | Chrome 156: fps, unpaced ms | Safari 27: fps, unpaced ms |
|---|---|---|
| As opened | 120, 6.4 | 18, 65.4 |
| Frosted panel | 120, 6.3 | 15, 68.8 |
| No blur | 120, 6.5 | 15, 68.5 |
| Shadows off | 103, 5.8 | 47, 22.1 |
| Occlusion off | 120, 6.3 | 16, 63.8 |
| Density 1.5 (3060 × 1737) | 120, 6.3 | 25, 43.3 |
| Density 1 (2040 × 1158) | 120, 6.3 | 40, 26.4 |
| Shadows off, density 1.5, panel | 120, 6.0 | 60, 13.8 |

- Safari draws the same frame about ten times slower than Chrome; Chrome is held by the page's
  own work (the same 6.3 ms at every size), Safari by the GPU's.
- In Safari the shadows are two thirds of a frame, and their cost falls with the pixel count:
  it is the shading of each pixel from the shadow maps, not drawing the maps.
- The frosted blur costs nothing measurable in either browser (its rows are within the runs'
  scatter).
- The iPhone: not measured yet.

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

- The page, `Web/index.html`; the benchmark and test settings, `Web/bench.js`; the camera, `Web/renderer/camera.js`; the core's moves in
  `core.js` (`show`, `step`, `crank`, `epoch`, `now`, `shown`, `runStart`, `runTo`,
  `speeds`, `shownParts`).
- `ShownMoment` and its exports, in WebCore; `DateEntry`, `ShownDates` and `Run`, in Mechanism,
  shared with the Mac's window.
- Tests: `ShownMomentTests` (each move lands where the Mac's command does; refusals leave the
  date), `DateEntryTests`, `OrbitCameraTests` (the views and limits `camera.js` copies). The
  core check (`Web/core/check.sh`) runs the moves in WebAssembly.

## Known limits

- No Settings (step 77) and no views beyond Front, Back and Side (step 78); no switch for occlusion
  or shadows on the page (only the test settings in the address, above), and the look always Bronze.
- Checked in Chrome on this Mac, with a mouse, keys and simulated touches; in Safari on this Mac
  only by the benchmark above, which also shows it drawing ten times slower there; never on a
  real touch screen or a phone. Reported working well in Firefox with WebGPU turned on, on
  CachyOS Linux with an Intel i9-12900K and an NVIDIA RTX 4090 (the owner, 2026-12-15; not
  benchmarked). Laid out for the desktop: at 1200 px wide the bar takes two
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
- **Test settings only from the address** (step 76d): the benchmark and its switches have no
  control on the page, so a visitor never meets them; each value is checked and anything else
  ignored, as `CLAUDE.md`'s "Exposure" asks of URL parameters. Step 77's Settings drawer takes
  over shadows and occlusion for visitors.
- **A wheel notch capped at the Mac's one line** (step 76a): browsers send a notch as about 100
  pixels, and five notches at 0.01 a pixel zoomed from the default all the way in; a trackpad's
  small deltas pass unchanged.
