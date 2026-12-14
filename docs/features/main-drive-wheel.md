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
pointer, the Moon phase cylinder with its rod and sphere, and the Dragon Hand, on the central
arbor and tubes, stay with the plates hidden.
(`--render main-drive-wheel.png --date -204-08-12T13:21 --view front --plates none --size 1200x750 --credit off`.)*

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
- **Rim and spokes, measured:** Spokes A and C are 15.0 mm wide [FJ2012 §2.6], B and D (at 4
  and 10 o'clock) 17.3 mm [P1974 p.28], each spoke its own width (`GearSpec.b1.spokeWidths`).
  The rim starts 56.0 mm from the axis, from FJ2012's measure of Spoke C's raised flat: "the
  full width of the spoke", 17.8 mm from 38.2 mm out "to the circumference ring" [FJ2012 §2.6].
  The flat itself is drawn to the 2021 measure (below). The spokes' sides meet 11.45 mm
  out (a 15.0 mm spoke beside a 17.3 mm one at each corner), outside the 9.0 mm hub (chosen), so each opening ends in that corner; until
  step 52 the openings' outlines crossed themselves there (`GearShapeTests`).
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
  front all told [F2021-SI §6.2.2]: a disk 15.5 mm in radius and 1.1 mm thick (both measured on
  Fragment A's CT, ±1.0 and ±0.3), with one rivet head 4.8 mm across on each spoke, 10.9 mm from
  the axis, standing 0.1 mm above it (`FrontGearLayout`), drawn by `FrontGearTrains`. The disk's hole is b1's own, 9.3 mm across
  (CT). Price has the disk 18.2 mm in radius with "one large rivet each" [P1974 p.28]. b1's own hub
  stays under it.
- **The hub** (`SpokeLayout.b1`): radius 9.0 mm, chosen, not published. A hole through it, 9.3 mm
  across (CT; `FrontGearLayout.b1BoreRadius`), a little wider than the fixed tube's 8.7 mm outside, which b1
  turns on; the hub's section round it is what holds b1.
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

- Tests: `MainDriveTests` (b1's turns from the date, exact over 2,600 years),
  `FrontLayoutTests` (b1 at 16.53° at the epoch, the Date pointer on the mean Sun),
  `GearShapeTests` (a closed solid, teeth on the published circles, the spokes and every feature
  of Fig. S12; `spokeAsFlatIsSunkIntoB1sFront`, `spokeCsRingStandsOutPastTheSpokesSides`),
  `FrontGearLayoutTests/nothingCollides` (the central disk and rivets clear of the spokes' arbors
  and Spoke D's block), `theHubsRivetsAreInTheHubClearOfTheHole` (each rivet inside the disk and clear
  of b1's hole), `ReferenceImageTests` (front and back, 92 days after the epoch, in
  `Tests/AppTests/References/`).

## Known limits

- Spoke A's small circular countersink 41.4 mm out, whose purpose F2021-SI §6.2.8 calls unclear,
  isn't drawn (owner, 2026-12-08). Spoke C's flat has no rivet of its own drawn; the bracket's
  post stands on it.
- Spoke B's bearing has an outer diameter of 9.7 mm [FJ2012 §2.6]: a ring inside its spoke,
  flush with it, not drawn. Of Spoke C's ring only the sides past the spoke are drawn, with no
  seam across the spoke. The 1.1 mm hole drilled out from Spoke C's ring isn't drawn.
- The rivets show only as heads on the disk, not through the spokes.
- The spoke openings have sharp corners.
- Not verified: the hub's (9.0 mm radius) size against Fragment A.
- Spoke C's raised flat is drawn and tested 14.2 mm wide [F2021-SI Fig. S12], where FJ2012 §2.6
  gives it the spoke's full 15.0 mm; the two sources differ by 0.8 mm.

## Decisions

- Unturned b1 has its spokes at 1, 4, 7 and 10 o'clock, as in Fragment A (step 1); at the epoch
  it has turned 16.53° from there, so the Date pointer along Spoke A reads the mean Sun (step 3b,
  owner, 2026-12-06).
- The rim begins 56.0 mm from the axis and Spokes A and C are 15.0 mm wide, measured [FJ2012
  §2.6], replacing step 1's chosen 57.0 mm rim (step 3b). Checked on Fragment A's CT in step 51
  (docs/research.md, "The CT checks"): A reads 15.2 and 14.6 (± 0.4) at 35 and 45 mm out and C
  14.7 ± 0.6, which agree (`FragmentACTReadingsTests`); A's 15.9 ± 0.4 at 25 mm doesn't, and
  FJ2012 is kept (recommended, owner OK'd, 2026-12-12). D reads 15.8 to 16.8 and B can't be
  read, so B and D are drawn at Price's 17.3 since step 52 [P1974 p.28]; Price's 15.6 for A and
  C is outranked by FJ2012. The CT puts the rim's inner edge at 50.7 ± 0.5 mm, a rim about
  13 mm wide; FJ2012's 56.0 (a 7.8 mm rim) is kept, since a paper outranks this project's
  reading (recommended, owner OK'd, 2026-12-12). The short pillar nearer b at Spoke B stands
  56.0 mm out on the CT, which needs metal inside 56.0: one more sign for the CT's rim, not
  taken at the design lock (owner, 2026-12-12).
- The round holes in Spokes B and C are drawn from step 1, so a turn of b1 can be seen (step 1);
  at their measured widths, 6.6 and 4.3 mm, since step 32 (they were 2.0 mm, chosen).
- Spoke C's ring is drawn where it shows, past the spoke's sides, and Spoke B's, which lies
  within its spoke, is left out (owner, 2026-12-11, step 36).
- Spoke A's depressed flat is cut into b1, as measured, rather than left as a known limit like
  the countersink: it is measured and Mercury's arbor stands in it (owner, 2026-12-08).
- The spokes' flats use the 2021 measures [F2021-SI Fig. S12]; the rim keeps FJ2012's 56.0 mm,
  which the 2021 papers don't give (step 16b).
- The central disk and its rivets at the sizes Fragment A's CT gives, not Price's 18.2 mm and "one large
  rivet" (owner, 2026-12-12; step 46); its thickness the CT's 1.1 mm since step 50 (0.8, chosen,
  before), so the rivet heads take only the last 0.1 mm of F2021's 1.2
  (`PublishedSizesTests/b1sCentralDiskIsTheCTs`).
- b1's tooth circles are its own published radii [F2021-SI Table S8], not worked out from the
  papers' average module of 0.5, which would make it too small (step 1).
- Front rings, the zodiac's place, the Date pointer on b1, pillars and plates are in
  `FrontLayout`; b1's angle comes from `MainDrive.turnsAtEpoch`, so the Date pointer stays on the
  mean Sun (`FrontLayoutTests`).
