# The Front Cover Inscription

## What it does

Engraves what survives of the Front Cover Inscription on the outside face of the Front Cover
([case.md](case.md)). The inscription describes the planets' synodic cycles in turn: each
planet's stations, its greatest distances from the Sun, its conjunctions, and the days between
them, Venus (Φωσφόρος) and Jupiter (Φαέθων) by name [IAM2016 §6.1]. 43 consecutive lines survive,
each broken off at both ends, on Fragments G, 26 and 29 and the accretion's offsets.

In the 2021 model, index letters on the planets' rings point into these lines, Α to Ω
([ring-markings.md](ring-markings.md)); the lines' starts, where the letters would stand, are lost.

The text was on the outside face, upright [IAM2016 §6.1]. So with the Front Cover shown, it reads
straight away from the front, over the dial it covers.

Only the letters read on the bronze are drawn, in Greek capitals without accents, each in its own
place along its line. Where letters are lost, the line has a gap as wide as the letters the
editors restore there, or as wide as the edition counts.

For example, line 6 reads in the edition ]ΥΣ υ̅ξ̅β̅, ἑ̣κάστην δ᾿ ἀποκατάστασιν ἐν ἡμέρ̣αις
φ̅[π̅δ̅, and the cover shows `ΥΣΥΞΒΕΚΑΣΤΗΝΔΑΠΟΚΑΤΑΣΤΑΣΙΝΕΝΗΜΕΡΑΙΣΦ` with bars over the second Υ,
Ξ, Β and Φ. The bars mark numerals: υξβ is 462, the years of Venus's period relation (289
returns in 462 years) behind the 2021 model's Venus train [F2021-SI §2.4.1], and φ[πδ] 584, its
last two letters restored.

**In English** (Lettering → English, step 27j), each line IAM2016 translates is its line of the
translation [IAM2016 §6.4], drawn over its Greek, 1.7 mm tall
([english-lettering.md](english-lettering.md)). Words restored past a line's broken ends are
drawn only by the tint, in blue:

| Line | IAM2016's translation | Drawn (plain) |
|---|---|---|
| 2 | greatest] elongation [ | `ELONGATION` |
| 6 | ]… 462, and each restitution in 5[84] days [ | `462, AND EACH RESTITUTION IN 5` … `DAYS` |
| 9 | ] it arrives at the evening station, being distant from the [Sun | `IT ARRIVES AT THE EVENING STATION, BEING DISTANT FROM THE` |
| 15 | ]… [ | its Greek letters |

Four lines are untranslated (15, 16, 42, 43) and keep their Greek letters. Two misprints in the
translation are corrected to its own Greek: line 5's "4[6]2" (the Greek reads 462 whole) and line
36's "as far as far as".

![The Front Cover Inscription over the dial](front-cover-inscription.png)

*From the front, with the Front Cover shown (`--plates back,front,circular,display,main,case,front-cover`).*

## How to use it

The Front Cover is hidden by default. Show it and look from the front:

```
.build/release/Antikythera --render fci.png --view front --plates back,front,circular,display,main,case,front-cover --date -204-08-25T12:00
```

In English, add `--lettering english`.

In the window: View → Plates → Front Cover. With the control channel, `scripts/control.sh
camera 0 0 160` looks at it closer.

## How it works

**The text** is `FrontCoverInscription.lines`, one string per line, one character per letter's
place, typed as `InscriptionLetter` reads them (as the other plate inscriptions are):

- a capital is a letter read on the plate (uncertain, dotted ones included);
- a small letter is one the editors restore;
- `·` is a letter lost but not restored, or a trace;
- `_` is a letter's width left blank (the edition's *v*);
- a combining macron after a letter puts a bar over it (the numerals).

Each line's comment gives the edition's line as printed. A line starts with the letters the
editors restore before its first surviving one, if any (line 9's "παρ]"). The year sign L (line 5)
is drawn as L. The elision mark (δ᾿) takes no place.

**Sizes** as measured on Fragment G [IAM2016 §6.2]:

- letters 2.0 mm tall, a letter every 2.2 mm along a line;
- lines 2.6 mm apart, much tighter than the Back Cover's 3.5 mm.

Each letter is centered in its place, so the spacing is the measured one, whatever the font's
own. A numeral's bar runs lower than on the other inscriptions, 0.05 mm over its capitals and at
most half as far from them as from the line above: at the usual height it would reach the letters
above, and halfway between the lines it reads as underlining them
(`FrontCoverInscription.barHeight`, `Lettering.barHeight`). Over the taller Φ the bar rises to
stay clear of it ([lettering.md](lettering.md)).

**Where the lines go, top to bottom** (`FrontCoverInscription.placedLines`): the 2021 authors size
their cover from this text. Mercury's section needs six lines before the edition's line 1, and
Saturn's ends at line 43: 49 lines, about 127 mm, on their 128.8 mm plate [F2021-SI §2.4.2].
So the edition's line `n` is the plate's line `n + 6`, and the 49 lines' 2.6 mm bands are
centered on the cover: line 1 is 46.8 mm above the cover's middle, line 43 62.4 mm below it.

**Where the lines go, side to side:** every line is broken off at its start, so none gives a
margin. Each line's first surviving letter (or trace) is placed where it was measured, and line
33 sets the margin:

- **Measured:** on the CT composite of the three plate fragments [IAM2016 Fig. 6.1], the plate's
  broken left edge at each line, its height read from the figure's line numbers. The scale is
  from their spacing (12.12 pixels a line, at 2.6 mm), and the figure is turned 1.7° to set the
  lines level. The results are `FrontCoverInscription.firstLetterOffsets`, in millimeters from
  line 33's.
- **Checked:** on the upper lines (1 to 13), each line's letters fill the plate's measured width
  to within about three letters, so the text runs to the broken edge. Lower right, lines end 5 to
  12 letters short of the plate's edge, where the surface "tapers to complete smoothness"
  [IAM2016 §6.2].
- **The margin:** line 33's word ἀποκα]ταστάσεις has its first five letters restored. That word is
  taken as the line's start, 2 mm from the cover's left edge, the Back Cover's margin [IAM2016
  §5.2].
- **The right edge:** a line whose last place, a letter, a trace or a restored letter, would pass
  2 mm from the right edge is narrowed to fit, as the spacing varies by up to about 10% from line
  to line [IAM2016 §6.2]: lines 15 and 16 by under 2% (both end in a trace, a mark on the bronze
  though not drawn); lines 7, 9, 13 and 29 by 3 to 8% for their restored endings (step 27e). Only
  each line's first letter is measured, so no measured letter moves.

The surviving text runs from line 1, at the right (only Fragment G's upper right piece reaches
that high), to lines 37–43 at the lower left on Fragment 29.

**Drawing.** `FrontCoverInscription.lettering()` gives one `Lettering` per letter, read from the
front, and the scene engraves them on the cover's outside face as the part "Front Cover
Inscription" (`Connections`, the cover's evidence class). They stand 0.05 mm proud of the face,
behind the moulding's lip.

**In English** (`FrontCoverInscription.englishLettering`, step 27j), each translated line
(`IAM2016Translations.frontCover`) is one line of English from its Greek line's first read or
restored letter to the end of its last place, at `englishLetterHeight`, 1.7 mm: the lines are
0.6 mm apart, and at 2.0 mm a comma's tail touched a parenthesis on the line below. The tightest
are lines 38 and 40, short fragments on Fragment 29: line 38 squeezed to 72%, line 40 to 70% and
drawn smaller, 1.59 mm. How a
line is fitted is shared with the other inscriptions ([english-lettering.md](english-lettering.md)).

## Files

- `Sources/Mechanism/FrontCoverInscription.swift`: the text, the sizes, the measured offsets,
  where each line goes
- `Sources/Mechanism/GlyphMarks.swift`: `Lettering.barHeight`, a line's own bar height
- `Sources/Geometry/LetteringShape.swift`: the bar drawn at it
- `Sources/AntikytheraApp/MechanismScene.swift`: the engraved letters on the Front Cover
- `Sources/Mechanism/Connections.swift`: the part's entry
- `Sources/Mechanism/IAM2016Translations.swift`: the English (CC BY-NC 4.0, step 27j)
- `scripts/relight-ptm.swift`: relights NYU's PTMs of the fragments ([ASSETS.md](../../ASSETS.md))

## How it was checked

- `FrontCoverInscriptionTests`:
  - `eachLineShowsWhatSurvives`: every line's drawn letters are those IAM2016 prints outside its
    brackets, taken from the edition separately from the typed lines; the bars over exactly the
    surviving numerals' letters.
  - `eachLetterStandsInItsPlace`: each surviving letter drawn once, in order, at its place times
    its line's pitch from the line's start, read from the front; 43 lines placed.
  - `everyLetterIsDrawn`: every letter has an outline in the font, L included.
  - `lettersReadFromTheFront`: Γ's bar reaches right of its stem, towards larger x.
  - `everyLetterIsOnTheCover`: every point of every letter and bar on the cover's plate, at least
    2 mm from its left and right edges.
  - `lettersDontTouch`: no two letters' boxes overlap, the numerals' bars included.
  - `barsSitOverTheirOwnLetters`: each bar clear of its own letters' tops, and at most half as far
    from them as from the line above's bottoms.
  - `linesStandWhereMeasured`: 2.6 mm spacing; line 1 the plate's 7th of 49, the block centered;
    line 33's start at the margin; each line's first place at its measured offset.
  - `longLinesAreNarrowedToFit`: only the lines whose last place would pass the margin are
    narrowed, each to end at it, by no more than 10%: lines 7, 9, 13, 15, 16 and 29, to 94%, 92.4%,
    96.2%, 99%, 99.2% and 96.6% of the pitch (step 27e; before it, lines 15 and 16 only).
- In English (step 27j): `everyLetterIsOnTheCover` and `lettersDontTouch` run in both languages;
  `LongInscriptionEnglishTests` checks each English line's start and size, the bracketed words
  restored (GREATEST in line 2, SUN in line 9), and the untranslated lines in Greek
  ([english-lettering.md](english-lettering.md)).
- `CoverClearanceTests/everythingStaysClearOfTheCovers`: the letters set into the cover's outside
  face, standing 0.05 mm proud of it, behind the moulding's lip.
- Rendered from the front with the cover shown, and looked at in a window through the control
  channel, close up and exploded: the text reads the right way round over the dial, in Fragment
  G's shape, line 1 at the upper right and lines 37–43 at the lower left; exploded, the letters
  go with the cover (one-off, step 26b).
- The typed lines checked against the edition's text by a second route (the brackets, accents,
  traces and blanks stripped from the printed lines by a script): all 43 lines agree (one-off,
  step 26b).
- Checked against a second figure, the 2021 team's own CT composite of the same fragments
  [F2021 Fig. 1b], with its line numbers and 5 cm scale bar: the plate's broken left edge traced
  at each line, measured from the mean of lines 8–15 on both figures. Fragment G's lines 5–31
  agree with IAM2016 Fig. 6.1, mostly within 2 mm (up to 3.3) where the edge is clear of the
  figure's drawn outlines. Fragment 29's pieces don't: F2021 joins them to G further right,
  about 4 mm at line 33 and up to about 10 mm at line 38. IAM2016's placement is kept (owner,
  2026-12-09) (one-off, step 27b).
- NYU's PTMs of Fragment G (11–16), relit at a low light: the lines show as rows, but too faintly
  to tell one line from another, so the measuring was done on IAM2016's Fig. 6.1. NYU's 3D model
  of Fragment G has IAM2016's proportions, 115 × 94 mm (one-off, step 26b).

## Not checked

- Each offset is good to about a pixel of Fig. 6.1 (0.2 mm), plus however much a letter at the
  break sits in from it; the check against F2021 Fig. 1b (above) agrees to about 2 mm on
  Fragment G.
- The text against a second edition: only IAM2016's is typed in.

## Known limits

- The two composites join Fragment 29 to Fragment G differently (above). Line 33, on
  Fragment 29, sets the margin, so by F2021's join Fragment G's lines would all stand about 4 mm
  further left on the cover, and Fragment 29's lines further right of them than drawn here, by up
  to about 10 mm (line 38).
- Restored letters show only in the evidence view's tint ([evidence-view.md](evidence-view.md)).
- The English is 1.7 mm against the Greek's 2.0 mm, for its punctuation.
- At 2.2 mm a letter the restored endings of lines 7, 9, 13 and 29 would run 3 to 8 mm past the
  2021 model's 128.8 mm cover, so those lines are narrowed to 92–97% of the pitch. The 2021 cover
  may be narrower than the plate IAM2016's restorations assume.
- Every letter has the same spacing, 2.2 mm (six lines a little less, above); the plate's ranges about
  10% either way from line to line [IAM2016 §6.2].
- Letters are the Aegean font's capitals, all one height; of the engraver's own letter forms
  only the dotted Θ is drawn ([lettering.md](lettering.md)).
- A numeral's bar is drawn over each of its letters separately, so it shows as short bars with
  gaps, not one.
- At 0.6 mm between lines, a numeral's bar is close to the line above too; close up it can look
  like an underline of the letters above it.
- The lines lost before line 1 and after line 43 are not drawn: their text is not known. The two
  fragments the editors could not place (42 and 51) are not drawn.

## Decisions

- On the outside face, read from the front with the cover on, as the evidence has it [IAM2016
  §6.1]. (Step 26b.)
- The 2021 dial-only cover kept: the inscription fits it, 49 lines at 2.6 mm on 128.8 mm; the
  whole-face cover is not wanted (owner, 2026-12-09; [ideas.md](../ideas.md), "Not wanted").
- Side to side: each line's first place at the plate's broken edge measured on IAM2016 Fig. 6.1,
  line 33's restored start at a 2 mm margin; not the edition's printed layout, whose spacing
  between words doesn't match the bronze (owner, 2026-12-09). (Step 26b.)
- IAM2016 Fig. 6.1's join of Fragment 29 to Fragment G kept over F2021 Fig. 1b's, which places
  it about 4 mm further right at line 33: IAM2016's is the editors' composite, the one their
  readings come from (owner, 2026-12-09; step 27b).
- A numeral's bar just over its capitals (0.585 of their height; 0.6 until step 27c's Aegean
  letters), not at the usual 0.82, which touches the line above at 2.6 mm spacing, nor halfway
  between the lines, which looked like an underline of the line above in the render; over Φ it
  rises to clear it (owner, 2026-12-10). (Steps 26b, 27c.)
- IAM2016's edition; only surviving letters drawn, each in its own place, as the other plate
  inscriptions. (Step 26b.)
- **The restored endings narrowed, kept** (owner, 2026-12-10): lines 7, 9, 13 and 29 narrowed by
  3 to 8% to fit their restored endings, within the plate's own variation; the narrowing doesn't
  show, so it isn't revisited. (Step 27e.)
- The lines are placed from the cover's middle (49 lines, the edition's line `n` the plate's
  `n + 6`), line 33's margin and each line's offset measured on IAM2016 Fig. 6.1
  (`FrontCoverInscription.placedLines`); a change to the cover's size or place, or to the letter
  or bar sizes, must keep `FrontCoverInscriptionTests` passing (on the cover, letters clear of
  each other, each bar over its own line) and the letters, 0.05 mm proud of the outside face,
  `CoverClearanceTests`. Its text is IAM2016's; the whole-face cover is not wanted (owner,
  2026-12-09).
- A line is narrowed to end at the margin by its last place, restored ones included, by no more
  than 10% (`FrontCoverInscriptionTests/longLinesAreNarrowedToFit`; owner, 2026-12-10: kept).
- In English, IAM2016's translation line for line over its Greek's span, at 1.7 mm so its
  punctuation stays clear of the next line (`FrontCoverInscriptionTests/lettersDontTouch`);
  untranslated lines keep their Greek letters (owner, 2026-12-10); two misprints corrected to the
  edition's Greek. (Step 27j.)
