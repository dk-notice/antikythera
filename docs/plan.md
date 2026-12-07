# Build plan

What gets built, in order. Each step ends with something the owner can see or try (or a measured
result), committed. Finished steps are listed in the table below. How each feature works now, how
it was checked and why it is built that way (its "Decisions") is on its page in
`docs/features/`; the detail of a step is in its merge commit (`git log --grep "Step 7"`).

**Status:** Part 1 (steps 1–9); steps 0–2 and 3a done; step 3b is next.

## Finished steps

| Step | What it built |
|---|---|
| 0 | Project set up from the template: architecture, test script and architecture test, Part 1 plan, research brief and asset sources |
| 1 | Skeleton: b1 turning with the date in a window, `--render`, `--readout`, the control channel, calendar dates, `scripts/make-app.sh` |
| 2a | Back trains as exact fractions, the epoch check (FM1 at 13:21 UT), each back pointer's reading in `--readout` |
| 2b | The Moon's pin-and-slot, longitude and phase; every back dial read by name (Metonic year and month, Games, Callippic, Exeligmos) |
| 3a | The back face's layout: every back arbor placed, gear specs and layers, the back plate, both spirals and the small dials, each pointer's direction; the Games year at its tilted dividers; `--layout` drawing |

## Batch-end checks

One line per check: when, what it covered, how many points came back and where each went.

# Part 1 — a first working version

The whole mechanism, front and back, driven by the date, in a plain studio-lit look. What "done"
means is in `state.md`. Each step adds its command-line options and control-channel commands for
what it builds (`CLAUDE.md`, "Architecture"). Tag `v1.0` when Part 1 is done.

### 1 — Skeleton

The app opens a window showing the main drive wheel b1 (223 teeth, its own module [F2021-SI
Table S8]) turning with the date. Lepine's renderer, studio light and orbit camera are adapted in.
`--render` writes a PNG, `--readout` prints the date and b1's angle, and `--control` starts the
control channel, with `scripts/control.sh` sending it `date`, `view` and `capture` (the window
saves its own frame as a PNG). Dates are converted to and from Julian days here (Julian and Gregorian
calendars, BC years included [M1998 ch. 7]), since `--date` needs them (moved from step 2,
owner, 2026-12-06). Only Lepine's plain studio-lit drawing is adapted; its ray tracing,
ambient occlusion and depth of field wait for Part 2 (owner, 2026-12-06). `scripts/make-app.sh` builds `build/Antikythera.app`. The owner sees:
a bronze wheel that turns once a year as the date changes. Tested: b1's angle from the date; calendar
conversions against published dates; one `--render` reference image; a control-channel round trip.

### 2 — The gear engine

Split into 2a and 2b (owner, 2026-12-06): one session each. The epoch moves from 0h UT to the
real time of the first full moon, 13:21 UT [F2014-SI Table S6] (owner, 2026-12-06).

#### 2a — Back trains and the epoch check

Exact fractions for every back train and the Moon's mean rate
([docs/research.md](research.md#back-trains-and-the-moon-rates-in-turns-per-year-b1--1)): every
arbor's turns since the epoch, and each back pointer's position on its dial (Metonic, Callippic,
Olympiad, Saros, Exeligmos), the mean Sun's longitude and the lunar anomaly's mean phase. `--readout` prints them. Nothing new is
drawn.

**Epoch check, before anything else:** every published starting condition (Saros and first full
moon, lunar apogee, mean Sun [F2014]; Metonic year 1 [I2017, J2020]; Metonic and Olympiad
pointers straight down [F2008-SI]; Exeligmos at zero [CE2014]) is turned into the dial reading it
requires and checked against the others through the gearing. Which way each dial's start faces
on the plate, and b1's angle against the zodiac, are layout (step 3); intermediate arbors'
starting angles are chosen in step 4 so the teeth mesh (owner, 2026-12-06). The aim is a measured
fit, not a perfect one: a table on the feature page saying which conditions are met exactly, which
are off and by how much, and which are chosen. A conflict larger than the sources' own
uncertainty goes to the owner. Tested: each train's fraction equals its published period
relation; the starting state matches the epoch table; each cycle closes (Saros 223 months,
Metonic 235 months, Callippic 27,759 days).

#### 2b — The Moon and the named readings

The lunar anomaly's pin-and-slot, the Moon's longitude and phase, and every back dial's reading
by name: Metonic year, month (by name) and cell, Callippic, Olympiad year and games, Saros cell,
Exeligmos sector. The pin-and-slot's geometry is F2006's (axes 1.1 mm apart, pin 9.6 mm out); the
Moon starts opposite the mean Sun at FM1, a full moon at apogee; the Moon's phase is the 2021
two-gear one, Moon minus mean Sun (the Carman & Di Cocco setting waits for step 6) (owner,
2026-12-06). Tested: the Metonic calendar closes after 235 months with month IV repeated in the
published years, and every month name surviving on the dial falls in its cell [J2020 Table 3].

### 3 — Layout of both faces

Split into 3a and 3b (owner, 2026-12-06): one session each. The owner approves both drawings in
`docs/features/layout.md` before step 4. The drawings are written by the app itself
(`--layout <file.svg>`, the back face; 3b adds `--face front`), from the same numbers the code uses. Each number is
marked measured (paper and figure, scaled by gears of known size) or chosen.

#### 3a — The back face

The position of every arbor behind b1 (the back dials' centers are arbors: the Metonic dial on
axis n, the Saros dial on axis g), measured from [F2006], [F2008-SI] and the fragment images, with
each meshing pair's center distance set by its pitch radii; the back spirals as ASCE2014 measured
them (half circles from two centers, turns 7.34 mm apart [ASCE2014]), their start and cell
spacing; the Callippic, Olympiad and Exeligmos dials' sizes and places; the back plate's outline.
Which way each dial's start faces, and where the Games dial's dividers sit, tilted about 8°
[F2008] (its named year changes there: step 2b counts quarters from straight down), checked
against two conditions step 2a left: the Saros and Exeligmos pointers nearly parallel at the start
of Metonic year 1, the Exeligmos zero at 1 o'clock [J2020 §5], and the fragments' setting about
143 months later (Carman, cited in [J2020 §5]). Tested: every meshing pair's center distance fits
its teeth; each dial's center is its arbor's axis; no two gears on one layer overlap and nothing
leaves the plate; the Games year changes at the tilted dividers.

#### 3b — The front face

The radii of the front rings (zodiac, calendar, planet rings), b1's angle against the zodiac (from
step 2a), the pillars and the front plates' outlines, measured from [FJ2012], [F2021-SI],
[V2025-ZOD] and Fragment C. Tested: rings in the published order without overlap; b1's reading
against the zodiac is the mean Sun.

### 4 — Back gearing drawn

Every gear behind b1 with even triangular teeth at its own module, on the arbors placed in step
3, each arbor's starting angle chosen so the teeth mesh (from step 2a); the meshes spaced loosely as triangular teeth need [F2021-SI §4.1.1]; the pin-and-slot on the
e3/e4 table. Each plate can be shown or hidden (View → Plates, `--plates`). Tested: no two gears
overlap; the pin stays in its slot through a turn.

### 5 — Back dials

The back plate with the Metonic spiral (5 turns, 235 cells) and the Saros spiral (4 turns, 223
cells), the Callippic, Olympiad and Exeligmos dials, and pointers that follow the spirals. Eclipse
glyphs generated by the Eclipse Year Model [F2014], shown as marks in their cells (inscriptions in
Part 2). `--readout` lists the glyphs. The spiral pointers' reset at the end of their spirals
(5 turns Metonic, 4 Saros): automatic by default, or "reset needed" with a control, as on the
original (`--pointer-reset auto|manual`). Tested: the generated glyphs match the 51 surviving glyphs
and index letters [F2014]; every glyph matches a NASA eclipse within ±1 day; the two synchronizing
eclipses.

### 6 — Front: Sun and Moon

The zodiac ring and the movable calendar ring (365 holes, with a 354-hole switch), the date
pointer, the mean and true Sun, and the Moon with its half-silver phase sphere, driven through the
2021 front gearing for the Sun. The calendar ring steps back a day each leap year: automatically
by default, or by a control (`--leap-step auto|manual`). Moon phase setting: the 2021 two-gear
differential (default) or Carman & Di Cocco's pin-and-slot [CDC2016], with the half moon shifted
from quadrature by an ancient Earth–Moon : Earth–Sun distance ratio (Aristarchus's 19:1 by
default). `--view front`. Tested against JPL Horizons over 205–150 BC: the
Sun and Moon fall within the mechanism's known error bands, two-sided; with Carman & Di Cocco, the
half moon falls before first quarter and after last quarter by the setting's angle.

### 7 — Front: planets

The Strap, the Circular Plate, the pillars and the 2021 trains for Mercury, Venus, Mars, Jupiter
and Saturn, with their rings and colored stone markers; the Dragon Hand (off by default); all
labelled hypothetical. Planets calibrated at the epoch by the published procedure [FJ2012 §3.9],
in whole-tooth steps (exact as a setting). Tested: each train's fraction equals its period
relation; the planets' drift against JPL matches [F2021-SI Tables S5–S6].

### 8 — Using it

A date picker (BC dates included), cranking by dragging the handle, speed for running it, front
and back views, orbit and zoom, and the Re-anchor setting (set the dials to look right for a chosen
date; faithful by default), and one Settings panel for every reconstruction option (see
`state.md`, "Decisions"). Every control also a command-line option and a control-channel command.
Tested: the commands, through the control channel.

### 9 — Video and v1.0

Render a movie of any date range, as Foldscape does: AVFoundation writing H.264, HEVC 10-bit or
ProRes, or a PNG sequence; from the command line (`--video out.mov --from … --to … --duration …
--view …`) and File → Export Video; the camera fixed or orbiting. Then the batch-end checks and the
`v1.0` tag. Tested: a short movie's frame count, size and codec; a frame matches `--render` at the
same moment.

# Part 2 — improving a working version

How it works (keep this; adjust with the owner):
- **Batches:** work in themed batches of 3–5 steps, chosen with the owner from `docs/ideas.md`
  and written here before they're built. Finish a batch, the owner uses the result for a while,
  then re-read the next batch's outline with them and adjust it. Step numbers carry on from
  Part 1.
- **Kinds of session:** feature steps, bugs and a cleanup every few steps run through
  `/next-step` ("Kind of session"); tweaks and small bugs run through `/light-step`.
- **Versions:** tag `main` at the end of each batch (`v1.1`, `v1.2`, …).
- **End of a batch:** before tagging, the batch-end checks in `docs/howto.md`. What each found is
  noted under "Batch-end checks" above.
- Start a step's session with `/next-step`.

Batches are chosen from the owner's wishes and `docs/ideas.md` (marked "Planned: step N" there;
the details stay in that file). The batches after the current one are outlines: before starting
each, re-read it with the owner after they've used the result, and adjust.
