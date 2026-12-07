# The planets and the Dragon Hand

## What it does

Works out, for any moment, where the 2021 model's five planet rings point (Mercury, Venus, Mars,
Jupiter and Saturn) and where its optional Dragon Hand, a double-ended pointer for the Moon's
nodes, points. Both are hypothetical: no planet gearing survives except perhaps Venus's 63-tooth
gear in Fragment D, and no trace of the Dragon Hand survives [F2021-SI §5, §6.2.5, §6.2.7]. They are
numbers only so far: step 7b draws them on the front dial.

```
$ .build/release/Antikythera --readout --date -204-05-12T13:21 --dragon-hand on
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
.build/release/Antikythera --readout --date -100-03-21 --dragon-hand on
```

`--planet-calibration whole-tooth|exact` (whole-tooth by default) and `--dragon-hand on|off` (off
by default) work with the window and `--readout`. `--render`, `--glyphs` and `--layout` refuse
them until step 7b draws the planets. In the window they change only the `readout` command's reply
so far; neither has a menu item yet (step 8's Settings panel). In a
running window:

```
scripts/control.sh planet-calibration exact   # reply: planet-calibration at the epoch, pin gears exactly
scripts/control.sh dragon-hand on             # reply: dragon-hand on (hypothetical)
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
phase's rounding.

**The Dragon Hand** (`DragonHand`). A fixed 49 at the center drives 62 + 64 on an arbor in
Spoke B's bearing, and the 64 drives a 48 on the central axis [F2021-SI §4.2.1]. On b1 the 48
turns 49·64 / (62·48) = 98/93 of a turn back for each turn of b1, so outside it turns −5/93 turns a
year: once round backwards in 18.6 years. Its start is set from the Saros dial's Eclipse Year
Model [F2014]: at FM1 the Sun is 49 of the model's 446 units short of the descending node, so the
descending node is 49/446 of a turn (39.55°) past the mean Sun, at 86.08°, and the ascending node
at 266.08°. Meeus's mean node, to its T² term, was at 266.73° [M1998 ch.47].

**Over time.** b1 turns once in 365¼ days, so the whole front falls behind the equinox by 0.0076°
a year (the Sun's drift, [sun-and-calendar.md](sun-and-calendar.md)). On top of that each
planet's synodic angle drifts by its period relation's error and by the 365¼-day year against the
sidereal year: in degrees a year, Mercury +0.017, Venus +0.010, Mars −0.0008, Jupiter −0.0065,
Saturn −0.0102 (`PlanetSkyTests`). The Dragon Hand runs ahead of the real node by 0.0135° a year.
So on 7 December 2026, calibrated exactly, the rings read 7° (Mercury) to 32° (Jupiter) short of the real planets.

## Files

- `Sources/Mechanism/Planet.swift` (the trains, the synodic angle, the ring's direction,
  calibration), `DragonHand.swift`, `ReconstructionOptions.swift` (`PlanetCalibration`,
  `dragonHand`), `FrontDials.swift` (`planets`, `dragonHand`: the directions step 7b draws)
- `Sources/AntikytheraApp/LaunchOptions.swift` (`--planet-calibration`, `--dragon-hand`),
  `ControlCommand.swift` and `Viewer.swift` (`planet-calibration`, `dragon-hand`), `Readout.swift`
  (the planet and `dragon hand` lines)
- `scripts/fetch-planets.py`, `Tests/MechanismTests/Data/jpl-planets.csv` and
  `jpl-planets-epoch.csv`

## How it was checked

- `PlanetTests`:
  - `eachTrainGivesItsPeriodRelation`: each train's teeth give exactly its period relation.
  - `fixedGearsAreSharedAndOutputGearsEqual`: the shared fixed 51 and 56; the superior planets'
    equal slot and output gears.
  - `pinGeometryGivesThePlanetsDistances`: Table S9's d / i and d / o give 0.39, 0.72, 1.52, 5.20
    and 9.58.
  - `everyPlanetReadsTheSkyAtTheEpoch`: with both settings, every ring reads JPL's longitude at
    FM1, read from `jpl-planets-epoch.csv` rather than the code's constants.
  - `wholeToothCalibrationIsWithinHalfAToothOfExact`: exact on JPL's synodic angle; whole-tooth
    within half a tooth of it and a whole number of teeth from conjunction.
  - `calibrationSettingMovesTheRings`: a year on, Mercury differs between the two settings.
  - `ringsMoveAsDeferentAndEpicycle`: over 30 years Venus and Mercury reach but never pass
    arcsin 0.72 and arcsin 0.39 from the mean Sun; at opposition a superior planet points
    opposite the mean Sun and runs backwards.
- `PlanetSkyTests`, against JPL Horizons' DE441 heliocentric longitudes every 10 days in two
  windows, 205–150 BC and AD 1950–2004 [JPL]. The synodic angle's residual (mechanism minus sky) is
  fitted to an offset, a drift, and in each window the planet's and the Earth's equations of center.
  Two-sided:
  - `planetDriftsByItsPeriodRelationAndTheMechanismsYear`: each drift equals the train's rate less
    the sky's, from Meeus's mean motions [M1998 Table 31.A], within 0.0004° a year. Fitted minus
    expected: Mercury +0.00021, Venus +0.00005, Mars −0.00003, Jupiter +0.00002, Saturn −0.00024.
  - `planetHasNoEquationOfCenter`: the residual keeps each real orbit's equation of center at full
    size, 2e − e³/4 (Mercury 23.39°, Mars 10.47°, Saturn 7.22°, Jupiter 5.15°, Venus 0.90°) within
    0.1°, and the Earth's 2.02° within 0.05°, since the gearing turns everything on circles.
  - `planetIsWrongOnlyInThoseWays`: under 0.2° rms left after that (largest, Saturn, 0.14°).
- `DragonHandTests`:
  - `trainTurnsTheHandBackOnceIn18Point6Years`: the train gives exactly −5/93.
  - `handsEndsMeetTheSunAtTheGlyphsNodePoints`: at all 38 node points of the first Saros cycle, the
    mean Sun is at the right end of the hand within one of the Eclipse Year Model's units (0.81°).
  - `handStartsOnTheRealNodeAndDriftsBy18Point6Years`: 0.65° short of Meeus's mean node (to its T² term) at FM1,
    and from 500 BC to AD 2100 off by that plus 0.0135° a year, within 1.5°.
  - `handIsShownOnlyWhenFitted`: `FrontDials` has no Dragon Hand unless fitted.
- `ReadoutTests/epochReadsThePlanetsWhereTheyWere`, `LaunchOptionsTests`, `ControlChannelTests`:
  the readout lines at the epoch, the options parsed and their misuses refused, the commands over a
  socket.
- Planted faults: Mars's pin gear 72 for 71 failed the period-relation and drift tests; the
  synodic angle run on a sidereal year in place of b1's 365¼ days failed every planet's drift test;
  the Dragon Hand's rate off by a thousandth failed its train, glyph and sky tests (one-off,
  step 7a).
- Every 10 days for 205–150 BC against JPL's geocentric longitudes: the rings were off by at most
  Mercury 27°, Venus 10°, Mars 33°, Jupiter 11°, Saturn 13° (rms 8.5°, 1.9°, 9.6°, 5.6°, 6.6°),
  in line with "Mars up to 38°" for epicyclic theory [F2021-SI p.12]. On 7 December 2026 the
  exact-calibrated rings stood 7° to 32° short of JPL. A live window driven through `dragon-hand
  on`, `planet-calibration exact` and `readout`: each reply as expected, `dragon-hand sideways`
  refused (one-off, step 7a).

## Not checked

- The planets on the dial: nothing is drawn until step 7b.
- Calibration dates other than the epoch: the code has only FM1's sky.

## Known limits

- Circular orbits: no planet's equation of center, by design of the 2021 mechanisms. Mars can be
  33° off within the first fifty years.
- The calibration values are this project's (JPL's sky at the epoch), not the ancient maker's,
  which are unknown.
- The window takes both settings, but until step 7b they change only the `readout` command's reply.

## Decisions

- **Mercury keeps the 2021 period relation, 1513 in 480,** not V2026-FCI's 145 in 46: Mercury's
  lines of the Front Cover text are lost, and 145 in 46 is a preprint's reconstruction of them,
  the Goal-Year period F2021-SI §3.3.3 weighs and does not use (owner, 2026-12-07).
- **Calibrated at the epoch to JPL's sky,** pin gears to the nearest whole tooth by default, exact
  as a setting (owner, 2026-12-06). The step is one tooth of the pin gear (chosen): in FJ2012's
  trains the pin gear meshes the fixed gear, so FJ2012 §3.9 steps by the fixed gear's teeth (Mars
  360°/79), but in the 2021 trains it meshes an idler, and re-meshing it there moves it a tooth of
  its own. Counted from conjunction, where the pin lies on the line through the pin gear's axis:
  F2021-SI §6.2.5 lines the outputs up with b1's spokes for calibration (chosen, step 7a).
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
