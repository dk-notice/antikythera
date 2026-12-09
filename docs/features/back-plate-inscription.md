# The Back Plate Inscription

## What it does

Engraves what survives of the Back Plate Inscription on the back plate, to the right of the Saros
dial seen from the back. The inscription describes the solar eclipses the dial predicts, in short
paragraphs: from which direction "they" start, veer about and end up, how large, and the color.
Each paragraph ends with a row of index letters naming the Saros dial's glyphs it describes
[IAM2016 §4.4 vi, §4.9]. Lines 1 to 18 stand beside the place where the two spirals meet, and
lines 19 to 36 in the lower right corner, as on Fragments A and F. Only the letters read on the
plate are drawn, in Greek capitals without accents, each in its own place along its line: where
letters are lost, the line has a gap as wide as the letters the editors restore there.

For example, line 7 reads in the edition λίβα. v μ̣[έ]σαι. τ[ὸ] δὲ χρῶ̣- ("lips. Intermediate.
The co-"), and the plate shows `ΛΙΒΑ Μ ΣΑΙΤ ΔΕΧΡΩ`: a blank letter where the engraver left one, and
one-letter gaps for the lost ε and ο. Line 18 is a row of index letters, `ΖΘ̄Σ Χ`.

## How to use it

It is part of the back plate, shown by default:

```
.build/release/Antikythera --render back.png --view back --date -204-08-25T12:00
.build/release/Antikythera --layout back.svg --date -204-08-25T12:00
```

The flat `--layout` drawing writes each letter as SVG text, the bars as overlines
([layout.md](layout.md)). In the window, zoom in on the back plate's right edge beside the Saros
dial.

## How it works

**The text** is `BackPlateInscription.lines`, one string for each of the edition's lines 0 to 36,
one character per letter's place: a capital for a letter read on the plate (uncertain, dotted ones
included), a small letter for a restored one, `·` for a lost letter not restored, a trace or an
erased letter, `_` for a letter's width left blank (the edition's *v*), and a combining macron
after a barred letter. Accents, word spaces, punctuation and line-end hyphens are left out; the
plate has none. Line 0 is wholly lost and left empty; line 4 lost its first ten or so letters
[IJ2019 p.478]. The index rows' special symbol is drawn as `2`, the dial's own glyph for cell 213
([eclipse-glyphs.md](eclipse-glyphs.md)).

**Sizes** as measured [IAM2016 §4.4 vi]: letters 1.6 mm tall (Fragment A; 2.0 mm on F, measured
on CT), lines 3.0 mm apart, a letter every 2.1 mm along a line. Each letter is centered in its
place, so the spacing is the measured one, whatever Helvetica's own.

**Where the lines go** (`BackPlateInscription.placedLines`, worked out once):

- Each line starts one letter in from the dials' outer edge at its height, plus 0.3 mm; so the
  left margin follows the dials' curve. The paragraphs' first lines (5, 10, 19, 30) start at the
  edge, standing out one letter ("in ecthesis" [IAM2016 §4.4 vi]); where the edge curves away fast,
  the next line is pushed in so the first still stands out.
- A line runs right to 0.3 mm from the plate's edge (the case wall's face). A line longer than its
  room is squeezed: its letters come closer, and narrowed if they would touch.
- Two blocks, lines 0–18 between the two dials' centers and 19–36 below the Saros dial's center
  ([IJ2019 p.470] counts six spaces outside the dials; these are the middle right one and the
  lower right corner). No lines are lost between 18 and 19 [IAM2016 §4.4 vi].
- Each block's height in its space is found by trying heights 0.1 mm apart: the one where the
  most squeezed line is squeezed least, or, where several heights fit every line unsqueezed, the
  one leaving the tightest line most room. Every line must stand beside a dial, not in the 5 mm
  strip under the Saros dial.

The upper block comes out from 2 mm to 53 mm below b1's center, beside the waist between the dials;
all its lines get their measured spacing but lines 1 and 11 (97–98%). The lower block comes out
from 108 mm to 159 mm below b1's center; lines 20 to 25, where the Saros dial comes nearest the
plate's edge, are squeezed to 74–96%.

**Drawing.** `BackPlateInscription.lettering()` gives one `Lettering` per letter, read from the
back; the scene engraves them like the dials' inscriptions (`LetteringShape`, `Material.engraving`)
as the part "Back Plate Inscription" (`Connections`, evidence class of the back markings).

## Files

- `Sources/Mechanism/BackPlateInscription.swift`: the text, the sizes, where each line goes
- `Sources/Mechanism/InscriptionLetter.swift`: reading a typed line into letters' places, shared
  with the Back Cover Inscription ([back-cover-inscription.md](back-cover-inscription.md))
- `Sources/AntikytheraApp/MechanismScene.swift`: the engraved letters on the back plate
- `Sources/AntikytheraApp/LayoutDrawing.swift`: the letters in the `--layout` drawing
- `Sources/Mechanism/Connections.swift`: the part's entry

## How it was checked

- `BackPlateInscriptionTests`:
  - `eachLineShowsWhatSurvives`: every line's drawn letters are those IAM2016 prints outside its
    brackets, typed again separately in the test; bars only over Θ (18), Π (29), Η and Ρ (36).
  - `eachLetterStandsInItsPlace`: each surviving letter drawn once, in order, spaced by its line's
    pitch times its places apart; lines 1 to 36 placed.
  - `indexRowsNameSolarGlyphsTheDialDraws`: every letter of the five index rows names a glyph with
    a solar prediction in the Eclipse Year Model the dial draws, each a different glyph (a letter
    read without a bar may name the barred one, as a bar can wear away).
  - `everyLetterIsOnThePlateClearOfTheDials`: every point of every letter and bar is 0.3 mm inside
    the plate and outside both spirals' outer scale; the blocks in their spaces.
  - `lettersDontTouch`: no two letters' boxes overlap, bars included.
  - `linesKeepTheMeasuredSpacing`: lines 3.0 mm apart in a block, no line squeezed below 0.7, the
    paragraphs' first lines starting left of the next.
- `LayoutDrawingTests/drawingShowsEveryAxisCellAndPointer`: a text in the drawing for every letter,
  and a barred Π.
- `ReferenceImageTests` (`back-quarter-year`): re-approved with the inscription (step 25b).
- Rendered from the back and drawn flat; the lines read the right way round, follow the dials'
  curve and stay clear of the scale (one-off, step 25b).
- Fault planted: Β in line 9 changed to Μ, a lunar-only glyph; `eachLineShowsWhatSurvives` and
  `indexRowsNameSolarGlyphsTheDialDraws` failed (one-off, step 25b).

## Not checked

- The lines' places against the fragments: no photograph or CT of Fragments A and F was measured.
  Where the lines start and how high each block stands are chosen by the rule above. Measuring
  them is plan step 27a.

## Known limits

- Restored letters aren't drawn, nor the lost lunar paragraphs on the plate's left side and upper
  right corner. Showing the restorations is for step 27c's evidence view.
- Lines 20 to 25 are squeezed further than the ±15% spread measured [IAM2016 §4.4 vi], probably
  because the Saros scale's strip outside its last turn is taken as wide as the others
  ([back-dials-3d.md](back-dials-3d.md)), perhaps wider than the original's.
- Letters are Helvetica capitals, all one height; the plate's own letter forms (cursive omega,
  hooked alpha) aren't copied.
- Line 36's start lies under the Saros dial's lower right, where the corner space narrows to the
  dial's bottom.

## Decisions

- IAM2016's edition, not IJ2019's (owner, 2026-12-09): IJ2019 reads a barred Ω before the symbol
  in its line 31, a glyph with only a lunar prediction in the Eclipse Year Model the dial draws.
  IJ2019 is parked in `docs/ideas.md`. (Step 25b.)
- Only surviving letters drawn, each in its own place, gaps as wide as the restorations, so a
  later evidence view can add the restored letters in place. (Step 25b.)
- Lines follow the dials' curve one letter in, and each block's height is computed, not fixed, so
  a change to the dials moves the text with them; a block that fits nowhere stops the program.
  (Step 25b.)
- The symbol drawn as `2`, as the dial's glyph for cell 213, so the row and the glyph it names
  match. (Step 25b.)
