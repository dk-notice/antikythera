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
.build/release/Antikythera --render frame.png --date -204-08-12T13:21 --view back --plates main --credit off   # the picture above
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
  through the dials' arbors [W2006 p.325]. 190 mm tall, from 95.0 mm below b's axis to 95.0
  above (`Frame.mainPlateBottom`, `mainPlateTop`), where the back plate runs from 164.5 below to
  150 above. The lower end is where Fragment A's CT shows an original edge, 95.0 ± 1.0 mm below b
  [PAK2018] (step 51; Price: "about 104.0 mm below the level of the main Axis B" [P1974 p.20];
  Wright saw the original end [W2006 pp.324–325]). No source gives the top: it mirrors the
  bottom, leaving arbor p (79.07 mm above b) about the margin the CT shows below g (15.5 mm).
  Every back arbor's bearing is on the plate; h1 (axis h 86.15 mm below b, tip radius 13.7)
  overhangs the lower end by about 4.9 mm. Thickness 2.0 mm, one sheet, as the CT has it (2.0 to
  2.1 mm).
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
  face and runs through b2 and b1: "fixed to the Main Plate" [F2021-SI p.49]. It is hollow, 8.7 mm across
  where round and square, 6.0 mm a side, from 0.5 mm behind b1's middle plane
  ([front-gearing.md](front-gearing.md)); the central arbor passes through it from the plate's hole.
- **b1's brackets** (`Frame.brackets`): four of them, at 303.5°, 66.5°, 116° and 234° clockwise
  from 12 o'clock seen from the front, measured on Fragment A's CT to ± 1.5°
  ([research.md](../research.md#dimensions-and-rendering-references), "Depths and places on the
  CT"; step 33). There is no spacer at the top, where m1 turns, and no bracket on the right,
  where a1 meets b1. Each is "shaped like an h" [P1974 p.28], as the CT has it (step 52): a
  foot 6.0 mm wide and 4.2 mm tall lying on the plate along the radius, from 0.4 mm outside
  b1's tips out to its end on the CT (76.4, 72.4, 81.0 and 78.0 mm in the order above), with
  the rivets the CT shows on its center line, 2.0 mm across (two each, one on the bracket at
  66.5°); an upright 1.8 mm thick at the foot's inner end, standing up past b1; and on it a
  1.4 mm lip reaching in over b1's teeth to 0.4 mm outside its root circle. The lip clears the
  long pillars, whose outer faces are flush with that circle, and a1's tips. The lower-left
  bracket's upright and lip are lost; drawn as the others'.
- **b1's spacers** (`Frame.spacers`): five arcs in one ring, end to end, under the inner edge
  of b1's 7.8 mm rim and reaching inside it, as on the CT (51 to 58 mm from b there), from the
  Main Plate's front face to b1's back face (4.05 mm; 2.8 to 4 on the CT). The three riveted
  ones are 4.5 mm across (52.5–57.0 mm out; 4 to 5 on the CT), the two thinner, probably
  soldered ones 2.5 mm (54.0–56.5 mm; 2 to 3 on the CT). Seen from the front, clockwise from
  12: upper right 50°–79.5°, right 79.5°–135°, lower 136°–235°, left 255°–295°, upper left
  295°–329°. The CT's readings overlap on the right (50°–82° and 77°–135°) and on the left
  (255°–310° and 280°–332°); since the strips lie in one ring, each pair is drawn meeting at
  the middle of its overlap. The upper-left strip stops at 329°, 3° short of its reading, to
  clear m1: at 332° it came within 0.3 mm of m1's teeth.
- **d2's spacer** (`Frame.dSpacerCenter`, `dSpacerRadii`, `dSpacerArc`): a flat ring under d2,
  from the Main Plate's back face to d2's front face (1.42 mm), open towards e, where e1 turns
  beside it [F2021-SI Fig. S16c]. As the CT has it (step 52): its edges are circles 16.5 and
  24.9 mm round a center of its own, 2.9 mm from d towards 240°, and it is open 141°, the
  opening's middle on the direction to e (44° on the CT, e at 41°).
- **The bridge over d1** (`BridgeOverD1`, step 47): d1 "is fixed in place and retained
  against becoming disengaged [...] by means of a bridge which has been erected on a pair of
  rectangular supports which flank the small wheel. The top of the bridge is now lacking and only
  the supports with their wedge and slot fittings remain", 11.8 mm wide and 32.5 mm "to the
  outsides of the rectangular supports" [P1974 p.30]. On Fragment A's CT (this project's
  reading, step 47) both supports stand on the plate's front face, 32.7 ± 0.4 mm apart outside,
  12.5 and 11.4 mm wide, their sides at 94.9° clockwise from 12 seen from the front: the left
  one 7.6 mm long and 2.2 mm tall, a little lower than d1's front face, the right one 9.2 mm
  long, its front corroded. Each holds a square insert about 4.3 by 4.4 mm with a slot about
  1 mm square through it across the bridge, read as the wedge fitting. Drawn: the supports
  (`d1 bridge support`, surviving) at the CT's places and lengths and Price's width and overall
  length, both 2.2 mm tall; the top (`d1 bridge`, lost), a plate 1.0 mm thick 0.2 mm in front of
  d1 (both chosen), with a leg down onto each insert. The inserts and slots aren't drawn apart.
- **What holds the plates**: the Main Plate, the back plate, the Dial Plate and the Parapegma
  Plates were held by the wooden case [IAM2016 §1.1; FJ2012 §1.4.1; W2006 p.325], drawn since
  step 23a: the Main Plate on battens fixed to the case's sides ([case.md](case.md)).
- **Drawing** (`MechanismScene`, `FrameShape`): the Main Plate is drawn in dark bronze so the
  bronze gears in front of it can be read from the back. The brackets and spacers are plain bronze.
  All are shown or hidden with the `main` plate setting (`Plate.main`).
- **Depth overall**: b1's back face is 15.55 mm from the back plate's front face.
  From the front plates' face to the back plate's back is 55.25 mm; the case, with room behind
  for the Back Cover, is 66.35 mm deep, and about 104.7 mm with the Front Cover's molding (105.65 mm with its bead), against
  the "something more than 80 mm from front to back" [IAM2016 §1.1].

## Files

- `Sources/Mechanism/Frame.swift` (the plate's outline and holes, brackets, spacers);
  `BackLayout.swift` (the plate's depth, `shaft`, `heldByBackPlate`); `FrontGearLayout.swift`
  (the fixed tube's start); `BridgeOverD1.swift`; `Connections.swift`, `Evidence.swift`
  (`mainPlate`, `frameFitting`, `d1BridgeSupport`, `lostD1Bridge`)
- `Sources/Geometry/FrameShape.swift`; `BackPlateShape.swift` (the arbor holes)
- `Sources/Scene/MechanismScene.swift`, `Sources/AntikytheraApp/SavedSettings.swift`, `Sources/Scene/ExplodedView.swift`
  (spacers join layers); `Sources/Scene/Plate.swift` (`main`)

- Tests: `FrameTests` (the plate between m1 and m2; every arbor held by it but f's; each arbor
  clear of other gears along its whole length; every back gear's axis on the plate and within its width, only h1 overhanging its lower end (about 4.9 mm); the brackets over b1's
  teeth and clear of the pillars and a1; the spacers in one ring where the CT has them, each
  bracket within 1.5° of its CT direction; spacers and brackets clear of the gears in front of
  the plate, d2's spacer clear of e1, the bridge over d1 clear of d1, c1, c2, b1 and its
  spacers and brackets), `BackPlateShapeTests/plateIsTheRectangleLessTheSlot` (the
  back plate's holes), `SavedSettingsTests/aPlateListKeptBeforeTheMainPlateShowsIt`,
  `LaunchOptionsTests` and `ControlChannelTests/platesCommandShowsAndHidesThePlates` (the `main`
  plate setting), `ConnectionAuditTests` and `OneTrainTests/nothingInATrainFloats` (the Main
  Plate as a holder), `ExplodedViewTests`, `CutawayTests`, `ReferenceImageTests` (the stored
  back-quarter-year frame).

## Known limits

- Where two spacers' readings on the CT overlap (5° on the right, 30° on the left), where they
  meet is chosen: the middle of the overlap. The lower spacer's ends are the least sure on the CT.
- The spacers' widths within their measured ranges are chosen. The brackets' uprights are
  drawn 1.8 mm thick and outside b1's tips, where the CT has them 2.3 to 5.4 mm thick with their
  inner faces 63.9 to 65.0 mm from b, inside the tips (b1's own center has shifted 0.7 mm):
  drawn thicker, they would cover the nearest rivets, which keep their CT places. The rivets
  are 2.0 mm across (1.8 to 3.0 on the CT).
- The brackets' lips stop at 64.2 mm, where on the CT they reach in to 59.8 to 62.6 mm, over
  b1's rim: drawn so, the pillars standing on b1 would strike them as b1 turns. The fragment
  may have bent them (recommended, owner OK'd, 2026-12-12, step 52).
- d2's spacer is 1.42 mm thick where the CT reads 1.7 ± 0.3: the gap between the plate and d2
  sets it.
- The Main Plate's width keeps Wright's 158 mm [W2006 p.325], though its surviving side edge is
  76.6 ± 0.8 mm from the b–g line on the CT, which would make it about 153: a paper outranks this
  project's reading (recommended, owner OK'd, 2026-12-12, step 51). Its top, 95.0 mm above b,
  is chosen. The wood Wright found against its lower end [W2006 pp.324–325] is not drawn: the
  plate stands on its side battens alone, its ends short of the case's walls.
- The bridge over d1: its top is lost, so its thickness, its gap over d1 and its legs are
  this project's; the supports' lateral offset on the CT (about 1.2 mm) and the right one's
  corroded height aren't drawn; whether the inserts run on through the plate as tenons isn't
  resolved on the CT.
- Bearings that aren't drilled through are not drawn as holes: the arbor just ends inside the plate.
- Gears on the central axis have a hole for the tube or arbor they sit on (b1 9.3 mm across, b2 as wide as the fixed tube's 8.7, the fixed
  gears 51 and 49 with a square hole on the tube's square, the nodes' 48 as wide as its tube's bore;
  b3 is fixed on the arbor and has none). Gears on other arbors have no hole: gear and arbor
  overlap there, but for r1 and Venus's disk, which have Fragment D's square hole
  ([front-gearing.md](front-gearing.md)).
- The Main Plate, the brackets and the spacers carry no label ([labels.md](labels.md)): none is
  in `PartLabel`'s list.
- Not verified by hand: how the plate looks and feels in the window.

## Decisions

- The Main Plate 95 mm above and below b, 190 mm tall; width kept at Wright's 158 mm
  (recommended, owner OK'd, 2026-12-12). Its lower end at the CT's 95.0 mm over Price's about
  104 [P1974 p.20], an exception to the ranking of sources (owner, 2026-12-12: "95 mm, the
  CT").
- Gears may overhang the Main Plate's edge; only the arbors need a bearing in it. h1 overhangs
  the lower end by about 4.9 mm (owner, 2026-12-12).
- Wright's wood against the plate's lower end is not drawn; the plate stands on the side
  battens only (owner, 2026-12-12).
- The Main Plate one sheet 2.0 mm thick, as Fragment A's CT has it (2.0 to 2.1 mm), not
  Price's two plates together, 4.0 to 4.6 mm [P1974 p.20] (recommended, owner OK'd,
  2026-12-12, step 49's audit).
- The plates are held by the case, not by metal pillars, as no source shows any (owner,
  2026-12-08).
- The Main Plate between m1 and m2, as [F2008-SI Fig. 14] and [F2021-SI Fig. S16f] show, not
  right behind b1 (step 22); at the depth Fragment A's CT has it, with b1's spacers and brackets
  where the CT has them (owner, 2026-12-11; step 33).
- b1's brackets and d2's spacer as Fragment A's CT has them (step 51's readings, drawn in
  step 52, measured on the drawn meshes by `CTRedrawsTests`), replacing chosen sizes; the
  brackets' lips kept clear of the turning pillars, not as far in as the CT reads (recommended,
  owner OK'd, 2026-12-12).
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
