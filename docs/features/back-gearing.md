# Back gearing, the back dials and the epoch

## What it does

Works out, for any moment, how far every arbor behind b1 has turned since the epoch, exactly,
and what each back dial reads, by name as its inscriptions give it and by position: the Metonic
calendar (year, month and cell), the Saros cell, the Callippic period, the Games dial's year and
festivals, and the Exeligmos dial's hours; also the mean Sun's longitude and the phase of the
Moon's anomaly. The starting readings come from the epoch check below. The gears are drawn in
[back-gearing-3d.md](back-gearing-3d.md); the dials in [back-dials-3d.md](back-dials-3d.md).

```
$ .build/release/Antikythera --readout --date -204-08-25T12:00
...
mean sun longitude: 149.9653°
...
lunar anomaly: 0.808672 of a turn since apogee
...
metonic: year 1, month I Phoinikaios; cell 1 of 235, 0.0010 through
metonic day: 2 of Phoinikaios (a 29-day month, day 1 skipped)
saros: cell 5 of 223, 0.0010 through
callippic: period 1 of 4 (19 years each); 0.000001 of a turn from straight down (hypothetical)
games: year 4, Nemea and Halieia; 0.000021 of a turn from straight down
exeligmos: sector 1 of 3, add 0 hours; 0.005980 of a turn from zero
```

*Three quarters of an hour after Metonic year 1 began: the Metonic, Games and Callippic pointers
have just left their starts, and the Saros pointer has just entered cell 5. The Games dial still
reads year 4: its year 1 begins a month later, at its tilted divider ([layout.md](layout.md)).* The Moon's lines
are on [moon.md](moon.md).

## How to use it

`--readout --date <date>`, or `scripts/control.sh readout` for a running window. Cells, years,
periods and sectors are numbered from 1, as on the dials; "0.4473 through" is how far the pointer
has crossed that cell. Decimals are cut, not rounded, so a pointer just before a cell's end reads
0.9999, never 1.0000; only a spiral pointer stopped at its slot's end by the manual reset reads
"1.0000 through" ([pointer-reset.md](pointer-reset.md)). The repeated month of an intercalary year reads "IV Machaneus (repeated)".

`metonic day:` is the calendar day the Metonic pointer shows. Every month counts its days 1 to
30, but 110 of the 235 skip one day number, so they have 29 days; which one is inscribed inside
the innermost turn ([back-dials-3d.md](back-dials-3d.md)). The day is read from how far the
pointer is through its cell, the month's days taking equal shares of it: the dial marks only
months, so this reading is the project's (`MetonicCalendar.day(inCell:through:)`). A pointer
stopped by the manual reset reads "none until the pointer is reset".

## How it works

- **Trains** (`BackGearing`): each arbor's rate is its driver's rate times −(driver teeth / driven
  teeth) for each mesh, as an exact `Fraction`, in turns per turn of b1 (that is, per year of
  365¼ days), clockwise from the front positive:

  | Arbor | Gears | Rate | Drives |
  |---|---|---|---|
  | b | b1, b2 | 1 | everything |
  | c, d | c1 c2, d1 d2 | −32/19, 64/19 | the Moon's input |
  | e2 | e2, e5 | −254/19 | the pin-and-slot (254 sidereal months in 19 years) |
  | l, m | l1 l2, m1 m2 m3* | −32/19, 53/57 | the Metonic and Saros trains |
  | n | n1* n2* n3* | −5/19 | Metonic pointer |
  | o | o1 | 1/4 | Olympiad pointer |
  | p, callippic | p1* p2*, a 60-tooth gear* | 5/76, −1/76 | Callippic pointer |
  | e3 | e3, e4 | −1431/12711 | the table carrying the pin-and-slot |
  | f, g | f1 f2, g1 g2 | 1692/4237, −940/4237 | Saros pointer |
  | h, i | h1 h2, i1 | 940/12711, −235/12711 | Exeligmos pointer |

  \* lost gears: m3, n1 and n3 are reconstructed (the surviving trains force them), the others hypothetical [F2008-SI Fig. 14]. The gears without a star survive [F2021-SI Table S8].
  Lost gears are drawn pale, or with the evidence tint on, the three reconstructed ones blue. The Callippic output gear is called "Callippic 60", never "q1" ([research.md](../research.md#pitfalls-for-the-code)).
- **Dials** (`BackDials`): a pointer's reading is its starting reading plus its arbor's turns since
  the epoch, in the dial's own units (cells for the spirals, turns for the small dials), taken
  modulo the dial's length. The back is seen from behind, so an arbor turning anticlockwise from
  the front (negative) moves its pointer forward; the Olympiad dial runs the other way on purpose.
- **Both spirals count the same month**: 235 months in 19 years. So the Metonic and Saros cells
  stay in step for ever, and Metonic cell 1 starts exactly where a Saros cell does.
- **Lunar anomaly**: the pin on k1 is turned by e5 relative to the table e3 that carries it, so its
  phase runs at e3 − e2 = 56165/4237 turns a year, 239 per Saros. What the pin-and-slot does with
  it is on [moon.md](moon.md).
- **The Metonic calendar** (`MetonicCalendar`): the 235 cells are 19 Corinthian years of the
  months I Phoinikaios to XII Apellaios [J2020 Table 2], with month IV repeated in the intercalary
  years 1, 3, 6, 9, 11, 14 and 17 [J2020 §5]: twelve years of 12 months and seven of 13. Cell 1 is
  year 1, month I.
- **Games dial**: four quarters, years 1 to 4, each with two festivals: Isthmia and Olympia;
  Nemea and Naa; Isthmia and Pythia; Nemea and Halieia [J2020 Table 4]. The pointer is straight down when
  Metonic year 1 starts; year 1 begins a month later, where the tilted divider is ([layout.md](layout.md)).
- **Callippic dial**: its quarters count the four 19-year periods of the 76-year cycle [J2020 §2];
  period 1 starts with Metonic year 1, as J2020 suggests. Hypothetical.
- **Exeligmos dial**: three sectors, blank, 8 and 16, the hours to add to the Saros glyphs' times
  [F2008]; sector 1 (0 hours) for the Saros cycle that starts with FM1's month [CE2014].
- **Starting readings** (`Epoch`): set at FM1 by the epoch check. Every arbor's turns are counted
  from 0 at the epoch (b1 itself stands at 16.53° then, [main-drive-wheel.md](main-drive-wheel.md)); each gear is fixed on its arbor at its own angle so the teeth mesh
  ([back-gearing-3d.md](back-gearing-3d.md)).

## The epoch check

Each published starting condition, turned into the reading it requires. The gearing ties only the
dials' rates: when the machine was put together each mesh could be engaged at any tooth, so each
pointer's start can be set on its own to within a tooth's step (step 4a picks the teeth). What can
conflict is time: conditions on dials that count the same months or years must name moments that
agree. All of them do. The two that can be compared with the sky are both within the sources'
own ranges.

| Condition | Source | Reading it requires | Result |
|---|---|---|---|
| FM1, the first full moon of the Saros dial, 205 BC May 12, 13:21 UT | [F2014-SI Table S6] | the epoch moment | Met exactly |
| At FM1 the Saros pointer is 17/38 through cell 1 (full moon 17 of a month's 38 units after first crescent) | [F2014] | Saros 17/38 at FM1 | Met exactly. Cell 1 then starts April 29, 08:17 UT, 1.34 days after the true conjunction of April 28, 00:01 UT [F2014-SI Table S6]: where first crescent should be |
| Exeligmos dial reads zero for the Saros cycle starting at FM1 | [CE2014, abstract] | Exeligmos 0 when Saros cell 1 starts | Met exactly |
| Mean Sun at FM1: 46.53° in the model | [F2014; F2014-SI Table S5] | mean Sun 46.53° | Met exactly; the sky's mean Sun was 46.75°, so the model is 0.22° behind it |
| Moon at apogee at FM1 | [F2014; CE2014] | lunar anomaly 0 at FM1 | Met exactly; checked against the sky in step 6 |
| Metonic year 1 begins with the month of the conjunction of 205 BC August 23, "or one or two days later" | [I2017 via J2020 §5] | Metonic cell 1 starts where Saros cell 5 does | Met: cell 1 starts August 25, 11:15 UT, about 1.6 days after that conjunction (about 21:00 UT on the 23rd, estimated from the May 27 new moon [F2014-SI Table S6] plus three mean months). Not exact: the dials run on mean months |
| Metonic and Olympiad pointers straight down at the start of Metonic year 1 (a hypothesis) | [F2008-SI p.21; J2020 §5] | both 0 then | Met exactly |
| Callippic pointer down at the same moment (a suggestion) | [J2020 §5] | Callippic 0 then | Met exactly; the dial is hypothetical |
| Games-dial year 1 is the Corinthian year 205/204 BC, since the Olympic games of 204 BC fell at its end | [J2020 §5] | Olympiad pointer straight down when Metonic year 1 starts | Met: the pointer is down then; its year 1 begins about 30 days later, at the tilted divider (step 3a, [layout.md](layout.md)) |

Two conditions on where the pointers stand on the plate were checked with the layout in step 3a
([layout.md](layout.md)): the Saros and Exeligmos pointers nearly parallel at the start of Metonic
year 1, the Exeligmos dial's zero at 1 o'clock [J2020 §5] (25.8° and 32.2°, 6.4° apart); and the
fragments' setting about 143 months later, 22 February 193 BC [C2017] (Metonic cell 143, the
Exeligmos pointer a little clockwise of its blank sector's middle).

## Files

- `Sources/Mechanism/BackGearing.swift` (`Arbor`, `BackGearing`), `BackDials.swift` (positions and
  readings by name), `MetonicCalendar.swift`, `Epoch.swift`, `Fraction.swift` (`modulo`)
- `Sources/AntikytheraApp/Readout.swift`

## How it was checked

- `BackGearingTests`: each pointer's rate against its period relation: Metonic −5/19, Olympiad
  1/4, Callippic −1/76, Saros 4 turns in 223 months (−940/4237), Exeligmos a twelfth of Saros, the
  Moon's input −254/19, and 239 anomalistic months per Saros [F2006]; which arbors are
  hypothetical; no "q1".
- `EpochTests`: each row of the epoch check that has a moment: FM1 at 13:21 UT; Saros, mean Sun
  and anomaly exactly at FM1, Exeligmos in its first sector; Saros and Exeligmos both at zero when
  cell 1 starts, 0.5 to 2.5 days after the April conjunction;
  Metonic year 1 starting with Olympiad, Callippic at zero and Saros in cell 5, 0 to 3 days after
  August 23.
- `BackDialsTests`: Saros closes after 223 months and not 222; Metonic after 235 months and 19
  years; Callippic after 27,759 days; Olympiad after 1,461 days; Exeligmos after 669 months, a
  third of a turn per Saros; the two spirals' months in step up to 2,600 years on; the mean Sun once
  a year.
- `MetonicCalendarTests`: 235 months with IV repeated in years 1, 3, 6, 9, 11, 14 and 17 only;
  every run of months surviving on the dial falls in its cells [J2020 Table 3]; the calendar
  closes after 235 months; the Games dial's years and festivals through four years; the Callippic
  periods at 19, 57 and 76 years; the Exeligmos hours 0, 8, 16, 0 over four Saros; the Games year changing at its tilted dividers,
  30 and 31 days after the quarter (`gamesYearChangesAtTheTiltedDividers`); 110 months of 29
  days and 6940 days a cycle, the same skipped day on every turn
  (`skippedDaysMakeTheCycle6940Days`); the eight numerals surviving inside the innermost turn
  [IAM2016 §4.4 ii] (`everySurvivingSkippedDayIsOnItsRadius`); skips 64 or 65 days apart across
  two cycles (`skippedDaysAreSixtyFourOrSixtyFiveDaysApart`); the day read in a cell, never the
  skipped one, day 2 as year 1 begins (`dayWithinTheMonthSkipsItsDay`).
- `ReadoutTests`: the mean Sun and Saros lines at the epoch; every back dial read by name at the
  start of Metonic year 1, the Metonic day there and in Kraneios, and none while stopped;
  decimals cut rather than rounded (`cellsReadUpToButNotPastTheirEnd`).
- Skipped day planted as 3 in e33 instead of 2: `everySurvivingSkippedDayIsOnItsRadius` and
  `skippedDaysAreSixtyFourOrSixtyFiveDaysApart` failed (one-off, step 25a).
- Intercalary years planted as 1, 4, 6, … failed both month tests; planted as 1, 3, 5, 8, 11, 13,
  16 (year 8 repeating IV, where the dial shows I to X in order) failed
  `everySurvivingMonthIsInItsCell` (one-off, step 2b).
- A Saros gear e3 of 222 teeth planted in place of 223 failed 15 tests; Metonic year 1 started one
  month early failed `metonicYearOneBeginsAtTheAugustConjunction` (one-off, step 2a).
- The mean Sun for 2026 December 6 reads 237.7° against the real Sun's 254°, about 16° behind:
  close to the 17 days a 365¼-day year loses over 2,230 years, the rest being the real Sun's own
  unevenness (one-off, step 2a).

## Not checked

- The hypothetical gears' tooth counts beyond their ratios: only the ratios are checked.

## Known limits

- The Games dial's year changes at its dividers, 7.5° past each quarter turn [J2020 §2]; the
  Callippic quarters at exact quarter turns, since where its dividers stood is unknown.
- The skipped days are IAM2016's reconstruction (its Table 4.2): it fits the 8 numerals that
  survive and spreads the skips most evenly; the other 14 aren't read.
- The day within the month assumes the month's days share its cell evenly; the gearing turns
  the pointer evenly through mean months of about 29.53 days, so it is a reading, not something
  the dial shows.
- The Callippic period's extra skipped day every 76 years [IAM2016 §4.5] isn't modelled: the
  inscriptions don't say which day.
- The surviving months fit other intercalation patterns too: every intercalary year but 11 could
  move by a year (5 for 6, 10 for 9, 13 for 14, 2 for 1 or 3, 16 or 18 for 17); 1, 3, 6, 9, 11,
  14, 17 is J2020's evenly spread cycle, which `nineteenYearsHold235MonthsWithIVRepeated` pins.
- Every back gear is drawn in 3D, the Moon's uneven train too ([back-gearing-3d.md](back-gearing-3d.md)); the dials are drawn too ([back-dials-3d.md](back-dials-3d.md)).

## Decisions

- Starting conditions are dial readings, not arbor angles; which way each dial's start faces is
  layout (step 3a, [layout.md](layout.md)), and each gear's angle on its arbor is chosen in step 4a so the teeth mesh
  (owner, 2026-12-06).
- The epoch is FM1's real time, 13:21 UT, not 0h UT [F2014-SI Table S6] (owner, 2026-12-06).
- Metonic year 1 starts exactly at the start of Saros cell 5: both spirals count the same mean
  months from first crescent, so their cells are made to coincide (step 2a).
- Mean Sun at FM1 is the model's 46.53°, not the sky's 46.75°: the mechanism as designed (step 2a).
- The Callippic dial starts down with the Metonic and Olympiad ones, as Jones suggests; it is
  hypothetical either way (step 2a). Its quarters are the four 19-year periods, period 1 first
  (step 2b).
- Skipped days by IAM2016's Table 4.2, and the day within the month read from the pointer's
  place in its cell as its own readout line, leaving the `metonic:` line as it was (step 25a).
- Intercalary years 1, 3, 6, 9, 11, 14, 17, each repeating month IV: J2020's evenly spread cycle;
  it fits the one attested intercalation (IV in year 11) and every surviving month (step 2b).
- The Games dial's year changes at its tilted dividers, a 48th of a turn past each quarter
  [J2020 §2], so it reads year 4 for the first month of Metonic year 1 (step 3a).
- Every arbor's rate comes from its tooth counts in `BackGearing`, and every dial reading from
  its arbor's turns plus its `Epoch` starting reading (`BackGearingTests`, `EpochTests`): a dial
  never gets a rate of its own. The Moon too: mean motion from e2, anomaly from e3 − e2
  (`MoonTests`, `BackGearingTests`).
