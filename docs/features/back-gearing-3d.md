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

*From the back, 205 BC August 12, 13:21 UT, the back plate left out (`--plates none`); the dark
bars are the back dials' pointers ([back-dials-3d.md](back-dials-3d.md)). In front is e3, the 223-tooth Saros gear, a solid
disc, and behind it b1, the only gear with spokes. The Metonic train runs up to n, with the Games dial's o1 and the
hypothetical Callippic gears beside it at the top. The Saros and Exeligmos trains run down to g,
h and i at the bottom. On e3, nearer the viewer, are e4's ring and inside it e6 and k2, the
gear with the slot.*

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
  e1 ~ b3 [F2006 Fig. 6; F2006-SN pp.20–22]. k1's axle stands on e3, 26.0 mm from e, straight up from e with e3 unturned
  (chosen); k2's 1.1 mm from k1's [F2006], straight out, away from e. That is the only way k2
  reaches e6: k2 ~ e6's pitch radii add up to 26.9 mm and e5 ~ k1's to 25.6, so k2's axis can be
  at most k1's distance + 1.1 mm from e. 26.0 mm leaves e5 ~ k1 0.40 mm loose and k2 ~ e6 0.20 mm.
  k1 turns on the table by the anomaly (e3 − e2, exact); the pin, 9.6 mm out, points back towards
  e at apogee, where it is farthest from k2's axis. k2's slot points at the pin, which is
  `PinAndSlot.correction` round from the pin's own direction, and k2 is fixed with its slot at
  its 12 o'clock. e6 turns on the table as far as k2 the other way (equal teeth), so
  e6 = e2 − correction; b3 = −e1 = −e6. Each gear is fixed at the angle that meshes it with its
  driver at the epoch, as for the fixed gears.
- **k1 and k2 drawn:** solid discs, as every gear but b1 is. The
  slot runs from 7.7 to 11.5 mm out from k2's axis, 1.6 mm wide; the pin is 1.0 mm across and
  runs from k1's middle to k2's back face, so it shows in the slot from the back. k1's axle runs
  forward to e3; k2's runs back through its bridge. All chosen.
- **What holds the table's parts** (`LunarTable`, step 33): e3 and e4 are one piece [J2017
  p.219]: e4, a toothed ring, lies on e3's back face. k2's arbor is held by a bridge: "part of
  this survives along with a pierced lug and pin for attachment to e3" [FJ2012 §2.4.3, Fig. 9].
  No paper gives the bridge's shape, so it is drawn as a strip 2.4 mm wide and 0.5 mm thick,
  0.2 mm behind k2 and the pin's end, from k2's arbor straight out to a lug, a block 2.0 by
  2.4 mm standing on e4's rim, 47.1 mm from e, 2 mm inside e4's roots, which runs forward past k2's
  edge to e4's back face (every size chosen). Both are plain bronze, class survives.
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
- **e4 is a toothed ring** (`GearSpec.back`, `SpokeLayout.ring`) on e3's back face, round e5,
  k1 and k2. On the CT its inner edge is a circle round e, 40.2 to 41.1 mm out, so the rim is
  about 8 mm wide inside the teeth (40.2 by the scan's scale; 41.1 counting 8.0 mm in from the
  published roots, since the scan reads e4's teeth 2% small). It is drawn 41.4 mm out: k2,
  whose place on the table is chosen, reaches 41.1 mm from e and turns 0.3 mm clear of it.
- **n1's teeth**: m2's measured teeth are shallow (root 3.7, tip 4.0 mm [F2021-SI Table S8]). A
  full module of tooth on the hypothetical n1 would reach below m2's root circle with the axes
  18 mm apart, so n1's tips stop 0.1 mm short of it (14.2 mm from n).
- **Shafts** (`BackLayout.shaft`, radius by axis `BackLayout.shaftRadius(of:)`): 1 mm in radius
  (chosen), except b's, the central arbor, 2.1 mm [FJ2012 §3.8; W2006 p.328]: it starts at b3's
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

## How it was checked

- `BackGearMeshTests/meshingTeethNeverCross`: at the epoch and 240 moments about 3,968 days apart
  from 500 BC to AD 2097, no tooth tip of either gear of a meshing pair lies inside the other's
  outline. It found n1's teeth cutting into m2's roots at 206 of the 241 moments, before n1's tips
  were shortened.
- The same test covers the uneven train's meshes: e5 ~ k1 and k2 ~ e6 with k1 and k2 where the
  table has carried them, and b3 ~ e1.
- `LunarTableTests`: the pin's center lies on k2's slot line, between its ends, at the epoch and
  240 moments from 500 BC to AD 2097 (`pinStaysInItsSlot`); b3's turn since the epoch equals the
  Moon pointer's to 1e-7° at the same moments (`b3FollowsTheMoonsLongitude`); e6 leads and lags
  e2 by arcsin(1.1/9.6) within a month and is back after one anomalistic month; k2 1.1 mm from
  k1, both meshes loose (at the first 20 of the moments); at the epoch the pin points away from
  k2's axis, 9.6 + 1.1 mm from it (`atTheEpochThePinPointsAwayFromK2`); e1 turns with e6 and b3 against it.
- `BackGearMeshTests/tableGearsHitNothing`: at the same moments k1 and k2 stay inside e4's ring
  and clear of every gear of another axis and every shaft whose depth they share, and the pin
  clears e6's teeth. `tableGearsStandBesideTheGearsTheyMesh`: k1 shares e5's depth and k2 e6's,
  k1 behind e3, and k1 in front of k2 and of e6, e5 in front of k2.
- `BackGearMeshTests/onlyB1HasSpokesAndOnlyTheRingsAreOpen`: no gear but b1 has spokes, and
  only e4, the fixed 56 and the three output gears are rings.
- `BackGearMeshTests/tableFixingsHitNothing`: the lug on e4's rim, outside k2's teeth, reaching
  forward to e4's back face; the bridge a gap behind k2 and in front of the back plate; no gear
  of another axis and no shaft but e's within the lug's circle at the bridge's and lug's depths,
  and every other gear on e inside it.
- `ReadoutTests`: the `moon train` line at the epoch.
- `BackLayoutTests/gearsThatShareDepthAreApartUnlessTheyMesh`: for every pair of gears, two on
  one arbor stand one behind the other (but e5 and e6, inside e4's ring); two that mesh share
  at least half the thinner one's depth; two others whose depths overlap are apart in plan; two
  that overlap in plan stand in the order of the 2008 diagram's rows; and all lie behind b1 and
  in front of the back plate.
- `BackLayoutTests/gearsStandAtTheirDepthsOnTheCT`: each of the 20 gears found on the CT is
  within 0.65 mm of its depth there, but six, which stand 0.65 to 1.3 mm deeper ("Known
  limits"); the Main Plate's faces within 0.3 mm, the back plate's between 16.2 and 17.0 mm.
- `BackLayoutTests/frontPlatesStandInFrontOfThePillars`.
- `ControlChannelTests/platesCommandShowsAndHidesThePlates`: all four plates, the ring display
  and the case shown at first, `plates none` changes the frame, `plates front,back,circular,display,main,case,dome`
  brings back the same frame,
  `plates side` is refused. `LaunchOptionsTests/allPlatesAreShownUnlessListed`, and refusals in
  `refusesWhatItCantDo`.
- `ReferenceImageTests`: front and back on 205 BC August 12, 13:21 UT, re-approved with the
  Moon's uneven train, again in step 5b with the back plate shown, and in step 6b with the front
  dial (owner, 2026-12-06), and in step 22 with the back 2.4 mm further away, in step 23a with the case round the plates, and
  the back again in step 23b with its walls 7.4 mm behind the back plate (owner, 2026-12-08), and in step 33 with the back plate 6 mm nearer, and the back in step 34 with solid gears behind the spiral slots (owner, 2026-12-11).
- e3 and e4 looked at on Fragment A's CT in slabs leveled to their own depths: e3 a whole disc
  with no openings; e4 a ring, its inner edge 396 to 399 pixels (0.1011 mm each) from e over
  115° at its middle depth and in front of it, and its teeth's half-height 480 pixels out
  (one-off, step 34).
- `--readout` at four dates from 205 BC to AD 1969 was identical before and after the gears
  became solid and f1 smaller; the back and front with the plates hidden, the exploded view
  and a labeled view rendered and looked at (one-off, step 34).
- Each driven gear left at angle 0 instead of meshed: 10 pairs crossed, most at every moment; the
  layer gap planted as −0.3 mm: the test that then kept the layers apart failed 61 times
  (one-off, step 4a).
- Rendered at 4800 × 3000 from the back and looked at close up: the teeth of each visible pair
  sit in each other's gaps (one-off, step 4a).
- The pin-and-slot's correction planted with its sign reversed: `pinStaysInItsSlot` and
  `b3FollowsTheMoonsLongitude` failed; k2 planted 1.1 mm inward of k1: `pinStaysInItsSlot` and
  `tableMeshesStandLoose` failed (one-off, step 4b).
- Rendered at 4800 × 3000 from the back on 205 BC May 12, 19 and 26: k2's slot, with the pin in
  it, moved half way round k2 over the two weeks, as half an anomalistic month should turn it.
  At the window's normal size the pin and slot are faint in the plain lighting (one-off, step 4b).
- The window over the control channel, from the back, May 12 and 26: the same movement in its
  captures; `readout` printed the `moon train` line (one-off, step 4b).
- The window driven over the control channel: a week after the epoch b1 and the Moon's gears had
  turned; `plates back` covered the gearing and `plates none` uncovered it (one-off, step 4a).
- With the faces in true contact, `GearLabelTests/everyLabelIsOnItsGearAndClearOfOthers` found 53
  labels inside the next gear and `ExplodedViewTests/fullyApartEveryLayerIsClearAndEveryShaftStillReaches`
  failed 12 times; with the faces 0.02 mm apart both pass (one-off, step 33).
- Rendered from the side, the back, cut away and exploded, before and after, and looked at: the
  back half thinner, the gears packed. A 5600 × 3600 frame from the back, cropped to the lunar
  table, showed the bridge and its lug on e4's rim (one-off, step 33).

## Not checked

- The front plates' place against the CT of Fragment A.
- Whether the gears smaller than e3 are solid on the CT: d2, m1, b2 and the l gears look so in passing; none was measured.
- Whether the teeth's flanks cross while both tips stay in gaps: the test checks the tips only.
- Where k1 and k2 really sit on e3, and the bridge's shape: chosen, not measured on the CT.
- How View → Plates looks and feels: by hand.

## Known limits

- Six gears stand 0.65 to 1.3 mm deeper than Fragment A's CT reads them, because the published
  thicknesses don't fit in the CT's depth: c2 stands behind b2, which it overlaps in plan,
  though the CT reads them at one depth; m2, 1.8 mm thick, starts at the Main Plate's back face;
  and g2, h1, h2 and i1 end a chain of gears that overlap in plan (e1, d2, e3, f1, g1,
  h1, h2), with about 0.1 mm of slack. So the back plate stands 16.9 mm behind b1's middle, 16.2 ± 0.4
  on the CT.
- The CT gives one depth for e5 and e6 together (13.2 to 14.2 mm); they are placed by e4, whose
  ring they turn in, and stand shallower than that: e5's front face by 0.85 mm.
- The 2021 animation spaces these gears more loosely than the fragment: e3 about 14.5 mm behind
  b1's back face in an edge-on frame of Video S2, 9.2 on the CT, 8.8 as drawn.
- Packed gears don't come apart in the exploded view, which separates parts by depth: the back
  gearing explodes into fewer groups than the 2008 diagram has rows
  ([exploded-view.md](exploded-view.md); planned for step 44).
- e4's inner edge is drawn 0.3 mm outside the CT's 40.2 to 41.1 mm, to clear k2 where it is
  placed. On the CT a 50-tooth gear inside the ring stands about 24 mm from e, nearer than the
  26.0 mm chosen for k1; it was not measured.
- A rectangular block about 9 by 11 mm shows inside e4's ring at e4's depth on the CT, about
  27 mm from e. No paper read for this project names it; it isn't drawn.
- With every gear solid and the faces 0.02 mm apart, gears lying on one another in the same
  bronze are hard to tell apart from straight behind; the exploded view, the cutaway, one
  train at a time and the labels show them.
- k2's bridge is drawn as a plain strip on one lug: part of it survives [FJ2012 §2.4.3], but its
  shape and sizes are chosen. The lug's pin isn't drawn.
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

## Decisions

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
  measured (step 4a).
- Every gear but b1 solid: no paper gives another gear spokes, and e3 is a whole disc on the
  CT; e4 a ring with its inner edge from the CT, eased 0.3 mm for k2 (owner, 2026-12-11; step
  34). Step 4a had drawn four spokes for a root radius of 12 mm or more, to see through.
- Hypothetical gears in pale bronze, with a line in the window's label saying what it means
  (step 4a); since step 5b the label says "Pale parts", as the Callippic dial is pale too, and since step 7b "Pale and gray parts", for the front's gray hypothetical pointers.
- The named views 400 mm from b1, to fit the gearing (step 4a).
- k2's axis straight out from k1's, k1 26.0 mm from e: the only arrangement in which k2, 1.1 mm
  from k1 [F2006], still meshes e6; it leaves e5 ~ k1 0.40 mm and k2 ~ e6 0.20 mm loose
  (owner, 2026-12-06).
- k1's axle on e3 at its 12 o'clock; the pin points back towards e at apogee (step 4b).
- e3 and e4 one piece [J2017 p.219] and k2 held by a bridge on a lug [FJ2012 §2.4.3], in plain
  bronze, class survives; they replace step 8e's four e4 posts and cantilevered k2 bracket, this
  project's interpretation (owner, 2026-12-11; step 33). The pin ends at k2's back face so the
  bridge can pass behind it (step 8e).
- Each back gear's angle is `BackGearAngles` (its arbor's turns plus a fixed starting angle);
  a change to a gear's teeth, axis or starting angle must keep `BackGearMeshTests` passing (teeth
  never cross). Depths are `BackLayout.frontFaceDepths`: a changed depth or thickness must keep
  `BackLayoutTests/gearsThatShareDepthAreApartUnlessTheyMesh` and
  `gearsStandAtTheirDepthsOnTheCT` passing.
- Arbor positions, the gears' rows and depths and the back plate are in `BackLayout`, dial shapes and pointer
  directions in `BackDialLayout`; a moved axis or resized gear must keep `BackLayoutTests`
  passing (meshing distances, no collisions, everything on the plate).
- What holds k2 (its bridge and lug) is in `LunarTable`; a change to the back depths or e-axis
  gears must keep `BackGearMeshTests/tableFixingsHitNothing` passing.
