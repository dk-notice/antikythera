# Labels

## What it does

Stamps each gear's name, tooth count and source round its rim, like a modern maker's mark: a thin
inlay of darker metal in a plain industrial typeface, so nobody takes it for an ancient
inscription. Each label turns with its part, and is read from the side it faces: the back gears'
back faces from behind, their front faces from in front.

![The Saros train from the back, pulled apart: "f2 · 30 · Frag. A" on f2's face, "f1 · 53 · Frag. A" and "g1 · 54 · Frag. A" on their rims](labels.png)

The text comes from the model's own data, never typed in:

| Label | Means |
|---|---|
| `e3 · 223 · Frag. A` | e3, 223 teeth, survives in Fragment A |
| `o1 · 60 · Frag. B`, `q1 · 20 · Frag. C`, `r1 · 63 · Frag. D` | the three gears outside Fragment A |
| `m3 · 27 · recon.` | lost, but the surviving trains need it (reconstructed) |
| `n2 · 15 · hyp.` | hypothetical: no physical evidence |
| `Mercury 72 · hyp.` | a front gear, whose name already gives its teeth |

Where the full mark doesn't fit, a gear gets its name and teeth, then its name alone. With the
defaults every gear gets the full mark.

The plates and the long flat brackets carry their name and source too, in larger letters on the
plates, the Strap and the D-plate (up to 3 mm, readable without zooming close): `Back Plate · survives`, `Strap · recon.`,
`k2 bridge · survives`. A rectangular plate or a bracket has its label in a straight line; the round
plates (the Circular Plate and the Sub-Plate) have theirs round the rim, like a gear.

![The Circular Plate from the front, "Circular Plate · recon." round its rim; "gear 64 · hyp." on a gear in front of it](plate-labels.png)

| Part | Faces labelled |
|---|---|
| Back Plate | front (the one facing the gearing; the back carries the dials) |
| Dial Plate, both Parapegma Plates | back (the front carries the dial and, later, the inscriptions) |
| Circular Plate, Strap, D-plate, Sub-Plate bar, Venus bracket, k2 bridge, mean Sun bar, true Sun pin arm | both |
| Sub-Plate | front only (both are listed): the fixed 56, gear 52, gear 64 and the true Sun's 56 lie against its back |

The true Sun pin arm, a short crank, has room for its name alone. The back pointers' brackets,
a few millimeters of face with the pointer passing through them, have no label.

## How to use it

- In the window: View → Labels (⌥⌘L), or the Settings panel's Labels group. Kept between
  launches. Zoom in to read the gears': their letters are 0.6 to 1 mm tall; the plates' are up to
  3 mm.
- `scripts/control.sh labels on` (or `off`) for a window started with `--control`.
- `--labels on` for the window, `--render` and `--video`:

```
.build/release/Antikythera --render saros.png --date -204-05-12 --view back --train saros --explode 1 --labels on --size 3840x2400
```

Labels work with one train, the exploded view, the cutaway and the evidence view: a label is
drawn where its part is, so it is pulled apart, cut and left out with it, and tinted in the dark
shade of its part's tint.

## How it works

- **The text** is Mechanism's `GearLabel`: for each gear in `GearLabel.gears` (every gear the scene
  draws), its name (`Connections`' name, [connections.md](connections.md)), its teeth unless the
  name ends with them, and its source: the fragment from `Evidence.fragment(ofGear:)` for a
  surviving gear, else `recon.` or `hyp.` from its class in `Connections`, the same class the
  evidence view tints it by. `GearLabel.texts` gives up to three lengths, longest first (two where the name already gives the
  teeth, as `Mercury 72`).
- **The fit** is Geometry's `GearLabelShape.fit`. The letters' outlines come from Core Text in
  DIN Condensed Bold (it ships with macOS), the same text-as-geometry route as the eclipse glyphs
  (`LetteringShape`). They run clockwise round a circle, tops outward, the highest point
  0.25 mm inside the edge of the metal: the teeth's roots, or a crown gear's rim. A placement fits when every point along every letter's outline
  (at most 0.05 mm apart) is on metal with 0.25 mm to spare: inside the roots, clear of every hole
  in the face (spoke openings, slots, bores) and of what passes through the center. Nothing standing
  on a face is avoided by the fit; `GearLabelTests` checks that no label ends up under one. Tried in
  order: the longest text first, at capital heights 1.0, 0.8 and 0.6 mm, centered at 12, 6, 3 and
  9 o'clock; the first that fits is kept. A label sweeps at most half way round its gear.
- **The faces.** A flat gear is fitted on each face on its own; the back face's letters are
  mirrored so they read from behind. A crown gear (a1, q1) has teeth standing on its front, so only
  its back is labelled. The fixed 56 lies against the Sub-Plate it is riveted to, so only its back
  is labelled; b1 slides on its spacers, so only its front is (step 22); e4 lies on e3's back
  face, one piece with it, so only its back is (step 33). The other back gears' faces stand
  0.02 mm apart, room for both labels ([back-gearing-3d.md](back-gearing-3d.md), "Depth").
- **The inlay** is a slab 0.05 mm thick, its top 0.01 mm proud of the face and the rest sunk into
  the gear, so it never stands into a part pressed against it. Every slab is a closed mesh, as the
  cutaway needs ([cutaway-view.md](cutaway-view.md)).
- **The plates and brackets** are listed, with the faces to label, in Mechanism's `PartLabel`; the
  text is the part's `Connections` name and the same source word as a gear's. App's `PartLabels`
  finds what stands on each face from the drawn scene itself: every part reaching within 0.06 mm
  of the face, in the face's own frame, at the epoch and 101 BC and with each set of options that
  changes which parts are drawn. Geometry's `PartLabelShape` lays the face and those parts on a
  grid of square cells (0.05 to 0.2 mm, about 500 across the face within those limits) and places the letters' box,
  with the 0.25 mm margin, where every cell under it is free, nearest the middle of the face,
  along the face's longer side first. A round plate is fitted round its rim by `GearLabelShape`
  first, with the parts standing on it as boxes to keep clear of (a part whose box lies round the
  whole face, as the case's does, by its own triangles instead), tried both ways below; only where
  the rim has no room either way (the Sub-Plate's front, crossed by its bar) does it get a
  straight label, tried the same two ways.
- **Seen, not buried.** Each plate's or bracket's label is first fitted clear of what stands in
  front of its face too (any part up to 20 mm away on that side, as a box), so it isn't hidden
  under the gears; the parts the plate switches show and hide don't count. Only if the whole text
  fits nowhere in view is it fitted clear of what touches the face alone (for a round plate, on
  its rim before any straight label is tried).
- **Drawing.** Each place that draws gears (`MechanismScene`, `FrontGearTrains`, `FrontDial`,
  `CrankParts`) hands the App's `GearLabels` each gear's face: its mesh, holes and what passes
  through it. The labels are built the first time they are shown (about a second for all of them, gears, plates and brackets), and
  each gear's `ScenePart` carries its label's mesh. The label is drawn right after its gear with
  the same transform, in a darker shade of its material: bronze → dark bronze, pale bronze → dark
  pale bronze, blue steel → dark blue steel.

## Files

- `Sources/Mechanism/GearLabel.swift`: a gear's text. `Sources/Mechanism/PartLabel.swift`: the
  plates and brackets labelled, their faces and text.
- `Sources/Geometry/GearLabelShape.swift`: the fit round a rim and the inlay's mesh;
  `GearShape.outline` gives the face it is fitted to. `Sources/Geometry/PartLabelShape.swift`: the
  straight fit on a face's grid.
- `Sources/AntikytheraApp/GearLabels.swift`: each gear's face, the labels built and uploaded, the
  darker material. `Sources/AntikytheraApp/PartLabels.swift`: each plate's and bracket's face, what
  stands on it and in front of it, the labels built and uploaded. `ScenePart.label`;
  `MechanismScene.labelled`.
- The switch: `LaunchOptions` (`--labels`), passed on by `AntikytheraMain` (`--render`,
  `--video`) and `Movie.write`, `ControlCommand` (`labels`), `Viewer.labels`,
  `SavedSettings`, `SettingsPanel`, the View menu in `AntikytheraApp`.
- Tests: `Tests/MechanismTests/GearLabelTextTests.swift`, `Tests/AppTests/GearLabelTests.swift`,
  `Tests/AppTests/PartLabelTests.swift`.

## How it was checked

- `GearLabelTextTests/everyLabelComesFromTheGearsData`: every gear's full label starts with its
  name, gives its teeth, and ends with the source its `Connections` class gives.
- `GearLabelTests/everyGearIsLabelledOnEachFace`: every gear drawn has a face to label and the
  whole mark on each, but b0; a part that isn't a gear has none.
- `GearLabelTests/largeGearsCarryTheWholeMark`: b1, e3, d2, m1 and Mars's output gear carry the
  full mark at 1 mm.
- `GearLabelTextTests/eachPartLabelSaysNameAndSource`: a plate's text by class, and every listed
  part named in `Connections`.
- `PartLabelTests/everyListedFaceIsLabelled`: each listed face carries its part's whole text (the
  true Sun pin arm its name; the Sub-Plate's back none), and no unlisted face carries one.
- `PartLabelTests/largePlatesCarryLargeLetters`: the Back Plate, the Dial Plate and the Circular
  Plate at 2 or 3 mm.
- `PartLabelTests/circularPlateIsLabelledRoundItsRim`: with every plate and the case drawn, the
  Circular Plate's labels run round its rim. The case's box and rails, each one mesh round the
  whole plate, had left the round fit no room since step 23a, and the label had gone straight;
  such a part now keeps its own triangles out of the round fit instead of its box (step 24).
- `GearLabelTests/everyLabelIsOnItsGearAndClearOfOthers` (the plates' and brackets' labels too): drawn with every plate, at the epoch and
  101 BC with the defaults, then at 101 BC with each set of options that changes which parts are
  drawn, every point along each label's sunk underside (every 0.25 mm) is inside its own gear, and
  every point of its top is inside no other part. It found the fixed 56's front label buried in
  the Sub-Plate, and in step 22 b1's back label under its spacers, so b1 is labelled on its front
  only. Letting labels reach 1 mm past the roots made it fail (one-off, step 20b).
- `GearLabelTests/labelsGoWithTheirGears`: with one train, the evidence view and the exploded view
  and cutaway, each label is drawn right after its gear, in the same place, in a darker shade.
- `CutawayTests/everyDrawnMeshIsClosed` builds and checks the labels' meshes too.
- The switch: `LaunchOptionsTests/labelsAreOffUnlessAskedFor`, `refusesWhatItCantDo`,
  `ControlChannelTests` (`labels on` adds items to the scene, `labels off` takes them away),
  `SavedSettingsTests/everySettingComesBackAtTheNextLaunch`.
- Looked at in the window over the control channel: the Saros train from the back, pulled apart,
  and the front gearing close up; labels on the rims, the right way round from the side they face,
  dark against their gears (one-off, step 20b).
- Timed: the first frame with labels took 0.32 s to build every gear's label, later frames under
  1 ms more (one-off, step 20b). With the plates' and brackets' labels, a `--render` with labels
  took about 1.2 s longer than without (one-off, step 20c).
- Looked at in the window over the control channel: the front with the Circular Plate, then
  without it, and the back with and without the plates; each label on its part, the right way
  round, the Circular Plate's round its rim at the top (one-off, step 20c).

## Not checked

- Whether the labels read well at every zoom and angle: judged by eye on a few views only.
- How the pause of about a second on first showing the labels feels in the window.

## Known limits

- The letters are 0.6 to 1 mm tall, so they can only be read zoomed in: one train or the exploded
  view, close up. From a whole-machine view they are a fine line on each rim.
- b1's back has no label, against its spacers, nor e4's front, against e3. A back gear's label
  is hidden wherever the next gear, 0.02 mm away, covers it. (b0 had none, too small, until step 28 drew it at
  q1's measured size.)
- The frame (the Main Plate, b1's brackets, the spacers), the case and its fixings, and the
  covers have no label: none is in `PartLabel`'s list.
- On the smallest gears the mark sweeps up to half way round.
- The first frame with labels on builds them all: about a second.
- A label is kept out from behind parts up to 20 mm in front of its face only; one farther off
  can still cover part of it (the Dial Plate's, seen from behind).
- The Sub-Plate's back and the back pointers' brackets have no label.

## Decisions

- The plates' labels are fitted clear of the dials' words in both languages, so a label stays put
  when the lettering changes ([english-lettering.md](english-lettering.md), step 27h).
- A maker's mark round the rim, in DIN Condensed Bold, a dark inlay of the gear's own metal, on
  both faces, the text shortened where it can't fit (owner, 2026-12-08, step 20b proposal).
- Label tests (one per face, text from the data, on its own metal, inside no other part) replace
  the first plan's test that every part has a name, a train and a source, since plates belong to
  no train and no part holds sources (owner, 2026-12-08).
- Kept between launches, off by default, like the evidence view (owner, 2026-12-08).
- Inlaid, 0.04 mm sunk and 0.01 mm proud, not standing on the face: a part pressed against the
  face hides it rather than being pierced by it (step 20b).
- Plates and long flat brackets labelled too, on the faces that look onto the gearing only; up to
  3 mm letters on the plates (owner, 2026-12-08, step 20c proposal). The round plates round their
  rim, like a gear (owner, 2026-12-08).
- A plate's label is placed where it can be seen before anywhere else on its face, as one buried
  under the gears was found unreadable (step 20c).
- Screen callouts with leader lines (readable at any zoom) were considered and parked in
  `docs/ideas.md`: with about 70 gears they would crowd the view (step 20b).
- Every gear the scene draws is in `GearLabel.gears` and hands its face (mesh, holes, what passes
  through it) to `GearLabels` where it is drawn; its label's text comes only from `GearLabel`
  (`Connections`' name and class, `Evidence.fragment`). A new gear, or a part placed against a
  gear's face, must keep `GearLabelTests` passing (each label on its own metal, inside no other
  part); a face pressed against something gets no label (`GearLabels.Face.faces`, as the fixed
  56's front). No gear is too small for one since step 28 drew b0 at q1's measured size
  (`GearLabelTests.unlabelled`, empty, lists any that are).
- The plates and brackets labelled, and on which faces, are listed in `PartLabel`; `PartLabels`
  finds what stands on and in front of each face from the drawn scene, at `PartLabels.moments`
  with each of `PartLabels.optionSets` (the label tests use the same lists). A part added against
  a labelled face must keep `PartLabelTests` and
  `GearLabelTests/everyLabelIsOnItsGearAndClearOfOthers` passing.
