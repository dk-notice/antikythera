# The Moon: pin-and-slot, longitude and phase

## What it does

Works out, for any moment, where the Moon pointer stands on the front zodiac and which way its
half-silver phase sphere has turned, through the 2021 gearing: the Moon's mean motion, the lunar
anomaly added by the pin-and-slot, and the phase from a two-gear differential. Nothing is drawn
yet (step 6).

```
$ .build/release/Antikythera --readout --date -204-08-25T12:00
...
moon longitude: 175.1575° (mean 169.2968°, pin-and-slot +5.8606°)
moon phase: 25.1922° (waxing crescent)
lunar anomaly: 0.808672 of a turn since apogee
```

*Two days after the conjunction that began Metonic year 1: a thin crescent, the Moon running
ahead of its mean place, past perigee and heading for apogee.*

## How to use it

`--readout --date <date>`, or `scripts/control.sh readout` for a running window. Longitudes are
degrees on the mechanism's zodiac. The phase is the Moon's longitude minus the mean Sun's:
0° new, 90° first quarter, 180° full, 270° last quarter. Its name is one of eight, each spanning
45° around its angle.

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
  from b1 through b0, from the Moon's rotation [F2021-SI §6.2.4]. So the phase is the Moon's true
  longitude minus the mean Sun's.
- **Starting position:** at FM1 the Moon is full and at apogee, so the pointer stands opposite the
  mean Sun, at 46.53° + 180° = 226.53°, with no correction (`Epoch.moonLongitude`). The mean phase
  then runs at 254/19 − 1 = 235/19 turns a year, the same months the Saros dial counts. So the
  mean Moon is full exactly when the Saros pointer is 17/38 through any cell.
- Everything up to the anomaly's phase is exact; the correction, the longitude and the phase are
  floating point, computed last.

## Files

- `Sources/Mechanism/Moon.swift`, `PinAndSlot.swift`, `Epoch.swift` (`moonLongitude`);
  `LunarTable.swift` for the gears' angles
- `Sources/AntikytheraApp/Readout.swift`

## How it was checked

- `MoonTests`: the pin-and-slot is zero at apogee and perigee, slow after apogee and fast after
  perigee; its swing is arcsin(1.1/9.6) both ways, within 0.1° of F2006's 6.5°, and −arctan(1.1/9.6)
  a quarter turn past apogee; it averages out over a turn; at FM1 the Moon is full at 226.53°;
  half a mean month later the mean Moon meets the mean Sun and the phase reads "new"; the mean
  Moon goes round 254 times in 19 years; the phase names split the circle evenly.
- `ReadoutTests`: the moon lines at the epoch.
- The Moon's longitude on 384 dates from 205 to 189 BC against Meeus's lunar series [M1998 ch. 47] (the 13
  largest longitude terms, with ΔT = 3.55 h): mechanism minus sky from −3.6° to +2.2°, mean −1.3°,
  as expected from the two terms the pin-and-slot leaves out (evection about 1.3°, variation about
  0.7° [research.md](../research.md#testing)). With the correction's sign reversed the
  differences reached ±15° (one-off, step 2b).

## Not checked

- Nothing against JPL Horizons yet: the Sun and Moon against JPL, with two-sided error bands, come
  in step 6.

## Known limits

- The Carman & Di Cocco moon phase (a pin-and-slot in the phase gearing) is a setting in step 6;
  only the 2021 two-gear phase exists now.
- The Moon pointer and phase sphere aren't drawn yet (step 6). The gears behind b1 that make the
  motion, k1 and k2 with the pin and slot, and e6, e1 and b3, are drawn
  ([back-gearing-3d.md](back-gearing-3d.md)); b3's turn matches this page's longitude
  (`LunarTableTests/b3FollowsTheMoonsLongitude`).

## Decisions

- The pin-and-slot's geometry is F2006's CT estimate, axes 1.1 mm apart and pin 9.6 mm out, not
  one of the
  two swings Hipparchos's anomaly values would need here (5.9° or 4.5° [F2006]) (owner, 2026-12-06).
- The Moon starts opposite the mean Sun at FM1, a full moon at apogee: not published, derived from
  the epoch (owner, 2026-12-06).
- The phase is the 2021 two-gear differential, Moon minus *mean* Sun [F2021-SI §6.2.4]; the
  Carman & Di Cocco version waits for step 6 (owner, 2026-12-06).
