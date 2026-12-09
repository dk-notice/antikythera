# Dates and time

## What it does

Turns a calendar date and time (UT) into the moment everything else is computed from, a Julian
day held as an exact fraction, and back. Dates before 15 October 1582 are on the Julian calendar,
later ones on the Gregorian, as astronomers count them. Years are astronomical: 1 BC is year 0,
205 BC is year −204.

```
$ .build/release/Antikythera --readout --date -204-05-12
date: -0204-05-12 00:00:00 UT (Julian calendar, 205 BC)
julian day: 1646678.50000
...
```

## How to use it

Wherever a date is asked for (`--date`, the control channel's `date`), write it as
`YYYY-MM-DD`, optionally followed by `T` or a space and `HH:MM` or `HH:MM:SS`, in UT. The window's
date field and the `date` command also take it as historians write it, `205 BC May 12 13:21`
([window-and-commands.md](window-and-commands.md)).

| Written | Means |
|---|---|
| `-204-05-12` | 205 BC May 12, 0h UT (Julian calendar) |
| `2026-12-06T18:30` | AD 2026 December 6, 18:30 UT (Gregorian) |
| `1582-10-04` then `1582-10-15` | consecutive days: the ten days between never happened |

A date that doesn't exist (`2026-02-30`, `1582-10-10`, `-203-02-29`) is refused. Without
`--date`, the app uses the current time.

## How it works

- **`Moment`** is a Julian day (UT) as a `Fraction`: a numerator and denominator in 128-bit
  integers, always in lowest terms. Nothing in Mechanism rounds a moment except a crank's shift,
  to under 5 microseconds ([crank.md](crank.md)), and re-anchoring's time shifts: the months', the
  Moon's and the nodes' to the nearest second, the anomaly's to whole teeth of k1 (`Reanchor`), so b1's angle is as exact 2,600 years from the
  epoch as one day after it.
- **`CalendarDate`** converts with Meeus's method [M1998 ch.7], worked in whole numbers: his
  constants 365.25 and 30.6001 become 1461/4 and 306001/10000, and his "integer part" is a floor
  division, which matters for negative quantities. Going back from a moment, it rounds to the
  nearest second.
- **`Epoch`** is 205 BC May 12, 13:21 UT, the first full moon of the Saros dial [F2014;
  F2014-SI Table S6]: Julian day 1646679.05625. What else it holds: [back-gearing.md](back-gearing.md).
- **Calendar months:** `CalendarDate.adding(months:)` moves by whole months keeping the day and
  time; a day the month lacks becomes its last, a day dropped in October 1582 becomes the 15th.
  It counts in 128 bits and returns nil before 4713 BC January 1 or after AD 999,999.
- Mechanism never reads the clock (`ArchitectureTests`). The App turns the system clock into a
  moment (`Moment(Date)` in `Readout.swift`) when no date is given.

## Files

- `Sources/Mechanism/Fraction.swift`, `Moment.swift`, `CalendarDate.swift`, `Epoch.swift`
- `Sources/AntikytheraApp/Readout.swift` (the clock's date as a moment)

## How it was checked

- `CalendarDateTests/datesGiveMeeussJulianDays` and `julianDaysGiveMeeussDates`: 17 worked
  examples from Meeus [M1998 ch.7, Table 7.a and examples], from 4713 BC to AD 2000, both ways.
- `CalendarDateTests/everyDayRoundTripsAndFollowsTheDayBefore`: every day from 600 BC to AD 2200
  converts back to itself and follows the day before, across month, year, century and calendar
  boundaries.
- `addingMonthsKeepsTheDayAndTime`: BC to AD, short months, Julian and Gregorian leap years, the
  1582 gap, before Julian day 0, past the latest year, a huge month count without a trap.
- `refusesYearsOutsideItsRange`: 4713 BC January 1 and AD 999,999 December 31 23:59:59 are
  accepted; the day before the first and the moment after the last (year 1,000,000) refused,
  typed or built.
- The limit's margin: with any setting off its default, `--readout` trapped at year
  800,000,000,000,000,000 and not at 10^17; with the limit raised to the first,
  `ControlChannelTests/computesAtBothEndsAndRefusesPastTheLatest` crashed (one-off, step 9b).
- `gregorianReformSkipsTenDays`, `leapDaysFollowEachCalendarsRule`,
  `readsAndWritesTheCommandLineForm`, `roundsToTheNearestSecondAcrossMidnight`.
- `EpochTests/epochIsTheFirstFullMoonAt1321UT` and
  `ReadoutTests/epochReadsAsTheFirstFullMoonWithTheDatePointerOnTheMeanSun`: the epoch is −204-05-12 13:21 UT, JD
  1646679.05625.
- `FractionTests`: lowest terms, floors of negative numbers, exact arithmetic.
- `ReadoutTests/systemDatesBecomeJulianDays`: 2000-01-01 12:00 UT from the clock is JD 2451545.
- The epoch date's 0h Julian day, 1646678.5, worked by hand from Meeus's year −122 January 1
  (123 BC, JD 1676497.5): 29,951 days back to −204 January 1 (82 years, 21 of them leap), then
  132 days on to May 12 (one-off, step 1).

## Not checked

- Dates before 4713 BC (Julian day 0) or after AD 999,999 are refused, so nothing outside is
  tested.

## Known limits

- UT only: no time zones, and no ΔT (the difference between UT and the uniform time the sky
  follows). The sky tests need none: JPL's positions are fetched in UT (`scripts/fetch-sky.py`),
  and NASA's eclipse canon carries its own ΔT (`EclipseRecordTests`).
- Whole seconds in dates; a moment itself can be finer.

## Decisions

- Calendar conversion was moved from step 2 into step 1, since `--date` needs it (owner,
  2026-12-06).
- Exact fractions, not floating point, for every moment: no dial can drift from rounding
  (`CLAUDE.md`, "Exact arithmetic").
- The epoch is FM1's real time, 13:21 UT, not 0h UT (owner, 2026-12-06).
