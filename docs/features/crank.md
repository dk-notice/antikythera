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
  (mean 3.7%) the 2021 authors find between meshing gears [F2021-SI Table S8]. a1 is a block 7.0 mm
  thick [P1974 p.27; 7.3 ± 0.3 on the CT], its toothed band standing 2.1 mm beyond the block's inner
  face [P1974 p.27; 1.85 ± 0.25 on the CT], so the block's middle is 69.6 mm from b1's axis
  (`Crank.a1Center`). Through it runs a rectangular socket 6.0 × 9.0 mm, as measured on Fragment A's
  CT (Price has 5.6 × 7.4 [P1974 p.27]). Drawn by `CrownGearShape`, as q1 is.
- **Axle and knob:** the axle has a rectangular end filling a1's socket, then is round, 10.8 mm
  across (the socket's diagonal, chosen), from a1's outer face through its hole in the case's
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

- Tests: `CrankTests` (a1's 223/48 turns and 17532/223 days a turn, exactly; a1's tips mid-gap of
  b1's where they meet; a1 clear of everything on b1's front and below the Circular Plate),
  `CrankMeshTests` (a1's drawn mesh, placed as the window places it, its tips in b1's gaps),
  `CrankKnobTests` (a whole circle dragged sends exactly one turn),
  `ControlChannelTests/crankAndSideView` (`crank` over the socket, 223 turns being exactly 48
  years; odd fractions staying on the crank's grid; `view side`), `LaunchOptionsTests`
  (`--view side`), `ReferenceImageTests` (the stored frames, with the crank at their edge).

## Known limits

- The axle's bearing is a plain hole in the wood; no bushing is drawn.
- The knob's shape is a guess: only the keyway survives. At 18 mm across it now looks small on the
  10.8 mm axle; its design is open (`docs/ideas.md`, "The crank's handle as a choice").
- On Fragment A's CT a1's axis stands 12.0 ± 0.5 mm in front of b1's middle, its inner face
  62.9 mm from b, and a1 is tilted 8° out of square; the model has 13.4 and 66.1, where its
  teeth meet b1's (Decisions).
- a1's teeth are even triangles standing straight up from the face, as q1's are, not shaped to
  roll on b1's; a1's teeth a tooth or more from 3 o'clock drift from b1's gaps.
- Not verified: a1's place along b1's rim against Fragment A's CT, beyond "beside the pillars".

## Decisions

- a1 where its teeth meet b1's at b1's middle plane, 13.4 mm in front of it, not at the CT's
  12.0: a1 lies loose in the fragment, its axle and the case wall that held it lost, tilted 8°
  (up to 1.9 mm at its rim), and at 12.0 its tips would stand 0.45 mm behind b1's back face
  (recommended, owner OK'd, 2026-12-12, step 47).

- A knob on the axle, not a crank handle: Jones thinks a knob more likely, "though cranks are not
  known to have been in use in ancient Greco-Roman machines" [J2017 p.54] (owner, 2026-12-07).
  The parts and the command are still called "the crank", as the papers speak of cranking it.
- Turned from a knob on the control bar, not by grabbing the 3D handle, whose axle is horizontal
  and turns edge-on in the front and back views (owner, 2026-12-07); a Side view added to watch it
  (owner, 2026-12-07).
- a1's fittings at the sizes Fragment A's CT gives, not Price's: the socket 6.0 × 9.0 mm in place
  of his 5.6 × 7.4 (owner, 2026-12-12). The block's 7.0 mm and the band's 2.1 mm are Price's, and
  the CT agrees within its error. The axle's round part is the socket's diagonal, 10.8 mm: a round
  shaft filed down to the rectangle, the way Price reasoned from his smaller hole (recommended,
  owner OK'd, 2026-12-12; reasoning in `Crank.axleRadius`'s comment). The case's hole follows
  (step 46).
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
