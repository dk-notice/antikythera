# Layout of the back face

## What it does

Places everything on the back of the mechanism before any of it is drawn in 3D: where each arbor
behind b1 stands, which layer each gear turns in, the back plate's outline, the two spirals and
the three small dials, and which way each pointer stands for a date. Every number is marked
measured (with its source) or chosen. The app draws it as a flat picture, from the same numbers
the code uses. The front face's layout is step 3b.

![The back face at the start of Metonic year 1](layout-back.svg)

*205 BC August 25, 12:00 UT, just after Metonic year 1 begins, seen from the back. The Metonic,
Games and Callippic pointers point straight down. The Saros pointer (4 cells past the top) and
the Exeligmos pointer (just past its zero at 1 o'clock) are nearly parallel, as J2020 §5 says
they were meant to be. Grey circles are the gears' pitch circles behind the plate.*

![The back face on 22 February 193 BC](layout-back-193bc.svg)

*22 February 193 BC, the date Carman reads off the fragments [C2017]: the Metonic pointer early
in cell 143 (the second month of the fourth turn) and the Exeligmos pointer a little clockwise of
the middle of its blank sector, where the surviving pointers stand.*

## How to use it

```
.build/release/Antikythera --layout back.svg --date -204-08-25T12:00
```

writes the drawing as an SVG file, pointers at the date (without `--date`, now). Open it in a
browser or any image viewer. The numbers themselves are in `BackLayout` and `BackDialLayout`.

## How it works

**Coordinates.** Millimeters from b1's center, seen from the front: +x right, +y up. The drawing
and the dial angles are seen from the back, where left and right swap. A dial angle is degrees
clockwise from 12 o'clock seen from the back.

**Axes.** No paper gives the back arbors' positions as numbers. Six are measured (b is the origin); the rest
follow from the gears joining them, since two meshing gears stand their two pitch radii apart
plus a 0.25 mm allowance (triangular teeth bind when meshed tight: the 2021 authors size their
node train 0.25 mm loose [F2021-SI p.25]). Where two points would fit, the one Fragment A shows
or the one that keeps gears apart is taken.

| Axis | x, y (mm) | Where it comes from |
|---|---|---|
| b | 0, 0 | b1's center |
| n | 0, 65 | measured: 65 mm above b [IAM2016 §1.5] |
| g | 0, −79.5 | measured: 79.5 mm below b [IAM2016 §1.5] |
| m | 0, 47 | measured: 47 mm from b, on the line b–n [IAM2016 §1.5] |
| o | −24.4, 65 | measured: level with n at its 3 o'clock seen from the back [J2020 §2], 24.4 mm away [F2008-SI p.22] |
| callippic | 24.4, 65 | chosen: mirrors o ([J2020 §2] "perhaps symmetrically situated"); hypothetical |
| e | −15.57, −9.33 | chosen: meets b3 ~ e1 and m3 ~ e3; down and to the right seen from the back, as e3 is in Fragment A [FJ2012 Fig. 1] |
| l | 18.97, 14.94 | chosen: meets b2 ~ l1 and l2 ~ m1, on the side away from c and d |
| c | 12.67, −21.95 | chosen: meets b2 ~ c1 at 5 o'clock from the front, near the middle of the directions (about 131° to 179°) that keep its gears and d's at least 7 mm from all others in their layers |
| d | 10.48, −38.16 | chosen: meets c2 ~ d1 and d2 ~ e2, away from b |
| f | 15.58, −64.03 | chosen: meets e4 ~ f1 and f2 ~ g1, clear of h and i |
| i | −25.3, −71.9 | measured: 26.4 mm from g, up and right seen from the back [F2008 Fig. 2], just inside the Saros spiral's 3 o'clock [J2020 §2] |
| h | −16.89, −86.15 | chosen: meets g2 ~ h1 and h2 ~ i1, away from f |
| p | 12.77, 79.07 | chosen: meets n2 ~ p1 and p2 ~ callippic, away from m3 |

k1 and k2 ride on the e3/e4 table and move with it, so they have no fixed place (step 4).

**Hypothetical gears' sizes** (`GearSpec.back`), chosen so their center distances close:

| Gear | Teeth | Pitch radius (mm) | Why |
|---|---|---|---|
| m3 | 27 | 6.29 | e3's tooth size (module 0.466), the gear it drives |
| n1 | 53 | 13.85 | closes b–m–n: 65 − 47 − m2's 3.9 − 0.25 |
| n3 | 57 | 11.65 | closes n–o's 24.4 mm with o1; F2008-SI notes n3 "might have been made slightly smaller to avoid binding" |
| n2, p1, p2, callippic | 15, 60, 12, 60 | 3.75, 15, 3, 15 | module 0.5 |

Their teeth reach one module either side of the pitch circle, and they are 1.3 mm thick, the
surviving gears' average [FJ2012].

**Layers.** Each gear's layer, from b1 (0) to the back plate (10), is its row in the 2008 gearing
diagram [F2008-SI Fig. 14]. Gears in one layer turn in one plane, so they must not overlap unless
they mesh. How deep each layer is in millimeters is step 4's.

**The spirals.** Both are made of half circles [ASCE2014; IAM2016 §1.5]. The half circles of the
half the spiral starts in are centered half a pitch from the pointer's axis, away from the start;
the others are centered on the axis. So each half circle is half a pitch larger than the last and
the slot runs on without a step.

| | Metonic | Saros |
|---|---|---|
| Cells, turns | 235 in 5 | 223 in 4 |
| Starts (inner end) | straight down [F2008-SI p.21; J2020 §5] | straight up [J2020 §2] |
| Turns apart | 7.5 mm [IAM2016 §1.5 (4)] (ASCE2014: 7.34) | 8.2 mm [IAM2016 §1.5 (5)] |
| Offset centers | left half seen from the back, 3.75 mm above n | right half seen from the back, 4.1 mm below g |
| Outer half circle | 72.25 mm (IAM2016: 73 ± 1.5) | 72.25 mm (IAM2016: 73 ± 2) |

The outer radii are chosen within IAM2016's ranges so the two slots end at one point, straight
below n and above g, as they probably did [J2020 §2]. Cells are equal angles about the pointer's
axis, as the pointer turns evenly. The slots are 1.5 mm wide [IAM2016 §1.5 (4)].

**The small dials** (`BackDialLayout`):

| Dial | Axis | Radius | Zero, direction | Dividers |
|---|---|---|---|---|
| Games | o | 12.1 mm, measured [F2008 Fig. 2] | straight down, anticlockwise [J2020 §2, §5] | 7.5° anticlockwise from 6, 3, 12 and 9 o'clock ([J2020 §2]: 7–8°) |
| Callippic (hypothetical) | callippic | 12.1 mm, chosen as the Games dial | straight down, clockwise [J2020 §2, §5] | 12, 3, 6, 9 o'clock: chosen, unknown [J2020 §2] |
| Exeligmos | i | 12.9 mm, measured [F2008 Fig. 2] | 1 o'clock, clockwise [J2020 §2] | 1, 5, 9 o'clock [J2020 §2] |

**The Games year at its dividers.** The tilt is a 48th of a turn (7.5°, about a month of the
pointer's motion), so a Games year now begins about 30 days after the pointer passes the quarter:
for the first month after Metonic year 1 begins, the dial still reads year 4 (Nemea and Halieia).
J2020 §5 explains the tilt so: the pointer is straight down when the calendar year begins, and the
divider marks the latest the year can begin.

**The back plate.** 171 mm wide, centered on the line b–n–g [IAM2016 §1.5 (8–9)], with 12 mm of
plate beyond each spiral's outer slot edge at top and bottom (measured at the bottom on the CT,
taken the same at the top [IAM2016 §1.5 (8)]): 314.5 mm tall, from y = −164.5 to 150.

## Files

- `Sources/Mechanism/BackLayout.swift`: `PlanePoint`, `Provenance`, the axes, meshes, layers and plate
- `Sources/Mechanism/BackDialLayout.swift`: the spirals, the small dials, each pointer's angle on
  the plate (`BackDials.metonicPointerAngle` and the others), the Games dividers' tilt
- `Sources/Mechanism/GearSpec.swift`: `GearSpec.back`, every gear behind b1 [F2021-SI Table S8]
  and the hypothetical ones
- `Sources/AntikytheraApp/LayoutDrawing.swift`: the SVG drawing; `LaunchOptions.swift` (`--layout`)

## How it was checked

- `BackLayoutTests`: every mesh's axes stand their pitch radii plus 0.25 mm apart; the measured
  distances (b–n 65, b–g 79.5, n–o 24.4) hold; each layout mesh turns its arbor at the rate
  `BackGearing` gives, from the gear specs' teeth; no two gears in one layer overlap; every shaft
  (to the plate for a dial) passes clear of other gears; every gear, both slots and the small dials
  lie on the plate; the small dials sit inside their spiral's innermost turn; the slots run on
  without a step and their turns are a pitch apart; the two spirals end at one point; each dial
  turns about its arbor's axis.
- `BackPointerTests`: at the start of Metonic year 1 the Metonic, Games and Callippic pointers
  point straight down and the Saros and Exeligmos pointers are between 1° and 10° apart [J2020
  §5]; on 22 February 193 BC the Metonic pointer is early in cell 143 and the Exeligmos pointer
  0° to 30° clockwise of its blank sector's middle [C2017].
- `MetonicCalendarTests/gamesYearChangesAtTheTiltedDividers`: the Games year changes 30 to 31 days
  after each quarter turn, not at it.
- `LayoutDrawingTests`: the drawing is well-formed SVG with every axis, a divider at every cell
  boundary of both spirals, and the five pointers. `LaunchOptionsTests` covers `--layout`.
- The drawings above were looked at against F2008's Fig. 2: the Games dial right of n and the
  Callippic left, the Exeligmos dial up and right of g, the Saros spiral starting at the top
  (one-off, step 3a).
- Carman's date read out: Metonic cell 143, 0.14 through (4.15 days into the month, its 5th day; Carman reads day 6),
  Exeligmos 0.218 of a turn, 78.6° past zero against the blank sector's middle at 60° (one-off,
  step 3a).
- Planted faults: c at 100° instead of 150° failed `noTwoGearsInOneLayerOverlap`; the Games tilt
  set to 0 failed `gamesYearChangesAtTheTiltedDividers`; the Saros start at 90° failed the
  Metonic-year-1 pointer test and `theTwoSpiralsEndAtOnePoint` (one-off, step 3a).

## Not checked

- The chosen axes against the CT volume of Fragment A (not downloaded; its license isn't
  confirmed): only their side was checked, by eye, against Fragment A's photograph.
- How deep each layer is, and whether the gears fit front to back: step 4.

## Known limits

- The drawing shows pitch circles, not teeth, and the slot as a band without the scale's
  inscriptions.
- The outermost turn's cell dividers are drawn outward across the joint where the two spirals meet,
  so a few cross the other spiral's outer turn.
- The cell boundaries are radial lines from the pointer's axis; where the real dividers were
  aimed is not modeled.
- k1 and k2 are not placed: they turn with the e3/e4 table (step 4).

## Decisions

- Arbor positions follow from six measured axes and the meshes, with a 0.25 mm allowance on every
  mesh [F2021-SI p.25]; sides chosen as in the table above (step 3a).
- c's free direction is 150° from the front, near the middle of the clear range, about 131° to 179° (step 3a).
- Saros starts at the top, as J2020 §2 and IAM2016's radii (left half larger) require, not at the
  bottom as F2006 had it (step 3a).
- Both spirals' outer half circles are 72.25 mm, inside IAM2016's ranges, so the slots end at one
  point [J2020 §2] (step 3a).
- The Games year changes at its dividers, 7.5° past each quarter: the dial reads year 4 for the
  first month of Metonic year 1 (step 3a). The Callippic quarters stay straight.
- The Callippic dial mirrors the Games dial across n (step 3a).
- `--layout` draws the back face only; `--face front` comes with step 3b.
- The back face's layout, as drawn here, approved (owner, 2026-12-06).
