# Layout of both faces

## What it does

Places everything on both faces of the mechanism before any of it is drawn in 3D. On the back:
where each arbor behind b1 stands, each gear's row front to back, the back plate's outline, the
two spirals and the three small dials, and which way each pointer stands for a date. On the
front: the radius of every ring of the dial, where the zodiac's 0° stands, b1's angle against it,
the pillars on b1, the Strap and the Circular Plate they carry, the gears on b1 and the Circular
Plate, and the front plates. Every number is marked measured (with its source) or chosen. The app
draws each face as a flat picture, from the same numbers the code uses, and draws one train on
its own the same way: only that train's gears, each with its name and teeth, and its table of
turns.

![The back face at the start of Metonic year 1](layout-back.svg)

*205 BC August 25, 12:00 UT, just after Metonic year 1 begins, seen from the back. The Metonic,
Games and Callippic pointers point straight down. The Saros pointer (4 cells past the top) and
the Exeligmos pointer (just past its zero at 1 o'clock) are nearly parallel, as J2020 §5 says
they were meant to be. Gray circles are the gears' pitch circles behind the plate; the letters in
the Saros cells are the eclipse glyphs, those in the Metonic cells the months and years, with the
skipped days inside the innermost turn and the Games and Exeligmos dials' words; the four short
lines inside the Saros dial's innermost turn are its fiducial marks
([back-dials-3d.md](back-dials-3d.md)); to the right of
the Saros dial, the Back Plate Inscription ([back-plate-inscription.md](back-plate-inscription.md)).*

![The back face on 22 February 193 BC](layout-back-193bc.svg)

*22 February 193 BC, the date Carman reads off the fragments [C2017]: the Metonic pointer early
in cell 143 (the second month of the fourth turn) and the Exeligmos pointer a little clockwise of
the middle of its blank sector, where the surviving pointers stand.*

![The front face at the epoch](layout-front.svg)

*205 BC May 12, 13:21 UT, the epoch, seen from the front. The Date pointer (red) stands at the
mean Sun, 46.53°, in Tauros; b1 has turned 16.53° from where Fragment A shows it, so Spoke A,
which carries the pointer, points the same way. Gray: b1's teeth circle, the Circular Plate and
its hole, the Strap, the eight pillars and the pitch circles of the gearing on b1 and the
Circular Plate, turned with b1 (dashed: hypothetical, all of them but r1). Dashed rings are the
2021 display's planets and true Sun (hypothetical). On the plates above and below, the
Parapegma's surviving letters; on the zodiac at the lower left, its index letters
([parapegma.md](parapegma.md)).*

![The Moon's train at the epoch, on both faces](layout-train-moon.svg)

*The Moon's train at the epoch: behind b1 (left, seen from the back) the Moon's drive from b2
through c and d to e2 and e5, on through k1 and k2 on the e3/e4 table (which b2 turns through l
and m) and back through e6 and e1 to b3; in front (right) b0 and q1, which
turns the phase sphere, and the Moon pointer in red. Below, the table `--train moon` prints.*

## How to use it

```
.build/release/Antikythera --layout back.svg --date -204-08-25T12:00
.build/release/Antikythera --layout front.svg --face front --date -204-05-12T13:21
```

writes the drawing as an SVG file, pointers at the date (without `--date`, now; without
`--face`, the back). Open it in a browser or any image viewer. The numbers themselves are in
`BackLayout` and `BackDialLayout` for the back, `FrontLayout` for the front.

```
.build/release/Antikythera --layout moon.svg --train moon --date -204-05-12T13:21
```

draws one train instead (the outputs are the ones `--train` takes: [one-train.md](one-train.md)),
on the face its gears are on: the back dials' trains on the back, the Sun's, Date's, nodes' and
planets' on the front, the Moon's on both side by side. It takes `--moon-phase` (with
`--sun-distance`), `--calendar-ring` and `--dragon-hand`, which change which parts there are, and
refuses `--face`.

## How it works: the back face

**Coordinates.** Millimeters from b1's center, seen from the front: +x right, +y up. The drawing
and the dial angles are seen from the back, where left and right swap. A dial angle is degrees
clockwise from 12 o'clock seen from the back.

**Axes.** No paper gives the back arbors' positions as numbers. Six are measured (b is the origin); the rest
follow from the gears joining them, since two meshing gears stand their two pitch radii apart
plus a 0.25 mm allowance (triangular teeth bind when meshed tight: the 2021 authors size their
node train 0.25 mm loose [F2021-SI p.25]). Where two points would fit, the one Fragment A's CT
shows is taken [PAK2018], or else the one that keeps gears apart. The CT was read to about 2 mm
([research.md](../research.md#dimensions-and-rendering-references), "The back axes on the CT"):
enough to settle a side or a direction, not a place, so the places still come from the gears'
sizes.

| Axis | x, y (mm) | Where it comes from |
|---|---|---|
| b | 0, 0 | b1's center |
| n | 0, 65 | measured: 65 mm above b [IAM2016 §1.5] |
| g | 0, −79.5 | measured: 79.5 mm below b [IAM2016 §1.5] |
| m | 0, 47 | measured: 47 mm from b, on the line b–n [IAM2016 §1.5] |
| o | −24.4, 65 | measured: level with n at its 3 o'clock seen from the back [J2020 §2], 24.4 mm away [F2008-SI p.22] |
| callippic | 24.4, 65 | chosen: mirrors o ([J2020 §2] "perhaps symmetrically situated"); hypothetical |
| e | 15.57, −9.33 | chosen: meets b3 ~ e1 and m3 ~ e3; down and to the right seen from the front, on l's side and across from i, as on Fragment A's CT [PAK2018] |
| l | 18.97, 14.94 | chosen: meets b2 ~ l1 and l2 ~ m1, on the side the CT shows |
| c | −5.70, −24.70 | chosen: meets b2 ~ c1, 193° clockwise from 12 o'clock seen from the front, the direction measured on the CT |
| d | −6.93, −41.00 | chosen: meets c2 ~ d1 and d2 ~ e2, beyond c, away from b, as on the CT |
| f | 20.66, −72.07 | chosen: meets e4 ~ f1 and f2 ~ g1, clear of h and i, as on the CT |
| i | −25.3, −71.9 | measured: 26.4 mm from g, up and right seen from the back [F2008 Fig. 2], just inside the Saros spiral's 3 o'clock [J2020 §2] |
| h | −16.89, −86.15 | chosen: meets g2 ~ h1 and h2 ~ i1, away from f, as on the CT |
| p | 12.77, 79.07 | chosen: meets n2 ~ p1 and p2 ~ Callippic 60, away from m3 |

k1 and k2 ride on the e3/e4 table and move with it, so they have no fixed place: where they are at a moment is `LunarTable` ([back-gearing-3d.md](back-gearing-3d.md)).

**Hypothetical gears' sizes** (`GearSpec.back`), chosen so their center distances close:

| Gear | Teeth | Pitch radius (mm) | Why |
|---|---|---|---|
| m3 | 27 | 6.29 | e3's tooth size (module 0.466), the gear it drives |
| n1 | 53 | 13.85 | closes b–m–n: 65 − 47 − m2's 3.9 − 0.25; its tips cut to 14.2 to clear m2's shallow roots ([back-gearing-3d.md](back-gearing-3d.md)) |
| n3 | 57 | 11.65 | closes n–o's 24.4 mm with o1; F2008-SI notes n3 "might have been made slightly smaller to avoid binding" |
| n2, p1, p2, Callippic 60 | 15, 60, 12, 60 | 3.75, 15, 3, 15 | module 0.5 |

Their teeth reach one module either side of the pitch circle (n1's tips less), and they are 1.3 mm thick, the
surviving gears' average [FJ2012].

**Layers.** Each gear's layer, from b1 (0) to the last gears before the back plate (9), is its
row in the 2008 gearing diagram [F2008-SI Fig. 14]: the gears' order front to back. Each gear has
its own depth, from Fragment A's CT; two gears whose depths overlap must not overlap in plan
unless they mesh: [back-gearing-3d.md](back-gearing-3d.md), "Depth".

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
| Callippic (hypothetical) | callippic | 10.5 mm, chosen: smaller than the Games dial, clear of the skipped-day numerals (step 25a) | straight down, clockwise [J2020 §2, §5] | 12, 3, 6, 9 o'clock: chosen, unknown [J2020 §2] |
| Exeligmos | i | 12.9 mm, measured [F2008 Fig. 2] | 1 o'clock, clockwise [J2020 §2] | 1, 5, 9 o'clock [J2020 §2] |

**The Games year at its dividers.** The tilt is a 48th of a turn (7.5°, about a month of the
pointer's motion), so a Games year now begins about 30 days after the pointer passes the quarter:
for the first month after Metonic year 1 begins, the dial still reads year 4 (Nemea and Halieia).
J2020 §5 explains the tilt so: the pointer is straight down when the calendar year begins, and the
divider marks the latest the year can begin.

**The back plate.** 171 mm wide, centered on the line b–n–g [IAM2016 §1.5 (8–9)], with 12 mm of
plate beyond each spiral's outer slot edge at top and bottom (measured at the bottom on the CT,
taken the same at the top [IAM2016 §1.5 (8)]): 314.5 mm tall, from y = −164.5 to 150.

## How it works: the front face

**The rings** (`FrontLayout.rings`), from the center out; each starts where the last ends.

| Ring | From, to (mm) | Where it comes from |
|---|---|---|
| Moon (the drum on [F2021 Fig. 7]; the cylinder is drawn at Fragment C's 30.0, [moon-cylinder.md](moon-cylinder.md)) | 0 – 34.5 | measured on [F2021 Fig. 7] |
| Mercury*, Venus* | 34.5 – 38.9, 38.9 – 43.7 | measured on [F2021 Fig. 7] |
| Sun* (true Sun) | 43.7 – 49.9 | measured on [F2021 Fig. 7] |
| Mars*, Jupiter*, Saturn* | 49.9 – 54.8, 54.8 – 59.6, 59.6 – 64.3 | measured on [F2021 Fig. 7] |
| Date | 64.3 – 66.54 | measured on [F2021 Fig. 7]; outer edge the zodiac's |
| Zodiac | 66.54 – 73.65 | CE2019's fit to Fragment C, scaled by IAM2016's 81 mm edge |
| Calendar | 73.65 – 81.0 | outer edge measured on the CT [IAM2016 §1.5 (7)] |
| Circle of holes | 76.19 | CE2019, scaled the same (IAM2016: 74.0 ± 3) |

\* hypothetical: the 2021 display's planet rings and true Sun ring have no physical evidence;
they are among the model's "hypothetical additions" [F2021-SI p.2].

Two sources measure Fragment C. CE2019 fits four circles to its X-rays at once (zodiac inner
edge, zodiac–calendar boundary, calendar outer edge, holes): precise in proportion, but its
millimeter scale it calls not "terribly precise" [CE2019 n.9]. IAM2016 fits the dial's outer
edge on the CT at 81 ± 3 mm. So the radii are CE2019's proportions scaled to 81 mm. The planet
rings are not published as numbers: they were measured at the dark grooves between the rings of
the 2021 display [F2021 Fig. 7], along seven directions (agreeing to 2 pixels in 639), scaled by
the same 81 mm edge. On that figure the zodiac's inner edge and the zodiac–calendar boundary fall
within 0.15 mm of the CE2019 radii, so the two sources agree.

**The zodiac's place.** 0° (the start of Krios) stands straight up, the signs running clockwise
seen from the front. Measured on [F2021 Fig. 7]: the middles of the twelve sign names fall on
average 0.9° from 15°, 45°, … 345°. It puts Chelai and Skorpios at the lower left, where
Fragment C, the dial's lower left corner, preserves them.

**b1 against the zodiac.** In the 2021 model the Date pointer is fixed to the Circular Plate,
which the long pillars fix to b1, so the pointer turns with b1 and reads the mean Sun
[F2021-SI p.51]. Which way it points on b1 isn't published; it is taken along Spoke A. So at the
epoch, with the mean Sun at 46.53°, b1 has turned 16.53° from where Fragment A shows it
(`MainDrive.turnsAtEpoch`). `MainDrive.datePointerDirection(at:)` gives the pointer's direction
exactly, from the same fractions as the back gearing's mean Sun.

**Pillars and plates** (positions on b1 unturned; they turn with it):

| Part | Numbers | Where they come from |
|---|---|---|
| Long pillars | four, 45° from the spokes; 32.0 mm tall, 27.5 to the shoulder, 9.1 × 7.0 mm | [FJ2012 §2.7.2, §4.2.2; F2021-SI §6.2.2]; outer face on b1's root circle: chosen |
| Short pillars | four, in pairs near Spokes B and D; 20.4 mm tall, 16.2 to the shoulder, 5.0 × 4.4 mm | [FJ2012 §2.7.3, §4.2.1; F2021-SI §6.2.2]; one under each corner of the Strap: chosen |
| Strap | 123.0 × 25.3 mm, 1.6 mm thick, 11° anticlockwise of Spokes B and D | length [FJ2012 §4.2.1]; width as the D-plate [F2021-SI p.36]; 11° [F2021-SI p.37], side as [F2021-SI Fig. S21] |
| Circular Plate | 65.0 mm radius, 2.0 mm thick, hole radius 9.0 mm | radius as the 2012 model's plate [FJ2012 §4.2.2]; thickness [F2021-SI §6.2.2]; hole: the output tubes' outside, 8.8 mm from the axis [F2021-SI §3.4], plus 0.2 mm, chosen |
| Dial Plate | 170.5 mm wide, 1.5 mm of plate above and below the dial (4.25 mm at the sides) | [IAM2016 §1.5 (7–8)] |
| Parapegma Plates | above and below the Dial Plate, the face as tall as the back plate | IAM2016 §1.5 (8)'s assumption |

## How it works: one train

`TrainDrawing` takes the train from Mechanism's `Trains`, as `--train` prints it, and draws:

- **Each gear of the train** as its pitch circle about its axis where it stands at the date, bronze,
  dashed when hypothetical by its evidence class (`Evidence.gear`: m3, n1 and n3 are lost but
  reconstructed, so drawn solid), labelled "name · teeth". Back gears stand where `BackLayout` puts them
  (k1 and k2 where the e3/e4 table has carried them, `LunarTable`); front gears where
  `FrontGearLayout` puts them on b1, turned with b1. a1 and q1 turn on axles lying across the face
  (the crank's, the Moon pointer's), so they show edge on, as a bar. b1 and a1, which start every
  train, are on each face shown.
- **A pin in a slot** as a dashed red line from the gear the pin turns with to the slot's gear, or
  to b1's axis for a follower on the central tubes (Mercury's, Venus's, the true Sun's).
- **The output:** a back dial's scale in the plate's brown and its pointer in red; in red, the Date,
  Sun or Moon pointer, the Dragon Hand, or a planet's ring and stone.
- **The rest of the face** pale: the plate or dial, the other gears fitted with those options.
- **The table** `--train` prints, below: each part, its teeth, what drives it, what holds it, turns
  a year and days a turn (`TrainListing.rows`).

Labels on the same or nearby axes would overprint, so each tries the places round its gear in turn
(top, bottom, right, left, the diagonals) and takes the first clear of those already placed.

## Files

- `Sources/Mechanism/BackLayout.swift`: `PlanePoint`, `Provenance`, the axes, meshes, layers and plate
- `Sources/Mechanism/BackDialLayout.swift`: the spirals, the small dials, each pointer's angle on
  the plate (`BackDials.metonicPointerAngle` and the others), the Games dividers' tilt
- `Sources/Mechanism/GearSpec.swift`: `GearSpec.back`, every gear behind b1 [F2021-SI Table S8]
  and the hypothetical ones
- `Sources/Mechanism/FrontLayout.swift`: the front rings, the zodiac's place, the Date
  pointer on b1, the pillars, the Strap, the Circular Plate and the front plates;
  `MainDrive.swift`: b1's turn at the epoch and the Date pointer's direction
- `Sources/AntikytheraApp/LayoutDrawing.swift` (back) and `FrontLayoutDrawing.swift` (front): the
  SVG drawings; `TrainDrawing.swift`: one train's; `LaunchOptions.swift` (`--layout`, `--face`,
  `--train` with `--layout`)

## How it was checked

- `BackLayoutTests`: every mesh's axes stand their pitch radii plus 0.25 mm apart; the measured
  distances (b–n 65, b–g 79.5, n–o 24.4) hold; each of the nine axes found on Fragment A's CT (m,
  g, i, l, h, e, c, d, f) stands within 3.5 mm of its place there
  (`axesStandWhereFragmentAsCTHasThem`; the furthest is d, 2.9 mm); each layout mesh turns its arbor at the rate
  `BackGearing` gives, from the gear specs' teeth; no two gears that share depth overlap in plan
  unless they mesh (`gearsThatShareDepthAreApartUnlessTheyMesh`); every shaft
  (to the plate for a dial) passes clear of other gears; every gear, both slots and the small dials
  lie on the plate; the small dials sit inside their spiral's innermost turn; the slots run on
  without a step and their turns are a pitch apart; the two spirals end at one point; each dial
  turns about its arbor's axis.
- `BackPointerTests`: at the start of Metonic year 1 the Metonic, Games and Callippic pointers
  point straight down and the Saros and Exeligmos pointers are between 1° and 10° apart [J2020
  §5]; on 22 February 193 BC the Metonic pointer is early in cell 143 and the Exeligmos pointer
  0° to 30° clockwise of its blank sector's middle [C2017].
- `MetonicCalendarTests/gamesYearChangesAtTheTiltedDividers`: the Games year changes 30 to 31 days
  after a quarter turn, not at it (checked at two of the four: year 4 to 1, and 2 to 3).
- `LayoutDrawingTests`: the drawing is well-formed SVG with every axis, a divider at every cell
  boundary of both spirals, the five pointers, a line of text for every glyph line and every other
  inscription, a text for every letter of the Back Plate Inscription, and the 47 skipped-day runs. `LaunchOptionsTests` covers `--layout` and `--face`.
- `FrontLayoutTests`: the rings in the published order, each starting where the last ends, the
  outer edge 81 mm; the planets' and the true Sun's rings marked hypothetical; the zodiac and calendar in CE2019's proportions, the holes under the calendar
  ring within IAM2016's 74.0 ± 3 mm; Chelai and Skorpios at the lower left; the Date pointer at
  46.53° at the epoch and on the back gearing's mean Sun a quarter year later, in 500 BC and in
  AD 2100; b1 at 16.53° at the epoch; the long pillars 45° from the spokes, every pillar's outer face on or inside
  b1's root circle, its corners inside the tip circle, and its inner face on the rim; the short pillars in opposite pairs under the Strap, each pair's
  middle 11° off its spoke; the Circular Plate over the long pillars, everything inside the Dial Plate.
- `FrontLayoutDrawingTests`: the front drawing is well-formed SVG with every ring, the twelve
  signs and 348 degree marks, the eight pillars, the Strap, the Date pointer, a pitch circle
  for every gear in `FrontGearing.gears`, and a text for each of the Parapegma's letters and
  index letters ([parapegma.md](parapegma.md)).
- `TrainDrawingTests`:
  - `drawsEachGearOfEveryTrainAndItsTable`: every train's drawing is well-formed SVG with a circle
    or bar and a label for exactly its gears, and a table row for each part.
  - `eachTrainIsOnTheFacesItsGearsAreOn`: the back dials on the back, the front outputs on the
    front, the Moon on both, with b1 on both.
  - `everyMeshInEveryTrainTouches`: the check on paper. Wherever a train has one gear meshing
    another, the two drawn pitch circles are never nearer than their two radii and at most 0.5 mm
    further apart. This holds with both moon-phase gearings at two dates. The layouts' 0.25 mm
    allowance applies where nothing else fixes a place; measured and chosen places stand 0.2 to
    0.4 mm: Venus's 51 ~ 44 (0.205), the nodes' 64 ~ 48 (0.232), k2 ~ e6 (0.20), e5 ~ k1
    (0.40). Whether teeth engage is `BackGearMeshTests`' and `FrontGearMeshTests`'; a1 and q1
    are `CrankMeshTests`' and `PhaseDeviceTests`'.
  - `launchOptions`: `--layout --train` with the options it takes, and the refusals.
- l1 moved 2 mm in the drawing failed `everyMeshInEveryTrainTouches` for each of the five back
  dials' trains (one-off, step 18).
- Every train's drawing was written from the built program and looked at, converted to PNG: Mars,
  Mercury, the Moon and Saros at the epoch; the Sun, nodes, Jupiter, Venus and Games dial in
  100 BC. Labels overprinted on near axes (k1 and k2, Mercury's 72 and 40) until the placement
  above (one-off, step 18).
- The back drawing written after the step was byte for byte the stored one (one-off, step 18).
- The front drawing was looked at, rendered at the epoch and at the summer solstice of 205 BC
  (June 26): the pointer in Tauros at 46.53° and at 90.33°, the start of Karkinos, with b1 at
  60.33°; the long pillars at 3, 6, 9 and 12 o'clock at the epoch (one-off, step 3b).
- The drawings above were looked at against F2008's Fig. 2: the Games dial right of n and the
  Callippic left, the Exeligmos dial up and right of g, the Saros spiral starting at the top
  (one-off, step 3a).
- Carman's date read out: Metonic cell 143, 0.14 through (4.15 days into the month, its 5th day; Carman reads day 6),
  Exeligmos 0.218 of a turn, 78.6° past zero against the blank sector's middle at 60° (one-off,
  step 3a).
- The layout as it was before step 31 (e to the left of b seen from the front, c at 150°, d on
  its other side) failed `axesStandWhereFragmentAsCTHasThem` for e, c, d and f, and no other test
  of `BackLayoutTests` (one-off, step 31).
- With the axes moved, `--readout` at five dates from 500 BC to AD 2026 differed from before only
  in its `moon train` line, the angles k1, k2, e6 and b3 are drawn at, which follow the direction
  from b to e; every dial's reading was the same. The back was rendered with the plates hidden,
  with labels, pulled apart and cut away, and the Saros train alone, and looked at (one-off,
  step 31).
- `ReferenceImageTests` back-quarter-year re-approved: the gears seen through the spiral slots
  have moved (owner, 2026-12-11, step 31).
- Planted faults: c at 100° instead of 150° failed the test that kept one layer's gears apart; the Games tilt
  set to 0 failed `gamesYearChangesAtTheTiltedDividers`; the Saros start at 90° failed the
  Metonic-year-1 pointer test and `theTwoSpiralsEndAtOnePoint` (one-off, step 3a).

## Not checked

- The Saros dial's four fiducial marks in the back drawing: no test counts them; the two stored
  drawings were re-made and compared line by line with the old ones (step 37).
- The train drawings in a web browser: they were looked at through macOS's own SVG reader only.
  Beyond what the face drawings use, they use `<g transform>` groups, bold text and
  `stroke-opacity`, all plain SVG 1.1.
- The planet rings' radii against anything but the 2021 figure: they are the 2021 model's design.
- The short pillars' exact places against Fragment A's photographs.
- Axes n, o, p and the Callippic axis are in Fragment B or lost, and were not looked for on a
  scan. The others were found by eye on a slice of Fragment A's scan (step 30, good to about
  2 mm) and again by fitting each gear's teeth (2026-12-11, [research.md](../research.md#dimensions-and-rendering-references), "Depths and places on the CT"):
  the two agree to about 1 mm, but for d.

## Known limits

- The drawing shows pitch circles, not teeth, and the slot as a band with its cell dividers; the
  glyphs and the other inscriptions are SVG text in Helvetica, a curved line (the Games dial's
  festivals) written straight at its middle, so the letters the 3D model draws in the engraver's
  forms show as typed: the digit `2`, a tailed `Ϛ`, a barred `Θ` ([lettering.md](lettering.md);
  owner, 2026-12-10).
- Near the joint where the two spirals meet, the strip between their outermost slots is shared:
  each spiral's lines stop 0.15 mm short of its middle, and the last line of each spiral, at
  the joint itself, is left out (step 25a, [back-dials-3d.md](back-dials-3d.md)).
- The front face's drawing shows the ring display's rings as circles only, with the Date pointer: not their stones, the Sun's and
  Moon's pointers, synodic marks, Age of the Moon scale or the Earth's dome (step 26c,
  [front-dial.md](front-dial.md)), which turn with the rings.
- The chosen axes stand where their gears' sizes put them, up to 2.9 mm from where step 30 read
  them on the CT (d). The tooth fit of 2026-12-11 puts d at −9.5, −40.0, 2.8 mm from where it is
  drawn, and c and d 15.6 mm apart, as c2's and d1's pitch radii give (16.1); step 30's by-eye d
  had them 18.3 mm apart.
- k1 and k2 aren't in the back face's drawing: they turn with the e3/e4 table (`LunarTable`). A
  train's drawing shows them where the table has carried them.
- With the Strap 11° off the spokes and as wide as the D-plate, one short pillar of each pair
  stands about 1.3° from its spoke, on the spoke's end at the rim, where FJ2012 §2.7.3 suggests
  the pillars were kept off the dovetail joints. The published numbers allow no other place under
  the Strap's corners.
- The front drawing shows the circle of holes, not the 365 holes, and not the calendar ring's
  rotation or the Sun and Moon pointers: those are in 3D ([front-dial.md](front-dial.md)), and
  neither the planets' rings nor their stones ([planets.md](planets.md)); a train's drawing shows
  its own output's pointer, or ring and stone. The eight gears on b1's own axis are
  unlabelled, their names running across the drawing; a train's drawing names them.
- A train's drawing shows pitch circles, not teeth, and not which layer a gear turns in: gears on
  one axis lie inside one another. Each gear's layer, and the trains as a diagram, are later steps
  (the exploded view, step 19; the gear-train schematic, step 59).
- A planet's opposition stone isn't marked in a train's drawing, only its stone.

## Decisions

- Arbor positions follow from six measured axes and the meshes, with a 0.25 mm allowance on every
  mesh [F2021-SI p.25] (step 3a). Where two places fit, the side is the one Fragment A's CT shows
  [PAK2018], not one read off a photograph: step 3a read e's side from [FJ2012 Fig. 1] and had it,
  and c and d with it, on the wrong side of b until the CT was measured in step 30 (owner,
  2026-12-10; step 31). The places still come from the gears' sizes: the CT was read to about
  2 mm only. `BackLayoutTests/axesStandWhereFragmentAsCTHasThem` holds them within 3.5 mm.
- c's free direction is 193° clockwise from 12 o'clock seen from the front, measured on the CT
  (step 31; 150°, the middle of the clear directions, before).
- f1 is drawn at [F2021-SI Table S8]'s size with its two radii read the other way round: tips
  13.6 mm, roots 12.9, pitch 13.2, module 0.499. The table prints the outer radius as 12.9 and
  the inner as 13.6; its own pitch and module fit the swap. On Fragment A's CT f1's tips are
  13.5 to 13.8 mm out and e and f 62.3 mm apart; drawn, they are 62.95 (49.5 + 13.2 and the
  mesh allowance). Step 31 had drawn the 2006 table's larger size (tips 14.6 mm [F2006-SN
  Notes 3, p.14]) before the CT was read for it (owner, 2026-12-11; step 34).
- Saros starts at the top, as J2020 §2 and IAM2016's radii (left half larger) require, not at the
  bottom as F2006 had it (step 3a).
- Both spirals' outer half circles are 72.25 mm, inside IAM2016's ranges, so the slots end at one
  point [J2020 §2] (step 3a).
- The Games year changes at its dividers, 7.5° past each quarter: the dial reads year 4 for the
  first month of Metonic year 1 (step 3a). The Callippic quarters stay straight.
- The Callippic dial mirrors the Games dial across n (step 3a).
- `--layout` draws the back face; `--face front` the front (step 3b).
- Zodiac and calendar radii: CE2019's proportions scaled to IAM2016's 81 mm edge, not IAM2016's
  74.0 mm hole circle alone (owner, 2026-12-06). Price's 62.5 mm zodiac edge is not used.
- Planet ring radii measured on the 2021 display [F2021 Fig. 7], not spaced evenly (owner,
  2026-12-06).
- The zodiac's 0° straight up, measured on [F2021 Fig. 7] (step 3b).
- The Date pointer stands on b1 along Spoke A (chosen: not published); b1's angle follows from it
  so the pointer reads the mean Sun (owner, 2026-12-06).
- Short pillars under the Strap's corners (step 3b), the Strap 11° anticlockwise of Spokes B and D,
  its B end towards Spoke A, as [F2021-SI Fig. S21] draws it (step 7c; step 3b had chosen clockwise).
- The front face's layout, as drawn here, approved (owner, 2026-12-06).
- The back face's layout, as drawn here, approved (owner, 2026-12-06; again with axes e, c, d
  and f moved, owner, 2026-12-11, step 31).
- One train's drawing picks its face from the train, the Moon's both side by side, and `--face`
  is refused with `--train`; each gear is labelled with its name and teeth (the teeth once:
  "Mercury 72", whose name holds them, step 20a), and the turns go in the
  table below, as long fractions beside each circle would bury the drawing (owner, 2026-12-08,
  step 18 proposal).
- The check that a train's meshing gears touch allows 0 to 0.5 mm beyond the pitch radii, not
  exactly the 0.25 mm allowance: measured and chosen places differ (step 18).
- A train's flat drawing (`TrainDrawing`) places each gear where the layouts do; a moved axis or
  a new mesh in a train must keep `TrainDrawingTests/everyMeshInEveryTrainTouches` passing (the
  two pitch circles 0 to 0.5 mm apart beyond their radii).
