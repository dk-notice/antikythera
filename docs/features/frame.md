# The frame

## What it does

Draws the Main Plate, the bronze plate the gearing is planted on, and what holds b1 against
it: four brackets whose lips hold down b1's teeth, and five bronze strips under b1's rim that b1
slides on. Behind the plate, a horseshoe-shaped spacer keeps d2 off it. Every arbor behind b1
now runs into a bearing, and the fixed tube that carries the front's fixed gears stands on the
Main Plate. The plate, the brackets and the spacers survive in Fragment A [F2021-SI §5.5.2,
Fig. S16; FJ2012 §2.4.1; W2006 p.324–325]; the arbors are reconstructed (p's and the Callippic
dial's hypothetical), and the fixed tube survives [FJ2012 §3.5; F2021-SI §6.2.6] (step 45). Each position was measured on Fragment A's CT; the sizes are chosen where
the CT doesn't give them, as described below.

![The back gearing in front of the Main Plate](frame.png)

*From the back, 205 BC August 12, 13:21 UT, with only the Main Plate shown (`--plates main`).
The back gears turn in front of the darker plate. The pale gears at the top are hypothetical.*

## How to use it

```
.build/release/Antikythera --render frame.png --date -204-08-12T13:21 --view back --plates main   # the picture above
.build/release/Antikythera --render side.png --view side --plates main,back --explode 1          # b1, the plate and the back gearing apart
scripts/control.sh plates back,front,circular,display,case                                       # a running window: hide the Main Plate
```

In the window: View → Plates → Main Plate. It is shown by default. Hiding it also hides the
brackets and spacers, so from the back you can see b1 and the gears in front of the plate. The
arbors stay.

## How it works

- **Where the plate stands** (`BackLayout.mainPlateFront`): between m1 and m2. b1 and seven
  gears (b2, c1, l1; c2, d1, l2, m1) turn in front of it, and every other back gear turns behind
  it. The 2008 gearing diagram draws the plate there [F2008-SI Fig. 14], and the CT section of
  Fragment A shows b2 in front of it and e3's gears behind [F2021-SI Fig. S16f]. Its front face
  is 5.4 mm behind b1's middle, as measured on Fragment A's CT [PAK2018] (about 4.0 mm behind
  b1's back face), and its back face 7.4 mm (step 33;
  [back-gearing-3d.md](back-gearing-3d.md), "Depth").
- **Its size** (`Frame.mainPlate`): 158 mm wide, from its one surviving side edge and the midline
  through the dials' arbors [W2006 p.325]. Height chosen: as tall as the back plate, so it carries
  every back arbor. Thickness chosen: 2.0 mm, as the back plate; 2.0 to 2.1 mm on the CT.
- **Bearings** (`BackLayout.shaft`): every arbor runs into the Main Plate. Arbors b, d and m pass
  through it, and l and c end at its back face (as [F2008-SI Fig. 14] draws them). These five
  have holes drilled through the plate (`Frame.mainPlateHoles`, which returns axes), each as
  wide as its own shaft (`BackLayout.shaftRadius(of:)`): the hole at b is 2.1 mm in radius,
  for the central arbor, one shaft 4.2 mm across from b3 to the Moon phase cylinder
  [FJ2012 §3.8; W2006 p.328: about 4.0 mm across in Fragment A]. The back shafts of the other
  axes are `BackLayout.backShaftAxes`; b has no back shaft of its own. An arbor whose gears are all
  behind the plate ends halfway into it, in a bearing that isn't drilled through. f's arbor is
  the exception (`BackLayout.heldByBackPlate`): it runs back into the back plate instead, where
  the 2008 diagram draws a bearing for each arbor on the Saros side.
  The back plate has holes for the five arbors that carry a dial's pointer out through it.
- **The fixed tube** (`FrontGearLayout.tubeStart(.fixed)`) now starts at the Main Plate's front
  face and runs through b2 and b1: "fixed to the Main Plate" [F2021-SI p.49]. It is hollow, and
  the central arbor passes through it from the plate's hole.
- **b1's brackets** (`Frame.brackets`): four of them, at 303.5°, 66.5°, 116° and 234° clockwise
  from 12 o'clock seen from the front, measured on Fragment A's CT to ± 1.5°
  ([research.md](../research.md#dimensions-and-rendering-references), "Depths and places on the
  CT"; step 33). There is no spacer at the top, where m1 turns, and no bracket on the right,
  where a1 meets b1. Each bracket is a foot riveted to the plate 0.4 mm outside b1's tips, 6 mm
  wide and 6 mm deep, standing up past b1 (sizes chosen). A 1.0 mm lip on top reaches in over
  b1's teeth to 0.4 mm outside its root circle. The lip clears the long pillars, whose outer
  faces are flush with that circle, and a1's tips. Rivets aren't drawn.
- **b1's spacers** (`Frame.spacers`): five arcs in one ring, end to end, under the inner edge
  of b1's 7.8 mm rim and reaching inside it, as on the CT (51 to 58 mm from b there), from the
  Main Plate's front face to b1's back face (4.05 mm; 2.8 to 4 on the CT). The three riveted
  ones are 4.5 mm across (52.5–57.0 mm out; 4 to 5 on the CT), the two thinner, probably
  soldered ones 2.5 mm (54.0–56.5 mm; 2 to 3 on the CT). Seen from the front, clockwise from
  12: upper right 50°–79.5°, right 79.5°–135°, lower 136°–235°, left 255°–295°, upper left
  295°–329°. The CT's readings overlap on the right (50°–82° and 77°–135°) and on the left
  (255°–310° and 280°–332°); since the strips lie in one ring, each pair is drawn meeting at
  the middle of its overlap. The upper-left strip stops at 329°, 3° short of its reading, to
  clear m1.
- **d2's spacer** (`Frame.dSpacerRadii`, `dSpacerArc`): a ring 24.6–27.6 mm out from d, under
  d2's rim, from the Main Plate's back face to d2's front face (1.42 mm). It is open 100° towards e, where
  e1 turns beside it [F2021-SI Fig. S16c]. Its radii, the opening's width and its side are chosen.
- **What holds the plates**: the Main Plate, the back plate, the Dial Plate and the Parapegma
  Plates were held by the wooden case [IAM2016 §1.1; FJ2012 §1.4.1; W2006 p.325], drawn since
  step 23a: the Main Plate on battens fixed to the case's sides ([case.md](case.md)).
- **Drawing** (`MechanismScene`, `FrameShape`): the Main Plate is drawn in dark bronze so the
  bronze gears in front of it can be read from the back. The brackets and spacers are plain bronze.
  All are shown or hidden with the `main` plate setting (`Plate.main`).
- **Depth overall**: b1's back face is 15.55 mm from the back plate's front face.
  From the front plates' face to the back plate's back is 55.25 mm; the case, with room behind
  for the Back Cover, is 66.35 mm deep, and about 104.7 mm with the Front Cover's moulding, against
  the "something more than 80 mm from front to back" [IAM2016 §1.1].

## Files

- `Sources/Mechanism/Frame.swift` (the plate's outline and holes, brackets, spacers);
  `BackLayout.swift` (the plate's depth, `shaft`, `heldByBackPlate`); `FrontGearLayout.swift`
  (the fixed tube's start); `Connections.swift`, `Evidence.swift` (`mainPlate`, `frameFitting`)
- `Sources/Geometry/FrameShape.swift`; `BackPlateShape.swift` (the arbor holes)
- `Sources/AntikytheraApp/MechanismScene.swift`, `Plate.swift` (`main`), `SavedSettings.swift`,
  `ExplodedView.swift` (spacers join layers)

## How it was checked

- `FrameTests/mainPlateStandsBetweenM1AndM2`: b1, b2, c1, c2, d1, l1, l2 and m1 stand in front
  of the plate and every other back gear behind it, none cutting into it, and the back plate
  behind the Main Plate.
- `FrameTests/everyArborIsHeldByTheMainPlate`: every arbor but f's runs at least 0.5 mm into
  the plate, none ends on its front face, and each stands on the plate. Holes are drilled for b,
  c, d, l and m. f's arbor runs to the back plate's middle. The fixed tube starts at the plate's
  front face.
- `FrameTests/arborsPassClearOfOtherGears`: each arbor along its whole drawn length clears every
  gear on another axis in the depths it runs through. This test found f's arbor running through
  d2 before f was moved to the back plate.
- `FrameTests/everyGearLiesOnTheMainPlate`, `bracketsHoldDownB1sTeeth`,
  `bracketsClearThePillarsAndTheCrank` (every pillar's footprint inside the lips; no bracket
  within a1's width beside 3 o'clock).
- `FrameTests/spacersFormOneRingUnderB1sInnerRim`: each spacer 51 to 58 mm from b, across the
  rim's inner edge, the riveted ones 4 to 5 mm across and the others 2 to 3, end to end without
  overlapping, each inside its reading on the CT and within 15° of its ends, as tall as the gap
  from the Main Plate to b1's back; each bracket within 1.5° of a direction found on the CT.
- `FrameTests/spacersAndBracketsClearTheGearsInFrontOfThePlate`: points every half degree along
  each spacer and every 0.25 mm round each bracket stay more than 0.3 mm from every tip circle and
  shaft in that depth (m1, l2, c1, d1, b2 among them). `dSpacerClearsWhatTurnsBesideIt`: the same
  for d2's spacer, with e1 beside it.
- `BackPlateShapeTests/plateIsTheRectangleLessTheSlot`: the back plate's area, less its spiral slot and its five holes.
- `SavedSettingsTests/aPlateListKeptBeforeTheMainPlateShowsIt`; `LaunchOptionsTests`,
  `ControlChannelTests/platesCommandShowsAndHidesThePlates` with `main`;
  `ConnectionAuditTests`, `OneTrainTests/nothingInATrainFloats` with the Main Plate as a holder.
- `ExplodedViewTests` and `CutawayTests` pass with the new parts. With the spacers counted as
  layer parts, the exploded view merged layers 1 and 2 into one. The review caught it, and the
  spacers now join layers (one-off, step 22).
- `ReferenceImageTests` back-quarter-year re-approved, the back plate 2.4 mm further away (owner,
  2026-12-08), and again in step 33, the back plate 6 mm nearer (owner, 2026-12-11).
- The spacers and brackets tried at the CT's places before they were built: the brackets passed
  every test; the upper left spacer's end at 332° came within 0.3 mm of m1's teeth, and at 329°
  it clears them (one-off, step 33).
- Rendered from the back, front and side (cutaway and exploded), and the window driven over the
  control channel (`plates main`, `plates none`, `defaults`, captures): the plate behind the back
  gearing, the brackets at b1's rim, and the spacers stretching between b1 and the plate when
  exploded (one-off, step 22).

## Not checked

- The brackets' sizes against the CT: only their directions were measured on it (one foot shows
  there, about 12 × 6 mm with two rivets; drawn 6 × 6).
- How the plate looks and feels in the window by hand.

## Known limits

- Where two spacers' readings on the CT overlap (5° on the right, 30° on the left), where they
  meet is chosen: the middle of the overlap. The lower spacer's ends are the least sure on the CT.
- The brackets' sizes, the spacers' widths within their measured ranges and the plate's
  thickness are chosen. No rivets are drawn.
- Bearings that aren't drilled through are not drawn as holes: the arbor just ends inside the plate.
- Gears on the central axis have a hole for the tube or arbor they sit on (b1, b2 and the fixed
  gears 51 and 49 as wide as the fixed tube's outside, the nodes' 48 as wide as its tube's bore;
  b3 is fixed on the arbor and has none). Gears on other arbors have no hole: gear and arbor
  overlap there, but for r1 and Venus's disk, which have Fragment D's square hole
  ([front-gearing.md](front-gearing.md)).
- The Main Plate, the brackets and the spacers carry no label ([labels.md](labels.md)): none is
  in `PartLabel`'s list.

## Decisions

- The plates are held by the case, not by metal pillars, as no source shows any (owner,
  2026-12-08).
- The Main Plate between m1 and m2, as [F2008-SI Fig. 14] and [F2021-SI Fig. S16f] show, not
  right behind b1 (step 22); at the depth Fragment A's CT has it, with b1's spacers and brackets
  where the CT has them (owner, 2026-12-11; step 33).
- f's arbor held by the back plate, as [F2008-SI Fig. 14] draws it. Chosen in step 22, when d2
  turned in front of f and it couldn't reach the Main Plate; kept when step 31 moved the axes to
  the CT's places and d2 came to stand about 10 mm clear of f (owner, 2026-12-10).
- The Main Plate in dark bronze, for reading the back gears against it (step 22).
- The Main Plate is a plate setting (`main`), shown by default. A plate list saved before step 22
  shows it, at every launch until the plates are next changed in the window (step 22).
- The Main Plate stands between m1 and m2 (`BackLayout.mainPlateFront`) and every back
  arbor runs into a bearing in it but f's, held by the back plate (`BackLayout.shaft`,
  `heldByBackPlate`); its outline, b1's brackets and spacers and d2's spacer are in `Frame`. A new
  back gear, a moved axis or a longer arbor must keep `FrameTests` passing (each arbor clear of
  other gears along its whole length; brackets and spacers clear of what turns beside them). A
  spacer joins layers in the exploded view (`ExplodedView.joiningKinds`).
