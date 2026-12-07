# Main drive wheel (b1)

## What it does

b1, the big four-spoked wheel the crank turns, drawn in bronze and turned to where the date puts
it: one turn every 365¼ days, clockwise seen from the front. The back arbors are driven from
it (`BackGearing`, [back-gearing.md](back-gearing.md)).

![b1 from the front, 92 days after the epoch](../../Tests/AppTests/References/front-quarter-year.png)

*From the front, 205 BC August 12, 13:21 UT, 92 days after the epoch (b1 turned about 90.7°): the two
spokes with round holes have moved from 4 and 7 o'clock to 7 and 10 o'clock.*

## How to use it

```
.build/release/Antikythera --readout --date -204-08-11T20:51     # "b1 angle: 90.0000° ..."
.build/release/Antikythera --render b1.png --date -204-08-12T13:21 --view back
```

## How it works

- **Angle:** `MainDrive.turns(at:)` is the moment minus the epoch, over 1461/4 days, as an exact
  fraction [F2021-SI p.53]; `angle(at:)` takes off the whole turns exactly, then turns what is
  left into radians, clockwise seen from the front [F2021-SI §4.1.2]. At the epoch the angle is
  0, which draws b1 with its spokes as Fragment A shows them. That starting angle is a placeholder:
  b1's reading is the mean Sun's longitude, 46.53° at the epoch
  ([back-gearing.md](back-gearing.md)), and step 3b places the zodiac it is read against.
- **Shape:** `GearShape` draws 223 even triangular teeth from the root circle (63.8 mm) to the
  tip circle (65.0 mm), 2.7 mm thick [F2021-SI Table S8]. The four spokes A to D stand at 1, 4, 7
  and 10 o'clock [F2021-SI §5.1], and Spokes B and C have round holes 27.0 and 25.6 mm from the
  axis [F2021-SI Fig. S12]. Those holes make the wheel's turn visible: without them, a quarter
  turn of four equal spokes would look like none. The outline (teeth outside, the openings between
  spokes and the holes inside) is filled with triangles and pushed out to a solid (`Extrusion`).
- **Numbers chosen, not published** (`SpokeLayout.b1`): rim inside radius 57.0 mm, spokes
  15.0 mm wide, hub radius 9.0 mm, holes 2.0 mm across. The spokes are wider than Spoke C's 14.2 mm
  raised flat, the widest feature measured on them, and the rim starts beyond its outer end.
- **Where the numbers live:** published ones (teeth, radii, thickness, spoke directions,
  bearings) in Mechanism's `GearSpec.b1`; chosen proportions in Geometry's `SpokeLayout.b1`.

## Files

- `Sources/Mechanism/MainDrive.swift`, `GearSpec.swift`
- `Sources/Geometry/GearShape.swift` (with `SpokeLayout`), and from Lepine `Outline.swift`,
  `Triangulation.swift`, `Extrusion.swift`, `Mesh.swift`
- `Sources/AntikytheraApp/MechanismScene.swift`: places b1 at its angle

## How it was checked

- `MainDriveTests`: four turns in four Julian years exactly; a quarter turn in a quarter year;
  negative turns before the epoch with the angle still in 0 to 360°; one second's turn measured
  exactly 2,600 years from the epoch.
- `GearShapeTests`: a closed solid whose volume is its area times its thickness; 223 tips and
  roots on the published circles; spokes at 1, 4, 7 and 10 o'clock; every feature of
  [F2021-SI Fig. S12] on metal and the two holes open.
- `ReferenceImageTests`: front and back on 205 BC August 12, 13:21 UT, 92 days after the epoch.
- A 1° error planted in b1's angle made both reference images fail, with about 1.9% of pixels
  changed against 0.2% allowed (one-off, step 1).
- Rendered and looked at by eye at the epoch and a quarter year later, front and back: the
  holed spokes move clockwise from the front, anticlockwise from the back (one-off, step 1).

## Not checked

- Whether the chosen rim, spoke and hub sizes look like Fragment A: step 3b measures them.

## Known limits

- The features on the spokes other than the two holes (Spoke A's depressed flat, Spoke C's
  raised flat, Spoke D's block, the rivets) aren't drawn; they carry the front gearing (step 7).
- One thickness throughout: the hub's 1.2 mm central disk [F2021-SI p.46] isn't modeled.
- The spoke openings have sharp corners.

## Decisions

- Unturned b1 has its spokes at 1, 4, 7 and 10 o'clock, as in Fragment A, until step 3b sets its
  angle against the zodiac (step 1; moved from step 2 to step 3, owner, 2026-12-06).
- The round holes in Spokes B and C are drawn from step 1, so a turn of b1 can be seen (step 1).
- b1's tooth circles are its own published radii [F2021-SI Table S8], not worked out from the
  papers' average module of 0.5, which would make it too small (step 1).
