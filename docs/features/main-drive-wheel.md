# Main drive wheel (b1)

## What it does

b1, the big four-spoked wheel the crank turns, drawn in bronze and turned to where the date puts
it: one turn every 365¼ days, clockwise seen from the front. The back arbors are driven from
it (`BackGearing`, [back-gearing.md](back-gearing.md)).

![b1 from the front, 92 days after the epoch](main-drive-wheel.png)

*From the front with the plates hidden (`--plates none`), 205 BC August 12, 13:21 UT, 92 days after
the epoch: b1 has turned about 90.7° since then, 107.2° from where Fragment A shows it, so the two
spokes with round holes (B and C) stand at about half past 7 and half past 10. The back gearing
shows through the openings between the spokes ([back-gearing-3d.md](back-gearing-3d.md)); the Moon
pointer and its phase sphere, on the central arbor, stay with the plates hidden.*

## How to use it

```
.build/release/Antikythera --readout --date -204-08-11T20:51     # "b1 angle: 106.5300° ..."
.build/release/Antikythera --render b1.png --date -204-08-12T13:21 --view back --plates none
```

## How it works

- **Angle:** `MainDrive.turns(at:)` is the moment minus the epoch, over 1461/4 days, as an exact
  fraction [F2021-SI p.53]; `angle(at:)` takes off the whole turns exactly, then turns what is
  left into radians, clockwise seen from the front [F2021-SI §4.1.2]. The angle is measured from
  where Fragment A shows the spokes, and at the epoch b1 has already turned 16.53°
  (`MainDrive.turnsAtEpoch`): the Date pointer, fixed on b1 along Spoke A, then points at the
  mean Sun, 46.53° on the zodiac ([layout.md](layout.md), the front face).
- **Shape:** `GearShape` draws 223 even triangular teeth from the root circle (63.8 mm) to the
  tip circle (65.0 mm), 2.7 mm thick [F2021-SI Table S8]. The four spokes A to D stand at 1, 4, 7
  and 10 o'clock [F2021-SI §5.1], and Spokes B and C have round holes 27.0 and 25.6 mm from the
  axis [F2021-SI Fig. S12]. Those holes make the wheel's turn visible: without them, a quarter
  turn of four equal spokes would look like none. The outline (teeth outside, the openings between
  spokes and the holes inside) is filled with triangles and pushed out to a solid (`Extrusion`).
- **Rim and spokes, measured:** the spokes are 15.0 mm wide and the rim starts 56.0 mm from the
  axis: Spoke C's raised flat is "the full width of the spoke" and runs 17.8 mm from 38.2 mm
  out "to the circumference ring" [FJ2012 §2.6].
- **Numbers chosen, not published** (`SpokeLayout.b1`): hub radius 9.0 mm, holes 2.0 mm across.
- **Where the numbers live:** published ones (teeth, radii, thickness, spoke directions and
  width, the rim, bearings) in Mechanism's `GearSpec.b1`; chosen proportions in Geometry's
  `SpokeLayout.b1`, which takes the rim and spokes from `GearSpec.b1`.

## Files

- `Sources/Mechanism/MainDrive.swift`, `GearSpec.swift`
- `Sources/Geometry/GearShape.swift` (with `SpokeLayout`), and from Lepine `Outline.swift`,
  `Triangulation.swift`, `Extrusion.swift`, `Mesh.swift`
- `Sources/AntikytheraApp/MechanismScene.swift`: places b1 at its angle

## How it was checked

- `MainDriveTests`: four turns in four Julian years exactly; a quarter turn in a quarter year;
  negative turns before the epoch with the angle still in 0 to 360°; 2,600 years from the epoch,
  one second after a whole number of turns, b1 stands exactly where it stood one second after
  the epoch.
- `FrontLayoutTests`: b1 at 16.53° at the epoch, and the Date pointer on the mean Sun at every
  date tested.
- `GearShapeTests`: a closed solid whose volume is its area times its thickness; 223 tips and
  roots on the published circles; spokes at 1, 4, 7 and 10 o'clock; every feature of
  [F2021-SI Fig. S12] on metal and the two holes open.
- b1's rim measured roughly on Fragment A's photograph [F2021-SI Fig. S9], scaled by the 65.0 mm
  tip: its inside at about 54 to 56.5 mm in three directions, against FJ2012's 56.0 (one-off, step 3b).
- `ReferenceImageTests`: front and back on 205 BC August 12, 13:21 UT, 92 days after the epoch.
- A 1° error planted in b1's angle made both reference images fail, with about 1.9% of pixels
  changed against 0.2% allowed (one-off, step 1).
- Rendered and looked at by eye at the epoch and a quarter year later, front and back: the
  holed spokes move clockwise from the front, anticlockwise from the back (one-off, step 1).

## Not checked

- The hub's size against Fragment A.
- `GearShapeTests` still checks Spoke C's raised flat at 14.2 mm wide [F2021-SI Fig. S12], where
  FJ2012 §2.6 gives it the spoke's full 15.0 mm; the two sources differ by 0.8 mm.

## Known limits

- The features on the spokes other than the two holes (Spoke A's depressed flat, Spoke C's
  raised flat, Spoke D's block, the rivets) aren't drawn; they carry the front gearing (step 7c).
- One thickness throughout: the hub's 1.2 mm central disk [F2021-SI p.46] isn't modeled.
- The spoke openings have sharp corners.

## Decisions

- Unturned b1 has its spokes at 1, 4, 7 and 10 o'clock, as in Fragment A (step 1); at the epoch
  it has turned 16.53° from there, so the Date pointer along Spoke A reads the mean Sun (step 3b,
  owner, 2026-12-06).
- The rim begins 56.0 mm from the axis and the spokes are 15.0 mm wide, measured [FJ2012 §2.6],
  replacing step 1's chosen 57.0 mm rim (step 3b).
- The round holes in Spokes B and C are drawn from step 1, so a turn of b1 can be seen (step 1).
- b1's tooth circles are its own published radii [F2021-SI Table S8], not worked out from the
  papers' average module of 0.5, which would make it too small (step 1).
