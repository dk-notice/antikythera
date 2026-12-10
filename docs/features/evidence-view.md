# The evidence view

## What it does

It shows how much of the machine is evidence and how much is reconstruction. Two switches:

- **Tint by evidence** colors every part by its class:
  - **bronze**: it survives, at least in part, in the fragments (the 30 surviving gears, the back
    plate, the Dial Plate, the calendar ring, the pillars, Fragment D's parts, Spoke D's block,
    b1's central disk and spoke rivets and Spoke C's raised flat, the Main Plate with b1's brackets
    and spacers and d2's spacer, the crank's axle, the wooden case and the Main Plate's battens,
    the Parapegma Plates and their rivets, the Dial Plate's lower left catch and the upper right
    bearing, the Front Cover's plate, the Back Cover and its bottom right catch, the Metonic pointer, and the Exeligmos pointer,
    whose hub survives);
  - **blue steel**: it is lost, but the evidence requires it (m3, n1 and n3, the Strap and the
    Circular Plate, the arbors behind b1, the Saros and Games pointers and the spiral pointers'
    hubs, the calendar ring's peg, the Date tube, the Date and Moon pointers, the rails behind the Parapegma
    Plates, the Front Cover's moulding, the other catches and bearings, and the inscriptions'
    restored letters);
  - **pale**: it is hypothetical, with no physical evidence (the planets' and the true Sun's
    gearing and rings with their arbors and tubes, the Dragon Hand, the Callippic gearing, the
    lunar-day pointer, the crank's knob, the fixings added in step 8e, the rings' markings and
    the Earth's dome).

  The engraving takes its part's class too: surviving markings keep their dark engraving color,
  the hypothetical ones (the planet rings' marks, the true Sun's eclipse limits) turn gray. And the
  tint adds the letters the editors restore in the four long inscriptions (the Back Plate
  Inscription, its wholly lost line 0 included, the Back Cover's, the Front Cover's and the
  Parapegma), in dark blue, each in the place the lost letter had, beside the surviving ones.
  Without the tint they aren't drawn.
- **Hide hypothetical parts** (the evidence-only preset) leaves every pale part out. The front is
  left with the Date and Moon pointers on the Date ring. This is how the Thessaloniki team's
  models show the machine: only what is proven [AUTH2019].

The two work together or apart. With both off every part looks as it always has; only the
corner label's wording changed (Known limits).

![The back with the plates hidden, tinted](evidence-back.png)

## How to use it

- In the window: View → Tint by Evidence and View → Hide Hypothetical Parts, or the Evidence group
  in the Settings panel. The label in the corner gives the key.
- The command line, for the window, `--render` and `--video`: `--evidence on|off` and
  `--hypothetical shown|hidden`.

  ```
  .build/release/Antikythera --render evidence.png --date -204-05-12 --view back --plates front,circular,display --evidence on
  .build/release/Antikythera --render proven.png --date -204-05-12 --evidence on --hypothetical hidden
  ```
- The control channel: `evidence on|off` and `hypothetical shown|hidden`.

## How it works

Every drawn part is a `ScenePart`: its draw item, its name and its class (`Evidence`), which it
takes from its name's entry in Mechanism's `Connections` ([connections.md](connections.md)); a
name missing there counts as hypothetical, and `ConnectionAuditTests` fails. The scene builds the
full list of parts. `EvidenceView` then turns it into draw items: it drops the hypothetical ones
if they are hidden, and with the tint on it swaps each metal material, and the wood of parts
that don't survive, for its class's color: the surviving case keeps its wood, the reconstructed
rails turn blue steel. A dark pointer gets the class's dark shade, so it still shows against its
plate.

The classes are in Mechanism (`Evidence`), with a source for each, and the App holds none of its
own:

- A gear survives if it is one of the 30 in [F2021-SI Table S8]. It is reconstructed if the
  surviving trains need it: m3 (Saros) and n1 (Metonic), gearing the 2021 authors call "forced
  by the data" [F2021-SI §1.2], and n3, which turns the surviving o1 of the Games dial
  [F2008-SI p.22]. Every other lost gear is hypothetical, the Callippic train included.
- Every other part has a kind (`Evidence.Part`) and a class for that kind. A part counts as
  surviving if any piece of it survives. A part whose survival no source here confirms is
  reconstructed, never surviving.

The tint gives a reconstructed or hypothetical engraving its class's dark shade (dark blue steel,
dark pale bronze) and leaves a surviving one, the stones and the golden and phase spheres in their
own colors.

The restored letters: each inscription types a restored letter as a small letter
(`InscriptionLetter.isRestored`), and its `lettering(drawing:)` lays out either its surviving
letters or its restored ones, in capitals, in the same places. The scene builds one mesh of
restored letters per inscription ("Back Plate Inscription, restored" and so on, classed
reconstructed in `Connections`) and adds it only when the tint is on
(`MechanismScene.parts(restored:)`). The plate labels are fitted clear of them either way.

## Files

- `Sources/Mechanism/Evidence.swift`: the three classes, the surviving and forced gears, and
  each other kind of part with its class and source.
- `Sources/AntikytheraApp/ScenePart.swift`: a draw item with its name and class.
- `Sources/Mechanism/Connections.swift`: each drawn part's name with its class (step 15).
- `Sources/AntikytheraApp/EvidenceView.swift`: the two switches, the tint and the legend.
- `Sources/Renderer/Material.swift`: `blueSteel` and `darkBlueSteel`.
- Each part is named where it is drawn (`MechanismScene`, `FrontDial`, `FrontGearTrains`,
  `CircularPlate`, `CrankParts`, `BackDialPointers`), and its class comes from that name's entry
  in `Connections` (since step 15).

## How it was checked

- `EvidenceTests`: 30 gears survive, each a gear of the model; a gear survives exactly when it is
  measured (not `GearSpec.hypothetical`); only m3, n1 and n3 are reconstructed among the gears,
  and every front gear but r1 (which survives) is hypothetical; the named parts have the classes their sources
  give.
- `EvidenceViewTests`: with every plate shown, at two dates, each with the default settings and
  with the lunar ring and the Dragon Hand, no bronze part is hypothetical and no pale part
  survives, and the pale reconstructed parts number six per scene (m3, n1, n3, the Strap, the Circular Plate and the Date tube; the test counts them,
  it doesn't name them); hiding drops exactly the
  hypothetical parts and nothing else; the tint gives each metal part its class's color, keeps
  the case's wood where it survives and turns the reconstructed Parapegma rails blue, gives each
  engraving its class's shade (a surviving one unchanged, the restored letters dark blue), and
  leaves other materials alone; `restoredLettersOnlyWithTheTint`: the four restored-letter parts
  are drawn exactly when the tint is on, with or without hiding, and are reconstructed; `--render`
  with either switch draws a different frame, and with both off the same frame.
- Each inscription's `eachLetterStandsInItsPlace` runs with and without the restored letters,
  and its placement and clearance tests (on the plate or cover, clear of the dials, rivets and
  catches, letters not touching, bars over their own letters) cover the restored ones too; so do
  `LetteringFontTests`, `CutawayTests/everyDrawnMeshIsClosed`, the exploded view's layer test and
  `ConnectionAuditTests` (step 27e).
- `EvidenceTests`, `ConnectionAuditTests`: the surviving catches named apart, bronze; the other
  catches and bearings reconstructed.
- `ControlChannelTests/leapStepStepRingAndMoonPhaseCommands`: the `evidence` and
  `hypothetical` commands over the socket, and the refused forms.
- `LaunchOptionsTests/evidenceViewIsOffUnlessAskedFor`, and `refusesWhatItCantDo` for
  `--evidence` with `--readout` and `--layout` and `--hypothetical` with `--glyphs`.
- `ReferenceImageTests`: the stored frames are unchanged, so the plain look is the same as before.
- Front, back and side frames at the epoch were rendered with the tint, and with the
  hypothetical parts hidden, and looked at. A first version left the Date ring floating with
  nothing holding it; the Strap, the Circular Plate and the Date tube were moved from
  hypothetical to reconstructed (one-off, step 11).

## Not checked

- The colors by eye on a real screen, and the menu and panel toggles by hand.
- Each part's class against the fragments themselves. The classes come from the sources cited in
  `Evidence.swift`, not from the CT scans.

## Known limits

- A part that survives only in pieces is tinted whole, such as the back plate, the Main Plate, the
  Dial Plate, the Parapegma Plates, the calendar ring, the pillars, the case and its battens, the
  catches, the covers, the Metonic and Exeligmos pointers. Showing exactly which pieces survive is the "fragments in place" idea
  ([ideas.md](../ideas.md)).
- The dials' scales, names and glyphs on surviving plates are not split into surviving and
  reconstructed parts: that is step 27f (`docs/plan.md`). Only the four long inscriptions show
  their restorations.
- Restored text that doesn't fit: the Back Plate's line 0 stands 5.8 mm above IJ2019's drawn
  place for it, and four Front Cover lines are narrowed to fit their restored endings
  ([front-cover-inscription.md](front-cover-inscription.md)); step 27g re-sets the inscriptions
  as a whole. The Callippic Scale is hidden with
  the hypothetical parts.
- In the plain look, m3, n1, n3, the Strap, the Circular Plate and the Date tube are pale, though
  they are reconstructed, not hypothetical. The plain legend says "hypothetical or inferred".
- With hypothetical parts hidden, k2 and e4 lose the fixings that hold them (step 8e's), and the
  Date ring's tube stands alone on the Circular Plate.
- Fragment C holds q1 and remains of the Moon's phase device [W2006], but the Moon pointer and
  phase sphere are classed reconstructed: no source here confirms which pieces survive.

## Decisions

- **A view setting, not a reconstruction option** (owner, 2026-12-07): it moves no gear and
  changes no reading, so it sits beside the plates setting, not in `ReconstructionOptions`, unlike
  the plan's first wording.
- **The classes live in Mechanism** (owner, 2026-12-07), with sources, so the App decides no class
  of its own and a test can check them against the gear tables.
- **Three classes, after F2021-SI's grades** (step 11): "forced by the evidence", "strongly
  indicated" and "hypothetical additions" [F2021-SI §1.2]. The Venus and Mercury trains, "strongly
  indicated", stay hypothetical, as the app has drawn them since step 7.
- **The plain look is unchanged** (step 11): every part keeps its Part 1 material, and only the
  tint uses the classes, so no stored reference image changed.
- **Restored letters only with the tint** (owner, 2026-12-10): the plain look shows what survives,
  as before; the tint adds the editions' restorations in blue, the class "reconstructed". A lost
  letter nobody restores stays blank. (Step 27e.)
- **The catches by corner** (step 27e): the surviving Dial Plate catch is the lower left one, as
  IAM2016 §3.9 says; the bearing at its lower left, a rivet hole and a "vestigial feature" the
  edition calls "suitably positioned", is not counted as surviving. The Back Cover's bottom right
  catch stays surviving though IAM2016 §5.2 doubts the piece is the cover's.
