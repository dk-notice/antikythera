# Main drive wheel (b1)

## What it does

b1, the big four-spoked wheel the crank turns, drawn in bronze and turned to where the date puts
it: one turn every 365¼ days, clockwise seen from the front. The back arbors are driven from
it (`BackGearing`, [back-gearing.md](back-gearing.md)).

![b1 from the front, 92 days after the epoch](main-drive-wheel.png)

*From the front with the plates hidden (`--plates none`), 205 BC August 12, 13:21 UT, 92 days after
the epoch: b1 has turned about 90.7° since then, 107.2° from where Fragment A shows it, so the two
spokes with round holes (B and C) stand at about half past 7 and half past 10, mostly under the
solid gears on b1's front ([front-gearing.md](front-gearing.md)); the back gearing shows below
b1 ([back-gearing-3d.md](back-gearing-3d.md)). The Moon
pointer and its phase sphere, the Dragon Hand, and b0 and q1, on the central arbor and tubes, stay with the plates hidden.*

## How to use it

```
.build/release/Antikythera --readout --date -204-08-11T20:51     # "b1 angle: 106.5300° ..."
.build/release/Antikythera --render b1.png --date -204-08-12T13:21 --plates none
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
  axis [F2021-SI Fig. S12], 6.6 and 4.3 mm across [FJ2012 §2.6]. The nodes' arbor fills Spoke B's
  and Venus's long arbor Spoke C's, each through to b1's back face
  ([front-gearing.md](front-gearing.md)). Those holes make the wheel's turn visible: without them, a quarter
  turn of four equal spokes would look like none. The outline (teeth outside, the openings between
  spokes and the holes inside) is filled with triangles and pushed out to a solid (`Extrusion`).
- **Rim and spokes, measured:** the spokes are 15.0 mm wide and the rim starts 56.0 mm from the
  axis, from FJ2012's measure of Spoke C's raised flat: "the full width of the spoke", 17.8 mm
  from 38.2 mm out "to the circumference ring" [FJ2012 §2.6]. The flat itself is drawn to the
  2021 measure (below).
- **The spokes' flats** (step 16b), `GearSpec.b1.flats` [F2021-SI Fig. S12a, c]: Spoke A's
  depressed flat, 10.5 mm across, 10.3 mm along and 1.1 mm deep, centered 31.6 mm out, is cut into
  b1's front face as a pocket (`Extrusion`'s pockets: the top face has it as a hole, a wall runs
  down to its floor, so the solid stays closed). Mercury's fixed arbor stands in it. Spoke C's
  raised flat, 14.2 × 12.0 mm and 1.1 mm high, centered 46.2 mm out, is a separate part on b1's
  front, carrying Venus's bracket ([front-gearing.md](front-gearing.md)).
- **Spoke C's ring** (step 36): the hole sits in "an outside ring of 18.1 mm diameter ... not
  visible from the front surface of the spoke, though it goes right through the rest of the
  spoke from 0.6 mm below the surface to the back" [FJ2012 §2.6] (`GearSpec.spokeCRing`). It is
  wider than the 15.0 mm spoke, so its two sides stand out 1.55 mm past the spoke's, from b1's
  back to 0.6 mm below its front; only those are drawn (`GearShape.ringEars`), as the rest lies
  inside the spoke.
- **The central disk** that joins the spokes, with a rivet on each spoke, 1.2 mm proud of b1's
  front all told [F2021-SI §6.2.2]: a disk 12.0 mm in radius and 0.8 mm thick, rivet heads 0.9 mm in radius
  10.5 mm out standing 0.4 mm above it (all chosen, `FrontGearLayout`), drawn by
  `FrontGearTrains`. b1's own hub stays under it.
- **The hub** (`SpokeLayout.b1`): radius 9.0 mm, chosen, not published. A hole through it, 2.84 mm
  in radius, is as wide as the fixed tube's outside, which b1 turns on
  (`FrontGearLayout.centralBore`); the hub's section round it is what holds b1.
- **Where the numbers live:** published ones (teeth, radii, thickness, spoke directions and
  width, the rim, the bearings' places and widths, the spokes' flats) in Mechanism's `GearSpec.b1`;
  Geometry's `SpokeLayout.b1` takes the rim and spokes from it and adds only the chosen hub radius.

## Files

- `Sources/Mechanism/MainDrive.swift`, `GearSpec.swift`
- `Sources/Geometry/GearShape.swift` (with `SpokeLayout`), and from Lepine `Outline.swift`,
  `Triangulation.swift`, `Extrusion.swift`, `Mesh.swift`
- `Sources/AntikytheraApp/MechanismScene.swift`: places b1 at its angle
- `Sources/Mechanism/FrontGearLayout.swift` (the central disk's and rivets' sizes) and
  `Sources/AntikytheraApp/FrontGearTrains.swift` (draws them and Spoke C's flat)

## How it was checked

- `MainDriveTests`: four turns in four Julian years exactly; a quarter turn in a quarter year;
  negative turns before the epoch with the angle still in 0 to 360°; 2,600 years from the epoch,
  one second after a whole number of turns, b1 stands exactly where it stood one second after
  the epoch.
- `FrontLayoutTests`: b1 at 16.53° at the epoch, and the Date pointer on the mean Sun at every
  date tested.
- `GearShapeTests`: a closed solid whose volume is its area times its thickness less Spoke A's
  recess; 223 tips and roots on the published circles; spokes at 1, 4, 7 and 10 o'clock; every
  feature of [F2021-SI Fig. S12] on metal and the two holes open; Spoke A's recess a forward-facing
  floor of 10.5 × 10.3 mm, 1.1 mm down, centered 31.6 mm out at 1 o'clock
  (`spokeAsFlatIsSunkIntoB1sFront`). With the recess left out of the mesh, both tests failed
  (one-off, step 16b).
- `GearShapeTests/spokeCsRingStandsOutPastTheSpokesSides`: what is drawn of the ring lies
  outside the spoke's sides and inside the ring's circle, on both sides. Looked at from low in
  front with the hypothetical parts hidden: the ring's side beside Spoke C's hole, a step below
  the spoke's face (one-off, step 36).
- `FrontGearLayoutTests/nothingCollides`: the central disk and its rivets clear of the spokes'
  arbors and Spoke D's block, and below the first layer of gears.
- The central disk and its four rivets looked at in the window, under the Strap, with the
  hypothetical parts hidden (one-off, step 16b).
- b1's rim measured roughly on Fragment A's photograph [F2021-SI Fig. S9], scaled by the 65.0 mm
  tip: its inside at about 54 to 56.5 mm in three directions, against FJ2012's 56.0 (one-off, step 3b).
- `ReferenceImageTests`: front and back on 205 BC August 12, 13:21 UT, 92 days after the epoch.
- A 1° error planted in b1's angle made both reference images fail, with about 1.9% of pixels
  changed against 0.2% allowed (one-off, step 1).
- On Fragment A's CT, b1's 223 tooth tips fit a circle of 65.0 mm at the scan's scale; its
  spokes stand at about 37°, 127°, 216° and 306° (±2°), 6° to 7° clockwise of the hours, at right
  angles; Spoke B's hole is 27.1 mm out and Spoke C's 26.3; the rim's inner edge is 55 to 56 mm
  out (one-off, research session of 2026-12-11:
  [research.md](../research.md#dimensions-and-rendering-references), "Depths and places on the CT").
- Rendered and looked at by eye at the epoch and a quarter year later, front and back: the
  holed spokes move clockwise from the front, anticlockwise from the back (one-off, step 1).

## Not checked

- The hub's size against Fragment A.
- `GearShapeTests` still checks Spoke C's raised flat at 14.2 mm wide [F2021-SI Fig. S12], where
  FJ2012 §2.6 gives it the spoke's full 15.0 mm; the two sources differ by 0.8 mm.

## Known limits

- Spoke A's small circular countersink 41.4 mm out, whose purpose F2021-SI §6.2.8 calls unclear,
  isn't drawn (owner, 2026-12-08). Spoke C's flat has no rivet of its own drawn; the bracket's
  post stands on it.
- Spoke B's bearing has an outer diameter of 9.7 mm [FJ2012 §2.6]: a ring inside its spoke,
  flush with it, not drawn. Of Spoke C's ring only the sides past the spoke are drawn, with no
  seam across the spoke. The 1.1 mm hole drilled out from Spoke C's ring isn't drawn.
- The central disk's and rivets' sizes are chosen, not measured; the rivets show only as heads on
  the disk, not through the spokes.
- The spoke openings have sharp corners.

## Decisions

- Unturned b1 has its spokes at 1, 4, 7 and 10 o'clock, as in Fragment A (step 1); at the epoch
  it has turned 16.53° from there, so the Date pointer along Spoke A reads the mean Sun (step 3b,
  owner, 2026-12-06).
- The rim begins 56.0 mm from the axis and the spokes are 15.0 mm wide, measured [FJ2012 §2.6],
  replacing step 1's chosen 57.0 mm rim (step 3b).
- The round holes in Spokes B and C are drawn from step 1, so a turn of b1 can be seen (step 1);
  at their measured widths, 6.6 and 4.3 mm, since step 32 (they were 2.0 mm, chosen).
- Spoke C's ring is drawn where it shows, past the spoke's sides, and Spoke B's, which lies
  within its spoke, is left out (owner, 2026-12-11, step 36).
- Spoke A's depressed flat is cut into b1, as measured, rather than left as a known limit like
  the countersink: it is measured and Mercury's arbor stands in it (owner, 2026-12-08).
- The spokes' flats use the 2021 measures [F2021-SI Fig. S12]; the rim keeps FJ2012's 56.0 mm,
  which the 2021 papers don't give (step 16b).
- b1's tooth circles are its own published radii [F2021-SI Table S8], not worked out from the
  papers' average module of 0.5, which would make it too small (step 1).
- Front rings, the zodiac's place, the Date pointer on b1, pillars and plates are in
  `FrontLayout`; b1's angle comes from `MainDrive.turnsAtEpoch`, so the Date pointer stays on the
  mean Sun (`FrontLayoutTests`).
