# The planets and the Dragon Hand

## What it does

Works out, for any moment, where the 2021 model's five planet rings point (Mercury, Venus, Mars,
Jupiter and Saturn) and where its optional Dragon Hand, a double-ended pointer for the Moon's
nodes, points. Both are hypothetical: no planet gearing survives except perhaps Venus's 63-tooth
gear in Fragment D, and no trace of the Dragon Hand survives [F2021-SI §5, §6.2.5, §6.2.7].

On the front dial each planet has its own ring, with a polished stone on it as its marker; with
the Dragon Hand fitted, the hand lies across the dial and small triangles on the true Sun's ring
mark the eclipse limits [F2021 Fig. 7]. All are hypothetical: the rings in pale bronze, the hand
in gray.

![The planets and the Dragon Hand at an eclipse](planets.png)

*205 BC December 20, 00:54 UT: the new moon of the solar eclipse glyph in Saros cell 8. The Moon
pointer, its sphere dark, covers the Sun's; the Dragon Hand's Head (the arrowhead, the ascending
node) lies between the triangles, 11° from the Sun, inside the wider limit. Stones, inside out:
Mercury turquoise (just past the Sun), Venus blue, Mars red, Jupiter white, Saturn black;
the small stones opposite Mars, Jupiter and Saturn mark where the Sun stands at their oppositions.
(`--render planets.png --date -204-12-20T00:54 --view front --size 1200x750 --credit off`.)*

```
$ .build/release/Antikythera --readout --date -204-05-12T13:21
...
mercury: 58.3443° (synodic angle 234.0000°; hypothetical)
venus: 91.7346° (synodic angle 305.7142°; hypothetical)
mars: 86.8890° (synodic angle 240.8450°; hypothetical)
jupiter: 84.7632° (synodic angle 221.8604°; hypothetical)
saturn: 88.8686° (synodic angle 227.6470°; hypothetical)
planet calibration: at the epoch, pin gears to the nearest whole tooth
dragon hand: ascending node 266.0815°, descending 86.0815° (hypothetical)
```

*The epoch: every planet where JPL puts it (the readout cuts, so 58.3443° is JPL's 58.3444°);
Mars, Jupiter, Saturn and Venus bunched 38° to 45° past the Sun.*

## How to use it

```
.build/release/Antikythera --readout --date 2026-12-07 --planet-calibration exact
.build/release/Antikythera --readout --date -100-03-21 --dragon-hand off
```

```
.build/release/Antikythera --render eclipse.png --date -204-12-20T00:54 --view front
```

`--planet-calibration whole-tooth|exact` (whole-tooth by default) and `--dragon-hand on|off` (on
by default, as in the 2021 model) work with the window, `--render`, `--video` and `--readout`; `--glyphs` and `--layout` refuse
`--planet-calibration`, and `--dragon-hand` too, except `--layout --train`, which takes it (as do
`--train` and `--connections`, as it changes which parts there are). In the window, the Settings panel switches both
([window-and-commands.md](window-and-commands.md#the-settings-panel)). Over the control channel:

```
scripts/control.sh planet-calibration exact   # reply: planet-calibration at the epoch, pin gears exactly
scripts/control.sh dragon-hand off            # reply: dragon-hand off
```

The `mercury` … `saturn` lines give where each ring's marker stands on the zodiac and the planet's
synodic angle (below); `planet calibration` says which setting is in use. `dragon hand` gives both of the hand's ends, or `off`.

## How it works

**One picture for every planet** (`Planet`). Each mechanism adds two turning vectors: one from the
Earth to the mean Sun, turning once a year with b1, and one from the Sun to the planet, turning at
the planet's own rate round the Sun. Their lengths stand in the ratio of the planet's distance from
the Sun to the Earth's. The ring points along their sum: the ancient deferent and epicycle, with
the orbits as circles [F2021-SI §4.2.2, §4.3.3].

- **Mercury and Venus** ride on b1: a train from a fixed 51 turns a pin gear, and a slotted
  follower pivoted on the central axis tracks the pin and turns the ring. The distance from the
  central axis to the pin gear (i) stands for the Earth–Sun distance, the pin's offset (d) for the
  Sun–planet distance.
- **Mars, Jupiter and Saturn** ride on the Circular Plate: a train from a fixed 56 turns a pin
  gear, whose pin drives a slot gear on an axis a small offset (o) away, and an equal output gear
  turns the ring the right way round. F2021-SI proves this gives the same sum, with o standing for
  the Earth–Sun distance and d for the Sun–planet distance.

| Planet | Train [F2021-SI Figs. S21, S23] | Period relation | d / i or d / o [F2021-SI Table S9] | Pin gear |
|---|---|---|---|---|
| Mercury | 51 ~ 72 + 89 ~ 40 ~ 20 ⊕ follower | 1513 in 480 | 14.04 / 36.0 = 0.39 | 20 |
| Venus | 51 ~ 44 + 34 ~ 26 ~ 63 ⊕ follower | 289 in 462 | 20.01 / 27.8 = 0.72 | 63 |
| Mars | 56 ~ 64 + 38 ~ 40 ~ 71 ⊕ 80 ~ 80 | 133 in 284 | 10.00 / 6.58 = 1.52 | 71 |
| Jupiter | 56 ~ 64 + 45 ~ 40 ~ 43 ⊕ 65 ~ 65 | 315 in 344 | 8.22 / 1.58 = 5.20 | 43 |
| Saturn | 56 ~ 52 + 61 ~ 40 ~ 68 ⊕ 86 ~ 86 | 427 in 442 | 14.37 / 1.50 = 9.58 | 68 |

**The synodic angle** is what the gearing fixes: the planet's longitude round the Sun less the
Earth's, 180° at conjunction with the Sun and 0° at opposition (Mars, Jupiter, Saturn) or inferior
conjunction (Mercury, Venus). The pin gear turns g1·g3 / (g2·g5) relative to its table for each
of the table's turns, exactly the period relation's synodic cycles a year
(`Planet.Train.synodicTurnsPerYear`). The synodic angle grows by that, forwards for Mercury and
Venus and backwards for the others, from b1's exact turns since the epoch. The ring's direction
then comes from the mean Sun and the synodic angle (`Planet.Train.direction`).

**Calibration** (`Planet.Calibration`), by the procedure FJ2012 §3.9 describes, at the epoch, FM1
(−204 May 12, 13:21 UT): the pin gear is set to the planet's synodic angle then, and the ring's
marker is turned on its tube until the ring reads the planet's observed longitude. Both come from
JPL Horizons [JPL] (`scripts/fetch-planets.py`, `jpl-planets-epoch.csv`). A pin gear can go back
only where its teeth mesh, so by default its phase is the nearest whole tooth: steps of 18° for
Mercury's 20-tooth pin gear, 5.1° to 8.4° for the others. With `--planet-calibration exact` it is
set exactly. Either way every ring reads the sky at the epoch; the two differ afterwards by the
phase's rounding. Re-anchored ([re-anchor.md](re-anchor.md)), the same procedure is done again on
the anchor date, to ModernSky's places then: each pin gear moves on by whole teeth (or exactly)
and each marker is set again; the readout's `planet calibration` line and the
`planet-calibration` command's reply then say "on the anchor date".

**The Dragon Hand** (`DragonHand`). A fixed 49 at the center drives 62 + 64 on an arbor in
Spoke B's bearing, and the 64 drives a 48 on the central axis [F2021-SI §4.2.1]. On b1 the 48
turns 49·64 / (62·48) = 98/93 of a turn back for each turn of b1, so outside it turns −5/93 turns a
year: once round backwards in 18.6 years. Its start is set from the Saros dial's Eclipse Year
Model [F2014]: at FM1 the Sun is 49 of the model's 446 units short of the descending node, so the
descending node is 49/446 of a turn (39.55°) past the mean Sun, at 86.08°, and the ascending node
at 266.08°. Meeus's mean node, to its T² term, was at 266.73° [M1998 ch.47].

**On the dial** (`FrontDial`, sizes in `FrontDialLayout`). The rings nest inside out Mercury,
Venus, the true Sun, Mars, Jupiter, Saturn [F2021 Fig. 7], open rings with their faces flush, each
held by arms on its own tube ([front-dial.md](front-dial.md)), each turned to its ring's direction (`FrontDials.planets`).

- **Stones:** a round cabochon (a smooth dome) 3.6 mm across and 1 mm high on the middle of each
  ring, in the Astrologer's Board's stones [F2021-SI §2.3.2]: Mercury turquoise, Venus lapis
  lazuli, Mars reddish onyx, Jupiter a whitish crystal, Saturn obsidian. On Mars's, Jupiter's and
  Saturn's rings a stone 1.7 mm across opposite the planet's, as F2021-SI Fig. S24 marks
  oppositions: it points at the Sun when the planet is at opposition. Sizes chosen, near
  [F2021 Fig. 7]'s 3.8 and 1.8 mm (step 42; 3.0 and 1.2 mm until then).
- **The Dragon Hand:** two arms, the Head and the Tail, joined by a disc 37.6 mm across (on the
  end of the nodes' tube, which the mean Sun's tube passes up through; as [F2021 Figs. 5b, 6f]
  draw it, step 42; the Moon phase cylinder hides it from the front, and its spacer stands on
  it), reaching the zodiac's degree strokes both ways, 68.7 mm out as the Moon pointer does
  ([front-dial.md](front-dial.md), Decisions), passing over the triangles on the true Sun's ring, just above
  the golden sphere, so it passes over the Sun's post (above the lunar-day pointer with the 354
  ring; step 8e). The Head, at the ascending node,
  ends in an arrowhead; the Tail, at the descending node, in a fork. Shape chosen; the Head and
  Tail are F2021's.
- **Eclipse-limit triangles:** engraved on the true Sun's ring, turning with its pointer, tips
  inward, at the glyphs' own limits (`EclipseGlyphs`): 20 of the Eclipse Year Model's 446 units
  (16.14°) either side for the wider limit, 7 (5.65°) for the narrower, larger triangles for the
  wider. Lunar eclipses are possible within the wider limit of either end of the hand; solar ones
  within the wider limit on the side where the Moon is north of the node, the narrower where it is
  south [F2014]. Drawn only with the Dragon Hand.

The glyphs use the mean Sun, the triangles ride the true Sun: near a limit the two can disagree
by the Sun's eccentre, up to 2.39° (as on the 2021 model).

**Over time.** b1 turns once in 365¼ days, so the whole front falls behind the equinox by 0.0076°
a year (the Sun's drift, [sun-and-calendar.md](sun-and-calendar.md)). On top of that each
planet's synodic angle drifts by its period relation's error and by the 365¼-day year against the
sidereal year: in degrees a year, Mercury +0.017, Venus +0.010, Mars −0.0008, Jupiter −0.0065,
Saturn −0.0102 (`PlanetSkyTests`). The Dragon Hand runs ahead of the real node by 0.0135° a year.
So on 7 December 2026, calibrated exactly, the rings read 7° (Mercury) to 32° (Jupiter) short of the real planets, run faithfully.

## Files

- `Sources/Mechanism/Planet.swift` (the trains, the synodic angle, the ring's direction,
  calibration), `DragonHand.swift`, `ReconstructionOptions.swift` (`PlanetCalibration`,
  `dragonHand`), `FrontDials.swift` (`planets`, `dragonHand`: the directions drawn),
  `FrontDialLayout.swift` (stone sizes, the hand's shape, the eclipse limits and their triangles)
- `Sources/Geometry/SphereShape.swift` (`cabochon`), `PointerShape.swift` (`dragonHandMesh`),
  `FrontScalesShape.swift` (`eclipseLimits`); `Sources/Renderer/Material.swift` (the five stones,
  `darkPaleBronze`); `Sources/AntikytheraApp/FrontDial.swift` (the rings, stones, hand and
  triangles placed for a moment)
- `Sources/AntikytheraApp/LaunchOptions.swift` (`--planet-calibration`, `--dragon-hand`),
  `ControlCommand.swift` and `Viewer.swift` (`planet-calibration`, `dragon-hand`), `Readout.swift`
  (the planet and `dragon hand` lines)
- `scripts/fetch-planets.py`, `Tests/MechanismTests/Data/jpl-planets.csv`,
  `jpl-planets-geocentric.csv` and `jpl-planets-epoch.csv`

- Tests: `PlanetTests` (trains against their period relations, the pin distances, every ring on
  JPL's sky at the epoch with either calibration, the deferent and epicycle's elongations),
  `PlanetSkyTests` (each synodic angle's drift and missing equation of center against JPL,
  two-sided), `PlanetRingSkyTests` (each ring's error against what circles leave out of Kepler's
  ellipses: `ringErrsExactlyAsCirclesDo`, `reanchoredRingErrsAsAtTheEpoch`,
  `faithfulRingRunsOnByItsGearingForTwoThousandYears`), `DragonHandTests` (the −5/93 train, the
  ends at the glyphs' node points, the start and drift, `handIsShownOnlyWhenFitted`),
  `ReadoutTests/epochReadsThePlanetsWhereTheyWere`, `LaunchOptionsTests`, `ControlChannelTests`,
  `FrontDialTests/eclipseLimitTrianglesMarkTheGlyphsLimits`, `FrontDialTests/stonesFitTheirRings`,
  `FrontDialTests/dragonHandReachesTheZodiac`, `FrontDialShapeTests/stoneIsAClosedDomeOfItsSize`,
  `FrontDialShapeTests/dragonHandIsClosedAndReachesBothWays`, `FrontDialStackTests` (every front
  layer clear of the next, the hand and triangles only when fitted), `ReferenceImageTests` (case
  `front-dragon-hand`).

## Known limits

- Circular orbits: no planet's equation of center, by design of the 2021 mechanisms. Over
  205–150 BC the rings' errors reach Mercury 27°, Venus 10°, Mars 33° (36° calibrated exactly),
  Jupiter 11°, Saturn 13° (rms 8.5°, 1.9°, 9.6°, 5.6°, 6.6° calibrated by whole teeth; exactly,
  Venus 1.6° rms), in line with "Mars up to 38°" for epicyclic theory [F2021-SI p.12].
- The calibration values are this project's (JPL's sky at the epoch), not the ancient maker's,
  which are unknown.
- Lapis lazuli's gold veins aren't drawn.
- Mercury's and Venus's gearing and the Dragon Hand's are drawn ([front-gearing.md](front-gearing.md));
  the true Sun's, Mars's, Jupiter's and Saturn's on the Circular Plate too
  ([circular-plate.md](circular-plate.md)).
- Not verified: the stones' colors against real stones; they were chosen by eye.
- The picture above predates step 42's longer Dragon Hand and larger stones
  ([tweaks.md](../tweaks.md)).

## Decisions

- **Mercury keeps the 2021 period relation, 1513 in 480,** not V2026-FCI's 145 in 46: Mercury's
  lines of the Front Cover text are lost, and 145 in 46 is a preprint's reconstruction of them,
  the Goal-Year period F2021-SI §3.3.3 weighs and does not use (owner, 2026-12-07).
- **Calibrated at the epoch to JPL's sky,** pin gears to the nearest whole tooth by default, exact
  as a setting (owner, 2026-12-06). F2021 says only that each planet was set to the sky on a chosen
  date; whole teeth are what its gearing allows, so whole-tooth is the pure-2021 default and exact
  an idealization, under Alternative reconstructions (owner, 2026-12-08). The step is one tooth of the pin gear (chosen): in FJ2012's
  trains the pin gear meshes the fixed gear, so FJ2012 §3.9 steps by the fixed gear's teeth (Mars
  360°/79), but in the 2021 trains it meshes an idler, and re-meshing it there moves it a tooth of
  its own. Counted from conjunction, where the pin lies on the line through the pin gear's axis:
  F2021-SI §6.2.5 lines the outputs up with b1's spokes for calibration (chosen, step 7a).
- **The rings tested against a predicted error, not a band** (owner, 2026-12-08): a ring's
  error swings with the planet's place (Mars 0° to 36°), so one band per planet wide enough for
  Mars would miss most mistakes. The prediction is circles less Kepler's ellipses, worked out in
  the test from the papers' numbers, and the ring must match it within 1° (chosen: what it leaves
  out, the planets' pulls on each other, their orbits' tilts and JPL's light-time, aberration and
  nutation, comes to 0.66° at most) (step 21b).
- **Stones on the rings, an opposition stone on the superior planets' only,** as F2021-SI
  Fig. S24; chosen low (1 mm) so the pointers pass over them (step 7b), and 3.6 mm across,
  not Fig. 7's 3.8, so each keeps a rim of more than 0.3 mm on Mercury's ring
  (`stonesFitTheirRings`; step 42).
- **The eclipse-limit triangles at the glyphs' limits, both sizes on both sides,** since which
  side takes a solar eclipse's narrower limit depends on the node and the Moon's side of it;
  drawn only with the Dragon Hand (step 7b).
- **The synodic scale marks and index letters** on the rings, drawn in step 26c after the Front
  Cover Inscription they index ([ring-markings.md](ring-markings.md)).
- **The Dragon Hand fitted by default,** labeled hypothetical: the 2021 model is drawn and built
  with it [F2021 Fig. 5b; F2021-SI §6.2.3], though its authors offer it as "an option" with no
  physical evidence (owner, 2026-12-08; it was off by default from step 7a).
- **The Dragon Hand set from the Eclipse Year Model,** so it agrees with the Saros dial's glyphs,
  rather than from the real node, 0.65° away; F2021 publishes no setting (chosen, step 7a).
- **The sky tests compare the synodic angle,** which the gearing fixes and which needs no
  equinox, rather than the ring's longitude, which mixes in the Sun's drift and both orbits'
  eccentricity. The expected drift comes from Meeus's mean motions, not F2021-SI Tables S5–S6:
  those take the year as exact, and round Mercury's orbital period to 0.240840 years (0.240842
  in sidereal years, as the tables count), which moves its error by about 0.013° a year. For Mars, Jupiter and Saturn the tables
  plus the 365¼-day year's share agree with Meeus within 0.0001° a year (step 7a).
- **Mars, Jupiter and Saturn from JPL are their systems' barycenters,** which DE441 covers at
  every date (step 7a).
- Each planet's synodic angle comes only from its train's teeth in `Planet.Train` and b1's turns,
  its ring's direction from that and the mean Sun; calibration only at the epoch, to the JPL values
  in `Planet.Calibration` (`PlanetTests`). A change to a train or to the mean Sun must keep
  `PlanetSkyTests` passing (two-sided drift and equation of center), and a change to how a ring
  points or is set must keep `PlanetRingSkyTests` passing (each ring's error within 1° of what
  circles leave out of Kepler's ellipses, faithful and re-anchored). The Dragon Hand's start comes
  from the Eclipse Year Model (`DragonHandTests`).
