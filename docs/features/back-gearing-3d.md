# The back gearing in 3D

## What it does

Draws every gear behind b1, with its teeth, in its layer, each turned to where the date puts it:
the fixed gears on the axes placed in step 3a, k1 and k2 where the turning e3 has carried them. That includes the Moon's uneven train: k1 and k2 ride round on
e3 with the pin on k1 running in k2's slot, and e6, e1 and b3 turn unevenly, b3 carrying the
Moon's longitude to the front. Meshing gears' teeth sit in each
other's gaps at every date. Each axis has a shaft (b's is the central arbor, drawn with the front's parts). The back plate and the front plates can be
shown or hidden, so the gearing behind them can be seen. Hypothetical gears (no physical
evidence) and the three lost gears the surviving trains force (m3, n1, n3, class reconstructed in
`Evidence.swift`) are drawn in a paler bronze (`EvidenceView.swift`), and the window's corner label says so.

![The mechanism from the back, 92 days after the epoch](back-gearing-3d.png)

*From the back, 205 BC August 12, 13:21 UT, the back plate left out (`--plates none`); the dark
bars are the back dials' pointers ([back-dials-3d.md](back-dials-3d.md)). In front is e3, the 223-tooth Saros gear with four
spokes, and behind it b1. The Metonic train runs up to n, with the Games dial's o1 and the
hypothetical Callippic gears beside it at the top. The Saros and Exeligmos trains run down to g,
h and i at the bottom. Between e3's spokes, nearer the viewer, are e6 and k2, the gear with
the slot, riding on e3.*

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
  e1 ~ b3 [F2006 Fig. 6; F2006-SN pp.20–22]. k1's axle sits on e3's first spoke, 26.0 mm from e
  (chosen); k2's 1.1 mm from k1's [F2006], straight out, away from e. That is the only way k2
  reaches e6: k2 ~ e6's pitch radii add up to 26.9 mm and e5 ~ k1's to 25.6, so k2's axis can be
  at most k1's distance + 1.1 mm from e. 26.0 mm leaves e5 ~ k1 0.40 mm loose and k2 ~ e6 0.20 mm.
  k1 turns on the table by the anomaly (e3 − e2, exact); the pin, 9.6 mm out, points back towards
  e at apogee, where it is farthest from k2's axis. k2's slot points at the pin, which is
  `PinAndSlot.correction` round from the pin's own direction, and k2 is fixed with its slot at
  its 12 o'clock. e6 turns on the table as far as k2 the other way (equal teeth), so
  e6 = e2 − correction; b3 = −e1 = −e6. Each gear is fixed at the angle that meshes it with its
  driver at the epoch, as for the fixed gears.
- **k1 and k2 drawn:** solid discs (spokes' openings would fall where the pin and slot are). The
  slot runs from 7.7 to 11.5 mm out from k2's axis, 1.6 mm wide; the pin is 1.0 mm across and
  runs from k1's middle to k2's back face, so it shows in the slot from the back. k1's axle runs
  forward to e3; k2's runs back through its bracket. All chosen.
- **What holds the table's parts** (step 8e, our interpretation: no paper shows either fitting,
  every size chosen; pale bronze, `LunarTable`): k2's bracket, a strip 2.4 mm wide and 0.5 mm
  thick, 0.2 mm behind k2 and the pin's end, from k2's axle straight out to 47.1 mm from e, the
  middle of e4's 4 mm rim; there a post 0.6 mm in radius runs forward past k2's edge to e4's back
  face. Four such posts, evenly round on the same circle, join e4's front face to e3's back face,
  where e3's rim is.
- **Depth** (`BackLayout.layerMiddles`): each of the ten layers of [F2008-SI Fig. 14] is as
  thick as its thickest gear, with a 0.4 mm gap after b1 and after each layer (chosen: not
  published; Fragment A packs five layers into about 8 mm [F2021-SI §5.5.2; FJ2012]). Gears share
  their layer's middle plane. The Main Plate takes a layer's place behind layer 2
  ([frame.md](frame.md), step 22). That puts b1's back face 21.6 mm from the back plate's front face.
  The back plate is 2.0 mm thick, taken as the inscribed back cover plate's "about two
  millimeters" [IAM2016 §5.1].
- **The front plates** (`FrontLayout.plateMiddle`) stand 1.0 mm in front of the long pillars'
  tops, the frontmost part on b1, and are 2.0 mm thick (both chosen). The Dial Plate's round
  cutout holds the front dial's ring display ([front-dial.md](front-dial.md)). From the front plates' face to the back
  plate's back is 61.3 mm, inside the case's "something more than 80 mm from front to back"
  [IAM2016 §1.1].
- **Spokes** (`SpokeLayout.back`, all chosen: no paper counts the back gears' spokes): four
  spokes for a gear whose root radius is 12 mm or more, so the gearing behind shows through;
  smaller gears, and k1 and k2, are solid discs. Rim, spoke width and hub scale with the gear. e4 shares its
  layer with e5 on the same axis, so it is a toothed ring with a 4 mm rim, held to e3 by four
  posts (step 8e), leaving room inside it for k1 and k2 (step 4b).
- **n1's teeth**: m2's measured teeth are shallow (root 3.7, tip 4.0 mm [F2021-SI Table S8]). A
  full module of tooth on the hypothetical n1 would reach below m2's root circle with the axes
  18 mm apart, so n1's tips stop 0.1 mm short of it (14.2 mm from n).
- **Shafts** (`BackLayout.shaft`, radius by axis `BackLayout.shaftRadius(of:)`): 1 mm in radius
  (chosen), except b's, the central arbor, 2.1 mm [FJ2012 §3.8; W2006 p.328]: it starts at b3's
  middle and runs on forward as one shaft to the Moon pointer ([front-dial.md](front-dial.md)).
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
- `Sources/Geometry/GearShape.swift` (`SpokeLayout.back`, rings, k2's slot), `PlateShape.swift`,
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
  and clear of every other gear and shaft in their layers, the pin clears e6's teeth, and k2's
  bracket stays in front of layer 8. `tableGearsFitTheirLayers`.
- `BackGearMeshTests/tableFixingsHitNothing` (step 8e): k2's bracket post and e4's posts on e4's
  rim and e3's, outside k2's teeth; the bracket a gap behind k2; each fixing's span running back
  to front; no gear of another axis and no shaft but e's within the fixings' circle at their
  depths, and every other gear on e inside it. Planting no gap between the bracket and k2 made it
  fail (one-off, step 8e).
- `ReadoutTests`: the `moon train` line at the epoch.
- `BackLayoutTests/gearsInDifferentLayersAreApartFrontToBack`: gears in different layers never
  touch front to back, and all lie behind b1 and in front of the back plate.
  `frontPlatesStandInFrontOfThePillars`.
- `ControlChannelTests/platesCommandShowsAndHidesThePlates`: all four plates, the ring display
  and the case shown at first, `plates none` changes the frame, `plates front,back,circular,display,main,case,dome`
  brings back the same frame,
  `plates side` is refused. `LaunchOptionsTests/allPlatesAreShownUnlessListed`, and refusals in
  `refusesWhatItCantDo`.
- `ReferenceImageTests`: front and back on 205 BC August 12, 13:21 UT, re-approved with the
  Moon's uneven train, again in step 5b with the back plate shown, and in step 6b with the front
  dial (owner, 2026-12-06), and in step 22 with the back 2.4 mm further away, in step 23a with the case round the plates, and
  the back again in step 23b with its walls 7.4 mm behind the back plate (owner, 2026-12-08).
- Each driven gear left at angle 0 instead of meshed: 10 pairs crossed, most at every moment; the
  layer gap planted as −0.3 mm: `gearsInDifferentLayersAreApartFrontToBack` failed 61 times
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

## Not checked

- The chosen spokes and front plate place against the CT of Fragment A. (The depths were
  measured on it on 2026-12-11: "Known limits".)
- Whether the teeth's flanks cross while both tips stay in gaps: the test checks the tips only.
- Where k1 and k2 really sit on e3, and how k2's axle and e4 are held: chosen, not measured on the CT.
- The bracket and posts were looked at from the back with the back plate hidden, in the window
  over the control channel (one-off, step 8e).
- How View → Plates looks and feels: by hand.

## Known limits

- The layers stand deeper than Fragment A's CT has them: 22.95 mm from b1's middle to the back
  plate's front face as drawn, about 16.2 mm on the CT, where the gears lie face to face and
  share depth (b2 spans both l1's and l2's). The order of the layers and the Main Plate's place
  and thickness agree. Each gear's depth: [research.md](../research.md#dimensions-and-rendering-references), "Depths and places on the CT"
  (measured 2026-12-11; step 33 moves the layers to these depths, owner, 2026-12-11). The 2021 animation spaces them more loosely
  than either: e3 about 14.5 mm behind b1's back face in an edge-on frame of Video S2, 12.2 as
  drawn, 9.2 on the CT.
- f1 is drawn at the 2006 table's size (tips 14.6 mm); on the CT its tips are 13.5 to 13.8 mm
  out and e and f 62.3 mm apart, which fits Table S8's f1 (the same place).
- k2's bracket and e4's posts are our interpretation: no paper shows how either was held.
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
- Layers spaced 0.4 mm, each as thick as its thickest gear; the plates 2.0 mm (step 4a).
- n1's tips cut back to clear m2's shallow roots rather than moving n or m, whose places are
  measured (step 4a).
- Four spokes for a root radius of 12 mm or more, solid below; e4 a ring (step 4a).
- Hypothetical gears in pale bronze, with a line in the window's label saying what it means
  (step 4a); since step 5b the label says "Pale parts", as the Callippic dial is pale too, and since step 7b "Pale and gray parts", for the front's gray hypothetical pointers.
- The named views 400 mm from b1, to fit the gearing (step 4a).
- k2's axis straight out from k1's, k1 26.0 mm from e: the only arrangement in which k2, 1.1 mm
  from k1 [F2006], still meshes e6; it leaves e5 ~ k1 0.40 mm and k2 ~ e6 0.20 mm loose
  (owner, 2026-12-06).
- k1 on e3's first spoke; k1 and k2 solid discs; the pin points back towards e at apogee (step 4b).
- k2's bracket and e4's posts always drawn, in pale bronze, as our interpretation, not a switch
  (owner, 2026-12-07); the pin shortened to k2's back face so the bracket can pass behind it
  (step 8e).
- Each back gear's angle is `BackGearAngles` (its arbor's turns plus a fixed starting angle);
  a change to a gear's teeth, axis or starting angle must keep `BackGearMeshTests` passing (teeth
  never cross). Layer depths are `BackLayout.layerMiddles`
  (`BackLayoutTests/gearsInDifferentLayersAreApartFrontToBack`).
- Arbor positions, gear layers and the back plate are in `BackLayout`, dial shapes and pointer
  directions in `BackDialLayout`; a moved axis or resized gear must keep `BackLayoutTests`
  passing (meshing distances, no collisions, everything on the plate).
- What holds the table's parts (k2's bracket, e4's posts) is in `LunarTable`; a change to the
  back layers or e-axis gears must keep `BackGearMeshTests/tableFixingsHitNothing` passing.
