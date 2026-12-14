# The back gearing in 3D

## What it does

Draws every gear behind b1, with its teeth, at its depth in Fragment A, each turned to where the date puts it:
the fixed gears on the axes placed in step 3a, k1 and k2 where the turning e3 has carried them. That includes the Moon's uneven train: k1 and k2 ride round on
e3 with the pin on k1 running in k2's slot, and e6, e1 and b3 turn unevenly, b3 carrying the
Moon's longitude to the front. Meshing gears' teeth sit in each
other's gaps at every date. Each axis has a shaft (b's is the central arbor, drawn with the front's parts). The back plate and the front plates can be
shown or hidden, so the gearing behind them can be seen. Hypothetical gears (no physical
evidence) and the three lost gears the surviving trains force (m3, n1, n3, class reconstructed in
`Evidence.swift`) are drawn in a paler bronze (`EvidenceView.swift`), and the window's corner label says so.

![The mechanism from the back, 92 days after the epoch](back-gearing-3d.png)

*From the back, 205 BC August 12, 13:21 UT, the back plate left out (`--render back-gearing-3d.png --date -204-08-12T13:21 --view back
--plates none --size 640x400 --credit off`); the dark
bars are the back dials' pointers ([back-dials-3d.md](back-dials-3d.md)). In front is e3, the 223-tooth Saros gear, a solid
disc, and behind it b1, the only gear with spokes. The Metonic train runs up to n, with the Games dial's o1 and the
hypothetical Callippic gears beside it at the top. The Saros and Exeligmos trains run down to g,
h and i at the bottom. On e3, nearer the viewer, are e4's ring and inside it e6 and k2, the
gear with the slot, which reaches over the ring's inner edge just behind it.*

## How to use it

```
.build/release/Antikythera --render back.png --date -204-08-12T13:21 --view back --plates none   # the picture above
.build/release/Antikythera --render covered.png --view back                     # the default plates and case shown
.build/release/Antikythera --view back --plates front,back                      # the window, only the front and back plates shown
scripts/control.sh plates none                                                  # a running window: hide them
```

In the window: View → Plates, a checkbox for each plate: front, back, the Circular Plate, the
Main Plate ([frame.md](frame.md)), the front's ring display, the case, the Earth's dome and the Front and Back Covers
([case.md](case.md)). All but the two covers are shown unless the list says otherwise.

## How it works

- **Each gear's angle** (`BackGearAngles`) is its arbor's exact turns since the epoch
  (`BackGearing`) plus the angle the gear was fixed to its arbor at. When the machine was put
  together each gear could be fixed at any angle and each mesh engaged at any tooth. So the angle
  is chosen so a gap of the driven gear faces the driver's tooth on the line between their axes:
  a driver's tip a fraction *f* of a tooth clockwise past that line meets the driven gear *f* of a
  tooth counterclockwise of its own contact point (counting in teeth, since both gears pass the same
  number of teeth through the mesh), and a gap is half a tooth past a tip. A gear nothing drives
  is fixed at 0; b1 at its turn from Fragment A's position (`MainDrive.turnsAtEpoch`). The ratios
  are exact, so teeth that mesh at the epoch mesh at every date. The pointers' starting readings
  (`Epoch`) are a separate choice, untouched.
- **The Moon's uneven train** (`LunarTable`): e5 ~ k1 ⊕ k2 ~ e6, e6 + e1 on e's inner shaft,
  e1 ~ b3 [F2006 Fig. 6; F2006-SN pp.20–22]. The stud's base, k1's axis, stands on e3, 26.0 mm from e, straight up from e with e3 unturned
  (chosen); k2's 1.1 mm from k1's [F2006], straight out, away from e. That is the only way k2
  reaches e6: k2 ~ e6's pitch radii add up to 26.9 mm and e5 ~ k1's to 25.6, so k2's axis can be
  at most k1's distance + 1.1 mm from e. 26.0 mm leaves e5 ~ k1 0.40 mm loose and k2 ~ e6 0.20 mm.
  k1 turns on the table by the anomaly (e3 − e2, exact); the pin, 9.6 mm out, points back towards
  e at apogee, where it is farthest from k2's axis. k2's slot points at the pin, which is
  `PinAndSlot.correction` round from the pin's own direction, and k2 is fixed with its slot at
  its 12 o'clock. e6 turns on the table as far as k2 the other way (equal teeth), so
  e6 = e2 − correction; b3 = −e1 = −e6. Each gear is fixed at the angle that meshes it with its
  driver at the epoch, as for the fixed gears.
- **k1 and k2 drawn:** solid discs, as every gear but b1 is. k2's
  slot runs from 7.7 mm out from its axis through the rim, 1.64 mm wide, taking one tooth; the piece
  that closed it, with that tooth, is a part of its own, `k2 slot closing piece`, reconstructed
  (lost) [W2005b p.61], drawn from 11.5 mm out to the tooth's tip. The pin is 1.0 mm across and
  runs from k1's middle to k2's back face, so it shows in the slot from the back. k1 and k2 turn
  on one `lunar table stud` planted in e3, surviving (seen by radiography [W2005b p.61]): 5.4 mm
  across in k1 and 2.6 mm in k2, as on the CT, the smaller step standing on the larger's end and
  running back to the bridge. The pin's size is chosen; the slot's width is the widest k2's
  tooth root allows, just under the CT's 1.8 ± 0.15.
- **What holds the table's parts** (`LunarTable`, step 33): e3 and e4 are one piece [J2017
  p.219]: e4, a toothed ring, lies on e3's back face. Over k2 lies a bridge: "part of
  this survives along with a pierced lug and pin for attachment to e3" [FJ2012 §2.4.3, Fig. 9].
  No paper gives the bridge's shape; on the CT it is a plate 1.0 ± 0.2 mm thick on k2's back face, at
  least 24 mm long and up to 7 mm wide, corroded (Price's "cap of radius ca. 9 mm" [P1974 p.35]
  is not borne out). It is drawn as a strip 7 mm wide and 1.0 mm thick, which no longer holds k2
  (the stud does),
  0.2 mm behind k2 and the pin's end, from past the stud straight out to a lug, a block 2.0 by
  2.4 mm standing on e4's rim, 47.1 mm from e, 2 mm inside e4's roots, which runs forward past k2's
  edge to e4's back face (the lug's place and size and the gap chosen). Both are plain bronze, class survives.
- **The block beside k1** (`LunarTable.block`, step 47): on Fragment A's CT a block 13.0 by
  9.4 mm and about 1.2 mm thick lies on e3's back face inside e4's ring, at k1's depth, 25.4 mm
  from e and 54° clockwise of k1 seen from the front, its long side 35° anticlockwise of the line
  out from e. A peg 3.9 by 2.8 mm runs through its middle from inside e3 to 1.7 mm behind it,
  between two slits across the block (this project's CT reading, step 46). No paper read here
  describes it and what it held is not known, so it is drawn as the CT has it: `lunar table
  block` and `lunar table block peg`, plain bronze, class survives, turning with e3.
- **Depth** (`BackLayout.frontFaceDepths`, step 33): each gear has its own depth, and its
  published thickness [F2021-SI Table S8]. Fragment A's gears lie face to face: "the gears and
  spacers throughout the Mechanism had their faces in contact with each other", five layers
  below the Main Plate "packed into a depth of about 8.0 mm" [F2021-SI §5.5.2]. So each depth
  starts from the gear's place on Fragment A's CT [PAK2018]
  ([research.md](../research.md#dimensions-and-rendering-references), "Depths and places on the
  CT") and is moved as little as lets the gears keep their thicknesses without cutting into
  each other: gears on one arbor stand one behind the other, and so do two gears that overlap
  in plan, in the order of the rows of [F2008-SI Fig. 14] (`BackLayout.layers`), unless they
  mesh. A gear shares depth with any gear it doesn't overlap in plan: m1 turns beside b2, d1
  beside c1. Faces that would touch are drawn 0.02 mm apart (chosen), so a face's label, which
  stands 0.01 mm proud, isn't inside the next gear, and the exploded view can tell the two
  apart. The gears not on that CT (n, o, p, the Callippic gear, m3; d1, too small to find) stand
  beside the gears they mesh with. The Main Plate's front face is 5.4 mm behind b1's middle, as
  on the CT ([frame.md](frame.md)), and the back plate's 16.9 mm, a hair behind h2, the gear
  furthest back (16.2 ± 0.4 on the CT): b1's back face is 15.55 mm from the back plate's front
  face. The back plate is 2.0 mm thick, taken as the inscribed back cover plate's "about two
  millimeters" [IAM2016 §5.1].
- **The front plates** (`FrontLayout.plateMiddle`) stand 1.0 mm in front of the long pillars'
  tops, the frontmost part on b1, and are 2.0 mm thick (both chosen). The Dial Plate's round
  cutout holds the front dial's ring display ([front-dial.md](front-dial.md)). From the front plates' face to the back
  plate's back is 55.25 mm, inside the case's "something more than 80 mm from front to back"
  [IAM2016 §1.1].
- **Solid gears** (step 34): no gear but b1 has spokes. No paper gives any other gear spokes,
  and on Fragment A's CT e3, the largest of them, is a whole disc across all of it that
  survives. A gear on the central axis has a hole for its tube. Until step 34 gears with roots
  of 12 mm or more were drawn with four chosen spokes, to show the gearing behind them.
- **e4 is a toothed ring** (`GearSpec.back`, `SpokeLayout.ring`) on e3's back face, round e5
  and k1, with k2 just behind it. On the CT its inner edge is a circle round e, 40.2 to 41.1 mm out, so the rim is
  about 8 mm wide inside the teeth (40.2 by the scan's scale; 41.1 counting 8.0 mm in from the
  published roots, since the scan reads e4's teeth 2% small). It is drawn 40.65 mm out, between
  the two. k2 reaches 41.1 mm from e, past that edge, so it stands a hair (0.02 mm) behind e4's
  back face, as the CT has it behind e4 (k2 at depth 13.9 to 14.7, e4's middle at 12.8); k1,
  at e4's depth, reaches 39.3 mm.
- **n1's teeth**: m2's measured teeth are shallow (root 3.7, tip 4.0 mm [F2021-SI Table S8]). A
  full module of tooth on the hypothetical n1 would reach below m2's root circle with the axes
  18 mm apart, so n1's tips stop 0.1 mm short of it (14.2 mm from n).
- **Shafts** (`BackLayout.shaft`, radius by axis `BackLayout.shaftRadius(of:)`): each its own width. Measured
  on Fragment A's CT, across: e 2.9, f 3.7, l 3.5, m 3.2 mm; o 4.0 mm [P1974 p.36]; p's and the
  Callippic dial's 2.0 mm, hypothetical (p2 is too small for more); the rest, 3.3 mm, the mean of the
  four measured: c, d, g, h and i, which don't show on the CT, and n, which Fragment A lacks. b's, the central arbor, is 4.2 mm [FJ2012 §3.8; W2006
  p.328; 4.2 ± 0.2 on the CT]: it starts at b3's
  middle and runs on forward as one shaft to the Moon phase cylinder ([front-dial.md](front-dial.md)).
  The axes with a back shaft of their own are `BackLayout.backShaftAxes` (all but b). Each runs from the middle of an axis's frontmost gear to
  that of its backmost, or on to the back plate's middle for an axis that carries a dial's pointer,
  and always into the Main Plate's bearing, or for f the back plate's ([frame.md](frame.md)).
- **Drawing** (`MechanismScene`): each mesh is built once; for a date each gear is turned about
  its own axis and moved to its place. Surviving gears are `Material.bronze`, hypothetical ones
  `Material.paleBronze`.
- **The camera**: the named views stand 400 mm from b1's center, to fit the gearing, about 200 mm
  from the top of p1 to the bottom of h1 (300 mm fitted b1 alone).

## Files

- `Sources/Mechanism/LunarTable.swift` (the Moon's uneven train), `BackGearAngles.swift`; `BackLayout.swift` (depths, shafts);
  `FrontLayout.swift` (the front plates' place); `GearSpec.swift` (n1's tip)
- `Sources/Geometry/GearShape.swift` (`SpokeLayout.ring`: e4 and the other rings; k2's slot), `PlateShape.swift`,
  `ShaftShape.swift`
- `Sources/AntikytheraApp/MechanismScene.swift`, `Plate.swift`; `Viewer.swift`,
  `ControlCommand.swift`, `LaunchOptions.swift`, `AntikytheraApp.swift` (View → Plates, the label), `EvidenceView.swift` (the label's text)
- `Sources/Renderer/Material.swift` (`paleBronze`)

- Tests: `BackGearMeshTests` (meshing teeth never cross, the uneven train's meshes included,
  from 500 BC to AD 2097; `tableGearsHitNothing`, `tableGearsStandBesideTheGearsTheyMesh`,
  `tableFixingsHitNothing` for k1, k2, the pin, the bridge and the lug;
  `theBlockBesideK1HitsNothing` (the block clear of k1 and e5 inside e4's ring, its peg clear of k2, the bridge and other axes' gears);
  `k2AndItsClosingPieceMakeAWholeGear`;
  `onlyB1HasSpokesAndOnlyTheRingsAreOpen`), `LunarTableTests` (`pinStaysInItsSlot`,
  `b3FollowsTheMoonsLongitude`, e6's swing, `tableMeshesStandLoose`,
  `atTheEpochThePinPointsAwayFromK2`, `theStudsStepStandsOnItsBase`, e1 and b3 with e6), `BackLayoutTests`
  (`gearsThatShareDepthAreApartUnlessTheyMesh`, `gearsStandAtTheirDepthsOnTheCT`,
  `frontPlatesStandInFrontOfThePillars`), `ReadoutTests` (the `moon train` line),
  `ControlChannelTests/platesCommandShowsAndHidesThePlates`,
  `LaunchOptionsTests/allPlatesAreShownUnlessListed` and `refusesWhatItCantDo`,
  `ReferenceImageTests` (front and back on 205 BC August 12, 13:21 UT).

## Known limits

- Six gears stand 0.65 to 1.3 mm deeper than Fragment A's CT reads them, because the published
  thicknesses don't fit in the CT's depth: c2 stands behind b2, which it overlaps in plan,
  though the CT reads them at one depth; m2, 1.8 mm thick, starts at the Main Plate's back face;
  and g2, h1, h2 and i1 end a chain of gears that overlap in plan (e1, d2, e3, f1, g1,
  h1, h2), with about 0.1 mm of slack. So the back plate stands 16.9 mm behind b1's middle, 16.2 ± 0.4
  on the CT.
- The CT gives one depth for e5 and e6 together (13.2 to 14.2 mm); they are placed by e4, whose
  ring they turn in, and stand shallower than that: e5's front face by 0.85 mm. k1's and k2's
  front faces likewise, by 0.3 and 0.8 mm (12.6 to 13.4 and 13.9 to 14.7 on the CT). Moving
  e5 and k1 back puts them in the depth of f2 and g1, a row behind them in the 2008 diagram,
  and the exploded view then puts the rows out of order (tried in step 47).
- The 2021 animation spaces these gears more loosely than the fragment: e3 about 14.5 mm behind
  b1's back face in an edge-on frame of Video S2, 9.2 on the CT, 8.8 as drawn.
- In the exploded view the packed gears come apart in the 2008 diagram's rows, but n3 and o1,
  row 7 there and drawn just behind m3 at e4's and f1's depth, stand in row 6's layer
  ([exploded-view.md](exploded-view.md)).
- What the block beside k1 and its peg were for is not known; the peg reaches the bridge's
  depth, 14 mm from the CT's lug, and a 0.5 mm wire 4 mm long lies beside it on the CT, not drawn.
- With every gear solid and the faces 0.02 mm apart, gears lying on one another in the same
  bronze are hard to tell apart from straight behind; the exploded view, the cutaway, one
  train at a time and the labels show them.
- k2's bridge is drawn as a plain strip on one lug: part of it survives [FJ2012 §2.4.3], but only its
  width and thickness are from the CT. The lug's place on e4's rim is chosen. The CT shows a lug
  about 6 by 8 mm and 1.3 to 1.4 thick at the plate's end towards e instead, 15.0 mm from e and
  26° clockwise of the line through k1 seen from the front, at and behind the bridge's depth
  (14.7 to 16.1); a post from there to e3 would pass through k2 and its mesh with e6, so the
  CT does not show what fixed the bridge down. Left as it is (owner, 2026-12-12, step 47; the design locked since,
  owner, 2026-12-12). The lug's pin isn't drawn.
- Not drawn, from Price 1974 and Wright 2005 (`docs/ideas.md`), each for want of a size or a
  place: the spacer under e3 ("strips of a spacer underlying the turntable" [P1974 p.33]; not
  seen on the CT round e), the blocks under the f, g and h gear pairs [P1974 p.35] (a round
  rimmed feature 5.8 mm across at g on the CT, unsure), and the wedge-and-pin fixings through
  the arbors of c, d and n and holding e4 to e3 [P1974 pp.30, 33, 36] (slots through c's and d's
  arbors seen on the CT, the wedges not) (recommended, owner OK'd, 2026-12-12, step 47).
- The gears' holes are square on the CT where they show (l2 4.1 by 3.8 mm, m1 3.7 by 4.1, g1
  about 4.0); the model's gears have round holes or none, left so at the design lock (owner, 2026-12-12).
- Washers where the arbors bear in the Main Plate are not drawn: Wright expects one at o,
  "similar to those found where other arbors take bearing in the plate" [W2005a], and on the CT
  round features 6.8, 6.4 and 6.2 mm across stand at c, d and e; those at c and e lie within the
  plate's thickness, more like bushes set in it than washers on its face, and d's rim about
  0.4 mm in front of it, in the depth d1 is drawn in (recommended, owner OK'd, 2026-12-12, step 47).
- The Main Plate and the arbors' bearings: [frame.md](frame.md); what holds the plates:
  [case.md](case.md).
- The slot's clearance (0.3 mm either side of the pin) and the pin's stick-out are wider than a
  working part's, so the pin shows; the motion uses the published 1.1 and 9.6 mm only.
- The Parapegma Plates are plain slabs (Part 2). Only the Main Plate and the back plate have holes
  for the arbors ([frame.md](frame.md)).
- The front gearing is on its own pages ([front-gearing.md](front-gearing.md),
  [circular-plate.md](circular-plate.md)).
- Teeth are even triangles at each gear's own module; gears of slightly different module mesh at
  the line of centers, not perfectly all round.
- At the window's normal size k2's pin and slot are faint in the plain lighting.
- Not verified: the front plates' place against the CT of Fragment A.
- Not verified: whether the gears smaller than e3 are solid on the CT; d2, m1, b2 and the l
  gears look so in passing, and none was measured.
- No test covers the teeth's flanks crossing while both tips stay in gaps: the mesh test checks
  the tips only.
- Not verified: how View → Plates looks and feels, by hand.

## Decisions

- k2's slot 1.64 mm wide: Fragment A's CT reads 1.8 ± 0.15 mm, wider than a tooth's root
  (1.645 mm), which the slot through the rim may not exceed (`GearShape.slotMouth`); 1.64 is
  the widest that leaves the neighboring teeth whole, just under the CT's lower bound (1.65) (recommended,
  owner OK'd, 2026-12-12, step 50; 1.6, chosen, before).

- Each gear, not each arbor, gets its own starting angle, so the pointers' starts stay as step 2
  set them (owner, 2026-12-06).
- Every plate is shown by default except the two covers (`Plate.shownByDefault`).
- Each back gear at its own depth, from Fragment A's CT, with its published thickness, faces
  0.02 mm apart; the layers of step 4a (each as thick as its thickest gear, 0.4 mm apart) stood
  the back plate 22.95 mm behind b1's middle, 6 mm too deep (step 33). The plates 2.0 mm (step 4a).
- The published thicknesses [F2021-SI Table S8] are kept, so the back plate stands at 16.9 mm,
  rather than thinning gears to reach the CT's 16.2 mm: the reference set puts published
  numbers first (owner, 2026-12-11).
- The packing follows the fragment and the 2021 text, not the 2021 animation, which spaces
  these gears more loosely (owner, 2026-12-11).
- n1's tips cut back to clear m2's shallow roots rather than moving n or m, whose places are
  measured; before, the mesh test found n1's teeth in m2's roots at 206 of 241 moments (step 4a).
- Every gear but b1 solid: no paper gives another gear spokes, and e3 is a whole disc on the
  CT; e4 a ring with its inner edge from the CT (owner, 2026-12-11; step 34), eased 0.3 mm for
  k2 until step 47 stood k2 a hair behind it. Step 4a had drawn four spokes for a root radius of
  12 mm or more, to see through.
- Hypothetical gears in pale bronze, with a line in the window's label saying what it means
  (step 4a); since step 5b the label says "Pale parts", as the Callippic dial is pale too, and since step 7b "Pale and gray parts", for the front's gray hypothetical pointers.
- The named views 400 mm from b1, to fit the gearing (step 4a).
- k2's axis straight out from k1's, k1 26.0 mm from e: the only arrangement in which k2, 1.1 mm
  from k1 [F2006], still meshes e6; it leaves e5 ~ k1 0.40 mm and k2 ~ e6 0.20 mm loose
  (owner, 2026-12-06).
- k1's stud on e3 at its 12 o'clock; the pin points back towards e at apogee (step 4b).
- e3 and e4 one piece [J2017 p.219] and a bridge over k2 on a lug [FJ2012 §2.4.3], in plain
  bronze, class survives; they replace step 8e's four e4 posts and cantilevered k2 bracket, this
  project's interpretation (owner, 2026-12-11; step 33). The pin ends at k2's back face so the
  bridge can pass behind it (step 8e).
- **The lunar table at the CT's sizes** (step 46): one stud for k1 and k2 in place of two arbors, k2's
  slot open through its rim with the lost closing piece a part of its own [W2005b p.61], the bridge
  7 mm wide and 1.0 mm thick (owner, 2026-12-12).
- **The block beside k1 drawn as the CT has it** (step 47): first tried as a seat under k1, with
  the peg as the stud's squared foot; the CT's readings put it 54° from k1 at k1's depth, and
  the seat pushed e5 and k1 into the next row's depth.
- **The back arbors each their own width** (step 46): the four measured on the CT, o's from Price, the
  rest the measured mean, 3.3 mm (recommended, owner OK'd, 2026-12-12).
- Each back gear's angle is `BackGearAngles` (its arbor's turns plus a fixed starting angle);
  a change to a gear's teeth, axis or starting angle must keep `BackGearMeshTests` passing (teeth
  never cross). Depths are `BackLayout.frontFaceDepths`: a changed depth or thickness must keep
  `BackLayoutTests/gearsThatShareDepthAreApartUnlessTheyMesh` and
  `gearsStandAtTheirDepthsOnTheCT` passing.
- Arbor positions, the gears' rows and depths and the back plate are in `BackLayout`, dial shapes and pointer
  directions in `BackDialLayout`; a moved axis or resized gear must keep `BackLayoutTests`
  passing (meshing distances, no collisions, everything on the plate).
- What holds the table's parts (the stud, the bridge and lug) is in `LunarTable`; a change to the back depths or e-axis
  gears must keep `BackGearMeshTests/tableFixingsHitNothing` passing.
