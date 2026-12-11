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

The bars (over the Back Plate's index letters and the Back Cover's one numeral) are drawn as
before (`LetteringShape`), and a bar rises to clear a letter taller than the capitals: Aegean's Φ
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

- **The font** is `Sources/Geometry/Resources/Aegean.ttf`, copied into Geometry's resource
  bundle (`Antikythera_Geometry.bundle` in the app). `LetteringShape` makes every font it uses
  from that file's descriptor (`LetteringShape.aegean`), never by name, so an Aegean installed on
  the Mac can't stand in for it or clash with it. The gear and plate labels keep their own font
  (DIN Condensed, [labels.md](labels.md)).
- **Drawn letters** (`DrawnLetter`): each is laid out as a stand-in letter of the font (Λ for the
  thousand sign, Ε for the 6, Ο for both thetas), so it takes that letter's room in its line and
  the letters after it stand where they would. Its outline then replaces the stand-in's: strokes
  as wide as the font's Ι, run along the described shape, stroked by Core Graphics, merged where
  they cross and cut flat at the baseline and the capitals' top. The dotted Θ is the font's own Ο
  with a dot two strokes across filled in its counter.
- **What is typed stays the papers' text.** The Mechanism module keeps `2`, `Ϛ` and `Θ` as the
  editions print them (`Lettering.thousandSign`); only the Back Cover's lettering hands its
  thetas over as `Lettering.ovalTheta`, since only that inscription's engraver cut them so.
  Geometry decides how each is drawn.
- **Bars** run at their line's usual height (0.82 of the capitals above their middle, 0.585 on
  the Back Plate Inscription and the eclipse glyphs, whose lines are close), or higher, to stay 0.02 of the capitals' height clear
  of the tallest ink under them (`LetteringShape.barClearance`).

## Files

- `Sources/Geometry/Resources/Aegean.ttf`: the font, unchanged.
- `Sources/Geometry/LetteringShape.swift`: the font from the bundled file, laying out a line,
  the bars.
- `Sources/Geometry/DrawnLetter.swift`: the four drawn letters.
- `Sources/Mechanism/GlyphMarks.swift`: `Lettering.thousandSign` and `Lettering.ovalTheta`.
- `scripts/make-app.sh`: copies Geometry's bundle into the app; `scripts/make-release.sh` signs it.

## How it was checked

- `LetteringFontTests/everyEngravedLetterComesFromTheBundledFont`: the font is the bundled
  file, version 6.14; every character the scene engraves, front and back, with either calendar
  ring, is one of its glyphs, the whole alphabet but Θ among them; exactly the four drawn
  letters are used.
- `LetteringFontTests/theThousandSignIsWhereThePapersPutIt`: only in the Back Plate Inscription's line 29 and Saros cell 213.
- `LetteringFontTests/theThousandSignIsAHookedAlpha`: one solid, no counter, a Λ's width and the
  capitals' height, ink at the hook's place near the top left where a Λ has none, and the letters
  after it where they stand after a Λ.
- `LetteringFontTests/theSixIsAnEWithoutItsMiddleStroke`: one solid between the baseline and the
  capitals' top, an Ε's width, no ink where Ε's middle stroke runs.
- `LetteringFontTests/thetasHaveTheirEngraversForms`: the round Θ is a ring and a dot with no
  ink between them; the oval is one solid with its counter cut in two, at most two thirds as wide.
- `LetteringFontTests/onlyTheBackCoverHasTheOvalTheta`.
- `BackPlateInscriptionTests/barsSitOverTheirOwnLetters`: each bar as drawn clear of its own
  letters and nearer them than the line above. The Front Cover's test of the same kind measured
  the raised bar over Φ until step 29 took the Front Cover's bars away; no barred letter taller
  than the capitals is drawn now, so the rise (`LetteringShape.barClearance`) is no longer
  exercised by a test.
- The placement and clearance tests of every inscription and dial (`BackInscriptionTests`,
  `BackPlateInscriptionTests`, `BackCoverInscriptionTests`, `ParapegmaInscriptionTests`,
  `FrontCoverInscriptionTests`, `RingMarkingsTests`, `GlyphMarkTests`) pass with the new letters.
- `ReferenceImageTests`: the four stored pictures changed in the lettering only (0.8–1% of their
  pixels) and were re-approved by the owner (2026-12-10).
- Close-ups captured from the running app of line 29, cell 213, a skipped-day `ΚϚ` beside the Callippic dial, a Saros `Θ`,
  the Back Cover's `ΟϚL ΙΘL` and the Front Cover's barred Φ, and looked at (one-off, step 27c).

## Not checked

- The drawn letters against the CT images: their shapes follow the editors' words, not
  measurements of the plates.
- The app on a Mac with Aegean installed: the font is made from the bundled file, so it
  shouldn't matter, but no such Mac was tried.

## Known limits

- One form for each letter. The engraver's own variation (sigmas with diverging or parallel
  strokes, small raised omicrons, the two forms of Ξ in the Front Cover Inscription) and the
  imitation serifs of stone lettering [IAM2016 §2.4] aren't drawn: Aegean is unserifed.
- All letters are their line's one height; the plates' letters vary in size.
- The `--layout` SVG drawings write the letters as SVG text in Helvetica, so they show the digit
  `2`, a tailed `Ϛ` and a barred `Θ` ([layout.md](layout.md)).

## Decisions

- **Aegean, bundled** (owner, 2026-12-09): its capitals are monoline and epigraphic, and it has
  Ϲ, Ϛ and ω; licensed "free for any use" (`ASSETS.md`). Made from the bundled file, not looked
  up by name (step 27c's review). The SVG drawings keep Helvetica (owner, 2026-12-10).
- **The four letters drawn** (owner, 2026-12-10): the hooked alpha (planned), the 6 and both
  thetas, after IAM2016 §2.4's descriptions. Freeth 2014's `3` and `4` are not engraved: their
  shapes are unknown, so their place in Saros cells 214 and 219 is left blank (owner,
  2026-12-10, step 37; [eclipse-glyphs.md](eclipse-glyphs.md)).
- **A bar clears a tall letter** (owner, 2026-12-10): Aegean's Φ is kept as designed and the bar
  over it rises, rather than every letter being squeezed to the capitals' height (step 27c; the
  Front Cover's barred Φ that called for it lost its bar in step 29).
- Every engraved Greek letter is made from the bundled `Aegean.ttf` (`LetteringShape.aegean`),
  never a font looked up by name; the papers' `2`, `Ϛ` and `Θ` stay typed as the editions print
  them and are drawn by `DrawnLetter` (the Back Cover's thetas handed over as
  `Lettering.ovalTheta`). A new character in any lettering must be a glyph of the font or a drawn
  letter (`LetteringFontTests`), and a bar clears the letters under it
  (`LetteringShape.barClearance`; owner, 2026-12-10: Aegean's tall Φ kept). The app bundle carries
  Geometry's resource bundle (`scripts/make-app.sh`).
