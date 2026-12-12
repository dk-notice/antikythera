# The 354-day lunar ring

## What it does

This is a switch beside the 2021 calendar ring: the ring as Budiselic et al. read it in 2020
[BTDR2020]. A hole count from Fragment C's CT scans gives about 354 holes, not 365. So the ring
would be a lunar calendar, not the Egyptian civil year.

- **The ring:** 354 day marks in twelve months, alternating 30 and 29 days, with the Egyptian
  month names (Thoth first). A peg under it sits in one of 354 holes in the sink's floor.
- **The lunar-day pointer** (hypothetical, gray): BTDR2020's pointer, geared from b1 on a
  small platform (teeth 20, 95, 14, 96, 52, 52). It turns once in twelve of the mechanism's
  months, so it passes one month of the ring each lunation. The Date pointer then reads only the
  zodiac.
- **Months:** each begins at the mechanism's mean new moon. Each takes the name of the Egyptian
  civil month it begins in. When two begin in the same civil month, the name repeats: the ring is
  turned forward a month, by itself or by hand.

![The 354-day ring at a new moon](lunar-ring.png)

*205 BC May 28, 12:00 UT, the day after a mean new moon. The gray lunar-day pointer has just
passed the line between ΦΑΜΕΝΩΘ and ΦΑΡΜΟΥΘΙ: it reads Pharmouthi 1. The Moon pointer stands about
18° past the Date pointer, with the phase sphere's dark half to the front; inside them, the planets'
stones on their rings ([planets.md](planets.md)).*

```
$ .build/release/Antikythera --readout --date -204-05-28T12:00 --calendar-ring 354
...
egyptian date: Pharmouthi 18 (civil calendar; not on the lunar ring)
calendar ring kind: 354 days, lunar (Budiselic et al. 2020, supported by Woan & Bayley 2024: a correction to the 2021 model)
lunar ring: Pharmouthi 1 (the lunar-day pointer 0.6770 through its day mark; hypothetical)
calendar ring: Thoth at hole 177 clockwise from 12; intercalation automatic
```

## How to use it

```
.build/release/Antikythera --readout --date -204-05-28 --calendar-ring 354
.build/release/Antikythera --render lunar.png --date -204-05-28 --view front --calendar-ring 354
.build/release/Antikythera --readout --date -199-08-12 --calendar-ring 354 --leap-step manual --last-leap-step -204-08-12
```

The third shows the ring two months behind after two intercalations were not made:
`lunar ring: Mesore 13 (…); ring 2 months behind, intercalations needed`.

In a running window:

```
scripts/control.sh calendar-ring 354    # the lunar ring; calendar-ring 365 goes back to the 2021 ring
scripts/control.sh leap-step manual     # the ring is turned by hand, counting as set right now
scripts/control.sh step-ring            # make the intercalations due: set the ring right now
```

Replies: `calendar-ring 354 days, lunar (Budiselic et al. 2020, supported by Woan & Bayley 2024:
a correction to the 2021 model)`, and `calendar-ring 365 days, Egyptian civil (2021 model)`. Under the manual setting, an
orange line in the window's corner says how many months the ring is off. View → Step Calendar Ring
does what `step-ring` does.

The by-hand setting (`--leap-step`, `leap-step`, `step-ring`) is one setting for whichever ring is
shown. Its "last set" moment is shared: `step-ring` on one ring also counts as setting the other.

The readout's lines with the 354 ring: `egyptian date` is the civil date, which no pointer then
shows. `lunar ring` is what the lunar-day pointer reads, with "(repeated)" in an intercalary
month once the ring has been turned for it (under the manual setting, a ring still behind shows
the next name instead, and the readout says an intercalation is needed). `calendar ring` gives the hole Thoth's start sits over, a whole number. With the 365 ring,
`calendar ring` keeps its 2021 form (`Thoth 1 at <x> day marks …`).

## How it works

**The pointer** (`LunarRing`). Relative to b1, the 95 rolls round the fixed 20, the 14 on its arbor
turns the 96, and two 52s carry that back to the pointer's shaft, reversing it. The pointer gains
20·14 / (95·96) of a turn on b1 each year: 235/228 turns per turn of b1, twelve months of 19/235
of a year [BTDR2020 part 2]. Its turns come from b1's through that fraction, exactly. It points
straight up at the reference new moon: half a month before FM1, when the Moon is at apogee and
its mean place is opposite the mean Sun. That setting is chosen; only the ring's place against
the pointer matters.

**When a month begins.** At every twelfth of the pointer's turn, which is the mechanism's mean
new moon. An Egyptian lunar month began on the morning the old Moon could no longer be seen,
which is the new-moon day about 70% of the time [G2024]. The Metonic dial's months begin at first
crescent instead, about 1½ days later.

**Which month.** A lunation takes the name of the Egyptian civil month it begins in. A start in
the five added days counts as Thoth (chosen: Papyrus Carlsberg 9's scheme leaves them out
[G2024]). No civil month is shorter than a lunation, so each name follows the last or repeats it.
A repeat is an intercalary month: as in Carlsberg 9's scheme, about 9 years in 25 have 13 months
(309 lunations in 25 civil years) [G2024].

**Where the ring sits.** The pointer passes 29½ marks a lunation, but the ring's months are 30 and
29. So at each intercalation the ring is turned forward (clockwise) 29 and 30 holes in turn. Then
every month on the ring begins within half a mark of the pointer at its new moon. Between
intercalations the ring stays in its hole. Under the manual setting it stays where it was last
set, and `intercalationsDue` counts the months it is behind. Re-anchored, the pointer reads
as the faithful one does `Reanchor.monthShift` later, but each month is named by the civil month
its real new moon falls in, so `lunar ring` and `egyptian date` agree.

**No 76-year step.** BTDR2020 also turn the ring back one hole every 76 years. They add it because
a train counted in 6,940-day Metonic cycles runs a quarter day slow every 19 years. Here b1 turns
once in 365¼ days, so the mechanism's month already is Callippus's: 27,759 days in 940 months. A
hole step would put the ring's months a day off the Moon every 76 years.

**Drawn** (`FrontDialLayout`, `FrontDial`). The ring's marks, names and holes come from
`FrontDialLayout` with the ring's kind. Both rings' engravings and sink floors are built once, and
the option picks which is drawn. The lunar-day pointer sits just above the golden sphere, so it
passes over the post that holds the Sun's pointer on its ring (step 8e). With the 354 ring, the
Moon's parts (the Moon phase cylinder with its pointer and phase sphere, q1 and b0) are lifted
until the cylinder's rim clears the pointer by a gap, so the
default stack is unchanged. Its hub rides on the tube passing up through it, the nodes' with the
Dragon Hand fitted, else the mean Sun's (step 16a); its train isn't drawn, so nothing drawn turns it.

## Files

- `Sources/Mechanism/LunarRing.swift`: the pointer's train, the month starts, naming,
  intercalations, the ring's setting and its reading.
- `Sources/Mechanism/ReconstructionOptions.swift` (`calendarRing`), `FrontDials.swift`
  (`lunarDayPointer`), `FrontDialLayout.swift` (marks, names and holes by ring kind, the pointer's
  size).
- `Sources/Geometry/FrontScalesShape.swift`; `Sources/AntikytheraApp/FrontDial.swift`.
- `Sources/AntikytheraApp/LaunchOptions.swift` (`--calendar-ring`), `ControlCommand.swift` and
  `Viewer.swift` (`calendar-ring`), `Readout.swift`, `AntikytheraApp.swift` (the orange line).

## How it was checked

- `LunarRingTests`:
  - the train gives 9400/9120 = 235/228 turns per turn of b1, twelve months, and the month is
    27,759/940 days;
  - the ring has twelve months of 29 and 30 days, 354 in all;
  - every 97th lunation from 500 BC to AD 2100 begins at a mean new moon, with the Moon pointer
    within 6.7° of the mean Sun (the pin-and-slot's 6.58° and a margin);
  - each name is the civil month the lunation begins in;
  - at every new moon from 500 BC to AD 2100 the pointer is within half a mark of its month's
    start on the ring;
  - the ring moves only at a repeated name, by 29 and 30 holes in turn;
  - every 25 civil years hold 8 or 9 repeats, and 250 years 89 to 91;
  - the manual ring stays where it was set and counts the intercalations due;
  - a manual ring still behind at an intercalary month shows no "(repeated)"; once set, it does;
  - the reading is a day of its month (1 to the month's length), sampled over 31 lunations.
- `ReanchorTests/lunarRingKeepsTheBackDialsMonthsAndTheCivilNames`: re-anchored on 2026-12-07,
  the pointer where the faithful one is the month shift later, and 38 months each named by the
  civil month its real new moon falls in.
- `FrontDialTests/lunarRingSitsInAHoleAndIsRead`: 354 holes a mark apart, the peg always in one,
  and the lunar-day pointer against the turned ring reading what `LunarRing` reads.
- `ControlChannelTests/leapStepStepRingAndMoonPhaseCommands` (`calendar-ring`, the readout,
  manual and `step-ring` with the lunar ring) and `LaunchOptionsTests` (`--calendar-ring`).
- `ReferenceImageTests` (its case `front-lunar-ring`): the front at the quarter-year date with the 354 ring,
  approved (owner, 2026-12-06), re-approved with the planets' rings and stones (owner, 2026-12-07).
- Rendered and looked at: the new moon of 28 May 205 BC, where the pointer has just passed the
  Phamenoth–Pharmouthi line, the Moon pointer is about 18° past the Date pointer and the sphere is dark. The
  live window over the control channel: `calendar-ring 354`, `date`, `leap-step manual`,
  "2 months behind" five years on, `step-ring`, and `capture` (one-off, step 6c).

## Not checked

- The 25-year count is checked against Carlsberg 9's total (9 long years in 25), not against its
  table of dates month by month.

## Known limits

- **The pointer's six gears** are not drawn, so nothing drawn turns the pointer; its hub rides on the tube passing up through it (step 16a). BTDR2020 mount their platform on b1's lug, Spoke D's
  block, which the 2021 model uses for the mean Sun's bar, and the 95 and 96 (each about 48 mm
  across) and a third fixed gear at the center would need about three more layers between b1 and
  the Strap, which the 2021 trains fill ([front-gearing.md](front-gearing.md)). BTDR2020 drew them
  on a bare b1, before the 2021 model was published (owner, 2026-12-07).
- **Which months are full (30 days)** isn't known: alternating from Thoth is chosen.
- **The day** is counted from midnight UT, as for the civil date
  ([sun-and-calendar.md](sun-and-calendar.md)), so a month whose new moon falls near midnight
  can take the neighboring civil month's name.
- **The mechanism's month** is Callippus's, about 23 seconds longer than the true mean month, so
  its new moons drift from the sky's by about a day in 300 years. The ring follows the mechanism,
  not the sky.
- `--layout` doesn't draw either ring's day marks, so it has no `--calendar-ring`; only
  `--layout --train` takes it, as it changes which parts there are.

## Decisions

- The 365 ring stays the default; 354 is a switch labelled a correction to the 2021 model
  (owner, 2026-12-06). The label names Budiselic et al. 2020 and Woan & Bayley 2024 and no longer
  says "published after 2021": BTDR2020 came out in December 2020, before the 2021 paper (owner,
  2026-12-06).
- A month begins at the mechanism's mean new moon, not with the Metonic dial's months at first
  crescent (owner, 2026-12-06).
- A month takes the civil month's name it begins in, and one beginning in the added days takes
  Thoth's (chosen). A repeat turns the ring forward 29 and 30 holes in turn (owner, 2026-12-06).
- No one-hole step every 76 years: b1's 365¼-day turn already gives Callippus's month (owner,
  2026-12-06).
- Re-anchored, each month is named by the civil month its real new moon falls in, not the
  faithful gearing's later one, so the ring agrees with the Egyptian date beside it (owner,
  2026-12-08): otherwise "Pachon 2" stood beside civil "Pharmouthi 28".
- One by-hand setting for both rings, `--leap-step`, with one "last set" moment (step 6c).
- The lunar-day pointer lifts the Moon's parts only with the 354 ring, so the 2021 pictures don't
  change (step 6c); it moved from just above the Date pointer to just above the golden sphere, to
  pass over the Sun's post (owner, 2026-12-07).
- The lunar ring's months come only from `LunarRing`: the pointer from b1 through its train,
  months at mean new moons, the ring at each month's start within half a mark of the pointer
  (`LunarRingTests`).
