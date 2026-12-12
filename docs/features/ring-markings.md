# The display rings' markings

## What it does

Adds the 2021 model's engravings to the ring display, and the Earth's dome at its center
[F2021 Fig. 7]. All three are hypothetical: nothing of the ring display survives.

- **The Age of the Moon scale** on the true Sun's ring: day strokes and the numbers Α to ΚΘ
  (1 to 29), read by the Moon pointer. It counts the days since new moon, as Cicero says of
  Archimedes' sphere [F2021 p.10].
- **The synodic marks and index letters** on the five planets' rings. A *synodic event* is a
  moment in a planet's cycle against the Sun: a conjunction, a station (where it seems to stop and
  turn back), a greatest elongation (its farthest from the Sun), an opposition. Each happens with
  the Sun at the same place on the planet's ring every time, so a stroke is engraved there, with an
  index letter beside it. The letters run Α to Ω through the five planets, and each points to the
  line of the Front Cover Inscription that describes the event
  ([front-cover-inscription.md](front-cover-inscription.md)). The 2021 authors call this indexing
  "not provable, as the beginning of the lines are lost" [F2021 p.10].
- **The Earth's dome**: a bronze half sphere on the Moon phase cylinder's face, over the phase
  gearing.

![The ring markings close up](ring-markings.png)

*203 BC February 20, from the front, close up. The Moon pointer (brown, top) stands in the third
day's cell, Γ, of the Age of the Moon scale that starts at the golden sphere: 2.2 days after new
moon, the phase sphere a thin crescent. Venus's stone (blue) has Η and Κ either side, its
conjunctions; Mercury's (turquoise) Α and Δ. Their strokes: Β, Γ, Ε, Ζ (Mercury) and Θ, Ι, Λ, Μ
(Venus). Mars's stone (red) has Ξ, its conjunction; Jupiter's and Saturn's opposition stones Υ
and Ω.*

## How to use it

The markings and the dome are shown by default. Look at the front:

```
.build/release/Antikythera --render front.png --date -203-02-20 --view front
```

Reading them:

- **Age of the Moon:** where the Moon pointer crosses the true Sun's ring, the cell it is in is the
  day of the month: in Γ, the third day.
- **A synodic event:** when the Sun pointer's line crosses a stroke on a planet's ring, that planet
  is at the event; the letter names the line of the Front Cover Inscription about it. At a planet's
  stone the event is a conjunction; at an opposition stone, the opposition. The Sun pointer
  crosses every planet's ring: outward from its sphere over Mars's, Jupiter's and Saturn's, and
  inward over Venus's and Mercury's to 35 mm from the center (step 42; until then it started
  at the sphere).

The dome has its own entry in the plates setting, Earth's dome (View → Plates or the Settings
panel in the window, `dome` in `--plates` or the `plates` command). Hidden, it shows the phase
gearing it covers. The markings go with the ring display (`display`).

```
.build/release/Antikythera --render hub.png --date -203-02-20 --view front --plates front,back,circular,display,main,case
scripts/control.sh plates front,back,circular,display,main,case   # a running window, the dome hidden
```

## How it works

**The Age of the Moon scale** (`AgeOfTheMoonScale`). The true Sun's ring turns with the Sun
pointer, so the Moon pointer stands over its start at new moon and goes round once in a synodic
month. A day is the mechanism's own month over the turn, 19 years of 365¼ days over 235 months
(29.5309 days), so 12.19°. The days run clockwise from the pointer, as the Moon moves on the dial.
The 30 strokes are 1.8 mm long at the ring's inner edge; the numbers stand between them, each cell
numbered with its day (Α the first day after new moon); the last cell, after day 29, is half a day wide and has no number.
The eclipse-limit triangles keep the ring's outer edge.

**The synodic marks** (`SynodicScale`). Each planet's ring points along the sum of two turning
vectors, the Earth–Sun and the Sun–planet ([planets.md](planets.md)), so the ring's place against
the mean Sun depends only on the synodic angle φ: with r the planet's distance in the Earth's,
D(φ) = atan2(−r sin φ, 1 − r cos φ). Each event is a value of φ, worked out in closed form from the
train's pin geometry and rate:

| Event | Where (φ) | Mark from the stone |
|---|---|---|
| Conjunction (Mercury and Venus: beyond the Sun and between) | 180°, and 0° | at the stone |
| Opposition (Mars, Jupiter, Saturn) | 0° | at the opposition stone |
| Station: the ring stands still, 1 + k·D′(φ) = 0, k the synodic turns a year | cos φ = (1 + r² + k r²) / (r (2 + k)) | Mercury 18.4°, Venus 28.3°, Mars 135.9°, Jupiter 115.6°, Saturn 108.9° |
| Greatest elongation (Mercury, Venus): D′(φ) = 0 | cos φ = r | Mercury 23.0°, Venus 46.0° |

Each stroke stands where the Sun stands on the ring at the event: −D(φ), less the turn the
calibration gave the ring on its tube when its stone was set to the sky (`Planet.Calibration`, up
to 3.0° by default; a re-anchor sets it again). The evening events (planet east of the Sun) stand
anticlockwise of the stone, the morning events clockwise. The figures in the table are before
that turn.

**The index letters** follow the 2021 authors' Index Letter Scheme [F2021 Fig. 8]:

| Planet | Letters | Events, in the inscription's order | Lines |
|---|---|---|---|
| Mercury | Α Β Γ Δ Ε Ζ | superior conjunction, greatest evening elongation, evening station, inferior conjunction, greatest morning elongation, morning station | lost, lost, lost, 1, 2, 3 |
| Venus | Η Θ Ι Κ Λ Μ | the same | 7 to 12 |
| Mars | Ν Ξ Ο Π | evening station, conjunction, morning station, opposition | 19 to 22 |
| Jupiter | Ρ Σ Τ Υ | the same | 27 to 30 |
| Saturn | Φ Χ Ψ Ω | the same | 36 to 39 |

Lines are the edition's numbers [IAM2016]; the cover's line is the edition's plus 6. Mercury's
first three events fall in the lines lost before line 1, so Fig. 8 prints only their letters; their
events are taken in Venus's order. A stroke's letter stands on its far side from the stone; at a
stone, a superior conjunction's letter stands anticlockwise and the others clockwise, the side the
Sun pointer goes on to after the event, so Venus's Η and Κ flank its stone as on Fig. 7. Letters
are 1.2 mm high, as the zodiac's index letters [IAM2016 §3 (2)].

**The Earth's dome** (`FrontDialLayout.earthDome…`, `SphereShape.dome`): a hollow shell 0.4 mm
thick, 12.0 mm in radius, a half sphere 12.0 mm high on a collar 1.0 mm high that stands on the
Moon phase cylinder's face ([moon-cylinder.md](moon-cylinder.md)), so it turns with the cylinder
and covers q1 where it comes up through the disc. Its post stands on the central arbor's squared
end. The shape is [F2021 Fig. 6f]'s, which shows the dome from the side (step 40; from step 28 it
was 7.0 mm high). The `dome` plates entry shows or hides it.

## Files

- `Sources/Mechanism/SynodicScale.swift`: the events, the marks and letters, where each stands
- `Sources/Mechanism/AgeOfTheMoonScale.swift`: the day strokes and numbers, the Moon pointer's reading
- `Sources/Mechanism/FrontDialLayout.swift`: the dome's sizes
- `Sources/Geometry/FrontScalesShape.swift` (`ageOfTheMoon`, `synodicMark`), `SphereShape.swift` (`dome`)
- `Sources/AntikytheraApp/FrontDial.swift`: each placed on its ring, the dome on the Moon phase cylinder
- `Sources/Mechanism/Connections.swift`, `Evidence.swift`: the parts' entries and the dome's class

## How it was checked

- `SynodicScaleTests`:
  - `eachStationAndElongationFallsOnItsMark`: the planet model run through three synodic cycles in
    tenths of a day, the stations found where the ring stops turning and the greatest elongations
    where the Sun stands farthest from the stone; at each, the Sun within 0.15° of its mark, and
    every mark reached. With the default calibration, the exact one and a re-anchored one.
  - `marksStandWhereTheGeometryPutsThem`: evening marks anticlockwise, morning clockwise; the
    greatest elongations at arcsin r; Mercury's and Venus's stations nearer the stone than their greatest elongations.
  - `lettersFollowTheIndexLetterScheme`: Α to Ω in order, each planet's lines in its section of the
    inscription (after Φωσφόρος on line 4 and Φαέθων on line 24), and the 15 lines whose surviving
    words name their event (στηριγμός or στάσις, σύνοδος, ἀπόστημα) are exactly those Fig. 8 gives
    those events.
- `AgeOfTheMoonScaleTests`: 30 strokes 12.19° apart, Α to ΚΘ each mid-day; the scale inside the
  ring, clear of the triangles and the golden sphere's post, with no stroke, numeral or triangle under the Sun's rays; over 124 months, the Moon pointer reads
  the days since mean new moon to within the true Moon's and Sun's swings (6.58° + 2.39°, 0.74 of a
  day), and off by at least half a day somewhere (two-sided).
- `RingMarkingsTests` (on the letters' real outlines): every letter on its ring, 0.2 mm clear of the
  stones, the strokes and the other letters, with both calibrations; each day's number between its
  strokes.
- `FrontDialStackTests/earthDomeClearsThePhaseGearingItCovers`: the shell's
  inside 0.3 mm over every point of q1, the collar round q1's hole, the post beside q1's teeth,
  the dome short of the phase sphere and its hole, in both of the cylinder's arrangements. `FrontDialShapeTests/earthDomeIsClosedAndItsSize`. `CoverClearanceTests`: the dome
  under the Front Cover. `CutawayTests/everyDrawnMeshIsClosed`, `ConnectionAuditTests`.
- Planting a wrong station formula failed `eachStationAndElongationFallsOnItsMark`, and putting the
  letters against the stones failed `RingMarkingsTests` (one-off, step 26c).
- Rendered from the front and looked at close up, at an angle, in the evidence view, with the
  dome hidden (the phase gearing shows) and with each calibration (the strokes
  move) through the control channel (one-off, step 26c).
- The model's days between events against the inscription's surviving intervals, where the line
  says which interval it is [F2021 Fig. 8 translation]: Venus, superior conjunction to greatest
  elongation 220.6 days (inscription 224), inferior conjunction to greatest morning elongation
  71.3 (68), morning station to greatest morning elongation 50.4 (49); Mars, evening station to
  conjunction and conjunction to morning station 353.5 (349 each); Jupiter, the same 139.1 (139
  each) (one-off, step 26c). F2021 proposes the inscription's intervals were counted on the
  machine this way [F2021 p.12].

## Not checked

- The marks against the true Sun pointer: they are placed from the mean Sun.
- The dome's size against anything but Fig. 7's picture.

## Known limits

- **Read by the true Sun pointer, placed from the mean Sun.** The planets' trains ride on the mean
  Sun, so each mark is where the mean Sun stands at the event. The true Sun pointer passes it up to
  its eccentre's 2.39° early or late, differently each cycle.
- **The dome's** radius is measured on Fig. 7 and its shape taken from Fig. 6f by eye; its collar's
  height, shell, post and how it is held are chosen.
- The marks are placed for the calibration in use: with the exact calibration or a re-anchor they
  move by up to a few degrees, as if engraved after that calibration.
- Mercury's Α, Β and Γ index lost lines, and their events are inferred.
- The `--layout` drawing of the front leaves the markings and the dome out ([layout.md](layout.md)).

## Decisions

- Index letters on the rings only, not at the Front Cover Inscription's line starts, which are
  lost: the cover shows only surviving letters (owner, 2026-12-09). (Step 26c.)
- Each mark where turning the model finds the event, from the train's geometry and the ring's
  calibration turn; the conjunctions and oppositions at the stones, no strokes there. (Step 26c.)
- A stroke's letter on its far side from the stone; a conjunction's or opposition's on the side the
  Sun pointer goes to next, so Venus's two conjunction letters flank its stone as on Fig. 7.
  (Step 26c.)
- The Age of the Moon scale divided by the mechanism's own month, numbers 1 to 29 between the
  strokes, at the ring's inner edge so the eclipse triangles keep the outer edge. (Step 26c.)
- The Earth's dome covers the phase gearing (step 26c). A half sphere on a collar, as [F2021
  Fig. 6f] draws it (owner, 2026-12-11, step 40). From step 28 it was 7.0 mm high, only as tall
  as q1 needs, to keep the Front Cover close (owner, 2026-12-10); with the cover's moulding at
  Fragment 3's 38.3 mm that reason went.
- The dome shown or hidden by its own entry in the plates setting, `dome`, shown by default
  (owner, 2026-12-09): a view choice, as the plates are, not a reconstruction option. It hides
  only the dome: the Moon phase cylinder under it is always drawn (step 40).
- The planet rings' synodic marks stand where turning the model finds each event, worked out in
  closed form from each train's geometry plus the ring's calibration turn (`SynodicScale.degrees`);
  a change to a train, a pin geometry or the calibration must keep `SynodicScaleTests` passing (the
  model run through three cycles lands on every mark), and a change to the rings, stones or letter
  sizes `RingMarkingsTests`. The Age of the Moon scale's day is `LunarRing.monthDays`'s share of
  the turn (`AgeOfTheMoonScaleTests`, two-sided).
- The Earth's dome rides on the Moon phase cylinder, shown or hidden by its own plates entry
  (`dome`, `SavedSettings.laterPlates`; owner, 2026-12-09): a taller front stack must keep `CoverClearanceTests` and
  `FrontDialStackTests/earthDomeClearsThePhaseGearingItCovers` passing (step 26c).
