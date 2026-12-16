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

In the window, open Settings (⌃⌘I), open **Calibration and resets**, and pick
**Re-anchored (modern sky)** under **Time**. The dials are set to
the sky on the date shown. **Re-anchor to Date Shown** sets them again on whatever date the bar
now shows. **Faithful (2021 model)** goes back. From the command line and a script:

```
.build/release/Antikythera --readout --date 2026-12-07T12:00 --anchor 2026-12-07T12:00
.build/release/Antikythera --render now.png --anchor 2026-12-07 --date 2026-12-07
.build/release/Antikythera --anchor 2026-12-07 --settings   # the window, re-anchored, its Settings drawer open
scripts/control.sh anchor 2026-12-07T12:00     # "anchor re-anchored to … (Date pointer and calendar ring 17 holes on)"
scripts/control.sh anchor faithful
```

`--anchor` takes the plain date form, as `--date` does, or `faithful`. The window keeps the
anchor date for the next launch and works the re-anchoring out again from it
([saved settings](window-and-commands.md#saved-settings)). The `anchor` command also takes
`205 BC May 12 13:21`. `--readout` prints a `time:` line, faithful or re-anchored, with the anchor
date.

On the web, the viewer opens re-anchored to the moment it opens, so the dials match today's sky;
the line under the title says "Set to the sky of" that day. Settings → **Calibration and resets**
→ **Time** holds the same two choices and the same button as the Mac
([web-viewer.md](web-viewer.md)). The Mac, the command line and the tests stay faithful by
default (Pure 2021).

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
- **Faithful, by comparison:** on 1977 May 19 the faithful Sun is more than 15° off JPL's, the
  Moon more than 50°, and the planets' synodic angles Mars 3.7°, Jupiter 15.5°, Saturn 19.6°,
  Venus 24.7°, Mercury 69.4° (measured).

## Files

- In Mechanism: `Reanchor` (the sky's numbers in, the shifts and holes out), carried in
  `ReconstructionOptions.time`; each output applies its own correction (`BackDials`,
  `EclipseGlyphs`, `Moon`, `Sun`, `DragonHand`, `CalendarRing`, `LunarRing`, `FrontDials`,
  `LunarTable`, `Planet`); the readout's `time:` line in `Readout`.
- In ModernSky: `DeltaT`, `SunAndMoon`, `PlanetOrbits`, `SkyMotion`.
- In App: `Anchoring` (ModernSky's numbers handed to Mechanism), the Time section in
  `SettingsDrawer` (its words, Mechanism's `Setting`), `ControlCommand` (`anchor`), `LaunchOptions` (`--anchor`).
- In WebCore: a copy of `Anchoring`, and the `anchor` command in `ShownSettings`, held to the
  App's by `Web/core/readouts.txt`'s re-anchored cases ([web-core.md](web-core.md)).
- `Tests/MechanismTests/Data/jpl-sun-moon-modern.csv`: JPL's Sun and Moon for AD 1950–2004,
  fetched by `scripts/fetch-sky.py`.
- Tests: `ModernSkyTests` (ΔT against NASA's table, Meeus's worked examples, Standish against
  JPL in both windows), `ReanchorTests` (nothing moves when anchored at the epoch; on a 2026
  anchor each correction as above; fixed numbers for other suites), `ReanchorSkyTests` (anchored
  on 1977 May 19 against JPL, two-sided), re-anchored runs in `EclipseGlyphsTests`,
  `FrontGearingTests` and `PlanetRingSkyTests`, `AppReadoutTests` (each of ModernSky's numbers
  reaching its field, the re-anchored glyph dates on real full and new moons),
  `ControlChannelTests`, `LaunchOptionsTests`, `SettingsDrawerTests` (the commands, options and
  Time section).

## Known limits

- **Rounding.** The mean Sun is set to the nearest whole hole, up to 0.49° off the sky's mean.
  The Moon's anomaly is set to the nearest tooth of k1, up to 3.6° off, which moves the Moon by up
  to 0.4°.
- **ModernSky's own error.** Its heliocentric planet longitudes are within 0.34° of JPL's in both
  windows (Saturn worst); its synodic angles and geocentric longitudes within 0.4° at the epoch.
  So anchored at the epoch itself, the planets' markers move by under 0.4°, set to ModernSky's
  places rather than JPL's; nothing else moves.
- **Anchor dates.** Only 3000 BC to AD 3000 (Mechanism's `Reanchor.years`, shared by both apps), where Standish's elements hold;
  anything else is refused by `--anchor` and the `anchor` command. While the date shown is
  outside, the Settings drawer, on both, grays out the Time choice (when faithful)
  or Re-anchor to Date Shown (when re-anchored), with a note.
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
- Not verified against JPL: anchor dates outside its two windows (205–150 BC, AD 1950–2004),
  which rest on ModernSky's published accuracy.
- No test covers the Settings drawer graying out the Time choices outside 3000 BC to AD 3000
  (SwiftUI); the command it would send is refused (`ControlChannelTests`).

## Decisions

- Re-anchored, the eccentre stays on b1 as the hardware has it, so the true Sun's apogee moves
  with the Date pointer's holes; it is not re-set to 65.5° (owner, 2026-12-08).
- **Anchors only from 3000 BC to AD 3000** (step 14): Standish's fitted span. Outside it the
  formulas drift and, far out, Mars's eccentricity passes 1 and its place came back as NaN, drawn
  as 0° under "Set to the sky on …". Refused, not clamped.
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
- **The Settings drawer anchors to the date shown,** with a button to anchor again, rather than a date field
  of its own; the bar's date controls pick the date (step 8d).
- Re-anchoring reaches Mechanism only as numbers in `ReconstructionOptions.time` (`Reanchor`):
  shifts in days, the Date pointer and ring by whole holes (`dateHoles`), the planets by their
  places (`Planet.Calibration`), handed over by the App's `Anchoring`
  (`AppReadoutTests/anchoringCarriesEachOfModernSkysNumbersToItsField`); an anchor only from 3000 BC
  to AD 3000 (`Reanchor.years`, refused by the option and the command); `ModernSky` holds the
  modern formulas and only the App and WebCore import it (`ArchitectureTests`). A change to a train or a
  starting reading must keep `ReanchorTests` and the two-sided `ReanchorSkyTests` passing.
