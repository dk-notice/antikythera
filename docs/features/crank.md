# The crank (a1)

## What it does

The mechanism was driven by hand through an axle out of its right-hand side. On it sat a1, a
48-tooth crown gear meshing with the main drive wheel b1. The app draws a1, the axle and a knob
on the axle's end, all turning with the date. You turn it with a knob on the control bar or the
`crank` command: one turn moves the date 48/223 of b1's 365¼-day turn, 17532/223 days, about
78.6.

![The crank from the right side](crank.png)

*The Side view at the epoch, 205 BC May 12, 13:21 UT, with the case hidden (cropped): the knob
with its grip, the axle, and behind it a1's back face, its teeth meeting b1 (seen edge-on to the
right of it) at the disc's right edge. The front plate is on the left, the back plate on the
right. With the case shown, its right wall hides a1, and only the axle and knob show outside it.*

## How to use it

In the window, drag round the knob on the control bar: clockwise goes forward. The knob's grip
and dot turn with a1, whatever moves the date. Side (on the bar, `view side`, `--view side`)
looks at the right side, where the crank turns face on. From a script:

```
scripts/control.sh crank 1         # forward one turn: 78.6 days
scripts/control.sh crank -0.25     # back a quarter turn; 1/4 works too
scripts/control.sh view side
.build/release/Antikythera --readout --date -204-08-11T20:51   # "crank turns since epoch: …"
.build/release/Antikythera --render side.png --date -204-05-12T13:21 --view side --plates back,front,circular,display,main
```

`crank` answers as `date` does (`crank 1` at the epoch: `date -0204-07-30 04:12:07`). It takes a whole number, a decimal
or a fraction, not 0, at most 100,000 turns either way; it is refused only where the date would
fall before 4713 BC or after AD 999,999. The days it moves are rounded to
1/(86,400,000 × 223) of a day (`Crank.momentGrid`, under 5 microseconds), a grid whole and
quarter turns, decimals to five places and the knob's 720ths land on exactly, so an odd fraction
such as `crank 1/99999989` can't carry its denominator into the gear trains' fractions and
overflow.

## How it works

- **Turns** (`Crank`, Mechanism): a1's turns are b1's turns from Fragment A's position times
  223/48 [F2021-SI Table S8], as exact fractions, plus a starting turn of −1/192 that puts a tip
  of a1 in a gap of b1 where the teeth meet. Both gears move one tooth per tooth, so they stay
  meshed at every date. `Crank.moment(_:turnedBy:)` is the moment plus turns × 17532/223 days, that shift rounded to
  `Crank.momentGrid` (only the shift: rounding the sum overflowed on odd fractions).
  `turnsSinceEpoch` is what `--readout` prints: the turns needed to get here from the epoch.
- **Direction:** clockwise seen from the right goes forward [J2017 p.54]. That is what b1's
  clockwise turn (seen from the front) asks of a gear meshing it at 3 o'clock from in front.
- **Where a1 is:** at b1's 3 o'clock, in front of b1, its axis horizontal along the line from
  b1's center, its teeth facing b1's center. Fragment A has it beside b1's pillars, one
  corroded onto it [FJ2012 §2.7; F2021-SI Fig. S10–S11], the input came "through the right side
  as seen from the front" [J2017 p.54], and Freeth's reconstruction draws it so [FJ2012 Fig. 23].
  Its tooth tips stand 64.0 mm from b1's axis, 0.2 mm outside b1's root circle (chosen), and its
  middle 13.4 mm in front of b1's, so the teeth meet in b1's middle plane.
- **Size:** 48 teeth [F2021-SI Table S8], 13.8 mm to the tips, the top of the CT's 13.6 ± 0.2
  [F2006-SN Notes 3], on a toothed band 0.8 mm wide; the teeth are b1's depth (module 0.578).
  On the band's middle they are 1.75 mm apart against b1's 1.81, a 3% mismatch, within the 1.0–7.6%
  (mean 3.7%) the 2021 authors find between meshing gears [F2021-SI Table S8]. The disc is 1.5 mm thick
  (chosen). Drawn by `CrownGearShape`, as q1 is.
- **Axle and knob:** the axle (1.5 mm radius, chosen) runs from a1 through its hole in the case's
  right wall ([case.md](case.md)) to 12 mm past the front plates' edge, 7.75 mm outside the wall. The knob is a disc 18 mm across and
  4 mm thick with a grip 16 × 3.5 × 4 mm across its face, all chosen. a1 and the axle are bronze:
  a1 survives, and the axle is reconstructed, since "only the keyway for the input remains"
  [FJ2012 §1.4.1], a rectangular hole through a1 [P1974 p.27] (step 45; blue steel with the
  evidence tint); the knob is pale bronze, as hypothetical.
- **The bar's knob** (`CrankKnob`): each bit of a drag sends `crank` with a whole number of
  720ths of a turn, the shortest way round from the last point, and keeps what is left over for
  the next bit, so a whole circle sends exactly one turn. A drag through the knob's middle waits
  until it is out again.

## Files

- `Sources/Mechanism/Crank.swift`: a1, its turns, the date per turn, the parts' places and sizes
- `Sources/AntikytheraApp/CrankParts.swift`: a1, the axle and the knob placed for a moment
- `Sources/AntikytheraApp/CrankKnob.swift`: the bar's knob
- `Sources/Geometry/CrownGearShape.swift`: the crown gear's mesh

## How it was checked

- `CrankTests`: one year of b1 is exactly 223/48 turns of a1; one turn is exactly 17532/223 days
  and `crank 1` then `-1` comes back exactly; the angle stays in one turn from 100,000 days before
  the epoch to 840,000 after; where the teeth meet, a1's tip sits mid-gap of b1's at every date
  tested (exact fractions); a1's teeth lie between b1's root and tip circles and its disc outside
  b1's tips; every pillar's corner, and every gear, disk, arbor and bar on b1's front below a1's
  top, reaches less far from b1's axis than a1's tips; a1's top stays below the Circular Plate.
- `CrankMeshTests`: a1's drawn mesh, placed as the window places it, at 60 dates from 500 BC: every
  tip in mesh (within b1's thickness and a tooth of 3 o'clock) sits between 0.4 and 0.6 of the
  way across a gap of b1. With a1 at 13.6 mm and a 1.2 mm band, tips a tooth out sat at 0.38 and
  0.62, in b1's teeth, so a1 was taken at the top of the measured range (one-off, step 8c).
- `CrankKnobTests`: a whole circle dragged in 7, 360 or 5000 moves, either way and across the
  knob's 6 o'clock, sends exactly one turn; moves smaller than a 720th add up.
- `ControlChannelTests/crankAndSideView`: `crank 1`, `-1`, `0.25`, `1/4`, `-2/4` and `223` over
  the socket (223 turns are exactly 48 years, b1 back where it was); `view side`; bad `crank`
  commands refused; `crank 1/999999999989` twice, `1/99999989` and `1/7` from AD 2026, and odd
  fractions from AD 999,999 December, leave the date on the crank's grid, with the readout and
  scene computed. Without the rounding, and with the sum rounded instead of the shift, the test
  crashed (one-off, step 9b). `LaunchOptionsTests`: `--view side`; `--face side` refused.
- In the running window (one-off, step 8c): `view side`, `crank 0.25` and `capture` showed the
  knob's grip turned about a quarter turn clockwise seen from the right, and `readout` said
  `crank turns since epoch: 0.250000`; one read-only window screenshot showed the knob on the bar
  between Now and the run buttons.
- Used by hand in the window (owner, 2026-12-07): the knob, a drag across its middle, and the
  Side view all worked well.
- `ReferenceImageTests`: the four stored frames were drawn again with the crank at the right edge
  (front) or left edge (back), and re-approved (owner, 2026-12-07). Without the crank the new
  frames differed from the old in 30 pixels at the center, within the test's allowance (one-off,
  step 8c).

## Not checked

- a1's place along b1's rim against Fragment A's CT, beyond "beside the pillars".

## Known limits

- The axle's bearing is a plain hole in the wood; no bushing is drawn.
- The knob's shape is a guess: only the keyway survives.
- a1's teeth are even triangles standing straight up from the face, as q1's are, not shaped to
  roll on b1's; a1's teeth a tooth or more from 3 o'clock drift from b1's gaps.

## Decisions

- A knob on the axle, not a crank handle: Jones thinks a knob more likely, "though cranks are not
  known to have been in use in ancient Greco-Roman machines" [J2017 p.54] (owner, 2026-12-07).
  The parts and the command are still called "the crank", as the papers speak of cranking it.
- Turned from a knob on the control bar, not by grabbing the 3D handle, whose axle is horizontal
  and turns edge-on in the front and back views (owner, 2026-12-07); a Side view added to watch it
  (owner, 2026-12-07).
- a1 at 13.8 mm to its tips, the top of the CT's range, with a 0.8 mm band, so its teeth in mesh
  clear b1's (step 8c).
- a1's tips 0.2 mm outside b1's root circle, so the long pillars, whose outer faces are flush with
  that circle (step 3b), pass them with 0.04 mm to spare (step 8c).
- The crank's shift rounded to a millisecond split by 223, not kept exact: an odd typed fraction
  otherwise overflowed the 128-bit fractions; refusing only fractions big enough to overflow at
  once would leave smaller odd ones, repeated, free to multiply their denominators (step 9b).
- The crank's a1 turns only from b1's turns through 223/48 (`Crank`); a change to its size, its
  place or anything on b1's front near its rim must keep `CrankTests` (clear of everything on
  b1, below the Circular Plate) and `CrankMeshTests` (teeth in b1's gaps) passing.
