# The crank (a1)

## What it does

The mechanism was driven by hand through an axle out of its right-hand side. On it sat a1, a
48-tooth crown gear meshing with the main drive wheel b1. The app draws a1, the axle and a turned
and fluted knob pinned on the axle's end, all turning with the date. The knob is wood by default, bronze as a
setting. You turn it with a knob on the control bar or the
`crank` command: one turn moves the date 48/223 of b1's 365¼-day turn, 17532/223 days, about
78.6.

![The crank from the right side](crank.png)

*The crank seen from the right, in front, at the epoch, 205 BC May 12, 13:21 UT, with the case
hidden (cropped): the fluted wooden knob on its neck, the pin's end just showing, the axle, and behind it
a1, its teeth meeting b1's. Made in the window with `--defaults --credit off --plates
back,front,circular,display,main`, then `epoch`, `view side`, `camera 50 15 170 88 0 10` and `capture`; of its 4080 × 2422 frame, a
2110-pixel square at x 1329, y 222 kept and scaled to 600 × 600.*

## How to use it

In the window, drag round the knob on the control bar: clockwise goes forward. The 3D knob's flutes
and pin, and the bar knob's dot, turn with a1, whatever moves the date. Settings → Crank knob picks turned
wood or turned bronze (`knob wood|bronze`, `--knob` for the window, pictures and movies). Side (on the bar, `view side`, `--view side`)
looks at the right side, where the crank turns face on. From a script:

```
scripts/control.sh crank 1         # forward one turn: 78.6 days
scripts/control.sh crank -0.25     # back a quarter turn; 1/4 works too
scripts/control.sh view side
scripts/control.sh knob bronze      # the knob in bronze; knob wood puts it back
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
- **Axle:** the axle has a rectangular end filling a1's socket, then is round, 10.8 mm across
  (the socket's diagonal, chosen), from a1's outer face through its hole in the case's right wall
  ([case.md](case.md)) into the knob's neck, 5.5 mm past the knob's inner face, so the knob's pin
  passes through it. a1 and the axle are bronze: a1 survives, and the axle is reconstructed,
  since "only the keyway for the input remains" [FJ2012 §1.4.1], a rectangular hole through a1
  [P1974 p.27] (step 45; blue steel with the evidence tint).
- **Knob** (`Crank`, "The knob"; `TurnedShape`): a lathe-turned knob, 1 mm clear of the wall, with
  a neck 18 mm across round the axle and a bulb 40 mm across, 29 mm long in all: the bulb is an
  ellipse, 13 mm long on the neck's side and 10 mm on the outer side of its widest point, so it
  swells from the neck and is rounded off at the end. A pin 1.6 mm across through the neck and
  the axle fixes it on, its ends 0.6 mm proud. Fourteen flutes are cut down the bulb, 1.2 mm
  deep, broad ribs between narrow grooves; they fade in from just past the neck to the widest
  point, run full for 4 mm, and fade out 2 mm before the end, leaving the end's middle smooth.
  Seen end on, as in the Side view, the flutes scallop the rim, so even a small turn shows.
  Every size is chosen. Wood by default, drawn in a pale, close-grained wood (`Material.turnedWood`) so it
  reads against the case's darker wood beside it; bronze as the setting
  (`ReconstructionOptions.KnobMaterial`), the same shape. Both are pale, and the pin pale bronze,
  as hypothetical; the evidence view tints both pale. The knob stays within the box's depth.
- **The bar's knob** (`CrankKnob`): each bit of a drag sends `crank` with a whole number of
  720ths of a turn, the shortest way round from the last point, and keeps what is left over for
  the next bit, so a whole circle sends exactly one turn. A drag through the knob's middle waits
  until it is out again.

## Files

- `Sources/Mechanism/Crank.swift`: a1, its turns, the date per turn, the parts' places and sizes
- `Sources/AntikytheraApp/CrankParts.swift`: a1, the axle, the knob and its pin placed for a moment
- `Sources/Geometry/TurnedShape.swift`: a profile spun round its axis, the knob's mesh
- `Sources/AntikytheraApp/CrankKnob.swift`: the bar's knob
- `Sources/Geometry/CrownGearShape.swift`: the crown gear's mesh

- Tests: `TurnedShapeTests` (the knob's mesh closed, facing out, at its sizes, and its flutes
  where they are cut),
  `CaseTests/crankTurnsInAHoleInTheRightWall` (the knob clear of the wall and within the box's
  depth, the axle through the pin and ending inside the neck), `CrankTests` (a1's 223/48 turns and 17532/223 days a turn, exactly; a1's tips mid-gap of
  b1's where they meet; a1 clear of everything on b1's front and below the Circular Plate),
  `CrankMeshTests` (a1's drawn mesh, placed as the window places it, its tips in b1's gaps; the
  the knob's material following the setting, its mesh and place the same in both),
  `CrankKnobTests` (a whole circle dragged sends exactly one turn),
  `ControlChannelTests/crankAndSideView` (`crank` over the socket, 223 turns being exactly 48
  years; odd fractions staying on the crank's grid; `view side`), `LaunchOptionsTests`
  (`--view side`), `ReferenceImageTests` (the stored frames, with the crank at their edge).

## Known limits

- The axle's bearing is a plain hole in the wood; no bushing is drawn.
- The knob is this project's design: only the keyway survives, and no paper gives a handle's
  shape or size ([research.md](../research.md#the-cranks-handle-in-the-papers)). Open: how hard the
  gearing was to turn, which sets how big a grip it needed (nobody has measured it); whether the
  knob and axle slid out together like a clock key, since the axle's square end only sits in
  a1's socket; and whether it was wood or bronze.
- In the Side view the knob, seen end on, hides a1; the crank is best seen from a little in front
  (the picture above).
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
  known to have been in use in ancient Greco-Roman machines" [J2017 p.54] (owner, 2026-12-07;
  confirmed 2026-12-12, step 48, the crank handle dropped). Price's folding crank handle is not
  offered: the drum he took for it is the Moon phase cylinder [W2006; J2017].
- The knob's design (owner, 2026-12-12, step 48): fixed on the axle, and big enough to grasp
  with the whole hand, for the strength to turn the packed gearing and the control to stop on a
  date (a day is 4.6° of the knob); turned, in wood by default, since the case was wood and a
  wooden knob would be lost with it; bronze as a setting of the same shape. Not a peg on the rim
  for spinning it fast: the gearing was turned slowly, watching for jams and the spirals' ends
  [J2017 p.56]. It replaced step 8c's 18 mm disc with a grip bar, small on the 10.8 mm axle.
- Fluted (owner, 2026-12-12, step 48): grooves carved after turning, as Hellenistic bronze
  lampstands' shafts and columns were fluted, workable in wood with a gouge or cast in bronze;
  they give the fingers purchase and show the turn end on, where a plain round knob looked the
  same at every angle. A dot on the end face was turned down as adding nothing for the hand.
- The wooden knob in a paler wood than the case (`Material.turnedWood`): in the case's own wood
  it all but vanished against the wall (step 48).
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
