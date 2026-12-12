# The back dials in 3D

## What it does

Draws the back plate with its dials, and the five back pointers, at any date. The two spirals
are one continuous slot cut through the plate. Their scales are engraved with a line at every cell boundary
that has room in its own spiral's half of the scale (`BackDialLayout.cellDividers`): all but the
last line of each spiral, at the junction, where the shared strip leaves none. The Games, Exeligmos and Callippic dials have their
rims and dividers. Just inside the Saros dial's innermost turn stand its four fiducial marks,
short radial lines at 12, 3, 6 and 9 o'clock. The 51 eclipse glyphs are engraved in their Saros cells as Greek letters
([eclipse-glyphs.md](eclipse-glyphs.md)). The other inscriptions of the dials are engraved too,
in Greek capitals: every Metonic cell's month, with the year number in each year's first month;
the skipped day of each 29-day month, inside the innermost turn; the Games dial's year numbers
and festivals; and the Exeligmos dial's hours. Each spiral pointer stands off the plate on a head
cap and bracket and slides through the bracket, so that the guiding pin under its turned-down tip
rides in the slot, in the turn its reading is in. When a cycle ends, the pin goes back from the outer end of the slot
to the inner end, by itself or, with the manual reset, when you reset it
([pointer-reset.md](pointer-reset.md)). The back plate is shown by default.

![The back dials thirteen days before Metonic year 1 begins](../../Tests/AppTests/References/back-quarter-year.png)

*205 BC August 12, 13:21 UT, the stored reference picture, seen from the back, the months and
the glyphs as small dark letters in the cells: thirteen days
before Metonic year 1 begins, so the Metonic pointer's pin is near the end of the outermost turn,
about to go back to the innermost; the Saros pointer at the upper right of its dial; the
Callippic dial (upper left) pale, as hypothetical; the case's walls frame the plate.*

## How to use it

```
.build/release/Antikythera --render back.png --view back --date -204-08-25T12:00
.build/release/Antikythera --render gears.png --view back --plates none --date -204-08-25T12:00
```

The first draws the dials at the start of Metonic year 1, when the Metonic, Games and Callippic
pointers point straight down. The second leaves the plate out to show the gearing; the pointers
stay on their axes. In the window, View → Plates does the same, and over the control channel
`plates none` and `plates back`.

## How it works

**The slot.** The two spirals' slots end at one point, arriving there head on (`BackDialLayout`,
[layout](layout.md)), so they are cut as one hole [IAM2016 p.140: "a single continuous slot for
both spirals"]. The hole runs in from the Metonic slot's inner end to the meeting point and on
along the Saros slot to its inner end. Its edges are the slot's half circles moved 0.75 mm out and in, each inner end
rounded (`BackPlateShape`). The slot is 1.5 mm wide [IAM2016 §1.5 (4)].

**The scales.** The scale runs along the outside of the slot. It fills the strip up to the next
turn, then goes once round outside the last turn [IAM2016 p.140]. That last strip is taken as
wide as the others, as Iversen draws it: the 46 lines round the last turn on [IJ2019 Fig. 1] are
6.7 mm long (median), the width of the strips between turns. Each cell line runs from the slot's edge across the strip and points at the
pointer's axis, even in the half drawn from the other center [ASCE2014 §4]
(`BackDialLayout.cellDividers`). Near the plate's middle the two outermost slots meet, and both
scales would claim the strip between them [IAM2016 p.140]. It is split as IAM2016's
reconstruction draws it [IAM2016 Fig. 4.1]: a point belongs to a spiral's scale only where it is
nearer that spiral's slot than the other's, by 0.3 mm (`BackDialLayout.isInOwnScale`). So beside
the junction, Metonic cells 234–235 share their strip with Saros cells 168–170, and Saros cells
221–223 theirs with Metonic cells 189–190 (and Metonic cell 191 0.2 mm at one edge); each spiral's lines, outer edge (`scaleOuterEdge`) and
letters keep to their own half. The last line of each spiral, standing at the junction itself,
has no half left and is left out. The flat `--layout` drawing draws the same lines.

**The Saros dial's fiducial marks** (`BackDialLayout.sarosFiducialMarks`, step 37). "Immediately
inside the innermost turn of the Saros Dial slot, at the 3-o'clock orientation with respect to
the pointer axis, is a short engraved radial line, presumed to be one of a set of four such marks
at the 12-o'clock, 3-o'clock, 6-o'clock, and 9-o'clock orientations" [J2020 §2; IAM2016
pp.188–189]. They are thought to mark the Full Moon Cycle: the pointer passes one about every
13.94 months, 16 times in a Saros [J2020 §2]. Each is drawn from the slot's inner edge towards
the axis, 6.5 mm long, as measured on Iversen's drawing, which shows all four (6.3, 6.6, 6.8 and
6.3 mm) [IJ2019 Fig. 1]. The one at 3 o'clock is cut to 6.2 mm, to end 0.56 mm outside the
Exeligmos dial's rim (0.3 mm between the two engraved lines' edges), which stands a little above 3 o'clock "probably to make room for" the mark
[J2020 §2]. The mark at 3 o'clock is engraved with the scales; the three presumed ones are a
part of their own, "Saros fiducial marks, reconstructed", blue with the evidence view's tint.

**Engraving.** The renderer has no textures, so each engraved line is a thin dark strip,
0.25 mm wide, lying 0.05 mm proud of the plate (`EngravingShape`). The Callippic dial's lines
are pale, like its pointer.

**Glyph marks.** Each glyph is drawn as lines of letters, top to bottom: Σ if lunar, Η if
solar, then the index letter at the bottom [F2014 p.5] (`BackDialLayout.glyphMark`). The papers
write the two alphabets of index letters "Α1" and "Α2"; on the plate the second alphabet has a
bar over the letter [F2014-SI p.5], and so it has here, just over its capital so it stays
clear of the Σ or Η above (the lines are 1.9 mm apart). Of the last three glyphs, which F2014 numbers 2, 3 and 4, the 2 is drawn as the hooked alpha
([lettering.md](lettering.md)) and the 3 and 4 have no index line: cells 214 and 219 show their
Σ and Η alone ([eclipse-glyphs.md](eclipse-glyphs.md)).
The letters' tops face outward: the Saros pointer turns clockwise, and the dials' inscriptions
are written so they read forward in time [IAM2016 p.174]. Letters are 1.4 mm tall, lines 1.9 mm
apart, centered in the cell's strip of scale on the line through the middle of the cell (chosen:
the inscriptions beside the dials average 1.6 mm, 2.5 mm apart [F2014 p.2], which would fill the
6.7 mm strip with three lines). Each letter's outline comes from the Aegean font through Core Text
([lettering.md](lettering.md)),
its curves cut into pieces at most 0.05 mm long, and is filled and laid on the plate like the
lines (`LetteringShape`). The original glyphs also give the hour of the eclipse; that waits for
the ZigZag Model (step 73). The flat `--layout` drawing writes the
same lines as SVG text.

**The dials' other inscriptions** (`BackDialInscriptions.swift`, step 25a), what each says from
the modern readings [IAM2016 §4.4], in capitals without accents:

- *Metonic cells.* Each cell names its month, split over two or three lines as the dial splits
  it: `ΚΡΑ / ΝΕΙ / ΟΣ` on turns 1 to 3, `ΚΡΑ / ΝΕΙΟΣ` on the wider turns 4 and 5, where the dial
  has both forms. The first month of each year has the year above it: an L-shaped year sign and
  the number, `LΑ` to `LΙΘ`. Lines are 1.4 mm tall and 1.8 mm apart (chosen: three lines keep
  0.3 mm from the slots in the 6 mm strip). A line wider than its cell between the dividers,
  less 0.3 mm each side, is squeezed along its length to fit (`Lettering.maxWidth`); on the
  innermost turn most are. Placed and turned as the glyphs are, tops facing out. Beside the
  junction a cell keeps only its half of the shared strip: it takes its month's shortest form
  read on the dial (`ΛΑΝΟΤΡΟ / ΠΙΟΣ`, cell 226), and its letters and line spacing shrink together
  to fit (`cellLettering`, which the glyphs use too).
- *Skipped days.* Each turn of 47 months has 22 of 29 days: in each, one day number of the
  count 1 to 30 is skipped, the same on every turn, a skip every 64 or 65 days of the count
  (`MetonicCalendar.skippedDayByRadius`, IAM2016's Table 4.2; 8 of its 22 numerals survive).
  The cell lines run on 2.1 mm inside the innermost turn (chosen: "slightly inside" [J2020 §2]),
  and the skipped day stands in that partial cell on its radius, 1.2 mm tall, a Greek numeral
  (`Α` = 1, `ΙϚ` = 16, `Λ` = 30).
- *Games dial.* Inside each quadrant its year, `LΑ` to `LΔ`; outside it, the year's two
  festivals on two curved lines, the first nearer the rim (`ΙΣΘΜΙΑ`, `ΟΛΥΜΠΙΑ` for year 1). This
  dial alone has its letters' tops towards the center, so they read anticlockwise, the way its
  pointer runs [IAM2016 p.174]. 1.2 mm letters, the smallest measured [FJ2012], so the names
  clear the skipped days.
- *Exeligmos dial.* `Η` (8 hours) in its second sector, `ΙϚ` (16) in its third; the first is blank.
- *Ϛ* (6) is drawn as the engraver's three straight strokes, an Ε without its middle stroke, of
  the capitals' height [IAM2016 §2.4] (J2020 writes 16 as "ΙC", a letter of capital height);
  see [lettering.md](lettering.md).

The Metonic day the pointer shows is in the readout as `metonic day:`
([back-gearing.md](back-gearing.md)).

**The spiral pointers.** The surviving Metonic pointer is about 52 × 4.3 × 2.3 mm. At its end
"a small vertical rectangular guiding pin" followed the slot, and right above it "a horizontal
arrow-shaped cylindrical pin" pointed at the scale's divisions. The whole pointer slid at its hub
end so the pin could follow the slot [ASCE2014 §2.1]. The Saros pointer is lost and drawn as a
copy of the Metonic one. Here each is a bar 4.3 mm wide and 2.3 mm thick, 80.7 mm from the
guiding pin to its far end: enough to pass through both sides of its bracket, and a millimeter
on, with the pin in the outermost turn. The pin stands at `BackDialLayout.followerPoint`: in the
slot, on the line from the axis at the pointer's angle, in the turn the reading is in. The
reading wraps from the last cell to the first, so the pin jumps back to the inner end. This is
the automatic pointer reset (the default); the manual one stops the pin at the slot's end
([pointer-reset.md](pointer-reset.md)). With the pin on an inner turn, the far end of the bar
sticks out past the bracket.

**What carries a spiral pointer** (`SpiralPointerFixing`, step 35), as found at the hub end of
the Metonic pointer in Fragment B and reconstructed in the paper's Fig. 5 [ASCE2014 §2.1]. From
the plate out:

- *The shaft's end.* A round shaft 4.4 mm across from the plate, trimmed to a square tip 3.3 mm
  a side. Inside the plate and the machine the shaft stays the 2 mm of every back arbor.
- *The head cap*, on the square tip: three cylinders, a narrow end (6.2 mm across), a wider
  middle segment (7.7 mm) and a disc 2.8 mm thick, cut to two flats 10.8 mm apart that face along
  the pointer. The disc's outer face has the four quarter-ring cavities the paper found on the CT
  and couldn't explain.
- *The bracket:* a base under the disc, round the middle segment, and two upright sides against
  the flats, 15 mm from end to end. Each side has two holes: the pointer slides through the
  upper, larger one, resting 0.1 mm clear of the disc.
- *The pin:* a square pin, 1.5 mm a side, through the sides' lower holes and through the disc,
  fastening bracket to cap. Lost on the original.
- *The tip:* the bar turns down to 0.3 mm from the plate in a block 2.4 mm long. The guiding pin,
  1.0 mm square in the 1.5 mm slot (chosen), reaches from it to the plate's middle. The arrow
  pin, 0.9 mm across, points outwards from the block just above the plate, ending in a cone
  1.75 mm out.

Only the square tip's 3.3 mm, the pin's 1.5 mm and the pointer's 2.3 mm are dimensioned in the
paper. The other sizes were measured on its section drawing (Fig. 5, middle) by the 2.3 mm
pointer, and are in [research.md](../research.md#dimensions-and-rendering-references). Four are
chosen, because the section doesn't show them: the disc's round part (12.6 mm across), the
bracket's width (13 mm), the cavities' size and depth, and the 0.1 mm of play in the holes.

**The small pointers** turn on their axes: a bar from 3.7 mm behind the axis (a millimeter of tail past the hub) to 1 mm short of the
rim, 1.6 mm wide and 1 mm thick (chosen), on a hub 5.4 mm across. Of the small pointers only the
Exeligmos pointer's broken-off hub survives, 5.4 mm across and about 1.0 mm thick [FJ2012 §2.8];
the Games and Callippic pointers' hubs are taken the same.

**Depths**, behind the plate's back face: the engraved lines (0.05 mm proud); 0.3 mm behind the
face, the small pointers (1 mm) and the spiral pointers' tips and arrow pins; the caps' narrow
ends from 0.3 mm; the brackets' bases from 1.4 mm; the bars from 5.6 to 7.9 mm; the tops of the
brackets' sides at 8.8 mm, the deepest part of the back, which the Back Cover rests 0.3 mm clear
of ([case.md](case.md)).

**Colors.** Pointers and the spiral pointers' brackets are a darker bronze than the plate
(`Material.darkBronze`; the head caps, their pins and the shafts' ends are plain bronze): the renderer
casts no shadows, and bronze on bronze showed only as a thin edge. Engraved lines are a dark
matte brown (`Material.engraving`). Hypothetical parts are pale bronze, and the window's legend
reads "Pale and gray parts: hypothetical or inferred" ([evidence view](evidence-view.md)).

## Files

- `Sources/Mechanism/BackDialLayout.swift`: `followerPoint`, `distanceToSlotLine`,
  `cellDividers`, `scaleOuterEdge`, `sarosFiducialMarks`, the pointers' sizes; `BackDials.pointerAngle(on:)`
- `Sources/Mechanism/SpiralPointerFixing.swift`: the sizes and heights of the shaft's end, the
  head cap, the bracket, the pin and the tip
- `Sources/Geometry/BackPlateShape.swift`: the plate with its slot and the dial arbors' holes
- `Sources/Geometry/BackScalesShape.swift`, `EngravingShape.swift`: the engraved lines, the
  three presumed fiducial marks apart (`presumedFiducialMarks`)
- `Sources/Mechanism/GlyphMarks.swift`: `Lettering`, `BackDialLayout.glyphMark` (where each
  glyph's letters go); `Sources/Geometry/LetteringShape.swift`: the letters' meshes
- `Sources/Mechanism/BackDialInscriptions.swift`: the months, years, skipped days and small
  dials' words, and where each goes; `MetonicCalendar.swift`: the skipped days
- `Sources/Geometry/PointerShape.swift`: the pointers' meshes;
  `SpiralPointerFixingShape.swift`: the shaft's end, the head cap, the bracket and the pin
- `Sources/AntikytheraApp/BackDialPointers.swift`: placing the pointers for a moment, the depths
- `Sources/AntikytheraApp/MechanismScene.swift`, `Plate.swift`: the plate's parts and its default
- `Sources/Renderer/Material.swift`: `darkBronze`, `engraving`

## How it was checked

- `BackScaleTests`:
  - `followerIsInTheSlotUnderThePointer`: for readings across every cell, the pin is on the
    slot's center line and on the pointer's line, and a turn later it is a pitch further out
    (within 0.05 mm where the half circle is centered off the axis).
  - `followerGoesBackToTheInnerTurnWhenTheCycleEnds`: half a day before and after the Metonic
    and Saros cycles end, the pin moves in by the spiral's turns times its pitch, pointing the
    same way.
  - `cellLinesCrossTheScaleClearOfTheSlots`: every line starts at its slot's edge, points at the
    axis, and keeps 0.75 mm from both slots' center lines along its length.
  - `cellLinesSpanTheStripBetweenTurns`: more than nine lines in ten span the full strip, and
    none is longer.
  - `spiralPointerReachesThroughItsBracket`.
  - `theSarosDialHasFourFiducialMarksInsideItsInnermostTurn`: four radial lines at 12, 3, 6 and
    9 o'clock about g, each from the slot's inner edge inward; three 6.5 mm long, the one at 3
    o'clock shorter but more than half that, every point clear of the Exeligmos dial's rim; only
    the one at 3 o'clock survives.
- `SpiralPointerFixingTests`:
  - `thePartsStackAndFitAsTheSectionDrawsThem`: the cap's cylinders widen in turn, the square
    tip fits the narrow end, the pin passes through the disc under the cavities and sticks out
    of both sides, the pointer rests just clear of the disc and the sides close over it.
  - `tipAndBracketClearTheSmallPointers`: at every quarter cell of both spirals, the turned-down
    tip with its arrow pin stays more than 0.3 mm outside the circle each small pointer sweeps;
    so does the circle each bracket sweeps.
- `SpiralPointerFixingShapeTests`: every piece faces outwards, the pin and the arrow pin hold
  what their sizes say, and the cap holds between half and nine tenths of its solid cylinders.
- `CoverClearanceTests/eachSpiralPointerStandsOnItsCapAndBracket`: in the drawn scene, the cap
  behind the plate, the pin within the cap, the bar behind the cap, the sides past the bar, the
  guiding pin in the slot, the bracket on the axis.
- Close-ups from the live window over the control channel on 205 BC August 25 and 191 BC
  March 1 looked at: the bar passing through both sides of the bracket, the disc with its
  cavities between them, the cap's steps and the pin's ends from the side, the tip down at the
  slot with the arrow pin pointing out, the Saros bar slid nearly to its end on an outer turn;
  with the evidence view, the Metonic set bronze and the Saros set blue (one-off, step 35).
- `GlyphMarkTests`:
  - `eachMarkSaysWhatItsGlyphSays`: every glyph's lines are Σ, Η and its index letter as the
    glyph has them, the bar only on the second alphabet; cells 214 and 219 have no index line.
  - `everyMarkStaysInsideItsCell`: every point of every letter and bar lies between its cell's
    lines, outside the slot's edge, inside the scale's outer edge, and 0.3 mm clear of both slots.
  - `barsSitOverTheirOwnLetters`: a barred index letter's bar is clear of its own letter, and
    no further from it than half its gap to the Σ or Η (MOON or SUN) above, on the letters' outlines, Greek and English.
  - `lettersAreClosedSolidsOfTheRightHeight`: Σ, Η, Θ, Ο, Β, Α and 2 are closed solids with the
    right number of holes; Η is 1.4 mm tall (within 0.03 mm); a bar adds to the mesh.
- `BackInscriptionTests`:
  - `everyCellNamesItsMonth`: every cell's lines join to its month's name, with the year line
    only in each year's first month, never more than three lines.
  - `theCellsReadOnTheDialSayWhatIsDrawn`: 30 cells read whole on Fragment B, and the six year
    numbers read, say what is drawn [IAM2016 §4.4 i].
  - `everyMonthStaysInsideItsCell`: every point of every letter keeps 0.15 mm inside its cell's
    lines, outside its slot, inside the scale, and 0.3 mm from both slots.
  - `skippedDaysStandInTheirPartialCells`, `theSmallDialsClearTheSkippedDayStrip`: the numerals
    between their runs, inside the slot; the Games words and the Games and Callippic rims clear
    of the strip.
  - `gamesDialNamesEachYearsFestivals`, `curvedBackLinesReadAnticlockwiseWithTopsIn`,
    `exeligmosDialReadsItsHours`, `greekNumerals`,
    `newLettersAreSolidsAndLongLinesAreSqueezed`.
- `LayoutDrawingTests/drawingShowsEveryAxisCellAndPointer`: a line of SVG text for every line of
  every glyph mark and every other inscription, a barred Α, and the 47 skipped-day runs.
- Fault planted: each glyph centered on its cell's line instead of the cell's middle;
  `GlyphMarkTests` failed (one-off, step 5c).
- `BackPlateShapeTests`: the plate's area is the rectangle less the slot and the five dial arbors' holes (within 0.2% of the
  slot's area), and its mesh is closed, with the volume of its area times its thickness.
- `ReferenceImageTests`: `back-quarter-year` and `front-quarter-year`; `back-quarter-year`
  re-approved with the glyph marks and the Callippic dial's pale lines (owner, 2026-12-06), and
  again with the frame (step 22), the case (step 23a) and its deeper walls (step 23b) (owner, 2026-12-08),
  and with the inscriptions, the split strip at the junction and the smaller Callippic dial
  (owner, 2026-12-09), and with the spiral pointers on their caps and brackets (owner,
  2026-12-11, step 35).
- `LaunchOptionsTests/allPlatesAreShownUnlessListed`;
  `ControlChannelTests/platesCommandShowsAndHidesThePlates` (all plates shown at first, hidden
  and shown again frame for frame).
- Fault planted: the follower kept on the innermost turn; `BackScaleTests` failed (one-off, step 5b).
- Renders of the back at 2400 × 3000 on 205 BC August 25 and 198 BC June 1 looked at: every cell
  lettered and readable, the Games names curved with their tops in, the numerals inside the
  innermost turn, Η and ΙϚ in their sectors (one-off, step 25a).
- `BackInscriptionTests/theSharedStripIsSplitBetweenTheDials`: exactly the cells IAM2016's
  drawing splits lose part of their strip; no line, glyph or month of one spiral reaches the
  other's half; the split cells' letters at least 0.85 mm tall. A render of the junction looked
  at: nothing crosses (one-off, step 25a).
- Pictures looked at: the start of Metonic year 1 (Metonic, Games and Callippic pointers straight
  down, Saros and Exeligmos nearly parallel); 20 July and 5 September 186 BC, either side of the
  Metonic cycle's end, with the pin in the outermost turn and then the innermost; 22 February
  193 BC, Carman's date, with the Metonic pin early in the fourth turn and the Exeligmos pointer
  in its blank sector; the live window over the control channel, with and without the plate
  (one-off, step 5b).

- Captured from the running app, straight on from the back (`camera 180 0 110 0 -79.5 -25` and
  `camera 180 0 70 52 -28 -25`), and looked at: the marks at 3 and 9 o'clock, the one at 3
  o'clock ending just outside the Exeligmos dial's rim (those at 12 and 6 were under the Saros
  pointer at the epoch); with the tint, the one at 9 o'clock blue and the one at 3 o'clock its
  engraving color; cell 214 with Σ alone and cell 219 with Σ and Η, in English MOON, and MOON and
  SUN (one-off, step 37).
- `ReferenceImageTests` passed with the stored pictures unchanged: at their 640 × 400 the marks
  and the two missing digits move fewer than 0.2% of the pixels, so `back-quarter-year.png` was
  not re-made. The four stored pictures were looked at for the back half's check (one-off,
  step 37).

## Not checked

- Whether the lines, letters, pointers and colors look right to the eye. A 3200 × 2000 render
  was looked at: the letters read upright at 12 o'clock and are not mirrored (one-off, step 5c).
- No test covers the cell lines' 0.3 mm clearance from the other slot (the glyph letters' is
  covered by `GlyphMarkTests`), the last turn's outer edge, the small
  dials' dividers, the Exeligmos dial's rim against the Saros slot, or that the two spiral pointers clear each other; only
  that every cell line keeps 0.75 mm from both slots' center lines.
- How the pointers look moving in the window (only still frames were looked at).

## Known limits

- The glyphs' hours wait for step 73. The Back Plate Inscription beside the Saros dial has its own
  page: [back-plate-inscription.md](back-plate-inscription.md).
- How the original divided the shared strip at the junction isn't known; IAM2016's drawing,
  followed here, splits it evenly. Cell 189 then gets two lines of 0.9 mm letters
  (`ΛΑΝΟΤΡΟ / ΠΙΟΣ`), and cell 235 1.1 mm; the dial itself has Lanotropios on three lines in cell
  189, so the original gave the Metonic more room there than an even split (the Saros cells
  beside it are blank).
- The letters are the Aegean font's, even in stroke, not the inscriptions' hand
  ([lettering.md](lettering.md)); on the innermost turn
  most lines are squeezed narrower than the plate's letters would be.
- With the evidence view's tint, the letters the edition reads keep their engraving color and the
  cells reconstructed from the calendar's cycle are blue ([evidence-view.md](evidence-view.md)).
- Through the slot you see whatever is behind the plate: gears, or the background.
- The spiral pointers' shafts are 4.4 mm across only behind the plate; the plate's hole and the
  arbor inside the machine stay 2 mm, a chosen size no source gives.
- The two spiral pointers can meet where the two slots end: with the manual reset, both stop
  there until reset, and are drawn through each other, tips, arrow pins and the ends of their
  bars. Nothing published says what the original did there, so it is left (owner, 2026-12-11,
  step 44). With the automatic reset it needs both cycles to end within about half a month of
  each other.

## Decisions

- The back plate and the front plate are shown by default (owner, 2026-12-06;
  [front-dial.md](front-dial.md)).
- The small pointers' tails end a millimeter past their hubs, 3.7 mm from the axis, as they
  did before the hubs took the surviving one's 5.4 mm (recommended, owner OK'd, 2026-12-11).
- The two slots cut as one continuous hole, since the layout makes their ends meet (step 5b).
- The scale outside the slot, the last strip as wide as the others [IAM2016 p.140] (step 5b).
  Kept in step 37 (owner, 2026-12-11): a narrower last strip was planned, to give the Back Plate
  Inscription's lines 20 and 22 room, but Iversen's drawing has it as wide as the others
  ([back-plate-inscription.md](back-plate-inscription.md), "Known limits").
- The Saros dial's fiducial marks: all four drawn, the one at 3 o'clock as surviving and the
  three presumed ones as lost markings (owner, 2026-12-11, step 37); 6.5 mm long as on [IJ2019
  Fig. 1], the one at 3 o'clock cut short of the Exeligmos dial rather than the dial moved
  (`BackScaleTests/theSarosDialHasFourFiducialMarksInsideItsInnermostTurn`).
- The strip the two spirals share at their junction split evenly between them, each keeping
  the half next to its own slot, as IAM2016 Fig. 4.1 draws it, rather than the two scales
  crossing (owner, 2026-12-09, after checking IAM2016, F2008 and Voulgaris et al. 2021). Not
  moved apart instead: F2008's 150 mm between the dials' centers and Voulgaris et al.'s 154 mm
  stretch the measurements IAM2016 adopts. A split Metonic cell takes its month's shortest form
  read on the dial (step 25a).
- Spiral pointers long enough to reach through the bracket from the outermost turn, so they
  stick out past it from inner turns, as a sliding pointer must [ASCE2014 §2.1] (steps 5b, 35).
- The spiral pointers carried as ASCE2014 reconstructs the Metonic one: head cap, bracket, pin,
  turned-down tip, arrow pin (owner, 2026-12-10; step 35). F2021 says nothing of how they are
  built; ASCE2014 is the only source that does. Sizes not dimensioned there are measured on its
  Fig. 5 section, so every height is in `SpiralPointerFixing` and the Back Cover's place follows
  from it (`Case.backCoverStandOff`): it stands 9.1 mm behind the plate, 3.7 mm more than before.
  The disc's cavities are drawn because they were found on the CT (owner, 2026-12-11). The
  shaft is drawn 4.4 mm across from the plate out only (owner, 2026-12-11).
- All three small pointers' hubs 5.4 mm across, the lost Games and Callippic ones copied from
  the Exeligmos pointer's, the only one that survives (owner, 2026-12-11, step 35), rather than
  the Exeligmos hub alone as first planned.
- Pointers in a darker bronze, engraved lines as dark strips laid on the plate: no shadows or
  textures in the renderer (step 5b).
- Glyphs marked as their Greek letters rather than symbols (owner, 2026-12-06); the second
  alphabet barred as on the plate, not subscripted as in the papers; 1.4 mm letters, under the
  inscriptions' 1.6 mm, so three lines fit the strip (step 5c).
- The month names split over lines as the dial splits them, never abbreviated; a line too wide
  for its cell squeezed along its length (step 25a): the dial itself splits rather than abbreviates.
- The Callippic dial (hypothetical) drawn 10.5 mm, not the Games dial's 12.1: at 12.1 its rim
  came within 1.7 mm of the innermost turn's slot line, where the skipped-day numerals stand
  (step 25a).
- The edition's numeral mark (΄) left off the numerals, as the plate's own marking isn't
  described (step 25a).
- The back scales' lines, the followers' places, the pointers' sizes and the glyph marks' places
  are in `BackDialLayout` (`BackScaleTests`, `GlyphMarkTests`); the 3D plate and the `--layout`
  drawing both draw them from there. So are the dials' other inscriptions
  (`BackDialInscriptions.swift`): a new line of letters near a slot, a dial or the skipped-day
  strip must keep `BackInscriptionTests` passing (inside its cell, 0.3 mm from the slots, the
  small dials clear of the strip, each spiral's lines and letters in its own half of the strip
  shared at the junction, `BackDialLayout.isInOwnScale`). The skipped days come only from
  `MetonicCalendar.skippedDayByRadius` (`MetonicCalendarTests`).
