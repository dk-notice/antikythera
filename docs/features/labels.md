# Gear labels

## What it does

Stamps each gear's name, tooth count and source round its rim, like a modern maker's mark: a thin
inlay of darker metal in a plain industrial typeface, so nobody takes it for an ancient
inscription. Each label turns with its gear, and is read from the side it faces: the back gears'
back faces from behind, their front faces from in front.

![The Saros train from the back, pulled apart: "l1 · 38 · Frag. A" and "g1 · 54 · Frag. A" on their rims](labels.png)

The text comes from the model's own data, never typed in:

| Label | Means |
|---|---|
| `e3 · 223 · Frag. A` | e3, 223 teeth, survives in Fragment A |
| `o1 · 60 · Frag. B`, `q1 · 20 · Frag. C`, `r1 · 63 · Frag. D` | the three gears outside Fragment A |
| `m3 · 27 · recon.` | lost, but the surviving trains need it (reconstructed) |
| `n2 · 15 · hyp.` | hypothetical: no physical evidence |
| `Mercury 72 · hyp.` | a front gear, whose name already gives its teeth |

Where the full mark doesn't fit, a gear gets its name and teeth, then its name alone. With the
defaults every gear gets the full mark but b0, the phase device's 2.6 mm gear, which gets none.

## How to use it

- In the window: View → Gear Labels (⌥⌘L), or the Settings panel's Labels group. Kept between
  launches. Zoom in to read them: the letters are 0.6 to 1 mm tall.
- `scripts/control.sh labels on` (or `off`) for a window started with `--control`.
- `--labels on` for the window, `--render` and `--video`:

```
.build/release/Antikythera --render saros.png --date -204-05-12 --view back --train saros --explode 1 --labels on --size 3840x2400
```

Labels work with one train, the exploded view, the cutaway and the evidence view: a label is
drawn where its gear is, so it is pulled apart, cut and left out with it, and tinted in the dark
shade of its gear's tint.

## How it works

- **The text** is Mechanism's `GearLabel`: for each gear in `GearLabel.gears` (every gear the scene
  draws), its name (`Connections`' name, [connections.md](connections.md)), its teeth unless the
  name ends with them, and its source: the fragment from `Evidence.fragment(ofGear:)` for a
  surviving gear, else `recon.` or `hyp.` from its class in `Connections`, the same class the
  evidence view tints it by. `GearLabel.texts` gives the three lengths, longest first.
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
  is labelled.
- **The inlay** is a slab 0.05 mm thick, its top 0.01 mm proud of the face and the rest sunk into
  the gear, so it never stands into a part pressed against it. Every slab is a closed mesh, as the
  cutaway needs ([cutaway-view.md](cutaway-view.md)).
- **Drawing.** Each place that draws gears (`MechanismScene`, `FrontGearTrains`, `FrontDial`,
  `CrankParts`) hands the App's `GearLabels` each gear's face: its mesh, holes and what passes
  through it. The labels are built the first time they are shown (about 0.3 s for all of them), and
  each gear's `ScenePart` carries its label's mesh. The label is drawn right after its gear with
  the same transform, in a darker shade of its material: bronze → dark bronze, pale bronze → dark
  pale bronze, blue steel → dark blue steel.

## Files

- `Sources/Mechanism/GearLabel.swift`: the text.
- `Sources/Geometry/GearLabelShape.swift`: the fit and the inlay's mesh; `GearShape.outline` gives
  the face it is fitted to.
- `Sources/AntikytheraApp/GearLabels.swift`: each gear's face, the labels built and uploaded, the
  darker material; `ScenePart.label`; `MechanismScene.labelled`.
- The switch: `LaunchOptions` (`--labels`), passed on by `AntikytheraMain` (`--render`,
  `--video`) and `Movie.write`, `ControlCommand` (`labels`), `Viewer.labels`,
  `SavedSettings`, `SettingsPanel`, the View menu in `AntikytheraApp`.
- Tests: `Tests/MechanismTests/GearLabelTextTests.swift`, `Tests/AppTests/GearLabelTests.swift`.

## How it was checked

- `GearLabelTextTests/eachLabelSaysNameTeethAndSource`: the three kinds of source, the four
  fragments, a name that already gives its teeth.
- `GearLabelTextTests/everyLabelComesFromTheGearsData`: every gear's full label starts with its
  name, gives its teeth, and ends with the source its `Connections` class gives.
- `GearLabelTests/everyGearIsLabelledOnEachFace`: every gear drawn has a face to label and the
  whole mark on each, but b0; a part that isn't a gear has none.
- `GearLabelTests/largeGearsCarryTheWholeMark`: b1, e3, d2, m1 and Mars's output gear carry the
  full mark at 1 mm.
- `GearLabelTests/everyLabelIsOnItsGearAndClearOfOthers`: drawn with every plate, at the epoch and
  101 BC with the defaults, then at 101 BC with each set of options that changes which parts are
  drawn, every point along each label's sunk underside (every 0.25 mm) is inside its own gear, and
  every point of its top is inside no other part. It found the fixed 56's front label buried in
  the Sub-Plate. Letting labels reach 1 mm past the roots made it fail (one-off, step 20b).
- `GearLabelTests/labelsGoWithTheirGears`: with one train, the evidence view and the exploded view
  and cutaway, each label is drawn right after its gear, in the same place, in a darker shade.
- `CutawayTests/everyDrawnMeshIsClosed` builds and checks the labels' meshes too.
- The switch: `LaunchOptionsTests/labelsAreOffUnlessAskedFor`, `refusesWhatItCantDo`,
  `ControlChannelTests` (`labels on` adds items to the scene, `labels off` takes them away),
  `SavedSettingsTests/everySettingComesBackAtTheNextLaunch`.
- Looked at in the window over the control channel: the Saros train from the back, pulled apart,
  and the front gearing close up; labels on the rims, the right way round from the side they face,
  dark against their gears (one-off, step 20b).
- Timed: the first frame with labels took 0.32 s to build every label, later frames under 1 ms
  more (one-off, step 20b).

## Not checked

- Whether the labels read well at every zoom and angle: judged by eye on a few views only.
- How the 0.3 s pause on first showing the labels feels in the window.

## Known limits

- The letters are 0.6 to 1 mm tall, so they can only be read zoomed in: one train or the exploded
  view, close up. From a whole-machine view they are a fine line on each rim.
- b0 has no label: 2.6 mm to its roots, with a bore 3.2 mm across.
- On the smallest gears the mark sweeps up to half way round.
- Only gears are labelled. Plates and brackets with a flat face are step 20c, if wanted.
- The first frame with labels on builds them all: about 0.3 s.

## Decisions

- A maker's mark round the rim, in DIN Condensed Bold, a dark inlay of the gear's own metal, on
  both faces, the text shortened where it can't fit (owner, 2026-12-08, step 20b proposal).
- Label tests (one per face, text from the data, on its own metal, inside no other part) replace
  the first plan's test that every part has a name, a train and a source, since plates belong to
  no train and no part holds sources (owner, 2026-12-08).
- Kept between launches, off by default, like the evidence view (owner, 2026-12-08).
- Inlaid, 0.04 mm sunk and 0.01 mm proud, not standing on the face: a part pressed against the
  face hides it rather than being pierced by it (step 20b).
- Screen callouts with leader lines (readable at any zoom) were considered and parked in
  `docs/ideas.md`: with about 70 gears they would crowd the view (step 20b).
