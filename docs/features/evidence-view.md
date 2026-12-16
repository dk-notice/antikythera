# The evidence view

## What it does

It shows how much of the machine is evidence and how much is reconstruction. Two settings: the
colors, one of three looks, and whether the hypothetical parts are shown.

- **Mark Hypothetical** is the plain look: what is hypothetical or inferred pale,
  the rest bronze, the inscriptions as they survive. Every hypothetical part is pale, those with
  colors of their own too: the planets' stones, the golden Sun and its rays, and the crank's
  cedar knob (owner, 2026-12-15). The phase sphere, reconstructed, keeps its silver and black. The window's corner reads "Pale and gray
  parts: hypothetical or inferred (By Evidence tells them apart)". With the hypothetical parts hidden, the
  window's corner says the pale parts left are inferred, not hypothetical.
- **Bronze**, the default, draws every metal part in bronze (the pins iron), the machine as it might have looked new, and adds the
  letters the editors restore in the four long inscriptions, as a complete machine had them. Only
  the pale metals change (pale iron to iron), and the hypothetical Callippic Scale's pale lines
  turn dark engraving like every other dial's: the wood, the stones, the golden Sun and the spheres keep their colors.
  Since nothing in it marks what is hypothetical, the window's corner says "Hypothetical parts
  shown in bronze" while it is on and they are shown ("Hypothetical parts hidden" when hidden).
- **By Evidence** colors every part by its class:
  - **bronze**: it survives, at least in part, in the fragments (the 30 surviving gears, the back
    plate, the Dial Plate, the calendar ring, the pillars, Fragment D's parts with their arbor and rivets, Spoke D's block,
    b1's central disk and spoke rivets, Spoke C's raised flat and bearing ring, the Main Plate with b1's brackets
    and spacers and d2's spacer, the supports of the bridge over d1, k2's bridge and its lug, k1's pin, the lunar table stud, the block beside k1 and its peg, the fixed tube through b1, the central arbor, the wooden case and the Main Plate's battens,
    the Moon phase cylinder,
    the Parapegma Plates and the lower one's rivet, the Dial Plate's lower left catch and the upper right
    bearing, the Front Cover's plate, the Back Cover and its bottom right catch, the Metonic pointer with its arbor's end, head cap and bracket, and the Exeligmos pointer,
    whose hub survives);
  - **blue steel**: it is lost, but the evidence requires it (m3, n1 and n3, the Strap and the
    Circular Plate, the arbors behind b1, the piece that closed k2's slot, the crank's axle, the upper Parapegma Plate's rivet, the Saros and Games pointers, the Saros pointer's head cap,
    bracket and arbor's end and both brackets' pins, the pillars' retaining pins, the cross pin of Fragment D's arbor and the pin through Spoke D's block, the calendar ring's peg, the Date tube, the Date and Moon pointers, the Moon phase sphere (two shades, light and dark, so the phase still reads), the Moon phase cylinder's spacer, the rails behind the Parapegma
    Plates, the top of the bridge over d1, the Front Cover's molding, the other catches and bearings, the inscriptions'
    restored letters, the dials' lost markings and the sink's floor round the lost holes);
  - **pale**: it is hypothetical, with no physical evidence (the planets' and the true Sun's
    gearing and rings with their arbors and tubes, the Dragon Hand, the Callippic gearing with its two arbors, the
    lunar-day pointer, the crank's knob, the planets' stones, the golden Sun and its rays, the front's fixings added in step 8e, the rings' markings, the
    Earth's dome, and Carman & Di Cocco's phase gears with their pin, stud and bridge).

  The engraving takes its part's class too: surviving markings keep their dark engraving color,
  the hypothetical ones (the planet rings' marks, the true Sun's eclipse limits and Age of the
  Moon scale, the Callippic Scale) turn gray. And the
  look adds the letters the editors restore in the four long inscriptions (the Back Plate
  Inscription, its wholly lost line 0 included, the Back Cover's, the Front Cover's and the
  Parapegma), in dark blue, each in the place the lost letter had, beside the surviving ones; in
  English, each inscription's restored words as its translation brackets them (steps 27i, 27j).
  Bronze draws the same letters in plain engraving; Mark Hypothetical leaves them out.

  The dials' markings, always drawn whole, show in this look what survives on the fragments,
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
- **Hypothetical Parts: Hide** (the evidence-only preset) leaves every hypothetical part out. The front is
  left with the fixed tube and the central arbor, the Date ring and pointer and the Moon phase cylinder with its pointer and sphere;
  on the back, arbor p and the Callippic dial's arbor go with their gears. This is how the Thessaloniki team's
  models show the machine: only what is proven [AUTH2019].

The two work together or apart, all three looks with the hypothetical parts shown or hidden.
Hidden, Mark Hypothetical still draws the inferred parts pale (m3, n1, n3, the Strap, the
Circular Plate and the Date tube), so it differs from Bronze in more than the restored letters.

![The back with the plates hidden, tinted](evidence-back.png)

(`--render evidence-back.png --date -204-05-12 --view back --plates front,circular,display,cylinder --colors evidence --size 800x600 --credit off`.)

![The back dials tinted: the readings dark, the rest blue](evidence-dials.png)

(Captured from the window, started with `--control --defaults --credit off --date -204-05-12`: `view back`,
`colors evidence`, `camera 180 25 400 0 -30 0`, `capture <absolute path.png>`; the frame cropped to 4:3 about its
middle and scaled to 800 × 600.)

## How to use it

- In the window: View → Evidence (Bronze, Mark Hypothetical, By Evidence; "Colors" until step
  78, the command still `colors`) and View → Hypothetical Parts (Show, Hide), or the Evidence
  group in the Settings panel's View tab. On the web: the Views drawer's Evidence
  ([web-viewer.md](web-viewer.md)). The label in the
  corner gives the key.
- The command line, for the window, `--render` and `--video`: `--colors bronze|marked|evidence`
  and `--hypothetical shown|hidden`.

  ```
  .build/release/Antikythera --render evidence.png --date -204-05-12 --view back --plates front,circular,display,cylinder --colors evidence
  .build/release/Antikythera --render proven.png --date -204-05-12 --colors evidence --hypothetical hidden
  .build/release/Antikythera --render new.png --date -204-05-12 --colors bronze
  ```
- The control channel: `colors bronze|marked|evidence` and `hypothetical shown|hidden`.

## How it works

Every drawn part is a `ScenePart`: its draw item, its name and its class (`Evidence`), which it
takes from its name's entry in Mechanism's `Connections` ([connections.md](connections.md)); a
name missing there counts as hypothetical, and `ConnectionAuditTests` fails. The scene builds the
full list of parts. `EvidenceView` then turns it into draw items: it drops the hypothetical ones
if they are hidden, then recolors by the look chosen (`EvidenceView.Colors`). Bronze swaps pale
bronze for bronze, dark pale bronze for dark bronze, pale iron for iron (the pins,
[materials.md](materials.md)) and the Callippic Scale's pale engraving for engraving, and nothing
else. The Callippic Scale is the one marking drawn pale in the plain look, since it lies on the
surviving Back Plate; the other hypothetical markings lie on pale rings and are dark there, or
they would vanish into the ring. Its material, `paleEngraving`, has pale bronze's color and sheen
and a cut line's plain finish; it is a material of its own, so the other looks treat it as engraving
(`EvidenceViewTests/hypotheticalMarkingsAreEngravedInEveryLook`). By Evidence swaps each
metal material, iron included, and the wood of parts that don't survive, for its class's color: the surviving case keeps its wood, the reconstructed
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
- The classes a reader might not expect (steps 45 and 46):
  - **The lunar table's stud survives,** "seen only by radiography" [W2005b p.61], and the
    piece that closed k2's slot at the rim, with its tooth, is reconstructed: it is lost
    [W2005b p.61].
  - **The crank's axle is reconstructed.** Only its socket is left, and that is a1's: "only the
    keyway for the input remains" [FJ2012 §1.4.1], a rectangular hole through a1, 6.0 mm by
    9.0 mm on Fragment A's CT (5.6 by 7.4 in [P1974 p.27]).
  - **The fixed tube survives.** Wright "observed that b1 turns on a bearing attached to a
    central pipe, fixed to the Main Plate" [FJ2012 §3.5], and the 2021 authors find "clear
    evidence for this in Fragment A" [F2021-SI §6.2.6].
  - **The central arbor survives:** its back end is in Fragment A, about 4.0 mm across
    [W2006 p.328].
  - **k1's pin survives:** it "can just be seen" on Fragment A's back face [FJ2012 Fig. 9].
  - **Arbor p and the Callippic dial's arbor are hypothetical:** an arbor is, when every gear
    on it is.
  - **One Parapegma rivet survives,** the lower plate's; the upper plate's is reconstructed
    ([case.md](case.md#how-it-works), "The rails").

By Evidence gives a reconstructed or hypothetical engraving its class's dark shade (dark blue steel,
dark pale bronze) and leaves a surviving one in its own color. No part keeps a color of its own
against its class (`EvidenceView.tinted`): the stones, the golden sphere and its rays turn pale,
the phase sphere blue steel, its dark half dark blue steel; wood or stone turned to a metal
drops its grain or flecks, here and when Mark Hypothetical pales it.

The restored letters: each inscription types a restored letter as a small letter
(`InscriptionLetter.isRestored`), and its `lettering(drawing:)` lays out either its surviving
letters or its restored ones, in capitals, in the same places. The scene builds one mesh of
restored letters per inscription ("Back Plate Inscription, restored" and so on, classed
reconstructed in `Connections`) and adds it in the Bronze and By Evidence looks
(`EvidenceView.restoresLetters`, `MechanismScene.parts(restored:)`). The plate labels are fitted clear of them either way.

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

- The classes, with a source for each, in `Evidence`; each drawn part's name and class in
  `Connections`; the dials' readings and the front's surviving stretches in `MarkingEvidence`,
  and each line's lost letters in `Lettering`; all in Mechanism.
- A line's surviving or lost letters drawn by `LetteringShape`, in Geometry.
- In Scene: each part a `ScenePart`, named where it is drawn (`MechanismScene`, `FrontDial`,
  `FrontGearTrains`, `CircularPlate`, `CrankParts`, `BackDialPointers`); the looks, hiding,
  recoloring and legend in `EvidenceView`; `Material.blueSteel` and `darkBlueSteel`.
- In App: View → Evidence in `ColorsChoice`, View → Hypothetical Parts in the View menu
  (`AntikytheraApp`), the panel's group in `SettingsPanel`.

- Tests: `EvidenceTests` (the surviving and reconstructed gears, the named parts' classes,
  nothing surviving held by a hypothetical part but q1 on the 2021 rod), `EvidenceViewTests`
  (bronze never hypothetical and pale never surviving, hiding exactly the hypothetical parts,
  each look's colors and engraving, the restored letters and lost markings, `--render`),
  `MarkingEvidenceTests` (each reading against the letters engraved there, the front's stretches
  and holes), `MarkingSplitTests` (the two halves make the whole line), `ConnectionAuditTests`;
  with the restored letters too, each inscription's placement and clearance tests,
  `LetteringFontTests`, `CutawayTests`, `ExplodedViewTests`; the switches in
  `ControlChannelTests`, `LaunchOptionsTests` and `SavedSettingsTests`; `ReferenceImageTests`
  (its stored pictures use the Bronze look, lightly toned).

## Known limits

- A part that survives only in pieces is tinted whole, such as the back plate, the Main Plate, the
  Dial Plate (all but its sink's floor, split round the holes), the Parapegma Plates, the calendar ring, the pillars, the case and its battens, the
  catches, the covers, the Metonic and Exeligmos pointers. Showing exactly which pieces survive is the fragments' scans in place,
  step 84 in [plan.md](../plan.md).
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
- Not verified by a test: the View menu's and the panel's items (checked by hand).
- No part's class is checked against the fragments themselves: the classes come from the
  sources cited in `Evidence`, not from the CT scans.

## Decisions

- **One rule through the whole mechanism** (owner, 2026-12-15): in By Evidence every part takes
  its class's colors, and in Mark Hypothetical every hypothetical part is pale, with no exception
  for parts whose color says what they are (the stones, the golden Sun, the phase sphere, the
  cedar knob); a two-toned part keeps two shades of its class. Bronze keeps their own colors
  (`EvidenceViewTests/everyPartTakesItsClassColor`).
- **A view setting, not a reconstruction option** (owner, 2026-12-07): it moves no gear and
  changes no reading, so it sits beside the plates setting, not in `ReconstructionOptions`.
- **The classes live in Mechanism** (owner, 2026-12-07), with sources, so the App decides no class
  of its own and a test can check them against the gear tables.
- **Three classes, after F2021-SI's grades** (step 11): "forced by the evidence", "strongly
  indicated" and "hypothetical additions" [F2021-SI §1.2]. The Venus and Mercury trains, "strongly
  indicated", stay hypothetical. The Strap, the Circular Plate and the Date tube are
  reconstructed, not hypothetical [F2021-SI §5.2], so hiding the hypothetical parts doesn't leave
  the Date ring floating with nothing holding it.
- **The plain look (Mark Hypothetical, the default until 2026-12-14) keeps each part's own
  material** (step 11), and only By Evidence uses the classes. Exceptions: since 2026-12-15 a
  hypothetical part in a color of its own (the stones, the golden sphere, the cedar knob) is drawn
  pale, and since step 45,
  which bronze never being hypothetical and pale never surviving force
  (`EvidenceViewTests/paleMeansHypotheticalAndBronzeMeansNot`): the fixed tube is bronze, and
  arbor p and the Callippic dial's arbor are pale.
- **Tags corrected once every part was in its final form** (owner, 2026-12-10, from an outside
  review; step 45): the classes listed under "How it works". The central arbor is classed by
  the piece Wright measured (recommended, owner OK'd, 2026-12-11). The pillars and the
  Exeligmos pointer were looked at and left, under the "any piece survives" rule.
- **Restored letters in Bronze and By Evidence** (owner, 2026-12-10): the plain look shows what
  survives; By Evidence adds the editions' restorations in blue, the class "reconstructed"
  (step 27e), and Bronze in plain engraving, as a complete machine had them (step 55). A lost
  letter nobody restores stays blank.
- **Bronze the default** (owner, 2026-12-14): the window, `--render`, `--video` and the web viewer
  open in Bronze, its corner saying the hypothetical parts are shown in bronze; Mark Hypothetical
  was the default until then. The preset is `EvidenceView.standard`.
- **Three looks in one choice** (owner, 2026-12-10; step 55): Bronze, Mark Hypothetical (then the
  default) and By Evidence replace the tint's on/off switch. The command is `colors
  bronze|marked|evidence` and `--colors` (recommended, owner OK'd, 2026-12-13); `evidence on|off`
  and `--evidence` were dropped, not kept as old spellings, as v1.0 is the first public release,
  and a tint saved by an earlier version is ignored. Bronze changes only the pale metals (and engraves the Callippic Scale's pale lines) and
  says so in the corner while they are shown, since nothing in it marks a hypothetical part. Mark Hypothetical
  stays enabled while hypothetical parts are hidden (recommended, owner OK'd, 2026-12-13): it was
  grayed out from 2026-12-10 as looking the same as Bronze but for the restored letters, but it
  still draws the inferred parts pale.
- **The dials' markings by letter, from IAM2016** (step 27f): the edition's letter-by-letter
  readings [IAM2016 §3.4, §4.4] rather than J2020 Table 3's cell ranges, so a half-read month is
  half blue. The plain look keeps the dials complete (owner, 2026-12-10): unlike the long
  inscriptions' restorations, the lost markings are always drawn, as two parts in one material.
- **The catches by corner** (step 27e): the surviving Dial Plate catch is the lower left one, as
  IAM2016 §3.9 says; the bearing at its lower left, a rivet hole and a "vestigial feature" the
  edition calls "suitably positioned", is not counted as surviving. The Back Cover's bottom right
  catch stays surviving though IAM2016 §5.2 doubts the piece is the cover's.
- The four long inscriptions type restored letters as small letters; `lettering(drawing:)` lays
  out the surviving ones (the plain look) or the restored ones, which the scene draws only in
  the Bronze and By Evidence looks (`MechanismScene.parts(restored:)`). The long inscriptions' English marks its
  restored letters by the translations' brackets (`EnglishLettering.typed`) as each line's `lost`
  letters, drawn apart by `LetteringShape.Letters` (steps 27i, 27j). A change to an inscription's text or placement
  must keep its tests passing for both (`eachLetterStandsInItsPlace`, the clearance tests over
  `\.isNamed`) and `EvidenceViewTests/restoredLettersInBronzeAndByEvidence`.
- Which dial markings survive is `MarkingEvidence` (IAM2016's readings, CE2019's stretches); each
  `Lettering` carries its lost places and each marking is drawn as two parts, "…" and "…,
  reconstructed", always in one material. A change to a cell's, glyph's or name's text, or to the
  Metonic calendar or the glyph scheme, must keep `MarkingEvidenceTests` passing (each reading the
  model's letters there), and a change to lettering layout `MarkingSplitTests` (the halves make
  the whole line).
- The view (`EvidenceView`, a view setting like the plates) recolors and hides by the class each
  part takes from its `Connections` entry (`EvidenceTests`, `EvidenceViewTests`), engraving by its
  part's class too (step 27e).
