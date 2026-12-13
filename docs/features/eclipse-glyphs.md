# Eclipse glyphs

## What it does

Works out which of the Saros dial's 223 month cells carry an eclipse glyph, and what each glyph
says: Σ (Selene) if a lunar eclipse is possible at that month's full moon, Η (Helios) if a solar
eclipse is possible at its new moon, or both, and the glyph's index letter. The index letter
points to a group of inscriptions beside the dial that describe the eclipse. The glyphs come from
an integer rule, not from a stored table. For any date the app also gives the moments the dial
assigns to each glyph's full and new moon in the Saros cycle running then.

There are 51 glyphs, carrying 38 lunar and 28 solar predictions. A glyph is a prediction that an
eclipse is possible, not a record of one that was seen. Each glyph is
engraved in its cell on the Saros dial as Greek letters ([back-dials-3d.md](back-dials-3d.md)).

## How to use it

```
.build/release/Antikythera --readout --date -207-02-16T19:14    # two lines: this cell's glyph and the next
.build/release/Antikythera --glyphs --date -194-05-21           # all 51, with their dates in that Saros cycle
scripts/control.sh readout                                      # a running window: as --readout
```

From `--readout` at the total lunar eclipse of 16 February 208 BC:

```
saros: cell 184 of 223, 0.4635 through
saros glyph: Σ Η Σ2 in cell 184: full moon -0207-02-16 07:43:59 UT, new moon -0207-03-03 02:06:11 UT
next saros glyph: Σ Τ2 in cell 190: full moon -0207-08-12 12:10:32 UT
```

`--glyphs` prints a header line naming the Saros cycle, then one line per glyph in cell order,
in the same form. Cycle 0 is the one whose first month holds the epoch (it begins 205 BC April 29, 13 days
before); 1 is the next, −1 the one before.

## How it works

**The Eclipse Year Model (EYM)** [F2014]. Freeth found a rule that generates every glyph and
index letter that survives:

- A month, first crescent to first crescent, is 38 *eclipse-year units* (EYu). An eclipse year,
  the time for the Sun to come back to the same node of the Moon's orbit, is 446 EYu. So 223
  months are exactly 19 eclipse years.
- Month n (cell n) starts 38(n − 1) EYu after the dial's start. Its full moon falls 17 EYu into
  the month and its new moon 36 EYu.
- The node points are 66 EYu (descending) and 289 EYu (ascending) into each eclipse year. F2014
  fitted them to the surviving glyphs [F2014-SI Table S2].
- **Lunar glyph:** the full moon is within 20 EYu of a node point, and the month before has no
  lunar glyph.
- **Solar glyph:** the new moon is within 20 EYu of a node point with the Moon north of the node,
  or within 7 EYu with the Moon south of it. Seen from the northern hemisphere, solar eclipses are
  lopsided that way. The Moon is north before the descending node and after the ascending one.
  So cell 38 has no lunar glyph (the month before has one), cell 2 no solar one (8 EYu south),
  and cell 31 has one (5 EYu south).
- **Index letters:** given out in cell order, Α1 to Ω1, then Α2 to Ω2. The last three glyphs,
  after Ω2, survive nowhere; F2014's reconstruction numbers them 2, 3 and 4 [F2014-SI Fig. S10],
  and so do the readout and `--glyphs`. On the dial, the "2" is drawn as the symbol read in the
  Back Plate Inscription's line 29 ([lettering.md](lettering.md)); the "3" and "4", in cells 214
  and 219, are left blank: F2014 has "no direct evidence" for them and says they "would not have
  been at all likely to have had this form" [F2014-SI p.5].

**Dates.** The glyphs belong to the cells, so the same 51 come round every Saros cycle. The
moment a glyph predicts is the moment the dial's pointer reaches that month's full moon (17 of 38
units through the cell) or new moon (36 of 38). The pointer turns evenly through exact fractions,
so in cycle c the full moon of cell n is the epoch plus 223c + n − 1 mean months of
365¼ × 19 / 235 days. The epoch (FM1) is cell 1's full moon in cycle 0, as the epoch check set
it up ([back-gearing.md](back-gearing.md)). Re-anchored, the Saros pointer runs
`Reanchor.monthShift` days ahead of the faithful one, so `EclipseGlyphs.cycle`, `fullMoon` and
`newMoon`, given the options, name the cycle running at that later moment and move each date that
much sooner ([re-anchor.md](re-anchor.md)).

**The real eclipses.** `scripts/fetch-eclipses.py` downloads NASA's Five Millennium Canon
(Espenak & Meeus) for 210–149 BC, lunar and solar, into
`Tests/MechanismTests/Data/nasa-eclipses.csv`: 144 lunar and 145 solar eclipses. Each row has
the time of greatest eclipse in Terrestrial Dynamical Time as NASA gives it, NASA's ΔT and the
eclipse type. The tests convert to UT by UT = TD − ΔT. The script was run once and its output
committed; the tests never use the network. F2014's two synchronizing eclipses, the lunar one of
208 BC February 16, 19:14 UT and the solar one of 207 BC July 17, 15:50 UT [F2014-SI Table S6],
fall in cells 184 (a lunar glyph) and 201 (a solar glyph).

## Files

- `Sources/Mechanism/EclipseGlyphs.swift`: the rule, the 51 glyphs (`EclipseGlyphs.all`), and
  each glyph's full and new moon in a given Saros cycle, faithful or re-anchored
- `Sources/AntikytheraApp/Readout.swift`: the two `saros glyph` lines of `--readout`, and
  `--glyphs`; `LaunchOptions.swift` parses `--glyphs`
- `scripts/fetch-eclipses.py` and `Tests/MechanismTests/Data/nasa-eclipses.csv`: NASA's canon
  for 210–149 BC

- Tests: `EclipseGlyphsTests` (the rule gives F2014's full table cell by cell [F2014-SI
  Fig. S10] and every surviving glyph and index letter [F2014-SI Table S2]; each glyph's full and
  new moon exactly where the Saros pointer says, faithful and re-anchored), `EclipseRecordTests`
  (the first cycle's glyphs against NASA's canon within a day, but cell 125; every umbral lunar
  eclipse of that cycle in a lunar glyph's cell; the canon covering the cycle; the synchronizing
  eclipses in their cells), `ReadoutTests` (the glyph lines, `--glyphs`), `LaunchOptionsTests`
  (`--glyphs` and the options it refuses).

## Known limits

- **Cell 125.** The lunar glyph there survives on the fragments, but no eclipse happened that
  month: the Moon was just too far north of the node [F2014-SI Note S5, Fig. S18]. The model
  shares the original's mistake, and the test checks that it does.
- **Dates drift far from the epoch.** The dial's months are 235 to 19 years of 365¼ days, so its
  full moons slip against the sky by about 1.5 hours per 19 years (235 dial months of 29.530851 days
  against the real 29.530589). For a date in AD 2014 the dial's
  full moon in cell 2 falls about a week after the real one. That is the gearing, and it is
  faithful. Re-anchored ([re-anchor.md](re-anchor.md)), the readout's glyph dates fall on the real
  months again, but the glyphs themselves stay those of the cycles after 205 BC.
- **No times.** The hours inscribed in the glyphs, and the "of the day" and "of the night" marks,
  come from F2014's separate ZigZag Model; that is planned, step 80 ([plan.md](../plan.md)).
- Not verified: glyphs in cycles other than the first, against NASA. The canon file covers
  210–149 BC only, and F2014 makes its claim for the first cycle.
- The index letter groups' inscriptions (what each letter's description says) aren't checked:
  F2014 reconstructs them only in part.
- Against NASA's canon in the first cycle, the largest gap between a matched glyph's moment and
  the greatest eclipse is 0.58 days, and 10 of the 37 matched lunar glyphs match only a
  penumbral eclipse (step 5a).

## Decisions

- Glyphs are generated by the EYM rule, not copied from a table, so the dial can be checked
  against the rule's source and the sky (step 5a).
- The three glyphs after Ω2 are labelled 2, 3 and 4, as F2014 reconstructs them; none survives
  (step 5a). On the dial the 3 and 4 are not engraved: cells 214 and 219 keep their Σ and Η with
  no index line (owner, 2026-12-10, reopening that morning's "stay digits"; step 37;
  `GlyphMarkTests/eachMarkSaysWhatItsGlyphSays`). The readout and `--glyphs` still name them.
- The test against NASA expects the one known miss (cell 125), so it also fails if the model
  becomes more accurate than the original (step 5a).
- A glyph's moment is the dial's own: the pointer 17 or 36 units of 38 through the cell, not the
  sky's true syzygy (step 5a).
- 51 glyphs are generated, not "51 surviving": the 22 surviving predictions (11 lunar,
  11 solar) and 17 surviving index letters are among them (owner, 2026-12-06).
- Glyphs come only from the Eclipse Year Model in `EclipseGlyphs`, and so do the dates they
  predict, re-anchored too: `EclipseGlyphs` applies `Reanchor.monthShift`, not the App
  (`EclipseGlyphsTests`); the NASA test expects the one known miss, cell 125
  (`EclipseRecordTests`).
