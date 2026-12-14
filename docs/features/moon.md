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
- **Carman & Di Cocco's gears as drawn** (`MoonPhaseAnomaly`, step 43). The four gears are
  Freeth's earlier proposal for a contrate facing outwards, which the paper cites
  [F2008-SI Fig. 14; FJ2012 Fig. 6] and to which it adds the pin and slot. Its Fig. 31 has
  them as u, x, y and z [CDC2016 §3]:

  | Paper | Drawn as | Teeth | What it does |
  |---|---|---|---|
  | u | Moon phase input gear | 20 | On the mean Sun's tube, where b0 was, a layer lower; turns with b1 |
  | x | Moon phase pin gear | 20 | Beside it on a stud in the Moon phase cylinder, meshing it; carries the pin |
  | y | Moon phase slot gear | 20 | Over x on the same stud, its axis a little to one side; the pin turns it through a slot |
  | z | q1 | 20 | The crown gear on the sphere's arbor, turned round: its teeth face the sphere, and y meshes them |

  The cylinder turns with the Moon and the input gear with the mean Sun, so seen from the
  cylinder the pin gear turns once a synodic month. The pin's distance from its gear's axis,
  2.4 mm, stands for the Earth–Sun distance, and the distance between the two axes for the
  Earth–Moon distance: 2.4 mm over the Sun-distance setting, so 0.13 mm with 19 and 0.27 mm
  with 9. The pin gear's axis is the one that moves with the setting, across the pointer. The
  slot gear's turn from the line of the axes is then exactly the phase above, and q1 passes it
  to the sphere one to one.

  q1 faces the sphere because that is how it lies in Fragment C: the paper's case is that it
  was not put back the wrong way round, as Wright took it, but meant so, which needs two more
  gears to reach it from the Sun's axis [CDC2016 §2]. With this setting q1 stands in the same
  hole in the disc, 1 mm nearer the center, and the sphere's arbor passes through it and
  stands 0.72 mm out of its back: the paper's 0.8 mm tip [CDC2016 §1] times the 0.9 of its note
  8, as the cylinder's other sizes from it are ([moon-cylinder.md](moon-cylinder.md)).

  The paper gives the arrangement and no size or tooth count for u, x and y, so all are chosen
  here. 20 teeth each keeps both pairs equal. The slot gear is q1's size (module 0.48); the
  other two have module 0.52, so the stud stands 10.4 mm from the center, where the slot gear
  meets q1. All three are 0.8 mm thick, in two layers 0.2 mm apart, the lower one 0.1 mm under
  q1's edge. The stud is stepped, as
  Fig. 31's sketch has it (read off the figure; the text says only that y is eccentric to x):
  the slot gear turns on its upper length and the pin gear on its lower.
  With the sphere's arbor behind the disc it hangs from a bridge across the cheeks' inner ends
  [CDC2016 Fig. 29]; with the rod on the front the drum has no cheeks, and it is planted in the
  disc's back ([moon-cylinder.md](moon-cylinder.md)).

  ![Carman & Di Cocco's gears in the Moon phase cylinder](moon-phase-gears.png)

  *205 BC June 3, the sphere's arbor behind the disc, seen from behind and to one side with the
  input and pin gears hidden: q1 in its hole with its teeth towards the sphere, the slot gear
  meshing it, the pin in its slot, the stud's lower length where the pin gear turns, and the
  pale bridge on the cheeks.*

  To see them (a window started with `--control --defaults --credit off`; the picture is its
  `capture`, scaled to 1600 × 950):

  ```
  scripts/control.sh date -204-06-03T06:00
  scripts/control.sh moon-phase carman-di-cocco
  scripts/control.sh moon-cylinder wright
  scripts/control.sh plates none
  scripts/control.sh parts only Moon phase cylinder, Moon phase sphere, Moon phase sphere arbor, q1, Moon phase slot gear, Moon phase pin, Moon phase gear stud, Moon phase gear bridge
  scripts/control.sh camera 120 -30 40 3.6 -9.8 50
  ```
- **Starting position:** at FM1 the Moon is full and at apogee, so the pointer stands opposite the
  mean Sun, at 46.53° + 180° = 226.53°, with no correction (`Epoch.moonLongitude`). The mean phase
  then runs at 254/19 − 1 = 235/19 turns a year, the same months the Saros dial counts. So the
  mean Moon is full exactly when the Saros pointer is 17/38 through any cell.
- Everything up to the anomaly's phase is exact; the correction, the longitude and the phase are
  floating point, computed last.

## Files

- `Sources/Mechanism/Moon.swift`, `PinAndSlot.swift`, `Epoch.swift` (`moonLongitude`);
  `LunarTable.swift` for the gears' angles; `ReconstructionOptions.swift` (`MoonPhase`,
  `sunDistanceRange`); `MoonPhaseAnomaly.swift` (Carman & Di Cocco's gears: names, sizes,
  places, and where each stands at a moment), with their entries in `Connections.swift`,
  `Evidence.swift` (`phaseAnomaly`), `Trains.swift` and `GearLabel.swift`
- `Sources/Mechanism/Readout.swift`; `Sources/AntikytheraApp/LaunchOptions.swift` (`--moon-phase`,
  `--sun-distance`), `ControlCommand.swift` and `Viewer.swift` (`moon-phase`), `TrainDrawing.swift`;
  `Sources/Scene/FrontDial.swift` (the gears drawn in the cylinder), `Sources/Scene/PartLabels.swift` (`optionSets`)

- Tests: `MoonTests` (the pin-and-slot's swing, the start at FM1, the mean motion, the phase
  names), `MoonPhaseTests` (the differential by default; Carman & Di Cocco's half moon 3.0° from
  quadrature at 19:1), `MoonPhaseAnomalyTests` (their gears as placed, at Sun distances 2 to
  1000), `PhaseDeviceTests/carmanDiCoccosGearsMesh` and
  `carmanDiCoccosGearsAreDrawnInsideTheCylinder` (the same gears as drawn, in both cylinder
  arrangements), `TrainsTests/dependsOnTheOptions` (the Moon's train under the setting),
  `SkyTests` against JPL Horizons' DE441 Moon for 205–150 BC in
  `Tests/MechanismTests/Data/jpl-sun-moon.csv` (from `scripts/fetch-sky.py`), two-sided
  (`moonDriftsBehindByItsPeriodRelation`, `moonMissesEvectionVariationAndTheAnnualEquation`,
  `moonsSecondHarmonicIsThePinAndSlots`, `moonsAnomalyIsNearlyInStep`,
  `moonIsWrongOnlyInThoseWays`), `ReadoutTests` (the moon lines at the epoch).

## Known limits

- **Carman & Di Cocco's gears are sized by this project,** not by the paper, which draws a
  schematic: the teeth, radii, thickness, pin distance, stud and bridge are all chosen.
- **The offset is hard to see at the default:** 0.13 mm between the two axes with the Sun 19
  Moon distances away. `--sun-distance 5` gives 0.48 mm.
- **The slot is cut for the nearest Sun the setting takes** (2 Moon distances, 3.1 mm long), so
  at 19 the pin moves along a twelfth of it.
- **With the Sun nearer than 3 Moon distances the stud's two lengths stand apart** (their axes
  more than the stud's width from each other), and the pin gear stands up to 0.07 mm farther
  from the input gear than their teeth want. No ancient ratio quoted is under 5 [CDC2016 §3].
- **q1 keeps its thin disc** (0.8 mm) with this setting. The paper measures the surviving
  contrate 5.2 mm wide along its arbor, in a hole 5.7 mm long [CDC2016 §1]; the drawn hole is
  2.2 mm.
- **Nothing is drawn over the gears' ends:** the paper notes a support there "could be easily
  added" [CDC2016 Figs. 28, 29].
- **Freeth's own figures of the four gears weren't read** [F2008-SI Fig. 14; FJ2012 Fig. 6]:
  the paper cites them for the arrangement it modifies.
- The gears behind b1 that make the motion, k1 and k2 with the pin and slot, and e6, e1 and b3, are drawn
  ([back-gearing-3d.md](back-gearing-3d.md)); b3's turn matches this page's longitude
  (`LunarTableTests/b3FollowsTheMoonsLongitude`).
- **Against the real Moon** (JPL Horizons, 205–150 BC) the pointer is up to 4.79° off (largest
  seen): its period relation drifts, the pin-and-slot leaves out evection, variation and the
  annual equation, and its anomaly leaves a first harmonic of 1.18° in the residual. Its second harmonic, 0.376°,
  is larger than the real Moon's 0.214° [M1998 ch.47]: the fit finds 0.178° left over, where
  0.162° is expected.
- Not verified: the phase against the sky. JPL gives the Moon's place, and the phase follows from
  it and the mean Sun, so it is checked only through the longitude.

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
- Carman & Di Cocco's gears drawn (owner, 2026-12-10: the setting exists, so v1.0 shouldn't ship
  it with nothing drawn; built in step 43, proposal OK'd by the owner, 2026-12-11):
  - Their input gear is a part of its own, not b0. b0's size is q1's, which puts the stud
    0.8 mm too near the center for a gear its size to turn there once q1 faces the sphere; the
    input and pin gears are each half the stud's distance in radius instead.
  - q1 is turned round in the same hole, not in a longer one, so the drum is one shape
    whatever the phase gearing.
  - The pin gear's axis moves with the Sun distance, across the pointer; the slot gear's stays
    on the pointer's line, since a flat gear meshing a crown gear must keep its axis across
    the crown gear's. Sideways, the pin gear stays within 0.07 mm of its meshing distance.
  - The three gears are 0.8 mm thick, not the other lost gears' 1.3 mm: the slot gear lies
    level with q1's teeth, and the layer below it must pass between q1's edge and the rim's
    edge, 1.19 mm of room, when the arbor is behind the disc.
  - The parts' names are this project's ("Moon phase input gear", "pin gear", "slot gear",
    "pin", "gear stud", "gear bridge"): the paper's u, x and y are a schematic's letters.
  - All are hypothetical; q1 stays surviving, and with this setting it faces as the fragment
    has it.
  - A change to q1's size, its hole or the rim's height must keep
    `MoonPhaseAnomalyTests/gearsFitInsideTheCylinder` passing.
- The Moon's uneven train (k1, k2, e6, e1, b3) is `LunarTable`, reached through
  `BackGearAngles.angle`; b3 must keep matching `Moon.longitude` and the pin must stay in k2's
  slot (`LunarTableTests`); k1 and k2 must hit nothing as the table turns
  (`BackGearMeshTests/tableGearsHitNothing`).
