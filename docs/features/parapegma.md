# The Parapegma

## What it does

Engraves what survives of the Parapegma Inscription on the two Parapegma Plates above and below
the front dial, and the index letters that survive on the zodiac.

A parapegma is a star calendar. This one listed 42 events in the Sun's year: the Sun entering
each sign, the solstices and equinoxes, and the first and last morning and evening appearances of
stars [IAM2016 §3.1]. Each event's line starts with an index letter and ends with its degree in
the sign as a numeral. The same letter is engraved on the zodiac at that degree. So when the Date
pointer stands on a lettered degree, the reader looks up the line with that letter.

For example, col. ii line 5 reads Μ v Ταῦρος ἄρχεται ἀνατέλλειν. Α ("Μ: Taurus begins to rise.
1"), and the plate shows `Μ ΤΑΥΡΟΣΑΡΧΕΤΑΙΑΝΑΤΕΛΛΕΙΝΑ`. On the zodiac, Β stands in Libra's 11th
degree, and col. iii line 3 ends in the numeral ΙΑ (11): "[Β Haedi] rise in the evening. 11".

The text runs in four columns, one per season, each beside its quarter of the dial (Aries at the
top) [IAM2016 §3.9]:

| Plate | Column | Signs | Index letters | Lines | Lines drawn |
|---|---|---|---|---|---|
| upper | i (left) | Capricorn to Pisces | Α to Θ | 9 | 1–4 (Fragment 9), 8 |
| upper | ii (right) | Aries to Gemini | Ι to Σ | 11 | 3–11 (Fragment C) |
| lower | iii (left) | Libra to Sagittarius | Α to Λ | 12 | 1–6 (Fragments C and 22) |
| lower | iv (right) | Cancer to Virgo | Μ to Ω | 14 | 1, 3–6 (Fragments 22 and 20) |

Only the letters read on the bronze are drawn, in Greek capitals without accents, each in its
place along its line, with gaps where letters are lost. On the zodiac, the 13 index letters that
survive on Fragment C are drawn: Ψ and Ω in Virgo, Α to Δ in Libra, Ε to Θ in Scorpio, Ι to Λ in
Sagittarius [IAM2016 §3.4].

**In English** (Lettering → English, step 27j), each line is IAM2016's translation [IAM2016 §3.4]
after its index letter, which stays Greek, the signs and stars by their names' meanings, as the
zodiac's (owner, 2026-12-10):

| Line | IAM2016's translation | Drawn (plain) |
|---|---|---|
| ii.4 | Λ Hyades set in the evening. 24 | `Λ HYADES SET IN THE EVENING. 21` |
| ii.11 | Σ Arcturus sets in the morning. 10 | `Σ BEAR-GUARD SETS IN THE MORNING. 10` |
| iv.4 | Ξ Sirius [rises in the morning. nn] | `Ξ DOG` (the rest restored, blue with the tint) |
| iii.3 | [Β ] rise in the evening. 11 | `RISE IN THE EVENING. 11` after a gap (Β restored) |

The "24" is a misprint for the Greek's ΚΑ, 21, corrected. Col. i's line 4, untranslated, keeps its
Greek letters.

![The front face with the Parapegma](parapegma.png)

*205 BC May 12, 13:21 UT, from the window (`camera 0 0 640 0 -7 30`). Upper plate: col. i at the
left (its line 8, the numeral ΙΑ, ends just left of col. ii's lines), col. ii at the right. Lower plate:
col. iii at the left, col. iv at the right. The index letters are the small letters just outside
the zodiac's strokes at the lower left.*

## How to use it

The Parapegma Plates are shown by default, with the front plate (`front` in `--plates`). The
render's front view frames the dial, so to see the plates use the window. With the control
channel:

```
scripts/control.sh view front
scripts/control.sh camera 0 0 170 0 116 30     # the upper plate
scripts/control.sh camera 0 0 170 0 -123 30    # the lower plate
scripts/control.sh camera 0 0 60 -55 -60 30    # the index letters in Scorpio
```

In English, `scripts/control.sh lettering english` first.

The flat drawing has both too (in Greek): `.build/release/Antikythera --layout front.svg --face front`
([layout.md](layout.md)).

## How it works

**The text** is `ParapegmaInscription.columnOne` to `columnFour`, one typed line per line number,
one character per letter's place, read by `InscriptionLetter` as the back plates' inscriptions are
([back-cover-inscription.md](back-cover-inscription.md)): a capital is read on the plate, a small
letter is restored, `·` is lost, `_` is a blank. Line numbers are IAM2016 §3.9's, where the
reconstruction places Fragment C's lines (x+1 is line 3 of col. ii). Details left to the typing:

- Letters read only on Karo's 1905 photograph count as read.
- Blanks take whole places: one after each index letter ("about 2 mm"), a half-letter blank one,
  "one to two letters" two. The apparatus's blanks count even where the transcription doesn't
  print them: col. ii x+1's half letter after its Ι, and x+8's one letter before its faint Ε,
  ἐπιτέλλει v ἑσπέριο[ς, as x+6 and x+9 have theirs (step 29).
- The index letters of col. i's lines 1, 3 and 4 (Α, Β, Γ) come from §3.9's reconstruction. They
  aren't drawn (restored); they only set where the surviving letters stand.
- The numeral 16, printed ΙC, is typed with Ϛ, as on the Back Cover, and drawn as the engraver's 6,
  an Ε without its middle stroke ([lettering.md](lettering.md)).

**Sizes** [IAM2016 §3.2]:

- letters 2.75 mm tall, the middle of the measured 2.5 to 3.0 mm;
- a letter every 3.0 mm, the measured average;
- lines 5.1 mm apart on the upper plate, 5.6 mm on the lower, and 4.7 mm on Fragment 9 (col. i's
  top lines).

**Where the lines go** (`ParapegmaInscription.placedLines`), from the margins the edition measures
[IAM2016 §3.4]:

- col. i: line 1's top 2.5 mm below the upper plate's top edge, lines 1–4 at Fragment 9's
  spacing. Line 8 is halfway between col. ii's lines 8 and 9 and ends just left of col. ii's
  lines, as the edition places it. It is placed from its end.
- col. ii: line 11's baseline 7 mm above the upper plate's bottom edge, lines 5.1 mm apart.
- cols. iii and iv: line 1's top 7.5 and 7.2 mm below the lower plate's top edge, lines 5.6 mm
  apart.
- Across, where the editors' drawings put the columns, in millimeters from the plate's middle,
  at the drawings' own scale (the dial's outer edge, 81 mm in radius):

  | Column | Starts | Ends | Measured on |
  |---|---|---|---|
  | i | 5.0 mm in from the left edge | 3.8 right of the middle | the start: Fig. 3.1; the end: Figs. 3.7 on 3.10 |
  | ii | 4.4 right of the middle | 5.0 mm in from the right edge | the start: Figs. 3.7 on 3.10; the end: Fig. 3.1 |
  | iii | 5.0 mm in from the left edge | 2.3 left of the middle | Fig. 3.1 |
  | iv | 2.1 right of the middle | 5.0 mm in from the right edge | Fig. 3.1 |

  - **Fig. 3.1** is the editors' drawing of the whole front face, with each column drawn as a
    box. Its boxes stand 18 and 17.5 pixels in from the plate's edges (5.1 and 4.9 mm, taken as
    5.0), and 2.3 and 2.1 mm either side of the middle.
  - **Figs. 3.7 on 3.10:** Fig. 3.10 draws each fragment's outline in its place on the face.
    Fragment C's CT image (Fig. 3.7) was laid on its outline there, matched at the fragment's
    left and right edges (1.735 image pixels to a drawing pixel). On it, col. ii's lines start
    4.4 mm right of the middle, not at the box's 2.1: the boxes are schematic. Col. i's line 8,
    the ΙΑ "just against the present left edge" of the fragment, ends 3.8 mm right of the
    middle, 0.6 mm short of col. ii's lines, "immediately to the left of the beginnings" of them.
    Col. ii's line 9, its longest, ends about 4.5 mm short of the right edge, as the box has it.
  - **Fragment 20's rivet** stands at the exact middle of the lower plate's edge, "between the
    left margin of the text and this edge". On its CT image (Fig. 3.8), col. iv's first line's
    letters ΚΑΡΚΙ start about two places right of the rivet, so its Μ stood about below it, as
    a start 2.1 mm right of the middle has it, to within the image's blur (about 2 mm).
- A line too long for its column at 3.0 mm has its places narrowed to fit. 12 of the 26 lines
  are narrowed, to between 2.69 and 3.0 mm (col. iii's line 3 the tightest, 29 places). The
  edition says the spacing varied "considerably from line to line", and col. ii's line 9, narrowed
  to 2.71 here, runs at about 2.8 mm on Fragment C.

**The index letters** (`ParapegmaInscription.indexLetters`): the edition puts each "to the right
of" a graduation, counting the sign's first graduation as the 1st, in its view with Libra up. That
is clockwise, so each letter stands in the middle of that degree. The letters are 1.2 mm tall, as
measured. They stand "outside and immediately clockwise of" their stroke [IAM2016 §3.1]: past the
groove at the strokes' outer ends, 0.1 mm clear of its engraved edge (about 70.4 mm from the
center), squeezed to keep within the degree. The sign names fill the band between the letters and
the calendar ring (`FrontDialLayout.signBand`), so a letter mid-sign (Libra's Β, Γ, Δ) misses its
name ([front-dial.md](front-dial.md)).

**Drawing.** The plates' letters are one part, "Parapegma Inscription", held by the Parapegma
Plate (`Connections`, the plate's evidence class), standing 0.05 mm proud of the plates' front as
the zodiac's engraving does. The index letters are part of the Zodiac Scale's mesh
(`FrontScalesShape.zodiac`).

**In English** (`ParapegmaInscription.englishLettering`, step 27j), a line that starts with an
index letter and its blank (or two blanks) keeps the letter Greek in its place, read or restored;
its English (`IAM2016Translations.parapegma`) runs from the next place to the column's end at the
Greek's 2.75 mm, and a lost star's name is a gap before it. No line needs squeezing. How a line is
fitted is shared with the other inscriptions ([english-lettering.md](english-lettering.md)).

## Files

- `Sources/Mechanism/ParapegmaInscription.swift`: the text, the sizes, where each line goes, the
  index letters
- `Sources/Mechanism/GlyphMarks.swift`: `Lettering`'s curved line read from the front, with a
  width limit
- `Sources/Geometry/FrontScalesShape.swift`: the index letters on the zodiac
- `Sources/AntikytheraApp/MechanismScene.swift`: the engraved letters on the plates
- `Sources/AntikytheraApp/FrontLayoutDrawing.swift`: both in the flat drawing
- `Sources/Mechanism/Connections.swift`: the part's entry
- `Sources/Mechanism/IAM2016Translations.swift`: the English (CC BY-NC 4.0, step 27j)

## How it was checked

- `ParapegmaInscriptionTests`:
  - `eachLineShowsWhatSurvives`: every line's drawn letters are those IAM2016 prints outside its
    brackets, typed again separately in the test; the columns have 9, 11, 12 and 14 lines.
  - `lostStretchesKeepTheirCounts`: where the edition counts lost letters (–7–, –13–, –12–, –5–,
    –6–, –14–), the next surviving letter stands after them.
  - `eachLetterStandsInItsPlace`: each surviving letter drawn once, at its place times its line's
    pitch, read from the front, top up.
  - `everyLetterIsOnItsPlateClearOfTheRivets`: every point of every letter is on its plate, inside
    its column, and clear of both rivets.
  - `lettersDontTouch`: no two letters' boxes overlap.
  - `linesKeepTheMeasuredSpacingAndMargins`: the spacings and margins above, col. i's line 8
    halfway between col. ii's lines 8 and 9 and ending at its column's end.
  - `columnsStandWhereTheDrawingsPutThem`: each column's start and end as in the table above,
    every line starting at its column's start but col. i's line 8, which ends 0.6 mm short of
    col. ii's start. A planted fault (col. ii starting 2.0 mm right of the middle) made it fail
    (one-off, step 27b).
  - `longLinesAreNarrowedToFitTheirColumn`: a narrowed line fills its column exactly, no tighter
    than 2.65 mm (chosen, under line 9's measured 2.8), and exactly the 12 lines it lists are
    narrowed.
  - `indexLettersStandInTheirDegrees`: the 13 letters, in order, each in the middle of its degree.
  - `indexLettersFitBetweenTheStrokes`: every point of every index letter is outside the groove's
    engraved edge, inside the zodiac, and within its degree, clear of the lines its two strokes
    would draw if extended; every sign name lies wholly outside the letters. Redefined in step 29
    for the scale turned the right way out; planting the old placement (letters 1.5 mm inside the
    strokes' ends) failed it (one-off, step 29).
- In English (step 27j): `everyLetterIsOnItsPlateClearOfTheRivets` and `lettersDontTouch` run in
  both languages; `LongInscriptionEnglishTests/parapegmaIndexLettersStayGreek` checks each index
  letter Greek in its place, restored where its Greek is;
  `EnglishLetteringTests/iam2016TranslationsAsCorrected`, the names by meaning and the 21
  ([english-lettering.md](english-lettering.md)).
- `FrontLayoutDrawingTests/drawingShowsEveryRingSignPillarAndThePointer`: one text in the drawing
  for each Parapegma letter and each index letter.
- `ReferenceImageTests`: the three front cases re-approved with the letters, the only change
  (owner, 2026-12-09, step 26a), again with the columns moved, 0.87% of the pixels (owner,
  2026-12-09, step 27b), and again with the zodiac turned the right way out and col. ii x+8's
  blank, only the zodiac ring and that line changed (owner, 2026-12-10, step 29).
- Rendered at 4000 pixels and looked at close up: the index letters just outside the strokes in
  Virgo and Libra, clear of ΧΗΛΑΙ and ΠΑΡΘΕΝΟΣ; x+8's blank before ΕΣΠΕΡΙΟ lined up with x+9's
  before ΕΩΙΟΣ (one-off, step 29).
- Looked at in the window through the control channel, plates and zodiac close up: the columns
  read upright from the front, left-aligned, apart from each other; the index letters between the
  strokes, Ε next to Scorpio's divider. A first try with the columns 0.5 mm apart ran col. iii's
  line 3 into col. iv's (one-off, step 26a).
- Looked at in the window again with the columns placed from the drawings, both plates close up:
  col. i's ΙΑ just left of col. ii's lines, col. iii's lines ending 4.4 mm short of col. iv's,
  the lower rivet just left of col. iv's Μ (one-off, step 27b).
- IAM2016 Fig. 3.2, Fragment C's zodiac, was looked at for where the index letters stand across
  the scale: at 626 pixels wide the 1.2 mm letters can't be told from the strokes, and no other
  paper's figure shows them (one-off, step 27b).

## Not checked

- The outer margins and cols. iii and iv against the fragments: Fig. 3.1's boxes are schematic,
  and only col. ii's start and col. i's end were measured on a fragment laid in place. The
  figures are 620 pixels across the face, about 3.6 pixels a millimeter, so a place is good to
  about 0.5 mm, plus however far the drawing's outlines are from the fragments' true edges.
- How far outside the strokes the index letters stand is chosen (0.1 mm past the groove): IAM2016
  says only "outside and immediately clockwise", and its Fig. 3.2 is too coarse to show them.

## Known limits

- Restored letters show only in the evidence view's tint ([evidence-view.md](evidence-view.md));
  the other 29 index letters on the zodiac aren't drawn at all.
- Fragment 28, which the edition leaves unplaced (in col. i or col. iv), isn't drawn.
- Every line has one pitch, 3.0 mm or narrowed; the original's spacing varied from line to line.
  The numerals at the lines' ends don't line up in a column, as the original's probably did.
- Col. iv's 14 lines at 5.6 mm wouldn't quite fit the lower plate below its 7.2 mm margin
  (0.75 mm short); only its first 6 lines survive, so none is drawn past the edge.
- Letters are the Aegean font's capitals, all one height; of the engraver's own letter forms
  only the 6 and the dotted Θ are drawn ([lettering.md](lettering.md)).

## Decisions

- IAM2016's edition (§3.4) for the letters and §3.9's reconstruction for the line numbers and
  col. i's index letters; col. i's ΙΑ on line 8, the edition's preferred line (step 26a).
- Only surviving letters drawn, each in its own place, as the back plates' inscriptions (step 26a).
- Columns across the plates from the editors' drawings: the outer margins and cols. iii and iv
  from Fig. 3.1's boxes, col. ii's start and col. i's end from Fragment C laid in place (Figs.
  3.7 on 3.10), where the fragment and the box disagree (4.4 against 2.1 mm), the fragment
  (owner, 2026-12-09: follow the drawing, checked against the fragments; step 27b). Over-long
  lines narrowed to fit, as tight as 2.69 mm; col. ii's line 9 measures about 2.8 (step 27b).
- Index letters outside the strokes, past the groove, in their degree, tops out as the sign names,
  from IAM2016 §3.1's "outside and immediately clockwise"; until step 29 they stood between the
  strokes of a scale drawn inside out (step 26a, step 29).
- The lines are placed from the Parapegma Plates' edges and the edition's margins
  (`ParapegmaInscription.placedLines`), each column's start and end across the plate where
  IAM2016's drawings put them (step 27b), an over-long line narrowed to fit; a change to the front
  plates, the rivets or the zodiac's strokes must keep `ParapegmaInscriptionTests` passing (on the
  plate, inside the column, clear of the rivets, the index letters outside the strokes in their
  degree). Its text is IAM2016's (step 26a).
- In English, IAM2016's translation after the Greek index letter, the signs and stars by their
  names' meanings from IAM2016's own table (Crab, Dog, Eagle, Bear-guard), not the edition's Latin
  names; its "24" corrected to the Greek's 21 (owner, 2026-12-10). (Step 27j.)
