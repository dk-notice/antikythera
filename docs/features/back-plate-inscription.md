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

For example, line 3 reads in IJ2019's edition [χρῶμα κελ]α̣ινόν· vacat ([color (is)
da]rk), and the plate shows `ΑΙΝΟΝ`, after an eight-letter gap for the restored χρωμακελ.
Line 7, Λίβα· v μ̣έσαι· τὸ δὲ χρῶ-, shows `ΛΙΒΑ ΜΕΣΑΙΤΟΔΕΧΡΩ`, a blank letter where the
engraver left one. Line 18 is a row of index letters, `ΖΘ̄Σ Χ`.

**Which edition.** The ordinary lines follow Iversen & Jones's 2019 edition [IJ2019
pp.476–483]; the five rows of index letters (lines 4, 9, 18, 29, 36) follow Anastasiou et al.
2016 [IAM2016 §4.4 vi], because they name the dial's glyphs, which follow Freeth 2014's eclipse
scheme, not IJ2019's. Lines are numbered as IAM2016 numbers them: IJ2019's numbers run one
higher, and two higher after its new index row (its line 20, not drawn).

| Line (IJ2019's) | Source | Drawn |
|---|---|---|
| 0 (1) | lost | nothing |
| 1–3 (2–4) | IJ2019 | `ΗΓΟΥ`, `ΙΚΡΑΙΤ`, `ΑΙΝΟΝ` |
| 4 (5) | IAM2016, index row | `Ω` |
| 5–8 (6–9) | IJ2019 | `ΑΠΟΒΟ ΠΕΡΙΙΣΤΑΝΤΑ` … `ΜΑΜΕΛΑΝ` |
| 9 (10) | IAM2016, index row | `Α Ν Β Φ` |
| 10–17 (11–18) | IJ2019 | `ΑΠΟΘΡΑΙΚΙΑΣΠΕ` … `ΠΥΡΡΟΝ` |
| 18 (19) | IAM2016, index row | `ΖΘ̄Σ Χ` |
| 19–28 (21–30) | IJ2019 | `Α` … `ΜΑΜΕΛΑΝ` |
| 29 (31) | IAM2016, index row | `2Π̄ΚΖΦ` |
| 30–35 (32–37) | IJ2019 | `ΑΠΟΝΟΤΟΥΠΕΡΙ` … `ΜΕΛΑΝ` |
| 36 (38) | IAM2016, index row | `Τ Η̄ Θ Ρ̄ Ψ` |

Where IJ2019 reads differently from IAM2016 in the ordinary lines: line 1 drops Λ (the plate is
broken there) and reads Υ; line 3 reads IAM2016's unread trace as Α and restores κελ (three letters where IAM2016 has
five); lines 5, 7, 11, 14, 17, 23 and 25 read letters IAM2016 restored (5's last Α, 7's Ε and Ο,
11's ΕΚ, 14's Ε, 17's ΡΟΝ, 23's Α, 25's Π); line 10 reads Σ for Ν, from the CT, the PTMs and Fragment 25's
mirror offset; lines 13 and 19 drop a letter (13's last Ι, 19's Π); lines 30 and 32 end in a blank letter.
Where IJ2019 corrects the engraver (line 10's Θραικί⟨ου⟩ for the plate's ΘΡΑΙΚΙΑΣ, line 15's
λ⟨αι⟩ for ΛΗΝ), the plate's letters are drawn.

**In English** (Lettering → English, step 27i), each ordinary line is the matching line of
IJ2019's translation [IJ2019 §2.2, pp.476–477], drawn where its Greek line stands. The translation
breaks words where the Greek lines break, so the English does too. As in Greek, the plain look
draws only what the edition reads, and the tint adds the letters it restores (its square
brackets) in blue:

| Line | IJ2019's translation | Drawn (plain) |
|---|---|---|
| 5 | From the No[rtheast], they wheel abou[t] | `FROM THE NO` … `, THEY WHEEL ABOU` |
| 7 | the Southwest; medium-(sized); and the co- | the whole line |
| 22 | bo[ut to] | `BO` |
| 0 | [From the East, they wheel] | nothing (all restored) |

The five index rows stay Greek in both settings, as both editions' translations print them
(`ΖΘ̄Σ Χ`), so they still match the Saros dial's glyphs.

## How to use it

It is part of the back plate, shown by default:

```
.build/release/Antikythera --render back.png --view back --date -204-08-25T12:00
.build/release/Antikythera --layout back.svg --date -204-08-25T12:00
```

In English:

```
.build/release/Antikythera --render back.png --view back --date -204-08-25T12:00 --lettering english
scripts/control.sh lettering english
```

The flat `--layout` drawing stays Greek. It writes each letter as SVG text, the bars as overlines
([layout.md](layout.md)). In the window, zoom in on the back plate's right edge beside the Saros
dial.

## How it works

**The text** is `BackPlateInscription.lines`, one string for each line 0 to 36,
one character per letter's place: a capital for a letter read on the plate (uncertain, dotted ones
included), a small letter for a restored one, `·` for a lost letter not restored, a trace or an
erased letter, `_` for a letter's width left blank (the edition's *v*), and a combining macron
after a barred letter. Accents, word spaces, punctuation and line-end hyphens are left out; the
plate has none. Each line's comment gives IJ2019's reading and line number, or IAM2016's for an
index row. Line 0 is wholly lost, typed as IJ2019 restores it, ἀπ' Ἀπηλιώτου περιίσταν-, all
small letters; line 4 lost its first ten or so letters
[IJ2019 p.478]. The index rows' special symbol is typed `2`, as the dial's own glyph for cell 213
([eclipse-glyphs.md](eclipse-glyphs.md)), and both are drawn as a hooked alpha
([lettering.md](lettering.md)).

**Sizes** as measured [IAM2016 §4.4 vi]: letters 1.6 mm tall (Fragment A; 2.0 mm on F, measured
on CT), a letter every 2.1 mm along a line. The lines' spacing is the drawing's (below). Each letter is centered in its
place, so the spacing is the measured one, whatever the font's own.

**Where the lines go** (`BackPlateInscription.placedLines`, worked out once) follows Iversen's
drawing of the inscription beside the Saros dial [IJ2019 Fig. 1]:

- **Measured on the drawing.** The drawing is to scale with the dial: g to the Exeligmos dial's
  center i is 220.8 pixels for 26.4 mm, so 8.36 pixels a millimeter, and the spiral's turns
  then come out 8.19 mm apart (the edition's 8.2). Each line's height and start were read on
  the printed figure, in millimeters from g, and are `BackPlateInscription.drawn`. A line starts
  at its first drawn letter's edge plus 0.45 mm (chosen: half a place less half a drawn
  letter). Lines 1–4, whose beginnings are lost, are counted back from a letter as the figure
  draws it, by its place in the typed line (line 1's Λ, though IJ2019 restores it; line 3's Ι is
  at place 9 with IJ2019's κελ, 10 as typed from IAM2016 before, so step 27d moved its start one
  place). Lines 18, 29 and 36 are counted back the
  same way, because the two editions read their index letters differently.
- **Heights.** Each block is evenly spaced, at the spacing of the straight line fitted (least
  squares) to its drawn lines' heights (`BackPlateInscription.lineSpacing(of:)`): 2.47 mm in the
  upper block (Fragment A), 2.93 mm in the lower (F). Line 0, with no letters on the drawing, is
  left out of the fit and lands 1.15 mm above the room the drawing leaves for it; no other line
  is more than 1.3 mm from its drawn height (line 18 the farthest). The edition's 3.0 mm is a mean
  over both fragments [IAM2016 §4.4 vi]: at 3.0 the upper block stood about 9.5 mm taller than
  drawn, its ends up to 4.6 mm off and line 0 5.8 mm above its room (until step 27g).
- **Starts.** Each line starts where it is drawn. The drawing has a straight left margin where
  the dial curves away (lines 5–8 about 44 mm from g, lines 30–35 about 55 mm) and follows the
  dial between; lines 1–4, placed by a letter the figure draws, start 38 to 43 mm from g. A line never starts closer than 0.3 mm to the dials' outer scale. This model's Saros
  scale is a little larger than the drawn one, so lines 6–8, 10–18 and 30 are held off, by up
  to 8.0 mm (line 8), and line 5 with line 6, to stand out from it. The paragraphs' first lines (5, 10, 19, 30) stand out one letter
  ("in ecthesis" [IAM2016 §4.4 vi]). Line 19, the first line below where the dial comes nearest
  the plate's edge, has room for only half a letter, and the drawing shows none; line 20 is moved out
  1.2 mm for it.
- **The plate's edge.** A line runs right to 0.3 mm from the plate's edge (the case wall's
  face). A line longer than its room is squeezed: its letters come closer, and narrowed if they
  would touch. Lines 5–6, 10–11, 20–25 and 34 are squeezed, line 20 most (76%). In the drawing,
  lines 20–25 run about 1.5 mm past this model's 171 mm plate.

The upper block's lines run from 7 mm to 52 mm below b1's center, the lower's from 106 mm to
155 mm.

**Bars** over the index letters run just over their capitals, their middle 0.585 of the letter's
height above its middle (`BackPlateInscription.barHeight`), as the Front Cover's numerals had
them until step 29 took their bars away: at the usual 0.82 and the upper
block's 2.47 mm, line 18's bar over Θ stood 0.26 mm under line 17 and read as underlining it.

**Drawing.** `BackPlateInscription.lettering()` gives one `Lettering` per letter, read from the
back; the scene engraves them like the dials' inscriptions (`LetteringShape`, `Material.engraving`)
as the part "Back Plate Inscription" (`Connections`, evidence class of the back markings).

**In English** (`BackPlateInscription.englishLettering`, step 27i), the translation is
`BackPlateInscription.english`, one string for each ordinary line, keyed by this project's line
numbers (IJ2019's 1 is 0 here; its 21 is 19). `EnglishLettering.typed` reads the edition's square
brackets as restored letters, `·` as a blank for lost text it doesn't restore ("- - -" in line 2),
and writes the line in capitals. Each English line is one line of text, not letter by letter:
its ink starts where the Greek line's first letter stands (the line's start less
`firstLetterInset`, 0.45 mm) and may run to 0.3 mm from the plate's edge. It keeps the Greek's
1.6 mm height and is squeezed along its length where it is too long, down to
`EnglishLettering.squeezeFloor` (0.7, the dials' English floor); a line that would need more is drawn
smaller instead. None does: the tightest, line 7, is squeezed to 71%. Mechanism can't read
fonts, so the scene passes in `LetteringShape.inkExtent`, the font's measure of a line's ink. The
index rows keep their Greek letters in their places. The scene builds both languages' meshes at
launch and draws the one the setting picks.

## Files

- `Sources/Mechanism/BackPlateInscription.swift`: the text, the sizes, where each line goes;
  the English (step 27i)
- `Sources/Mechanism/LetteringLanguage.swift`: `EnglishLettering.typed`, reading a translation's
  brackets; `EnglishLettering.fitted` and `squeezeFloor`, fitting a line to its room, shared with
  the other long inscriptions (step 27j)
- `Sources/Geometry/LetteringShape.swift`: `inkExtent`, the font's measure an English line is
  fitted by
- `Sources/Mechanism/InscriptionLetter.swift`: reading a typed line into letters' places, shared
  with the Back Cover Inscription ([back-cover-inscription.md](back-cover-inscription.md)), the
  Front Cover Inscription and the Parapegma Inscription
- `Sources/AntikytheraApp/MechanismScene.swift`: the engraved letters on the back plate, in
  each language
- `Sources/AntikytheraApp/LayoutDrawing.swift`: the letters in the `--layout` drawing
- `Sources/Mechanism/Connections.swift`: the part's entry

## How it was checked

- `BackPlateInscriptionTests`:
  - `eachLineShowsWhatSurvives`: every line's drawn letters are those IJ2019 prints outside its
    brackets (the index rows: IAM2016), typed again separately in the test; bars only over Θ
    (18), Π (29), Η and Ρ (36).
  - `eachLetterStandsInItsPlace`: each surviving letter drawn once, in order, spaced by its line's
    pitch times its places apart; lines 0 to 36 placed.
  - `indexRowsNameSolarGlyphsTheDialDraws`: every letter of the five index rows names a glyph with
    a solar prediction in the Eclipse Year Model the dial draws, each a different glyph (a letter
    read without a bar may name the barred one, as a bar can wear away).
  - `everyLetterIsOnThePlateClearOfTheDials`: every point of every letter and bar is 0.3 mm inside
    the plate and outside both spirals' outer scale; the blocks in their spaces. Run in Greek
    and English.
  - `lettersDontTouch`: no two letters' boxes overlap, bars included; in English, no two lines'.
  - `englishLinesStartWhereTheGreekDo`: each English line's ink starts `firstLetterInset` inside
    its Greek line's start, at its Greek line's height; the index rows' Greek letters, in order.
  - `englishLinesStayReadable`: no English line squeezed below 0.7 nor drawn below 85% of 1.6 mm.
  - `theDialsClearanceBandReachesTheBarsTops`: the band a barred row keeps clear of the dials
    (`BackPlateInscription.barTop`, Mechanism) reaches the top of each bar as drawn
    (`LetteringShape.bar(over:)`, Geometry), so the two copies of the bar's proportions can't
    drift apart unseen (step 37).
  - `barsSitOverTheirOwnLetters`: each of the four bars, restored letters drawn too, is clear of
    its own letter and at most half as far from it as from the line above (or, under a short
    line, from where its letters would be).
  - `linesKeepTheMeasuredSpacing`: each block evenly spaced at its fitted spacing, which lies
    between the drawing's 2.3 mm and the edition's 3.0; no line squeezed below 0.7; the
    paragraphs' first lines starting left of the next.
  - `linesStandWhereTheDrawingPutsThem`: each block fitted to IJ2019 Fig. 1's lines (their
    distances from the drawn heights add up to nothing), no line, line 0 included, more than
    1.5 mm from its drawn height; each line starting where drawn, unless the dials hold it off
    or a paragraph's first line moves for standing out.
- `EnglishLetteringTests/bracketsMarkTheRestoredLetters`: a typed line's capitals, its brackets
  taking no place, the letters inside them restored, `·` a blank.
- `EnglishLetteringTests/backPlateLinesHaveIJ2019sTranslation`: every ordinary line and no index
  row has English; line 0 wholly restored, line 16 wholly read, line 5's restored letters RTHEAST
  and T.
- `LetteringFontTests/englishLettersComeFromTheFontAsTheyAre`: the English lines' letters and
  punctuation are the font's own glyphs.
- `CutawayTests/everyDrawnMeshIsClosed`: draws each language, so the English parts' labels are
  built and checked too.
- `LayoutDrawingTests/drawingShowsEveryAxisCellAndPointer`: a text in the drawing for every letter,
  and a barred Π.
- `ReferenceImageTests` (`back-quarter-year`): re-approved with the inscription (step 25b), and
  with the lines placed from the drawing (owner, 2026-12-09, step 27a); still within tolerance
  after step 27g's spacing, so not re-approved.
- Rendered from the back at 3000 × 3000 in Greek, English and English with the tint, and the
  lower block captured in a live window (`--control`, `camera 180 0 110 -62 -132 0`): each English
  line in its Greek line's place, the read words alone in the plain look, the restored letters
  blue with the tint (NO*RTHEAST*, BO*UT TO*), the Greek unchanged; `lettering greek` switched
  back in the window. At a first squeeze floor of 0.8, lines 7 and 10 were drawn at 1.42 and
  1.46 mm and stood out from their neighbors, hence 0.7 (one-off, step 27i).
- Rendered from the back at 4000 × 5000 before and after the fitted spacing: the upper block
  tighter, each line clear of the dial; line 18's bar first read as underlining line 17, and
  after it was lowered sits over its Θ. The lower block, outside the frame, was looked at in the
  `--layout` drawing: evenly spaced, line 29 `2Π̄ΚΖΦ` (one-off, step 27g).
- Fault planted: the bars back at 0.82; `barsSitOverTheirOwnLetters` failed (one-off, step 27g).
- Rendered from the back at 4000 × 5000 with IJ2019's readings: the upper block's new letters
  (line 1's ΗΓΟΥ, 3's ΑΙΝΟΝ, 7's ΜΕΣΑΙΤΟΔΕΧ, 10's ΑΣ) in place, clear of the dial; the lower
  block was outside the frame and is covered by the tests only. `back-quarter-year` still
  matched its reference within tolerance (one-off, step 27d).
- Every line's letters and the feature page checked against IJ2019's edition and apparatus, and
  the corrections made (one-off, step 27d).
- Rendered from the back and compared by eye with IJ2019 Fig. 1: the straight margins at the
  top of the upper block and the foot of the lower, the lines between following the dial
  (one-off, step 27a).
- Fault planted: every line started at the dials' margin instead of where drawn;
  `linesStandWhereTheDrawingPutsThem` failed (one-off, step 27a).
- Rendered from the back and drawn flat; the lines read the right way round, follow the dials'
  curve and stay clear of the scale (one-off, step 25b).
- Fault planted: Β in line 9 changed to Μ, a lunar-only glyph; `eachLineShowsWhatSurvives` and
  `indexRowsNameSolarGlyphsTheDialDraws` failed (one-off, step 25b).

## Not checked

- The drawing against the bronze: Iversen's drawing is the only placement measured. The
  edition's CT image of Fragment F (IAM2016 Fig. 4.4) is printed at 150 dpi, too coarse to
  measure letters or lines on. The drawing's tighter spacing on Fragment A (2.3–2.7 mm against
  the edition's mean of 3.0, which it says holds for both fragments) is unexplained; the drawing's
  is used.

## Known limits

- The restored letters show only in the evidence view's tint ([evidence-view.md](evidence-view.md)).
  The lost lunar paragraphs on the plate's left side and upper right corner aren't drawn: no
  edition restores them.
- In English, a line's read and restored words are as the translation brackets them, which needn't
  match the Greek letter for letter (line 6's "[sub]side" against the Greek's [κατ]αλήγουσι).
  The English is drawn in the font's own spacing, not in the Greek's places.
- The English is IJ2019's translation word for word, its parentheses ("medium-(sized)") and
  punctuation included; the plate's Greek has neither.
- The lines' spacing follows Iversen's drawing (2.47 and 2.93 mm), tighter than the edition's
  stated mean of 3.0 mm, most on Fragment A.
- Lines 20 and 22 are squeezed further than the ±15% spread measured [IAM2016 §4.4 vi] (to 76%
  and 77%), because this model's Saros spiral is larger than the one Iversen draws: its
  outermost turn is 72.25 mm from g (chosen within IAM2016's 73 ± 2 mm so the two spirals' ends
  meet), about 70.4 mm on [IJ2019 Fig. 1]. The strip outside the last turn is not the cause: the
  drawing has it as wide as the others (its 46 lines there 6.7 mm long, median; measured in step
  37, which had planned to narrow it). The drawing also runs these lines past this model's plate
  edge. The dial isn't shrunk and the plate isn't widened for them (owner, 2026-12-11 and
  2026-12-10).
- The index letters' bars sit lower than those of the Saros dial's glyphs they name (0.585 of a
  letter's height against 0.82); the dial's cells have room for the usual height.
- Letters are the Aegean font's capitals, all one height. Of the plate's own letter forms the
  hooked alpha (line 29) and the dotted Θ are drawn; the likely cursive omega of line 4 isn't, as
  the edition types it Ω ([lettering.md](lettering.md)).

## Decisions

- The index rows IAM2016's, not IJ2019's (owner, 2026-12-09): IJ2019 reads a barred Ω before
  the symbol in its line 31, a glyph with only a lunar prediction in the Eclipse Year Model the
  dial draws; its new index row (its line 20) isn't added either. IJ2019's glyph scheme is parked
  in `docs/ideas.md`. (Step 25b.)
- The ordinary lines IJ2019's, the newer readings from the CT and PTMs (owner, 2026-12-09), read
  from its edition and apparatus, pp. 476–483; where it corrects the engraver's wording, the
  plate's letters are drawn. (Step 27d.)
- Only surviving letters drawn in the plain look, each in its own place, gaps as wide as the
  restorations; the evidence view's tint adds the restored letters in those gaps (step 27e).
  (Step 25b.)
- Line 0 typed with IJ2019's restoration, drawn only by the tint, placed a spacing above line 1 at
  the block's fitted spacing, and starting at line 1's drawn start, from which it stands out
  (owner, 2026-12-10; steps 27e, 27g).
- Lines placed from Iversen's drawing [IJ2019 Fig. 1]: each line's start as drawn, held off the
  dials where this model's scale is larger (step 27a; replaced step 25b's rule, one letter in
  from the dials' curve). Measured on the papers' figures only, not NYU's PTMs (owner,
  2026-12-09).
- **Each block at the drawing's spacing** (owner, 2026-12-10, step 27g): evenly spaced, fitted
  by least squares to its drawn lines (line 0 left out, `notDrawn`), not at the edition's 3.0 mm
  mean (owner's choice of 2026-12-09, replaced): at 3.0 line 0 stood 5.8 mm above its room. Only
  the Back Plate was re-set: the other three inscriptions fit, their narrowed lines within the
  plates' own variation, so step 27g left their measured places alone. No plate changes size.
- **Bars just over their letters** at 0.585 of the height (the Front Cover's, until step 29): at 0.82 they read
  as underlining the line above at 2.47 mm (step 27g).
- **Line 29 without IAM2016's `·ΛΞ`** (owner, 2026-12-10, step 27g): the traces fit no three
  letters [IJ2019 p.494], and F2014-SI Fig. S6 reads none; the line is `2Π̄ΚΖΦ`, its symbol
  where the drawing puts it. IJ2019's barred Ω before the symbol stays out with its glyph scheme
  (above).
- Where the dial leaves a paragraph's first line no room to stand out a whole letter, it stands
  out half a letter, so the next line isn't squeezed below 0.7 (line 19). (Step 27a.)
- **English: IJ2019's translation, line for line** (owner, 2026-12-10, step 27i): each line
  where its Greek line is, the edition's brackets as restored letters, its "- - -" blank. The
  index rows stay Greek: both editions' translations keep them so, and transliterating would make
  Η and Ε both E, Ω and Ο both O (owner, 2026-12-10).
- **An English line fitted, not set letter by letter** (step 27i): its ink starts where the Greek
  line's first letter stands, the Greek's 1.6 mm height kept, squeezed to no less than 0.7 (the
  dials' English floor, `EnglishLettering.squeezeFloor`), smaller only past that. A floor of 0.8 drew lines
  7 and 10 smaller than their neighbors.
- The symbol typed as `2`, as the dial's glyph for cell 213, so the row and the glyph it names
  match; both are drawn as a hooked alpha (step 27c). (Step 25b.)
- The lines stand where Iversen's drawing puts them (`BackPlateInscription.drawn`, measured on
  IJ2019 Fig. 1 in millimeters from g), a line held off the dials where this model's scale is
  larger (`BackPlateInscription.placedLines`); a change to the spirals, the plate or the letter
  sizes must keep `BackPlateInscriptionTests` passing (letters and bars clear of the dials, no
  line squeezed below 0.7, lines where drawn unless held off), and its index rows must name solar
  glyphs `EclipseGlyphs` draws. The index rows (4, 9, 18, 29, 36) are numbered as IAM2016
  numbers them.
