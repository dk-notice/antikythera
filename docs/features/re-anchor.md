# Re-anchor

## What it does

Run faithfully, the gearing turns on from its setup in 205 BC and drifts from the sky as the
real machine would, because its period relations aren't exact. On 2026 December 7 the Date
pointer is 17 days behind the mean Sun, the back dials a week behind the Moon's months, the Moon
pointer about 100° behind the Moon, and the planets several degrees to tens of degrees off.

Re-anchored, the machine is set up again on a chosen date, the way it was set up in 205 BC, so
its dials look right on that date. From there the gears run on as before, so the drift builds up
again either side of the anchor date. Faithful is the default.

On 2026 December 7, 12:00 UT, from `--readout`:

| | Faithful | Re-anchored to that day |
|---|---|---|
| mean Sun | 239.16° | 255.93° (17 holes on) |
| Moon, phase | 135.0°, last quarter | 237.9°, new (it was two days before new moon) |
| Metonic cell | 90, 0.64 through | 90, 0.89 through |
| Jupiter, Saturn | 114.0°, 338.0° | 147.0°, 7.9° |

## How to use it

In the window, open Settings (⌃⌘I), open **Alternative reconstructions**, and pick
**Re-anchored** under **Time**. The dials are set to
the sky on the date shown. **Re-anchor to Date Shown** sets them again on whatever date the bar
now shows. **Faithful** goes back. From the command line and a script:

```
.build/release/Antikythera --readout --date 2026-12-07T12:00 --anchor 2026-12-07T12:00
.build/release/Antikythera --render now.png --anchor 2026-12-07 --date 2026-12-07
.build/release/Antikythera --anchor 2026-12-07 --settings   # the window, re-anchored
scripts/control.sh anchor 2026-12-07T12:00     # "anchor re-anchored to … (Date pointer and calendar ring 17 holes on)"
scripts/control.sh anchor faithful
```

`--anchor` takes the plain date form, as `--date` does, or `faithful`. The window keeps the
anchor date for the next launch and works the re-anchoring out again from it
([saved settings](window-and-commands.md#saved-settings)). The `anchor` command also takes
`205 BC May 12 13:21`. `--readout` prints a `time:` line, faithful or re-anchored, with the anchor
date.

## How it works

- **The rule** (owner, 2026-12-07): on the anchor date, each output is set the way it was at the
  epoch. The Sun, the Moon, the nodes and the back dials take the sky's mean motion since the
  epoch, so the epoch's own small offsets stay (the mean Sun 0.22° short [F2014-SI Note S5], the
  Moon at apogee at FM1). The planets are set to their real places that day (`Planet.Calibration`,
  [FJ2012 §3.9]).
- **What "the sky" is:** the `ModernSky` module. It holds ΔT by Espenak & Meeus's polynomials
  [EM2006], the mean Sun, mean Moon, the Moon's anomaly and node by Meeus [M1998 ch.25, ch.47],
  and the planets' places from Standish's Keplerian elements for 3000 BC to AD 3000 [S1992],
  turned to the equinox of date by the general precession [M1998 ch.21]. Mechanism never imports
  it (`ArchitectureTests`), so the two-sided sky tests still catch a modern ephemeris slipped
  into the model. The App's `Anchoring` asks ModernSky for the sky's motion from the epoch to the
  anchor date and the planets' places then, and hands those numbers to Mechanism's `Reanchor`
  inside the options value.
- **Most corrections are shifts in time** (`Reanchor`): an output reads what the faithful gearing
  would read some days later, so every reading stays an exact function of the moment. The Date
  pointer, calendar ring and true Sun instead move by a whole number of holes, and the planets by
  their pin gears' teeth and their markers' angle (below).
  - The back dials share one shift (`monthShift`), since one train from b1 drives the Metonic,
    Saros, Exeligmos, Games and Callippic pointers. It makes their months the real ones since the
    epoch: the Moon's mean motion less the Sun's. The 354-day lunar ring's pointer keeps the same months; under its
    manual intercalation the last-set moment is shifted too. Each of its months is still named by
    the civil month its real new moon falls in (the shift earlier), so the ring agrees with the
    Egyptian date beside it.
  - The Moon's mean motion (`moonShift`), its anomaly (`anomalyShift`) and the Dragon Hand
    (`nodeShift`) each have their own shift.
- **What a person could move** bounds the corrections:
  - **Sun and calendar ring:** the Date pointer and the calendar ring both move on by whole holes
    (`dateHoles`, the mean Sun's correction to the nearest day). The Egyptian date read stays
    exactly the faithful one, and the peg stays in a hole. The true Sun's pointer moves with the
    Date pointer, over the eccentre that still rides on b1.
  - **The Moon:** k1, which carries the Moon's pin, is put back on e5 by whole teeth (50 to a
    turn of the anomaly), so the Moon's train is drawn re-meshed (`LunarTable` with the options).
    The Moon pointer is set on its arbor, a fixed angle off b3.
  - **The planets:** each pin gear moves by whole teeth from where the epoch's setting has turned
    it (exactly with `--planet-calibration exact`), and the ring's marker is set again on its tube.
- **The glyph lines** of `--readout` give the dates the re-anchored Saros dial means, from
  `EclipseGlyphs` with the options: the cycle running at the shifted moment, each date moved back
  by the shift ([eclipse-glyphs.md](eclipse-glyphs.md)).

## Files

- `Sources/Mechanism/Reanchor.swift`: the sky's numbers in, the shifts and holes out
- `Sources/Mechanism/ReconstructionOptions.swift`: `time`, faithful or re-anchored
- `Sources/Mechanism/BackDials.swift`, `EclipseGlyphs.swift`, `Moon.swift`, `Sun.swift`, `DragonHand.swift`,
  `CalendarRing.swift`, `LunarRing.swift`, `FrontDials.swift`, `LunarTable.swift`, `Planet.swift`:
  each applies its correction
- `Sources/ModernSky/`: `DeltaT`, `SunAndMoon`, `PlanetOrbits`, `SkyMotion`
- `Sources/AntikytheraApp/Anchoring.swift`: ModernSky's numbers handed to Mechanism
- `Sources/AntikytheraApp/SettingsPanel.swift` (the Time group), `ControlCommand.swift`
  (`anchor`), `LaunchOptions.swift` (`--anchor`), `Readout.swift` (`time:`)
- `Tests/MechanismTests/Data/jpl-sun-moon-modern.csv`: JPL's Sun and Moon for AD 1950–2004,
  fetched by `scripts/fetch-sky.py`

## How it was checked

- `ReadoutTests/anchoringCarriesEachOfModernSkysNumbersToItsField`: the App's `Anchoring` puts
  each of `SkyMotion`'s numbers in its own field (the MechanismTests below build theirs from a
  copy of it). With the anomaly and node swapped, it failed (one-off, step 9b).
- `ModernSkyTests`:
  - ΔT against NASA's table within each value's standard error, and within a second where
    observed; the pieces join within 2 s.
  - The mean Sun, Moon, anomaly and node against Meeus's worked examples 25.a, 47.a and 22.a.
  - Over 205–150 BC, JPL's Sun averages to the mean Sun, and JPL's Moon less the mean Moon fits
    6.289° sin M′ at the right phase.
  - Standish's heliocentric longitudes against JPL's in both windows, measured up to 0.02° (Earth,
    Mercury, Venus) to 0.34° (Saturn).
  - Each planet's synodic angle and geocentric longitude at FM1 within 0.4° of JPL's.
- `ReanchorTests`:
  - Anchored at the epoch, nothing moves but the planets' markers, by under 0.4°: they are set
    to ModernSky's places rather than JPL's.
  - On a 2026 anchor date: the mean Sun is right to the nearest hole, and the Egyptian date is
    unchanged with the ring 17 holes on.
  - The back dials count the real months, 7.2 days' worth more than faithful.
  - The Moon's mean longitude and the Dragon Hand read the sky's motion, the anomaly to half a
    tooth.
  - Each planet reads its place exactly, its pin gear moved by whole teeth.
  - k1 stays meshed by whole teeth, the pin stays in k2's slot, and the Moon pointer and the true
    Sun's pointer stay a fixed angle off b3 and the true Sun's follower.
  - The lunar ring keeps the back dials' months.
- Re-anchored from fixed numbers (`ReanchorTests.fixedAnchor`, ModernSky's for 2026 December 7,
  rounded):
  - `EclipseGlyphsTests/reanchoredAGlyphsFullAndNewMoonAreWhereThePointerSaysTheyAre`: each
    glyph date is exactly where the re-anchored Saros pointer stands 17 or 36 units through the
    cell.
  - `FrontGearingTests/followerPointsWhereTheRingDoes` and `superiorOutputPointsWhereTheRingDoes`
    also run re-anchored: each planet's follower or output gear keeps the same angle to its ring.
    With the pins placed by the faithful calibration while the rings were re-anchored, both
    failed (one-off, step 10).
- Moving the glyph dates from `Readout` to `EclipseGlyphs` changed nothing: `--readout` at six
  dates from 205 BC to AD 2100, faithful and re-anchored to three dates (with the manual pointer
  reset too), and `--glyphs`, 43 outputs, byte for byte the same before and after (one-off,
  step 10).
- `ReanchorSkyTests`, against JPL for AD 1950–2004, anchored on 1977 May 19:
  - Two-sided: the Sun is off by the epoch's 0.22° plus the part of a hole the Date pointer
    couldn't move, within 0.05°, and drifts at the epoch's rate. Faithful, it is more than 15° off.
  - Two-sided: the Moon is within 0.1° of its epoch offset. Its anomaly is at most as far out of
    step as at the epoch plus half a tooth (one-sided). Faithful, it is more than 50° off.
  - On the anchor date each planet's synodic angle is within 0.4° of JPL's (exact) or half a
    tooth more (whole tooth); faithful, each is more than 3° off (measured: Mars 3.7°, Jupiter
    15.5°, Saturn 19.6°, Venus 24.7°, Mercury 69.4°). The rings' longitudes are checked against
    ModernSky's places in `ReanchorTests`, and against JPL's over the whole window in
    `PlanetRingSkyTests/reanchoredRingErrsAsAtTheEpoch`: re-anchored, each ring is wrong only as
    circles are, within 1° of the error predicted from Kepler's ellipses, as at the epoch
    ([planets.md](planets.md#how-it-was-checked)).
- `ReadoutTests/reanchoredGlyphDatesFallOnRealFullAndNewMoons`: re-anchored in 2026, each glyph
  date in the readout falls within 20° of mean elongation of a real full or new moon; faithful,
  each is more than 50° off.
- `ControlChannelTests`, `LaunchOptionsTests`, `SettingsPanelTests`: `anchor <date>` and
  `anchor faithful` over the socket, `--anchor` for `--readout` and `--render`, refused for
  `--glyphs` and `--layout`, and an anchor outside 3000 BC to AD 3000 refused by both; the Time
  group's command changes only `time`.
- Rendered on 2026 December 7, re-anchored to that day: the Sun, the Date pointer and the dark
  (new) Moon together in Sagittarius, Mercury and Venus near the Sun, Mars and Jupiter in Leo,
  Saturn in Pisces, and the calendar ring turned 17 holes. Faithful, the Moon showed last quarter
  (one-off, step 8d).
- In the running window: `anchor`, `readout`, `capture`, `step 1 year` and `anchor faithful` over
  the control channel. A year on, the re-anchored Moon read first quarter (one-off, step 8d).
- Used by hand in the window (owner, 2026-12-07): the Time group re-anchors the dials.

## Not checked

- Anchor dates outside JPL's two windows are checked only through ModernSky's published accuracy.
- The Settings panel greying out the Time choices outside 3000 BC to AD 3000: SwiftUI, no test
  reaches it; the command it would send is refused (`ControlChannelTests`).

## Known limits

- **Rounding.** The mean Sun is set to the nearest whole hole, up to 0.49° off the sky's mean.
  The Moon's anomaly is set to the nearest tooth of k1, up to 3.6° off, which moves the Moon by up
  to 0.4°.
- **ModernSky's own error.** Its heliocentric planet longitudes are within 0.34° of JPL's in both
  windows (Saturn worst); its synodic angles and geocentric longitudes within 0.4° at the epoch.
- **Anchor dates.** Only 3000 BC to AD 3000 (`Anchoring.years`), where Standish's elements hold;
  anything else is refused by `--anchor` and the `anchor` command. While the date shown is
  outside, the Settings panel greys out the Time choice (when faithful) or Re-anchor to Date
  Shown (when re-anchored), with a note.
  Before 500 BC ΔT falls back to a long-term parabola.
- **Glyphs.** The eclipse glyphs are engraved for the Saros cycles after 205 BC. Re-anchored, the
  Saros pointer stands on the right month, but a glyph doesn't say whether that month really has
  an eclipse.
- **The phase sphere's gears.** b0 turns as the faithful gearing does and q1 meshes it, while the
  sphere shows the re-anchored phase: it is set on q1's axle at a fixed angle, as the Moon pointer
  is set on its arbor (step 16a).
- **The eccentre.** The eccentre's pin rides on b1, which re-anchoring doesn't turn, while the
  true Sun's pointer moves on with the Date pointer's holes. So the apogee as read on the
  zodiac moves with them, from Hipparchos' 65.5° to about 82° anchored in 2026 (17 holes); the
  real apogee is near 103° today.

## Decisions

- Re-anchored, the eccentre stays on b1 as the hardware has it, so the true Sun's apogee moves
  with the Date pointer's holes; it is not re-set to 65.5° (owner, 2026-12-08, after an outside
  review found this page saying it stays at 65.5°).
- **Anchors only from 3000 BC to AD 3000** (step 14): Standish's fitted span. Outside it the
  formulas drift and, far out, Mars's eccentricity passes 1 and its place came back as NaN, drawn
  as 0° under "Set to the sky on …" (fresh-eyes review). Refused, not clamped.
- **The rule:** set up again the way the machine was in 205 BC: the Sun, the Moon, the nodes and
  the back dials by mean motion, the planets by their places that day. Not exact positions
  everywhere, which would fix that day's errors in as offsets (owner, 2026-12-07).
- **Where the modern formulas live:** a separate `ModernSky` module that Mechanism may not import
  (owner, 2026-12-07).
- **Shifts in time where the gearing allows:** the back dials, the Moon and the nodes are
  corrected by a fixed number of days, so readings stay exact functions of the moment (step 8d).
- **The Date pointer and the ring move together by whole holes:** the Egyptian date stays exact
  and the peg stays in a hole, at the cost of up to half a degree on the mean Sun (step 8d).
- **k1 by whole teeth, exactly:** so the Moon's train stays meshed (step 8d).
- **The panel anchors to the date shown,** with a button to anchor again, rather than a date field
  of its own; the bar's date controls pick the date (step 8d).

- Re-anchoring reaches Mechanism only as numbers in `ReconstructionOptions.time` (`Reanchor`):
  shifts in days, the Date pointer and ring by whole holes (`dateHoles`), the planets by their
  places (`Planet.Calibration`), handed over by the App's `Anchoring`
  (`ReadoutTests/anchoringCarriesEachOfModernSkysNumbersToItsField`); an anchor only from 3000 BC
  to AD 3000 (`Anchoring.years`, refused by the option and the command); `ModernSky` holds the
  modern formulas and only the App imports it (`ArchitectureTests`). A change to a train or a
  starting reading must keep `ReanchorTests` and the two-sided `ReanchorSkyTests` passing.
