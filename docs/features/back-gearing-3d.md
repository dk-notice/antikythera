# The back gearing in 3D

## What it does

Draws every gear behind b1 that turns about a fixed axis, with its teeth, in its layer, on the
axes placed in step 3a, each turned to where the date puts it. Meshing gears' teeth sit in each
other's gaps at every date. Each axis has a shaft. The back plate and the front plates can be
shown or hidden, so the gearing behind them can be seen. Hypothetical gears (no physical
evidence) are drawn in a paler bronze, and the window's corner label says so.

![The mechanism from the back, 92 days after the epoch](../../Tests/AppTests/References/back-quarter-year.png)

*From the back, 205 BC August 12, 13:21 UT. In front is e3, the 223-tooth Saros gear with four
spokes, and behind it b1. The Metonic train runs up to n, with the Games dial's o1 and the
hypothetical Callippic gears beside it at the top. The Saros and Exeligmos trains run down to g,
h and i at the bottom.*

## How to use it

```
.build/release/Antikythera --render back.png --date -204-08-12T13:21 --view back
.build/release/Antikythera --render covered.png --view back --plates back       # the back plate shown
.build/release/Antikythera --view back --plates front,back                      # the window, both plates shown
scripts/control.sh plates none                                                  # a running window: hide them
```

In the window: View → Plates, a checkbox for the front plate and one for the back. Both are
hidden unless asked for.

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
- **Depth** (`BackLayout.layerMiddles`): each of the ten layers of [F2008-SI Fig. 14] is as
  thick as its thickest gear, with a 0.4 mm gap after b1 and after each layer (chosen: not
  published; Fragment A packs five layers into about 8 mm [F2021-SI §5.5.2; FJ2012]). Gears share
  their layer's middle plane. That puts b1's back face 19.2 mm from the back plate's front face.
  The back plate is 2.0 mm thick, taken as the inscribed back cover plate's "about two
  millimeters" [IAM2016 §5.1].
- **The front plates** (`FrontLayout.plateMiddle`) stand 1.0 mm in front of the long pillars'
  tops, the frontmost part on b1, and are 2.0 mm thick (both chosen). The Dial Plate has a 9.0 mm
  hole for the output tubes, as the Circular Plate does. From the front plates' face to the back
  plate's back is 58.9 mm, inside the case's "something more than 80 mm from front to back"
  [IAM2016 §1.1].
- **Spokes** (`SpokeLayout.back`, all chosen: no paper counts the back gears' spokes): four
  spokes for a gear whose root circle is 12 mm or more, so the gearing behind shows through;
  smaller gears are solid discs. Rim, spoke width and hub scale with the gear. e4 shares its
  layer with e5 on the same axis, so it is a toothed ring with a 4 mm rim, held to e3 by fittings
  not drawn, leaving room inside it for k1 and k2 (step 4b).
- **n1's teeth**: m2's measured teeth are shallow (root 3.7, tip 4.0 mm [F2021-SI Table S8]). A
  full module of tooth on the hypothetical n1 would reach below m2's root circle with the axes
  18 mm apart, so n1's tips stop 0.1 mm short of it (14.2 mm from n).
- **Shafts** (`BackLayout.shaft`): 1 mm in radius, from an axis's frontmost gear to its backmost,
  or on to the back plate for an axis that carries a dial's pointer.
- **Drawing** (`MechanismScene`): each mesh is built once; for a date each gear is turned about
  its own axis and moved to its place. Surviving gears are `Material.bronze`, hypothetical ones
  `Material.paleBronze`.
- **The camera**: the named views stand 400 mm from b1's center, to fit the gearing, about 200 mm
  from the top of p1 to the bottom of h1 (300 mm fitted b1 alone).

## Files

- `Sources/Mechanism/BackGearAngles.swift`; `BackLayout.swift` (depths, shafts);
  `FrontLayout.swift` (the front plates' place); `GearSpec.swift` (n1's tip)
- `Sources/Geometry/GearShape.swift` (`SpokeLayout.back`, rings), `PlateShape.swift`,
  `ShaftShape.swift`
- `Sources/AntikytheraApp/MechanismScene.swift`, `Plate.swift`; `Viewer.swift`,
  `ControlCommand.swift`, `LaunchOptions.swift`, `AntikytheraApp.swift` (View → Plates, the label)
- `Sources/Renderer/Material.swift` (`paleBronze`)

## How it was checked

- `BackGearMeshTests/meshingTeethNeverCross`: at the epoch and 240 moments about 3,968 days apart
  from 500 BC to AD 2097, no tooth tip of either gear of a meshing pair lies inside the other's
  outline. It found n1's teeth cutting into m2's roots at 206 of the 241 moments, before n1's tips
  were shortened.
- `BackLayoutTests/gearsInDifferentLayersAreApartFrontToBack`: gears in different layers never
  touch front to back, and all lie behind b1 and in front of the back plate.
  `frontPlatesStandInFrontOfThePillars`.
- `ControlChannelTests/platesCommandShowsAndHidesThePlates`: `plates back,front` changes the
  frame, `plates none` brings back the same frame, `plates side` is refused.
  `LaunchOptionsTests/platesAreHiddenUnlessListed`, and refusals in `refusesWhatItCantDo`.
- `ReferenceImageTests`: front and back on 205 BC August 12, 13:21 UT, re-approved with the
  gearing (owner, 2026-12-06).
- Each driven gear left at angle 0 instead of meshed: 10 pairs crossed, most at every moment; the
  layer gap planted as −0.3 mm: `gearsInDifferentLayersAreApartFrontToBack` failed 61 times
  (one-off, step 4a).
- Rendered at 4800 × 3000 from the back and looked at close up: the teeth of each visible pair
  sit in each other's gaps (one-off, step 4a).
- The window driven over the control channel: a week after the epoch b1 and the Moon's gears had
  turned; `plates back` covered the gearing and `plates none` uncovered it (one-off, step 4a).

## Not checked

- The chosen depths, spokes and front plate place against the CT of Fragment A.
- Whether the teeth's flanks cross while both tips stay in gaps: the test checks the tips only.
- How View → Plates looks and feels: by hand.

## Known limits

- The Moon's uneven train (k1, k2, e6, e1 and b3) is not drawn yet (step 4b), but the shafts on
  the e and b axes already run through its layers.
- The plates are plain slabs: no spiral slots or dials (steps 5 and 6), no holes for the shafts.
- The front gearing (Strap, Circular Plate, the Sun, Moon and planet trains) isn't drawn (steps
  6 and 7).
- Teeth are even triangles at each gear's own module; gears of slightly different module mesh at
  the line of centers, not perfectly all round.

## Decisions

- Each gear, not each arbor, gets its own starting angle, so the pointers' starts stay as step 2
  set them (owner, 2026-12-06).
- Plates hidden by default until steps 5 and 6 put dials on them (owner, 2026-12-06).
- Layers spaced 0.4 mm, each as thick as its thickest gear; the plates 2.0 mm (step 4a).
- n1's tips cut back to clear m2's shallow roots rather than moving n or m, whose places are
  measured (step 4a).
- Four spokes for a root circle of 12 mm or more, solid below; e4 a ring (step 4a).
- Hypothetical gears in pale bronze, with a line in the window's label saying what it means
  (step 4a).
- The named views 400 mm from b1, to fit the gearing (step 4a).
