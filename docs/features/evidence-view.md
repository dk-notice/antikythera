# The evidence view

## What it does

It shows how much of the machine is evidence and how much is reconstruction. Two switches:

- **Tint by evidence** colors every part by its class:
  - **bronze**: it survives, at least in part, in the fragments (the 30 surviving gears, the back
    plate, the Dial Plate, the calendar ring, the pillars, Fragment D's parts with their arbor and rivets, Spoke D's block,
    b1's central disk and spoke rivets, Spoke C's raised flat and bearing ring, the Main Plate with b1's brackets
    and spacers and d2's spacer, k2's bridge and its lug, k1's pin, the fixed tube through b1, the central arbor, the wooden case and the Main Plate's battens,
    the Moon phase cylinder,
    the Parapegma Plates and the lower one's rivet, the Dial Plate's lower left catch and the upper right
    bearing, the Front Cover's plate, the Back Cover and its bottom right catch, the Metonic pointer with its arbor's end, head cap and bracket, and the Exeligmos pointer,
    whose hub survives);
  - **blue steel**: it is lost, but the evidence requires it (m3, n1 and n3, the Strap and the
    Circular Plate, the arbors behind b1, the crank's axle, the upper Parapegma Plate's rivet, the Saros and Games pointers, the Saros pointer's head cap,
    bracket and arbor's end and both brackets' pins, the pillars' retaining pins, the cross pin of Fragment D's arbor and the pin through Spoke D's block, the calendar ring's peg, the Date tube, the Date and Moon pointers, the Moon phase cylinder's spacer, the rails behind the Parapegma
    Plates, the Front Cover's moulding, the other catches and bearings, the inscriptions'
    restored letters, the dials' lost markings and the sink's floor round the lost holes);
  - **pale**: it is hypothetical, with no physical evidence (the planets' and the true Sun's
    gearing and rings with their arbors and tubes, the Dragon Hand, the Callippic gearing with its two arbors, the
    lunar-day pointer, the crank's knob, the front's fixings added in step 8e, the rings' markings, the
    Earth's dome, and Carman & Di Cocco's phase gears with their pin, stud and bridge).

  The engraving takes its part's class too: surviving markings keep their dark engraving color,
  the hypothetical ones (the planet rings' marks, the true Sun's eclipse limits) turn gray. And the
  tint adds the letters the editors restore in the four long inscriptions (the Back Plate
  Inscription, its wholly lost line 0 included, the Back Cover's, the Front Cover's and the
  Parapegma), in dark blue, each in the place the lost letter had, beside the surviving ones; in
  English, each inscription's restored words as its translation brackets them (steps 27i, 27j).
  Without the tint they aren't drawn.

  The dials' markings, always drawn whole, show with the tint what survives on the fragments,
  letter by letter and stroke by stroke: the letters the editions read keep their dark engraving,
  the dials' other letters and the front scales' other strokes are dark blue (the back spirals'
  lines stay as they are: Known limits). On the back, the Metonic months and years read on Fragment B (75 cells, many only in
  part, cell 1's ΦΟΙΝΙΚΑΙΟΣ with its ΟΙΝΙ restored), the skipped-day numbers read inside its
  innermost turn, the 20 eclipse glyphs read on Fragments A, E and F (a line the edition can't
  read is blue, as cell 61's index letter), the Games dial whole but one restored Θ, and the
  Exeligmos dial's numbers. On the front, the zodiac's strokes from 164° to 252° (Virgo 14° to
  Sagittarius 12°) with Virgo's ΕΝΟΣ, ΧΗΛΑΙ, ΣΚΟΡΠΙΟΣ, Sagittarius's ΤΟΞ and the index letters;
  the calendar ring's day marks from Pachon 3 to Epeiph 21 with the names ΠΑΧΩΝ, ΠΑΥΝΙ and
  ΕΠΕΙΦ; and the floor round the 81 holes that show in the CT under the ring (blue steel round
  the rest).
- **Hide hypothetical parts** (the evidence-only preset) leaves every pale part out. The front is
  left with the fixed tube and the central arbor, the Date ring and pointer and the Moon phase cylinder with its pointer and sphere;
  on the back, arbor p and the Callippic dial's arbor go with their gears. This is how the Thessaloniki team's
  models show the machine: only what is proven [AUTH2019].

The two work together or apart. With both off every part has its plain material.

![The back with the plates hidden, tinted](evidence-back.png)

(`--render evidence-back.png --date -204-05-12 --view back --plates front,circular,display --evidence on --size 800x600`.)

![The back dials tinted: the readings dark, the rest blue](evidence-dials.png)

(Captured from the window, started with `--control --defaults --date -204-05-12`: `view back`,
`evidence on`, `camera 180 25 400 0 -30 0`, `capture <absolute path.png>`; the frame cropped to 4:3 about its
middle and scaled to 800 × 600.)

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
- The classes a reader might not expect (step 45):
  - **The crank's axle is reconstructed.** Only its socket is left, and that is a1's: "only the
    keyway for the input remains" [FJ2012 §1.4.1], a rectangular hole through a1, 5.6 mm by
    7.4 mm [P1974 p.27].
  - **The fixed tube survives.** Wright "observed that b1 turns on a bearing attached to a
    central pipe, fixed to the Main Plate" [FJ2012 §3.5], and the 2021 authors find "clear
    evidence for this in Fragment A" [F2021-SI §6.2.6].
  - **The central arbor survives:** its back end is in Fragment A, about 4.0 mm across
    [W2006 p.328].
  - **k1's pin survives:** it "can just be seen" on Fragment A's back face [FJ2012 Fig. 9].
  - **Arbor p and the Callippic dial's arbor are hypothetical:** an arbor is, when every gear
    on it is.
  - **One Parapegma rivet survives,** the lower plate's, in Fragment 20 [IAM2016 §3.9]
    ("Parapegma rivet, lower plate"); the upper plate's ("Parapegma rivet") is reconstructed.

The tint gives a reconstructed or hypothetical engraving its class's dark shade (dark blue steel,
dark pale bronze) and leaves a surviving one, the stones, the golden sphere with its rays and the phase sphere in
their own colors.

The restored letters: each inscription types a restored letter as a small letter
(`InscriptionLetter.isRestored`), and its `lettering(drawing:)` lays out either its surviving
letters or its restored ones, in capitals, in the same places. The scene builds one mesh of
restored letters per inscription ("Back Plate Inscription, restored" and so on, classed
reconstructed in `Connections`) and adds it only when the tint is on
(`MechanismScene.parts(restored:)`). The plate labels are fitted clear of them either way.

The dials' markings (step 27f): `MarkingEvidence` holds the editions' readings, typed as the
long inscriptions are (a capital read, a small letter restored, all of a cell's lines run
together): the Metonic cells [IAM2016 §4.4 i], the skipped days (ii), the Games dial's one
restored letter (iii), the glyphs' Σ, Η and index letter (iv), the signs' names [IAM2016 §3.4]; and
the front's surviving stretches: zodiac degrees 164–252 and calendar marks 3 to 81 counted from
Pachon's first [CE2019 §2, Figs. 6–7; IAM2016 §3.4], and 81 holes. The holes are placed from
CE2019's note that hole 3 lies under day mark 3, at longitude 168.2° as worked out from ECT2010
Table 1 (169° at day mark 3.76, 170° at 4.69):
the model's hole nearest that longitude is the fragment's hole 3, and the 81 run on from two
before it. Each `Lettering` carries the places of its lost letters (`lost`), set where the line is
laid out; `LetteringShape` lays out the whole line and draws all its letters, only the surviving
ones or only the lost ones, so the two halves sit exactly where the whole line does. The scene
draws each marking as two parts, the surviving half under its old name ("Zodiac Scale", "eclipse
glyphs") and the lost half as "…, reconstructed" (class `lostMarkings`); the sink's floor is split
round the holes the same way ("Dial Plate holes, reconstructed"). Both halves are always drawn in
the same material, so the plain look is exactly as before. The Saros dial's fiducial marks are
split likewise: the one read at 3 o'clock is part of "back dial scales", the three presumed ones
are "Saros fiducial marks, reconstructed" [J2020 §2] (step 37).

## Files

- `Sources/Mechanism/Evidence.swift`: the three classes, the surviving and forced gears, and
  each other kind of part with its class and source.
- `Sources/AntikytheraApp/ScenePart.swift`: a draw item with its name and class.
- `Sources/Mechanism/Connections.swift`: each drawn part's name with its class (step 15).
- `Sources/AntikytheraApp/EvidenceView.swift`: the two switches, the tint and the legend.
- `Sources/Renderer/Material.swift`: `blueSteel` and `darkBlueSteel`.
- `Sources/Mechanism/MarkingEvidence.swift`: the dials' readings and the front's surviving
  stretches, with their sources (step 27f); `Lettering.lost` in `GlyphMarks.swift`, and
  `LetteringShape.Letters` for drawing a line's surviving or lost letters.
- Each part is named where it is drawn (`MechanismScene`, `FrontDial`, `FrontGearTrains`,
  `CircularPlate`, `CrankParts`, `BackDialPointers`), and its class comes from that name's entry
  in `Connections` (since step 15).

## How it was checked

- `EvidenceTests`: 30 gears survive, each a gear of the model; a gear survives exactly when it is
  measured (not `GearSpec.hypothetical`); only m3, n1 and n3 are reconstructed among the gears,
  and every front gear but r1 (which survives) is hypothetical; the named parts have the classes their sources
  give; an arbor is hypothetical exactly when every gear on it is; and nothing that survives is
  held by a hypothetical part, but q1 on the 2021 rod. `EvidenceViewTests/theSurvivingRivetIsTheLowerPlates`:
  the rivet named as surviving is drawn below the dial.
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
- `MarkingEvidenceTests` (step 27f): each Metonic reading's capitals are the letters the model
  engraves in that cell, so a month in the wrong cell fails; the lost letters are exactly the
  readings' small letters, and a cell not read is lost whole; each skipped day and glyph read
  agrees with the model's; the small dials survive but year 3's Θ; the zodiac's strokes survive at
  164° and 252° and not at 163° or 253°, its groove split into two parts that make the circle; the
  signs' and months' names as read; the ring's marks from Pachon 3 to Epeiph 21, Payni whole; 81
  holes in one run, the third nearest 168.2°, on either ring. `MarkingSplitTests`: for every dial
  line, the surviving and lost halves' outlines together are exactly the whole line's, and a bar
  goes with its letter. `EvidenceViewTests/lostMarkingsShowBlueWithTheTint`: each marking's two
  halves drawn, the lost one reconstructed, the same material in the plain look and dark blue with
  the tint; the Saros dial's three presumed fiducial marks likewise; the floor round the lost
  holes blue steel. `ReferenceImageTests` passed unchanged.
- Front and back frames at the epoch were rendered with the tint and looked at close up: cell 1's
  Φ and ΚΑΙΟΣ dark with ΟΙΝΙ blue, the Saros glyphs mostly blue, the Exeligmos numbers dark,
  Libra's name and strokes dark and ΘΩΘ blue (one-off, step 27f).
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
  hypothetical parts hidden, and looked at. The Strap, the Circular Plate and the Date tube are
  classed reconstructed, not hypothetical, so the Date ring isn't left floating with nothing
  holding it (one-off, step 11).

## Not checked

- The colors by eye on a real screen, and the menu and panel toggles by hand.
- Each part's class against the fragments themselves. The classes come from the sources cited in
  `Evidence.swift`, not from the CT scans.

## Known limits

- A part that survives only in pieces is tinted whole, such as the back plate, the Main Plate, the
  Dial Plate (all but its sink's floor, split round the holes), the Parapegma Plates, the calendar ring, the pillars, the case and its battens, the
  catches, the covers, the Metonic and Exeligmos pointers. Showing exactly which pieces survive is the "fragments in place" idea
  ([ideas.md](../ideas.md)).
- The back spirals' grooves and cell dividers keep their engraving color whole (classed surviving): no source found lists which
  cells of the scales survive (IAM2016 Table 4.5 boxes only the cells with glyphs read). Only their
  letters are split.
- The calendar ring turns, so its surviving stretch stands over the zodiac's only near the
  position Fragment C was found in; at 205 BC it is about a quarter of a turn away. On the 354 ring the
  same 79 marks from Pachon's start are taken as surviving (chosen: no source maps the fragment
  onto that ring).
- The holes are hidden under the ring unless it is cut away or exploded.
- A letter the editions read as uncertain (dotted) counts as surviving, as in the long
  inscriptions; the glyphs' hour lines, never drawn, are left out.
- Restored text that doesn't fit: four Front Cover lines are narrowed to fit their restored
  endings ([front-cover-inscription.md](front-cover-inscription.md)).
- The Callippic Scale is hidden with the hypothetical parts.
- In the plain look, m3, n1, n3, the Strap, the Circular Plate and the Date tube are pale, though
  they are reconstructed, not hypothetical. The plain legend says "hypothetical or inferred".
- With hypothetical parts hidden, the Date ring's tube stands alone on the Circular Plate.
- The fixed tube and the central arbor are tinted whole, as surviving: the sources say a piece
  of each is in Fragment A, not how much, and their lengths in front of b1 are the 2021
  model's.
- Fragment C holds q1 and the Moon phase cylinder [W2006 pp.326–327; IAM2016 §3, p.73], drawn as
  surviving. The rod across the cylinder's front, which the 2021 pictures draw and the fragment
  doesn't have, is hypothetical; the arbor behind the disc, drawn instead with
  `--moon-cylinder wright`, is reconstructed ([moon-cylinder.md](moon-cylinder.md)). With
  hypothetical parts hidden the rod goes, and q1 and the sphere are left held by nothing; under
  Carman & Di Cocco's gearing their gears go too, and nothing drawn turns q1. The Moon pointer and the phase sphere are classed reconstructed: the pointer's part
  of the cylinder is missing [F2021-SI p.9] and the sphere has fallen out [W2006 p.327].

## Decisions

- **A view setting, not a reconstruction option** (owner, 2026-12-07): it moves no gear and
  changes no reading, so it sits beside the plates setting, not in `ReconstructionOptions`.
- **The classes live in Mechanism** (owner, 2026-12-07), with sources, so the App decides no class
  of its own and a test can check them against the gear tables.
- **Three classes, after F2021-SI's grades** (step 11): "forced by the evidence", "strongly
  indicated" and "hypothetical additions" [F2021-SI §1.2]. The Venus and Mercury trains, "strongly
  indicated", stay hypothetical.
- **The plain look is unchanged** (step 11): every part keeps its Part 1 material, and only the
  tint uses the classes, so no stored reference image changed. Two exceptions since step 45,
  which bronze never being hypothetical and pale never surviving force
  (`EvidenceViewTests/paleMeansHypotheticalAndBronzeMeansNot`): the fixed tube is bronze, and
  arbor p and the Callippic dial's arbor are pale.
- **Tags corrected once every part was in its final form** (owner, 2026-12-10, from an outside
  review; step 45): the classes listed under "How it works". The central arbor is classed by
  the piece Wright measured (recommended, owner OK'd, 2026-12-11). The pillars and the
  Exeligmos pointer were looked at and left, under the "any piece survives" rule.
- **Restored letters only with the tint** (owner, 2026-12-10): the plain look shows what survives; the tint adds the editions' restorations in blue, the class "reconstructed". A lost
  letter nobody restores stays blank. (Step 27e.)
- **The dials' markings by letter, from IAM2016** (step 27f): the edition's letter-by-letter
  readings [IAM2016 §3.4, §4.4] rather than J2020 Table 3's cell ranges, so a half-read month is
  half blue. The plain look keeps the dials complete (owner, 2026-12-10): unlike the long
  inscriptions' restorations, the lost markings are always drawn, as two parts in one material.
- **The catches by corner** (step 27e): the surviving Dial Plate catch is the lower left one, as
  IAM2016 §3.9 says; the bearing at its lower left, a rivet hole and a "vestigial feature" the
  edition calls "suitably positioned", is not counted as surviving. The Back Cover's bottom right
  catch stays surviving though IAM2016 §5.2 doubts the piece is the cover's.
- The four long inscriptions type restored letters as small letters; `lettering(drawing:)` lays
  out the surviving ones (the plain look) or the restored ones, which the scene draws only with
  the tint (`MechanismScene.parts(restored:)`). The long inscriptions' English marks its
  restored letters by the translations' brackets (`EnglishLettering.typed`) as each line's `lost`
  letters, drawn apart by `LetteringShape.Letters` (steps 27i, 27j). A change to an inscription's text or placement
  must keep its tests passing for both (`eachLetterStandsInItsPlace`, the clearance tests over
  `\.isNamed`) and `EvidenceViewTests/restoredLettersOnlyWithTheTint`.
- Which dial markings survive is `MarkingEvidence` (IAM2016's readings, CE2019's stretches); each
  `Lettering` carries its lost places and each marking is drawn as two parts, "…" and "…,
  reconstructed", always in one material. A change to a cell's, glyph's or name's text, or to the
  Metonic calendar or the glyph scheme, must keep `MarkingEvidenceTests` passing (each reading the
  model's letters there), and a change to lettering layout `MarkingSplitTests` (the halves make
  the whole line).
- The view (`EvidenceView`, a view setting like the plates) tints and hides by the class each
  part takes from its `Connections` entry (`EvidenceTests`, `EvidenceViewTests`), engraving by its
  part's class too (step 27e).
