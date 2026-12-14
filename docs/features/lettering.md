# The engraved letters

## What it does

Every engraved Greek letter, on the dials and in the four inscriptions, is cut in the Aegean font,
a monoline epigraphic Greek by George Douros. Four letters the Mechanism's engraver cut in forms
the font doesn't have are drawn instead, from the editors' descriptions [IAM2016 §2.4, §4.4 vi]:

| Typed | Drawn as | Where |
|---|---|---|
| `2` (the papers' symbol) | A hooked alpha, the papyri's numeral 1000: a low, broad Λ whose left stroke curls over at the top like the head of a 2 | Back Plate Inscription line 29; Saros dial, cell 213 |
| `Ϛ` (6) | Three straight strokes, an Ε without its middle stroke | Every Greek numeral 6, 16 or 26: the Metonic years and skipped days, the Exeligmos dial's 16, the Age of the Moon scale, the Back Cover, the Parapegma |
| `Θ` | A circle with a central dot | Everywhere but the Back Cover: the inscriptions, the dials' names, the Saros index letters, Venus's synodic mark |
| `Θ` on the Back Cover | A narrow oval with a cross stroke (typed `ϴ` in its lettering) | The Back Cover Inscription |

The bars (over the Back Plate's index letters, the Saros glyphs' index letters and the Back Cover's one numeral) are drawn by
`LetteringShape`, and a bar rises to clear a letter taller than the capitals: Aegean's Φ
stands about 7% above and below them.

With the Lettering setting on English ([english-lettering.md](english-lettering.md)), the dials'
English words are the font's own letters and digits: an English line's 2 is a digit, never the
hooked alpha.

## How to use it

Nothing to switch: every view, `--render`, `--video` and the control channel's `capture` draw the
letters this way. To look closely, pan and zoom onto a line, for example the hooked alpha in
cell 213:

```
open build/Antikythera.app --args --control --defaults --date -204-05-12
scripts/control.sh camera 180 0 45 69.8 -51.0 -25
```

## How it works

- **The font** is `fonts/Aegean.ttf`, which neither the app nor the website ships. Our own
  TrueType reader (`scripts/fonts/TrueTypeFont.swift`, step 69) reads it in
  `scripts/bake-fonts.sh` (step 70): the outlines (`glyf`, composite glyphs moved and scaled into
  place), which glyph draws which character (`cmap`), each letter's advance (`hmtx`), the
  capitals' height (`OS/2`) and kerning (the old `kern` table; Aegean has none). The script
  writes those numbers, for ASCII and the Greek block only, into
  `Sources/Geometry/AegeanOutlines.swift`, as plain text Geometry reads once (`BakedFont`), with
  no font file and no Foundation. Numbers are written as Swift prints a Double, so they read back
  exactly: the baked letters are point for point the reader's. An Aegean installed on the Mac is
  never looked at. The gear and plate labels have their own font (Routed Gothic Narrow,
  [labels.md](labels.md)), baked the same way.
- **Baking again** after a font or the baked characters change: `scripts/bake-fonts.sh`, then
  `scripts/test.sh`. `scripts/bake-fonts.sh --check` says whether the committed files still match
  the fonts.
- **Laying out a line** (`LetteringShape.letterGlyphs`): each letter set after the last by its
  advance plus the pair's kerning, no ligatures; the line centered on its typographic width and
  its capitals' middle. Curves are cut into straight pieces at most 0.05 mm long, measured along
  their control points (`CurvePath`); a contour of control points only (a round letter can be
  drawn so) starts halfway between its first two. When the reader replaced Core Text, every
  ordinary letter the scene engraves came out point for point as before.
- **Drawn letters** (`DrawnLetter`): each is laid out as a stand-in letter of the font (Λ for the
  thousand sign, Ε for the 6, Ο for both thetas), so it takes that letter's room in its line and
  the letters after it stand where they would. Its outline then replaces the stand-in's: strokes
  as wide as the font's Ι, run along the described shape, square-ended and mitered, cut flat at
  the baseline and the capitals' top, worked out in code as closed outlines (step 69; Core
  Graphics stroked them before). The thousand sign is one outline, its descending stroke starting
  where it leaves the ascending stroke's edge; the oval Θ is a ring whose two edges are the
  centerline oval moved out and in by half a stroke, its counter split by the bar. The dotted Θ
  is the font's own Ο with a dot two strokes across filled in its counter.
- **What is typed stays the papers' text.** The Mechanism module keeps `2`, `Ϛ` and `Θ` as the
  editions print them (`Lettering.thousandSign`); only the Back Cover's lettering hands its
  thetas over as `Lettering.ovalTheta`, since only that inscription's engraver cut them so.
  Geometry decides how each is drawn.
- **Bars** run at their line's usual height (0.82 of the capitals above their middle, 0.585 on
  the Back Plate Inscription and the eclipse glyphs, whose lines are close), or higher, to stay 0.02 of the capitals' height clear
  of the tallest ink under them (`LetteringShape.barClearance`).

## Files

- `fonts/Aegean.ttf`: the font, unchanged, not shipped (`fonts/README.md`).
- `scripts/bake-fonts.sh`, `scripts/fonts/main.swift` (which characters are baked, the file
  written) and `scripts/fonts/TrueTypeFont.swift` (reading a font file).
- `Sources/Geometry/AegeanOutlines.swift`: the baked outlines, generated.
  `Sources/Geometry/BakedFont.swift`: reading them back.
- `Sources/Geometry/CurvePath.swift`: curves cut into straight pieces, a glyph's contours into
  loops.
- `Sources/Geometry/LetteringShape.swift`: the baked font, laying out a line, the bars.
- `Sources/Geometry/DrawnLetter.swift`: the four drawn letters.
- `Sources/Mechanism/GlyphMarks.swift`: `Lettering.thousandSign` and `Lettering.ovalTheta`.

- Tests: `LetteringFontTests` (every character engraved, in Greek and in English, all four
  inscriptions included, a glyph of the baked font, version 6.14; the four drawn letters'
  shapes and where each is used), `TrueTypeFontTests` (the baked outlines against numbers Core
  Text gave: sizes, advances, boxes of simple and composite glyphs, kerning, a contour of
  control points only),
  `BackPlateInscriptionTests/barsSitOverTheirOwnLetters` and
  `GlyphMarkTests/barsSitOverTheirOwnLetters` (each bar over its own letter and nearer it than the line above),
  the placement and clearance tests of every inscription and dial (`BackInscriptionTests`,
  `BackCoverInscriptionTests`, `ParapegmaInscriptionTests`, `FrontCoverInscriptionTests`,
  `RingMarkingsTests`), and `ReferenceImageTests` (the stored pictures in
  `Tests/AppTests/References/` include the letters).

## Known limits

- One form for each letter. The engraver's own variation (sigmas with diverging or parallel
  strokes, small raised omicrons, the two forms of Ξ in the Front Cover Inscription) and the
  imitation serifs of stone lettering [IAM2016 §2.4] aren't drawn: Aegean is unserifed.
- All letters are their line's one height; the plates' letters vary in size.
- The `--layout` SVG drawings write the letters as SVG text in Helvetica, so they show the digit
  `2`, a tailed `Ϛ` and a barred `Θ` ([layout.md](layout.md)).
- Not verified: the drawn letters against the CT images. Their shapes follow the editors' words,
  not measurements of the plates.
- Only ASCII and the Greek block are baked from Aegean: a letter outside them needs
  `scripts/fonts/main.swift` widened and a re-bake (`LetteringFontTests` name the missing one; in the app it stops with a message).
- The reader reads only what these two fonts use: no `GSUB` or `GPOS` (substitutions, mark
  positioning, OpenType kerning), no hinting, no composite glyph placed by matching points (it
  stops with a message). A font that needs any of them would be drawn wrong or not at all.

## Decisions

- **Aegean, for the engraved letters** (owner, 2026-12-09; its outlines baked since step 70): its capitals are monoline and
  epigraphic, and it has Ϲ, Ϛ and ω; licensed "free for any use" (`ASSETS.md`). Made from its
  own outlines, not looked up by name (step 27c's review). The SVG drawings keep Helvetica (owner, 2026-12-10).
- **The four letters drawn** (owner, 2026-12-10): the hooked alpha, the 6 and both
  thetas, after IAM2016 §2.4's descriptions. Freeth 2014's `3` and `4` are not engraved: their
  shapes are unknown, so their place in Saros cells 214 and 219 is left blank (owner,
  2026-12-10, step 37; [eclipse-glyphs.md](eclipse-glyphs.md)).
- **A bar clears a tall letter** (owner, 2026-12-10): Aegean's Φ is kept as designed and the bar
  over it rises, rather than every letter being squeezed to the capitals' height (step 27c; the
  Front Cover's barred Φ that called for it lost its bar in step 29, and the Saros dial's
  barred Φ has it).
- Every engraved Greek letter is made from Aegean's baked outlines (`LetteringShape.aegean`),
  never Core Text or a font looked up by name (step 69, so the web version can draw them; a
  missing character stops with a message, no fallback font); the papers' `2`, `Ϛ` and `Θ` stay typed as the editions print
  them and are drawn by `DrawnLetter` (the Back Cover's thetas handed over as
  `Lettering.ovalTheta`). A new character in any lettering must be a glyph of the font or a drawn
  letter (`LetteringFontTests`), and a bar clears the letters under it
  (`LetteringShape.barClearance`; owner, 2026-12-10: Aegean's tall Φ kept).
- **The drawn letters as computed outlines** (step 69; the design manifest's lettering lines
  re-approved, owner, 2026-12-14): the same strokes Core Graphics stroked, worked out in code.
  It also fixed two faults Core Graphics had left: the 6 at 1.2 mm
  came out with a thin, slanting upright, and at 2 mm and larger with its outer corners cut off;
  the thousand sign lost a small nub where its strokes met.
- **Baked outlines, no font file** (step 70; the plan, owner, 2026-12-14; the form and the
  ranges, recommended, owner OK'd, 2026-12-14): both fonts' outlines are compiled in as Swift
  files of plain numbers, not a data file beside the app: one needs Foundation to find it on the
  Mac and passing in on the web, the other neither. The full fonts stay in `fonts/`, in git with
  their licenses. Whole ranges are baked (Aegean's ASCII and Greek block; the labels' ASCII,
  Latin-1 and general punctuation), not only the letters drawn today, so a new label rarely needs
  a re-bake. `TrueTypeFontTests` check the baked numbers, the ones the app uses, against Core
  Text's; the reader itself runs only in the script.
