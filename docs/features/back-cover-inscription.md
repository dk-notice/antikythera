# The Back Cover Inscription

## What it does

Engraves what survives of the Back Cover Inscription on the inside face of the Back Cover
([case.md](case.md)). The inscription was a guide for the viewer, describing the mechanism's
dials and pointers in turn [IAM2016 §5.1]. Two runs of lines survive, all from the left ends of
long lines:

- **Part I** (30 lines, Fragment B) describes the front: the planets' "little spheres", "on the
  pointer lies a golden little sphere", the Sun's ray, Venus, Mars, Jupiter and Saturn.
- **Part II** (25 lines, Fragments A, E, 19 and 67) describes the back: "in the entire spiral
  235 sectors", the omitted days, two pointers, the 19-year period of the 76-year period, "223
  equal parts", eclipses.

Only the letters read on the bronze are drawn, in Greek capitals without accents, each in its own
place along its line. Where letters are lost, the line has a gap as wide as the letters the
editors restore there, or as wide as the edition counts.

For example, Part II line 19 reads in the edition ̣ς τ̣ὴ̣ν τῆς v οϛL v ιθL v του[ ("… the 19-year
period of the 76-year period …"), and the cover shows `ΣΤΗΝΤΗΣ  ΟϚL ΙΘL ΤΟΥ`. The first place is
an unread trace, the blanks are the engraver's, and Ϛ (stigma) and L are the numeral 6 and the
year sign.

The text was on the cover's inside face, facing the back plate, and the outside face had none
[IAM2016 §5.1; FJ2012 §1.4.1]. So with the cover on, the back shows plain bronze. The letters
read the right way round from the front, as they would with the cover taken off and turned
round.

**In English** (Lettering → English, step 27j), each line IAM2016 translates is its line of the
translation [IAM2016 §5.4], drawn over its Greek ([english-lettering.md](english-lettering.md)).
The translation is phrases between gaps, as the plate is, and brackets only the gods' names whose
Greek is restored, so those are the only English letters the tint adds:

| Line | IAM2016's translation | Drawn (plain) |
|---|---|---|
| I.21 | on the pointer lies a golden little sphere… | `ON THE POINTER LIES A GOLDEN LITTLE SPHERE` |
| I.24 | of [Zeus] Phaethon, and the… making its way through… | `OF` … `PHAETHON, AND THE` … `MAKING ITS WAY THROUGH` |
| II.19 | … the 19-year period of the 76-year period… | `THE 19-YEAR PERIOD OF THE 76-YEAR PERIOD` |
| II.12 | … | its Greek letters, `Σ ΑΓΕΣ` |

Eleven lines are untranslated (I.1, 5–8, 11, 13; II.1, 12, 13, 25) and keep their Greek letters.

![The Back Cover Inscription seen from the front, the parts pulled apart](back-cover-inscription.png)

*From the front, the parts pulled apart, only the Back Cover shown of the plates (`--render
back-cover-inscription.png --date -204-05-12T13:21 --plates back-cover --explode 1 --size 1400x1000 --credit off`). Part I is at the upper left, partly behind the gearing; Part II is at
the lower left.*

## How to use it

The Back Cover is hidden by default. Show it and look from the front:

```
.build/release/Antikythera --render bci.png --view front --plates back-cover --explode 1 --date -204-08-25T12:00
```

In English, add `--lettering english`.

In the window: View → Plates → Back Cover, then View → Exploded View. Orbit or pan to look past
the gearing; with the control channel, `scripts/control.sh camera 25 0 260 -55 -50 -60` looks at
Part II close up once the window is exploded.

## How it works

**The text** is `BackCoverInscription.partOne` and `partTwo`, one string per line, one character
per letter's place, typed as `InscriptionLetter` reads them (the same code the Back Plate,
Front Cover and Parapegma inscriptions use):

- a capital is a letter read on the plate (uncertain, dotted ones included);
- a small letter is one the editors restore;
- `·` is a letter lost but not restored, or a trace;
- `_` is a letter's width left blank (the edition's *v*);
- a combining macron after a letter puts a bar over it.

Each line's comment gives the edition's line as printed (Part I line 26's with the 2021
authors' α). Some details are left to the typing:

- Letters read only on the 1918 photograph of Fragment A count as read.
- A blank the apparatus measures as half a letter takes a whole place, and one and a half takes
  two (Part II lines 5, 16, 17, 19, 20, 21).
- Letters the engraver left out, which the edition adds in angle brackets (Part I line 19, Part
  II lines 3 and 21), take no place.
- Part II line 8's lost stretch `[ ]` has no count in the edition; it takes one place (chosen).
- The numeral 235 has its bar over σλ, as the edition prints it.

**Sizes** as measured on Fragment B [IAM2016 §5.2]:

- letters 2.0 mm tall, a letter every 2.2 mm along a line;
- lines 3.5 mm apart in Part I and 3.7 mm in Part II (measured on Fragment 19).

Each letter is centered in its place, so the spacing is the measured one, whatever the font's
own.

**Where the lines go** (`BackCoverInscription.placedLines`):

- **Left margin:** every line starts 2 mm from the cover's left edge read from the front, the
  edge at the plate's least x, on the side of Fragments A and B. On Fragment B the margin is "at
  most about 2 mm" from the edge [IAM2016 §5.2]. When found, Part II's plate had shifted about a
  centimeter and turned slightly against Part I's [IAM2016 §5.1]. That is taken as damage, so
  Part II's margin is Part I's.
- **Height:** Part II's lines read on Fragment A (8 to 25) lie over the Exeligmos dial [F2008-SI
  Fig. 24; J2017 Fig. M2]. Their middle is placed level with that dial's center (chosen: no source
  gives the lines' height on the plate). Part I runs straight on above, its last line one Part I
  spacing above Part II's first: the edition finds no line lost between them [IAM2016 §5.4].
- **The result:** Part I runs from about 90 mm above b1's center to 11 mm below it, in front of
  the upper (Metonic) dial, which matches Fragment B. Part II runs from 15 mm to 103 mm below.
  The longest line, Part I line 23 (38 places), reaches the plate's middle in places; its last
  drawn letter stops about 15 mm short, as its last seven letters are restored.

**Drawing.** `BackCoverInscription.lettering()` gives one `Lettering` per letter, read from the
front (`readFromBack: false`), and the scene engraves them on the cover's inside face as the part
"Back Cover Inscription" (`Connections`, the cover's evidence class). They stand 0.05 mm proud
of the face towards the back plate, as the back plate's letters stand off its back face.

**In English** (`BackCoverInscription.englishLettering`, step 27j), each translated line
(`IAM2016Translations.backCoverPartOne`, `backCoverPartTwo`) is one line of English from its
Greek line's first read or restored letter to the end of its last place, at the Greek's 2.0 mm,
squeezed where it is too long (the tightest, Part II line 9, to 72%); how it is fitted is shared
with the other inscriptions ([english-lettering.md](english-lettering.md)). An untranslated
line's Greek letters stay where `lettering` puts them.

## Files

- `Sources/Mechanism/BackCoverInscription.swift`: the text, the sizes, where each line goes
- `Sources/Mechanism/InscriptionLetter.swift`: reading a typed line into letters' places,
  shared with `BackPlateInscription`, `FrontCoverInscription` and `ParapegmaInscription`
- `Sources/Mechanism/GlyphMarks.swift`: `Lettering`, with straight lines read from the front
- `Sources/Geometry/LetteringShape.swift`: drawing a straight line read from the front
- `Sources/AntikytheraApp/MechanismScene.swift`: the engraved letters on the Back Cover
- `Sources/Mechanism/Connections.swift`: the part's entry
- `Sources/Mechanism/IAM2016Translations.swift`: the English (CC BY-NC 4.0, step 27j)

- Tests: `BackCoverInscriptionTests` (each line's surviving letters against IAM2016, typed again
  in the test; each letter in its place, read from the front, on the cover clear of its catches,
  not touching; the measured spacing and the placement on the Exeligmos dial; the catches and not-touching tests
  run in both languages), `LongInscriptionEnglishTests` (the English lines' starts, squeeze, restored
  words and untranslated lines), `CoverClearanceTests/everythingStaysClearOfTheCovers` (the
  letters clear of the deepest back part).

## Known limits

- Restored letters show only in the Bronze and By Evidence looks ([evidence-view.md](evidence-view.md)).
- Every letter has the same spacing, 2.2 mm; the measured lines range from 1.9 to 2.6 mm a
  letter [IAM2016 §5.2].
- Letters are the Aegean font's capitals, all one height; of the engraver's own letter forms
  only the 6 and the oval Θ are drawn ([lettering.md](lettering.md)).
- The numeral 235's bar is drawn over each of Σ and Λ separately, so it shows as two short bars
  with a gap, not one.
- From the back, with the cover on, the inscription can't be seen (it faces the back plate), and
  from the front the gearing hides part of it.
- Part II is not shifted and turned against Part I as found: the cover is drawn as one plate
  in its place ([case.md](case.md)).
- Not verified: the text's height against the fragments. No published figure shows the lines
  together with a fixed point of the dials or the plate: IAM2016 Fig. 5.1 lays B-1 on A-2 as
  found, with both margins and a scale bar (3.94 pixels a millimeter), its margins about 13 mm
  apart side to side, close to the edition's "about 30 mm and 20 mm" from the plate's edge
  [IAM2016 §5.1], but no dial center or plate edge in it can be identified with confidence;
  Figs. 5.2–5.4 show the text alone; F2008-SI Fig. 24a shows the Exeligmos dial "mostly
  overlaid" by the text, too small to tell which lines cross its center (step 27a).
- Only IAM2016's edition is typed in; the text isn't compared with a second edition.
- Not verified: Part I in English by eye; the gearing hides it in renders.

## Decisions

- On the inside face, read from the front, as the evidence has it, not on the outside where it
  would be seen at once (owner, 2026-12-09). (Step 25c.)
- Height: Part II's Fragment A lines centered on the Exeligmos dial, Part I straight on above;
  margin 2 mm from the cover's edge for both parts (owner, 2026-12-09). (Step 25c.)
- IAM2016's edition, as F2021-SI Table S1 reproduces it (step 25c), with the one letter the
  2021 authors revise: Part I line 26's uncertain ε is engraved as their uncertain α, "to match
  the word Παρά" [F2021-SI p.6] (recommended, owner OK'd, 2026-12-11). The line's English stays
  IAM2016's translation.
- Only surviving letters drawn, each in its own place, as the Back Plate Inscription's, so the Bronze and By Evidence looks
  add the restored ones in place. (Step 25c.)
- The lines are placed from the Exeligmos dial's center (`i`) and the cover's left edge
  (`BackCoverInscription.placedLines`), read from the front; a change to the cover, its catches
  or axis i must keep `BackCoverInscriptionTests` passing, and the letters, 0.05 mm proud of the
  cover's inside face, must keep `CoverClearanceTests` passing. Its text is IAM2016's; all four
  inscriptions read their typed lines through `InscriptionLetter` (owner, 2026-12-09: inside
  face, placement as chosen).
- In English, IAM2016's translation line for line over its Greek; untranslated lines keep their
  Greek letters; the restored English is the translation's brackets, [Zeus] and [Kronos] (owner,
  2026-12-10). (Step 27j.)
