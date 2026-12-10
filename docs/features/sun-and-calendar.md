# The Sun and the calendar ring

## What it does

Works out, for any moment, where the front dial's Sun pointers stand and what date the Date
pointer reads on the movable calendar ring:

- **The mean Sun:** b1's turn, which the Date pointer shows on the zodiac.
- **The true Sun:** the Sun with its uneven speed through the year, from the 2021 model's
  three-gear mechanism on the Circular Plate. Hypothetical: none of this gearing survives.
- **The Egyptian date:** the 365-day Egyptian civil calendar engraved on the movable calendar
  ring, which steps back a day every fourth year, automatically or by hand.

The ring, its holes and the Sun's pointer and sphere are drawn on the front dial
([front-dial.md](front-dial.md)).

```
$ .build/release/Antikythera --readout --date -204-05-12T13:21
...
mean sun longitude: 46.5300°
true sun longitude: 47.2765° (mean 46.5300°, eccentre +0.7465°; hypothetical)
egyptian date: Pharmouthi 2 (the Date pointer 0.8780 through its day mark)
calendar ring kind: 365 days, Egyptian civil (2021 model)
calendar ring: Thoth 1 at 200.2981 day marks clockwise from 12; leap step automatic
```

*The epoch: the true Sun 0.75° ahead of the mean, 19° before reaching its apogee; the Egyptian
date the second of Pharmouthi, 211 days after Thoth 1 (14 October 206 BC).*

## How to use it

`--readout --date <date>`, or `scripts/control.sh readout` for a running window. The leap step:

```
.build/release/Antikythera --readout --date -194-09-01 --leap-step manual --last-leap-step -204-05-12
```

prints `egyptian date: Epeiph 23 (…); ring 2 days behind, step needed`: two steps have fallen due
since the ring was last set. `--leap-step manual` alone counts as set right at `--date`. Both work
with the window, `--render`, `--video` (counting from `--from`) and `--readout`; `--glyphs` and `--layout` refuse them.

In a running window:

```
scripts/control.sh leap-step manual    # manual, counting as set right at the date shown
scripts/control.sh date -194-09-01     # two steps due: the readout says "ring 2 days behind"
scripts/control.sh step-ring           # set the ring right for the date shown
scripts/control.sh leap-step auto
```

The replies: `leap-step manual, last set -0204-05-12 13:21:00 UT`, `calendar ring set right at
-0194-09-01 00:00:00 UT`, `leap-step automatic`, and in automatic `leap step is automatic: the
ring steps by itself`. View → Step Calendar Ring does what `step-ring` does, and an orange line
under the date says how many days the ring is off.

## How it works

**The true Sun** (`Sun`). A fixed 56-tooth gear at the center drives an idler 52 on the Circular
Plate, which drives a second 56 on the plate [F2021-SI §4.3.1, Fig. S23]. The plate turns once a
year with b1. On the plate, the fixed gear turns −1, the idler +56/52, the second 56 −1; outside,
the second 56 turns 1 − 1 = 0. So it keeps one orientation, and a pin on it always points the same
way (`Sun.pinGearTurnsPerYear` is exactly 0). A follower pivoted on the central axis tracks the
pin and carries the true Sun's pointer. This is Hipparchos' eccentre [FJ2012 §3.3.3]: the pin is
the Sun, its gear's center the eccentre's center, the pivot the Earth. With the mean Sun M past
the apogee, the true Sun stands at apogee + atan2(sin M, cos M + e), the same geometry as the
lunar pin-and-slot (`PinAndSlot.correction(anomaly:eccentricity:)`).

F2021 doesn't publish the pin's offset. It is Hipparchos' solar theory as Ptolemy gives it
[Almagest III.4]: eccentricity e = 1/24, apogee at 65.5° (Gemini 5½°). F2014 used the same apogee
to fix the epoch [F2014-SI Note S5], and FJ2012's model has the same eccentricity, a pin 2.1 mm off
a gear 51.2 mm from the axis [FJ2012 Fig. 42]. The largest correction is arcsin(1/24) = 2.39°.

**The Egyptian calendar** (`EgyptianCalendar`): twelve months of 30 days, Thoth to Mesore, then
five added (epagomenal) days, 365 days every year [IAM2016 §3]. Dates count from Nabonassar's
era, Thoth 1 = 26 February 747 BC [Almagest III.7], with each day running from midnight UT
(chosen). Pachon, Payni and Epeiph survive on the ring, running clockwise [IAM2016 §3].

**The calendar ring** (`CalendarRing`). The ring carries the 365 days clockwise. A peg on its back
sits in one of 365 holes in the plate below [IAM2016 §3]. The Date pointer turns once in 365¼
days, so against a 365-day ring it falls behind the Egyptian date by a quarter day a year. Every
fourth year the ring is moved back one hole, adding the day [F2021-SI §6.4.2]. That is one hole
every 1461 days exactly, so 19 in a 76-year Callippic cycle.

- **When it steps:** at the start of year 4 of the Callippic cycle and every four years from it
  (`CalendarRing.firstStep`), counting from the start of Metonic year 1 (25 August 205 BC). Which
  year was the first leap year isn't known; year 4 is F2021's example [F2021-SI §6.4.4].
- **Where it is set:** so the pointer reads half a day ahead of the Egyptian date just after each
  step and half a day behind just before the next. It is never more than half a day off.
- **Manual** (`ReconstructionOptions.LeapStep.manual(lastStep:)`): the ring stays where it was at
  the last setting. `stepsDue` counts the steps fallen due since, or before it when the date goes
  back. `step-ring` makes the moment shown the last setting.

The readout's `egyptian date` is what the pointer reads on the ring, and its fraction is how far
the pointer is through that day's mark, not the time of day. `calendar ring` gives where Thoth 1
begins on the plate, in day marks clockwise from 12 o'clock (365 to the turn).

## Files

- `Sources/Mechanism/Sun.swift`, `PinAndSlot.swift` (the shared eccentre geometry)
- `Sources/Mechanism/EgyptianCalendar.swift`, `CalendarRing.swift`, `Epoch.swift`
  (`metonicStart`), `ReconstructionOptions.swift` (`LeapStep`)
- `Sources/AntikytheraApp/LaunchOptions.swift` (`--leap-step`, `--last-leap-step`),
  `ControlCommand.swift` and `Viewer.swift` (`leap-step`, `step-ring`), `AntikytheraApp.swift`
  (the menu item, the orange line), `SettingsPanel.swift` (the Leap step group), `Readout.swift` (the `true sun longitude`, `egyptian date` and
  `calendar ring` lines)
- `scripts/fetch-sky.py`, `Tests/MechanismTests/Data/jpl-sun-moon.csv`

## How it was checked

- `SunTests`: the pin gear turns exactly 0 times a year; the follower adds nothing at apogee and
  perigee, is behind the mean past apogee and ahead past perigee, and swings arcsin(1/24) both ways, within
  0.01° of Hipparchos' largest equation, 2;23°; at FM1 the true Sun is 0.75° ahead of the mean;
  over four years it never strays farther from the Date pointer than that swing.
- `SkyTests`, against JPL Horizons' DE441 Sun every 2 days for 205–150 BC [JPL]. The residual
  (mechanism minus sky) is fitted to the errors the model is known to make. Each must come out
  at its computed size, two-sided (each test's comment says why its tolerance has its width):
  - `sunStartsAQuarterDegreeBehind`: −0.22° at the epoch (46.53° against the sky's 46.75°
    [F2014-SI Note S5]), within 0.03°. Fitted: −0.23°.
  - `sunDriftsBehindByTheYearsDifference`: the 365¼-day year against the Sun's mean motion
    [M1998 ch.25], −0.0076° a year, within 0.0005°. Fitted: −0.0074°.
  - `sunsYearlySwingIsHipparchos`: a yearly term of −(2.39° − 2.02°) ≈ −0.37° (behind past
    apogee): Hipparchos' swing less the real one at 177 BC [M1998 ch.25], within 0.03°. Fitted:
    −0.375°.
  - `sunsApogeeIsHipparchos`: the yearly term's phase, with the real apogee at 177 BC (about 65.7°
    [M1998 ch.25]) and the model's lag behind the real mean Sun taken out, gives the model's
    apogee measured against the sky: 65.5° within 0.1°. Measured: within 0.02°. Moving the apogee
    to 66° failed it, measuring 65.99° (one-off, 2026-12-07).
  - `sunIsNeverFartherThanItsKnownErrors`: never farther than the three together plus 0.1°
    (1.11°), and more than 0.5° somewhere. Largest seen: 1.02°.
- `CalendarRingTests`:
  - Thoth 1 falls on 26 February 747 BC and on 12 November 324 BC (Philip's era [Almagest III.7]),
    and the day before the second is the fifth added day.
  - With the automatic step, from 500 BC to AD 2100 at three times of day (12h, 20h and 4h UT),
    the pointer is never more than half a day from the Egyptian date.
  - A step turns the ring back exactly one hole and adds a day to the reading.
  - 19 steps fall in a Callippic cycle.
  - Manual reads as automatic until a step falls due, then a day behind for each; before the setting a step is counted as
    due the other way.
- `ReadoutTests`, `LaunchOptionsTests/leapStepAndMoonPhaseTakeTheirSettings` and
  `ControlChannelTests/leapStepStepRingAndMoonPhaseCommands`: the readout lines at the epoch, the
  options parsed and their misuses refused, and the commands over a socket.
- Planting a modern Sun eccentricity in place of 1/24 failed `sunsYearlySwingIsHipparchos` and
  `sunIsNeverFartherThanItsKnownErrors` (one-off, step 6a).
- The readout on five dates from 205 to 151 BC against the JPL rows: the true Sun 0.1° to 0.6° from
  the sky. The live window driven through `leap-step manual`, `date`, `step-ring` and `readout`
  over the control channel: the ring moved back exactly two holes, each reply as expected
  (one-off, step 6a).

## Not checked

- The window's orange "Calendar ring off" line and the View → Step Calendar Ring menu item
  (enabled only in manual): `capture` leaves out the window's text and menus, so these need
  checking by hand.

## Known limits

- The 354-day lunar ring, a switch beside this one: [lunar-ring.md](lunar-ring.md).
- The Egyptian day is taken from midnight UT. It began at dawn, and Alexandria is about 2 hours
  ahead of UT, so near the turn of a day the readout can name the day before or after.

## Decisions

- The true Sun's eccentricity and apogee are Hipparchos', 1/24 and 65.5° [Almagest III.4], since
  F2021 doesn't publish the pin's offset; labelled hypothetical (owner, 2026-12-06, with the
  step-6a proposal).
- The ring steps once every 1461 days, at the start of Callippic year 4 and every four years after:
  F2021's example of the first leap year (step 6a).
- The ring is set so the pointer is never more than half a day off the Egyptian date. Any other
  setting reads a whole day out for part of every four years (step 6a).
- Manual works like the pointer reset: the moment the ring was last set right is a field of the
  options value (`LeapStep.manual(lastStep:)`), and switching to manual counts as setting it at
  the moment shown (step 6a).

- The true Sun comes only from `Sun` (the mean Sun through Hipparchos' eccentre), the Egyptian
  date only from `CalendarRing` (one hole every 1461 days, never more than half a day off with
  the automatic step). A change to either, or to the Moon, must keep `SkyTests` passing: they
  fail if the model gets more accurate as well as less.
