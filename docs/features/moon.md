# The Moon: pin-and-slot, longitude and phase

## What it does

Works out, for any moment, where the Moon pointer stands on the front zodiac and which way its
half-silver phase sphere has turned, through the 2021 gearing: the Moon's mean motion, the lunar
anomaly added by the pin-and-slot, and the phase from a two-gear differential or, as a setting,
Carman & Di Cocco's pin-and-slot. The pointer and sphere are drawn on the front dial
([front-dial.md](front-dial.md)).

```
$ .build/release/Antikythera --readout --date -204-08-25T12:00
...
moon longitude: 175.1575° (mean 169.2968°, pin-and-slot +5.8606°)
moon phase: 25.1922° (waxing crescent)
moon phase gearing: 2021 differential
lunar anomaly: 0.808672 of a turn since apogee
...
```

*Two days after the conjunction that began Metonic year 1: a thin crescent, the Moon running
ahead of its mean place, past perigee and heading for apogee.*

## How to use it

`--readout --date <date>`, or `scripts/control.sh readout` for a running window. Longitudes are
degrees on the mechanism's zodiac. With the 2021 gearing (the default), the phase is the Moon's
longitude minus the mean Sun's:
0° new, 90° first quarter, 180° full, 270° last quarter. Its name is one of eight, each spanning
45° around its angle.

The phase gearing is a setting, for the window, `--render`, `--video` and `--readout` (and for
`--train`, `--layout --train` and `--connections`, which list the parts it changes):

```
$ .build/release/Antikythera --readout --date -204-08-25T12:00 --moon-phase carman-di-cocco
...
moon phase: 26.5397° (waxing crescent); elongation 25.1922°
moon phase gearing: Carman & Di Cocco pin-and-slot, Sun 19 Moon distances away (hypothetical)
```

`--sun-distance <n>` sets how many times farther the Sun is than the Moon, a whole number from 2
to 1000 (19, Aristarchus's, if not given). In the window, the Settings panel's Moon phase gearing group switches it
([window-and-commands.md](window-and-commands.md#the-settings-panel)); over the control channel: `scripts/control.sh moon-phase
carman-di-cocco 12`, `scripts/control.sh moon-phase differential`; the replies are
`moon-phase Carman & Di Cocco pin-and-slot, Sun 12 Moon distances away (hypothetical)` and
`moon-phase 2021 differential`.

## How it works

- **Mean motion:** e2 turns −254/19 times a year (254 sidereal months in 19 years), and through
  e1 ~ b3 (equal teeth) the Moon pointer turns the other way, eastward. Its mean longitude is its
  starting longitude plus those turns, exactly (`Fraction`).
- **The pin-and-slot** (`PinAndSlot`): on the e3/e4 table, k1 carries a pin that runs in a slot on
  k2, whose axis is 1.1 mm off k1's; the pin is 9.6 mm from k1's axis [F2006 Fig. 6]. k1 turns
  evenly, so k2 runs slow while the pin is on the far side of k2's axis and fast on the near side.
  With the anomaly M turns past apogee, the Moon's correction to its mean place is
  `atan2(sin M, cos M + e) − M`, with e = 1.1/9.6. It is zero at apogee and perigee, and at most
  arcsin(e) ≈ 6.58° either way (F2006 gives 6.5°). The anomaly's phase runs at e3 − e2 turns a
  year, from 0 at FM1 (`BackDials`, [back-gearing.md](back-gearing.md)).
- **The phase** (`Moon`): the 2021 model's two-gear differential subtracts the mean Sun, fed in
  from b1 through b0, from the Moon's rotation [F2021-SI §6.2.4]. So the sphere turns with the
  elongation, the Moon's true longitude minus the mean Sun's (`Moon.elongation`).
- **Carman & Di Cocco's phase** (`ReconstructionOptions.MoonPhase.carmanDiCocco`): a pin-and-slot
  between the differential and the sphere [CDC2016 §3]. Held still with Earth and Moon, the pin's
  axis is the Earth, the pin the Sun, the slot's axis the Moon; the pin's distance stands for the
  Earth–Sun distance and the axes' offset for the Earth–Moon distance. The sphere then shows 180°
  less the angle at the Moon between Sun and Earth, which is the elongation η plus
  atan2(r sin η, 1 − r cos η), r the Moon's distance over the Sun's (`Moon.phaseShift`). New and
  full stay at 0° and 180°; the half moon comes at η = arccos r, 3.0° before first quarter and
  after last quarter with Aristarchus's 19:1, as his treatise has it [CDC2016 §3]. With
  Eudoxus's 9:1 the shift passes 6°.
- **Starting position:** at FM1 the Moon is full and at apogee, so the pointer stands opposite the
  mean Sun, at 46.53° + 180° = 226.53°, with no correction (`Epoch.moonLongitude`). The mean phase
  then runs at 254/19 − 1 = 235/19 turns a year, the same months the Saros dial counts. So the
  mean Moon is full exactly when the Saros pointer is 17/38 through any cell.
- Everything up to the anomaly's phase is exact; the correction, the longitude and the phase are
  floating point, computed last.

## Files

- `Sources/Mechanism/Moon.swift`, `PinAndSlot.swift`, `Epoch.swift` (`moonLongitude`);
  `LunarTable.swift` for the gears' angles; `ReconstructionOptions.swift` (`MoonPhase`)
- `Sources/AntikytheraApp/Readout.swift`; `LaunchOptions.swift` (`--moon-phase`,
  `--sun-distance`), `ControlCommand.swift` and `Viewer.swift` (`moon-phase`)
- `Tests/MechanismTests/SkyTests.swift`, `Data/jpl-sun-moon.csv` (from `scripts/fetch-sky.py`)

## How it was checked

- `MoonTests`: the pin-and-slot is zero at apogee and perigee, slow after apogee and fast after
  perigee; its swing is arcsin(1.1/9.6) both ways, within 0.1° of F2006's 6.5°, and −arctan(1.1/9.6)
  a quarter turn past apogee; it averages out over a turn; at FM1 the Moon is full at 226.53°;
  half a mean month later the mean Moon meets the mean Sun and the phase reads "new"; the mean
  Moon goes round 254 times in 19 years; the phase names split the circle evenly.
- `MoonPhaseTests`: the differential is the default and shows the elongation, and the setting
  doesn't move the Moon; with 19:1 the half moon falls at arccos(1/19), 3.0° from quadrature
  (within 0.05°), on both sides, with new and full unmoved; 9:1 shifts more than 6° and more than
  19:1; over two months the sphere runs ahead while waxing and behind while waning. Planting the
  shift with its sign reversed failed the last (one-off, step 6a).
- `SkyTests`, against JPL Horizons' DE441 Moon every 2 days for 205–150 BC [JPL]. The residual
  (mechanism minus sky) is fitted to the errors the model is known to make, each at its computed
  size, two-sided:
  - `moonDriftsBehindByItsPeriodRelation`: 254 turns in 19 years against the real mean motion
    [M1998 ch.47], −0.047° a year, within 0.003°. Fitted: −0.046°.
  - `moonMissesEvectionVariationAndTheAnnualEquation`: the terms the pin-and-slot leaves out at
    full size [M1998 ch.47], with the signs they take in the residual (each term negated, angles
    from apogee rather than perigee): evection +1.274° (fitted
    1.243°), variation −0.658° (fitted −0.658°), the annual equation −0.186° (fitted −0.194°).
  - `moonsSecondHarmonicIsThePinAndSlots`: the pin-and-slot's second harmonic, 0.376°, against the
    real 0.214°, within 0.03°. Fitted: 0.178°, against 0.162° expected.
  - `moonsAnomalyIsNearlyInStep`: the anomaly's first harmonic left in the residual is between 0.25°
    (just under the difference in size, 0.28°) and 1.65°, what a phase up to 15° off would leave. Fitted: 1.18°.
  - `moonIsWrongOnlyInThoseWays`: with those parts taken out, under 0.3° rms remains; the residual
    as a whole stays under the sum of the parts: the expected drift and terms, the anomaly's and the
    leftover's bounds, and a 0.2° start (7.9°, none of it taken from the fit), and more than 2° somewhere (the model
    is no ephemeris). Largest seen: 4.79°.
  - Planting evection in the model (making it more accurate) failed
    `moonMissesEvectionVariationAndTheAnnualEquation` (one-off, step 6a).
- `ReadoutTests`: the moon lines at the epoch.
- The Moon's longitude on 384 dates from 205 to 189 BC against Meeus's lunar series [M1998 ch. 47] (the 13
  largest longitude terms, with ΔT = 3.55 h): mechanism minus sky from −3.6° to +2.2°, mean −1.3°,
  as expected from the two terms the pin-and-slot leaves out (evection about 1.3°, variation about
  0.7° [research.md](../research.md#testing)). With the correction's sign reversed the
  differences reached ±15° (one-off, step 2b).

## Not checked

- The phase against the sky: JPL gives the Moon's place, and the phase follows from it and the
  mean Sun, so it is checked only through the longitude.

## Known limits

- The gears behind b1 that make the motion, k1 and k2 with the pin and slot, and e6, e1 and b3, are drawn
  ([back-gearing-3d.md](back-gearing-3d.md)); b3's turn matches this page's longitude
  (`LunarTableTests/b3FollowsTheMoonsLongitude`).

## Decisions

- The pin-and-slot's geometry is F2006's CT estimate, axes 1.1 mm apart and pin 9.6 mm out, not
  one of the
  two swings Hipparchos's anomaly values would need here (5.9° or 4.5° [F2006]) (owner, 2026-12-06).
- The Moon starts opposite the mean Sun at FM1, a full moon at apogee: not published, derived from
  the epoch (owner, 2026-12-06).
- The phase is the 2021 two-gear differential, Moon minus *mean* Sun [F2021-SI §6.2.4], by
  default; Carman & Di Cocco's pin-and-slot is a setting, its distance ratio 19:1 by default
  (owner, 2026-12-06). It feeds the same elongation through the pin-and-slot; the Moon's place is
  untouched (step 6a).
- The ratio is a whole number from 2 to 1000: the ancient ones quoted are whole (Eudoxus 9,
  Phidias 12, Aristarchus 19 [CDC2016 §3]), and at 1 the Sun would be no farther than the Moon,
  where the pin-and-slot's geometry fails (step 6a).

- The Moon's uneven train (k1, k2, e6, e1, b3) is `LunarTable`, reached through
  `BackGearAngles.angle`; b3 must keep matching `Moon.longitude` and the pin must stay in k2's
  slot (`LunarTableTests`); k1 and k2 must hit nothing as the table turns
  (`BackGearMeshTests/tableGearsHitNothing`).
