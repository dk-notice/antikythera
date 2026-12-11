# The gearing from b1 to the Strap

## What it does

Draws the gearing that rides on b1's front face, as the 2021 model has it [F2021-SI §6.2.5–6.2.8,
Fig. S21]: the four long and four short pillars, the Strap, the mean Sun's bar, the Dragon Hand's
train, and Mercury's and Venus's trains with their pins and slotted followers. Every part turns
with the date, from the same tooth counts that set the front dial's pointers.

![The gearing on b1 at the epoch, plates hidden, Dragon Hand fitted](front-gearing.png)

Between b1 and the Strap, back to front:

| Layer | Parts | Thickness |
|---|---|---|
| 1 | fixed 51 (center), Mercury's 72 (Spoke A), Venus's 44 (Spoke C) | 1.3 mm |
| 2 | the nodes' fixed 49 (center) and 62 (Spoke B) | 1.3 mm |
| 3 | the mean Sun's bar, from its hub on the mean Sun's tube out to Spoke D's block | 1.5 mm |
| 4 | the nodes' 64 (Spoke B) and 48 (center) | 1.3 mm |
| 5 | Mercury's follower | 0.8 mm |
| 6 | Mercury's disk, carrying its pin | 1.0 mm |
| 7 | Mercury's 89, idler 40 and pin gear 20 | 1.3 mm |
| 8 | Venus's follower | 0.8 mm |
| 9 | Venus's disk (Fragment D's, 21.5 mm radius), carrying its pin | 1.0 mm |
| 10 | Venus's 34, idler 26 and pin gear r1 (63, Fragment D's) | 1.6 mm |
| 11 | the D-plate (Fragment D's), under the Strap's D end | 1.0 mm |

The layers fill the 15.0 mm between b1's central disk and the Strap [F2021-SI §6.2.2], with
0.175 mm above b1's central disk, between each pair, and under the Strap. F2021-SI counts nine
layers there, the disks and the D-plate among them [F2021-SI §6.2.2]; the two more here are the
followers, each in a layer of its own (chosen: the paper doesn't say where its followers lie). At the Moon pointer, b0 on the mean Sun's tube turns
the crown gear q1 set in the pointer, which turns the phase sphere's axle [F2021-SI §6.2.6; W2006].

## How to use it

Hide the front plate and the ring display to see the gearing (it is drawn whether or not they
are shown):

```
.build/release/Antikythera --render gearing.png --date -204-05-12T13:21 --view front --plates none
scripts/control.sh plates none           # in a window started with --control
scripts/control.sh camera 30 -30 240     # a three-quarter view from above
```

The Dragon Hand's train (49, 62, 64, 48) and its tube are drawn only with the hand fitted
(`--dragon-hand on`, the default); b0
and q1 only with the 2021 phase gearing (`--moon-phase differential`, the default).

## How it works

**The trains ride on b1.** Each starts from a gear fixed at the center: 51 for both planets, 49
for the nodes, on a fixed tube that comes through b1 from the Main Plate [F2021-SI §6.2.6]. A gear
carried round by b1 turns on its arbor against the fixed gear. Relative to b1, the fixed gear goes
back one turn for each turn of b1, and each mesh multiplies by minus driver over driven
[F2021-SI §4.1.3]. So Mercury's pin gear turns 51·89 / (72·20) = 1513/480 turns relative to b1
for each turn, and Venus's 51·34 / (44·63) = 289/462: each planet's synodic cycles a year. The
nodes' 48 turns 1 − 49·64 / (62·48) = −5/93 turns a year. `FrontGearing` holds these as exact
fractions, and `FrontGearAngles` turns them into angles from b1's turns since the epoch, so
nothing drifts.

**Where the gears stand.** The first arbors are on b1's spokes [F2021-SI Fig. S12]: Mercury's
72 + 89 on Spoke A's flat 31.6 mm out, the nodes' 62 + 64 in Spoke B's bearing at 27.0 mm, and
Venus's 44 + 34 in Spoke C's at 25.6 mm. The nodes' arbor is 6.6 mm across, as wide as Spoke B's
hole ("their arbor exactly matches the large bearing on Spoke B" [F2021-SI §6.2.7]); Venus's long
arbor is 4.3 mm across, as wide as Spoke C's [FJ2012 §2.6]. Both run through b1 to its back face.
Every other arbor off the center is 1.2 mm across (chosen), but r1's, which is Fragment D's (below). The pin gears sit at the published distance i from the
center [F2021-SI Table S9], on the Strap's axis [F2021-SI Fig. S21]: Mercury's 20 at the B end,
36.0 mm out, turning in the Strap [F2021 Fig. 5d]; Venus's r1 at the D end, 27.8 mm out, turning
in the D-plate [F2021-SI §5.4]. Each idler (40, 26) stands where it meshes both neighbors, on the
side nearer the center, as Fig. S21 draws them. The modules are the paper's: 0.53 for 51, 0.54
for 44, 0.521 for 34 and 26 (r1's), 0.482 and 0.478 for the nodes' pairs [F2021-SI pp.25, 36];
0.5 for the rest of Mercury's train. Gears with no published distance stand their pitch radii plus
0.25 mm apart, as behind b1.

**The fixings on b1's spokes** (step 16b). Venus's 34 must sit just behind the Strap, so its
arbor is long, and a bracket holds its top end; F2021-SI §5.4 finds the bracket's foot in Spoke
C's raised flat, 46.2 mm out. Here a square post 6.3 mm wide (the arbor's width and a millimeter of metal either side,
chosen) rises from the flat and an arm as wide runs back
along Spoke C over the 34 to the arbor, at the D-plate's depth, which lies along the Strap clear
of Spoke C (`FrontGearLayout.venusBracket`). Mercury's 89 is too big to leave room for a bracket,
so its arbor is fixed: riveted through Spoke A's depressed flat (cut into b1,
[main-drive-wheel.md](main-drive-wheel.md)), ending flush with b1's back, with 72 and 89 joined
by a hollow pipe, 1.1 mm in outside radius, that turns on it [F2021-SI §6.2.8] (`FrontGearLayout.mercuryPipe`).
b1's central disk and its spoke rivets fill the 1.2 mm under the first layer.

**Fragment D's arbor, and the pierced ends** (step 36). r1, Venus's disk and the D-plate are
Fragment D's, and so is the arbor that joins them, drawn as the supplement describes it
[F2021-SI §5.4, Fig. S14] (`FragmentD`):

- The disk and r1 "have square holes at their centre matching squared sections on one end of the
  arbor". The arbor is 3.6 mm square from the disk's back face, where it ends flush, to the
  middle of r1; round and no wider for the rest of r1; then 5.2 mm round through the D-plate,
  which has a round hole for it (0.05 mm play, chosen). Both widths are measured roughly on
  Fig. S14, scaled by the disk's 43.0 mm; the text gives none. Until step 36 the arbor was
  1.2 mm, chosen.
- Beyond the plate a cross pin, 0.8 mm across and 7.4 mm long, lies 0.15 mm clear of the plate's
  front ("a cross hole through the arbor where a pin would have held the plate in place"), and
  the tip is "finished in a shallow dome", 0.4 mm high. The pin is near what Fig. S14 draws
  (about 0.7 by 7.5 mm); the dome's height is chosen.
- The tip ends 1.5 mm beyond the D-plate, inside the Strap's 1.6 mm: Venus's arbors are
  "recessed below the level of the Strap" [F2021-SI §6.2.8]. So the Strap has a round hole over
  it, 4.0 mm in radius, wide enough for the pin to turn in (chosen; no source draws the hole).
- Three rivets join the disk to r1 [FJ2012 §3.6.2: "three rivets ... pass through both disk and
  gear"], 11.0 mm from the axis and 1.1 mm across as Fig. S14 draws them, their heads 0.1 mm
  proud of each face (chosen), less than the gap the follower runs in.
- The letters "ME" are engraved on the D-plate's face against the Strap, the side the text says
  was soldered [F2021-SI §5.5.1]: 45 as a Greek numeral [FJ2012 §3.6.2], "45" with English
  lettering. 2.0 mm high, halfway between r1's bearing and the plate's inner end (chosen).

Spoke D's block is 5.5 mm long at its base and 5.0 mm at its top, 5.0 mm high and 3.4 mm deep,
with a 1.4 mm hole centered 2.3 mm above b1's face [F2021-SI Fig. S12d]
(`FrontGearLayout.blockSize`, `blockHole`). Its length is taken along the spoke, as the lug lies
in that figure's photograph, so the hole runs across the spoke. Each pillar's end is pierced "for
retaining pins" [F2021-SI §5.2]: a 1 mm hole [FJ2012 §2.7] across the tenon, 0.1 mm in front of
the plate the pillar carries, with a 0.9 mm pin through it, a millimeter proud either side
(the hole's direction and the pin's size chosen; `FrontLayout.pillarPinHole`).

**The pins and followers.** Each pin gear carries a disk with a pin at the distance d from the
gear's axis [F2021-SI Table S9]: Mercury 14.04 mm, Venus 20.01 mm. A slotted follower pivots on
the center behind the disk; its slot holds the pin, so it points at the pin. Its tube turns the
planet's ring. The pin is set at the epoch where the planet's calibration puts it
([planets.md](planets.md)). With d less than i, the follower never swings more than asin(d / i)
from its pin gear's direction: 23° for Mercury, 46° for Venus. So each stays over its own end of b1
and misses the other planet's gears.

**The outputs nest** in the published order, from the back: mean Sun, nodes, Mercury, Venus
[F2021-SI §6.2.3]. Each tube starts at its bar, gear or follower and runs forward round the one
inside it, all hollow. At the middle is the central arbor, 4.2 mm across, one solid shaft from b3
to the Moon pointer ([back-gearing-3d.md](back-gearing-3d.md)). Round it, outside radii: the fixed
tube and the mean Sun's tube 2.55 mm, the nodes' 3.0, Mercury's 3.45, Venus's 3.9. The walls are
0.35 mm with 0.1 mm between tubes (chosen): Venus's idler 26 comes within 3.95 mm of the axis, so
the arbor and four tubes have to fit inside that, and 0.5 mm walls would not (owner, 2026-12-11,
step 32). Mercury's and Venus's tubes run on through the Strap to their rings, inside the Circular
Plate's outputs ([circular-plate.md](circular-plate.md)). The gears on the axis have a hole: b1,
b2 and the fixed 51 and 49 as wide as the fixed tube's outside, the nodes' 48 as wide as its own
tube's bore (`FrontGearLayout.centralBore`). The mean Sun's tube runs on to b0 under the
Moon pointer, the nodes' to the Dragon Hand.

**b0 and q1.** q1, the 20-tooth crown gear found in Fragment C, sits in the Moon pointer with its
axle along the pointer and its teeth facing the center [W2006; F2021-SI §6.2.4]. b0, 20 teeth on
the mean Sun's tube [F2021-SI §6.2.6], meshes it from below. As the Moon pointer turns against the
mean Sun, q1 turns the phase sphere by the Moon's phase. q1 turns in an opening cut in the
pointer's hub, a plate 8.4 mm wide round the center (chosen), on the sphere's axle (0.6 mm across,
chosen), which lies half sunk in the pointer's front face from q1 out to the sphere's center
(step 16a). q1's turn is set from b0's angle and the pointer's, so a tip of q1 always sits in a
gap of b0's; 20 teeth each, so q1 turns as far as the pointer turns against b0.

## Files

- `Sources/Mechanism/FrontGearing.swift`: each gear's spec, which part it belongs to and its turns
  relative to b1; the meshes; each planet's pin gear.
- `Sources/Mechanism/FrontGearLayout.swift`: the axes on b1, the layers and their depths, the
  arbors, disks, pins and followers, the bar and Spoke D's block, the D-plate, the tubes; the
  fixings on b1's spokes (`venusBracket`, `mercuryPipe`, the central disk and spoke rivets).
- `Sources/Mechanism/FragmentD.swift`: Fragment D's arbor, cross pin, rivets and letters, and the
  Strap's hole over the arbor's end; the pillars' pin holes are in `FrontLayout.swift`.
- `Sources/Mechanism/FrontGearAngles.swift`: each gear's angle at a moment, the pins and the
  followers.
- `Sources/Geometry/FragmentDShape.swift` (the arbor, pin, rivets, and the disk and r1 with
  their square hole), `Sources/Geometry/PiercedLugShape.swift` (Spoke D's block and the pillars'
  pierced ends).
- `Sources/Geometry/CrownGearShape.swift` (q1), `Sources/Geometry/FollowerShape.swift`,
  `Sources/Geometry/PointerShape.swift` (`moonMesh`: the Moon pointer with q1's opening and the
  sphere's ring); the phase device's sizes in `Sources/Mechanism/FrontDialLayout.swift`.
- `Sources/AntikytheraApp/FrontGearTrains.swift`: draws the pillars, Strap and gearing, and the
  fixings on b1's spokes with Spoke C's flat;
  `FrontDial.swift` draws b0, q1, the phase sphere's axle and the mean Sun's and nodes' tubes.

## How it was checked

- `FrontGearingTests`: Mercury's pin gear turns 1513/480 and Venus's 289/462 relative to b1, the
  same as `Planet.Train`; the 48 turns −5/93 a year, the same as `DragonHand`; the fixed gears
  stand still; at 61 dates from 500 BC to about AD 2065, each follower, worked out from where its pin
  is, keeps the same angle to its planet's ring, with either calibration, faithful or
  re-anchored, within 1e-6°; the
  Dragon Hand keeps the same angle to the 48.
- `FrontGearLayoutTests`: the arbors in Spoke B's and Spoke C's holes as wide as the holes
  (`arborsFillTheirSpokeBearings`); the tubes nesting round the central arbor out to 8.8 mm
  (`tubesNestRoundTheCentralArborOutToThePublishedRadius`); the gears on their published bearings and pin distances; meshing gears
  at least their pitch radii apart and close enough to mesh; the layers inside the 15.0 mm space
  with at least 0.15 mm between them; each pin inside its follower's slot at 401 dates; Venus's
  arbors on the D-plate, r1's bearing a millimeter inside its edges; at those dates, no gear, arbor, tube, disk, pin, follower, bar, block,
  D-plate, pillar, central disk, spoke rivet, Fragment D's rivets (the circle they sweep), Spoke C's flat, Venus's bracket or Mercury's pipe
  touching a part it isn't meant to; every gear, disk, arbor and tube within b1's tip circle at
  the epoch (a follower's arm modeled from half a millimeter inside its hub, where it really starts); Venus's bracket on Spoke C's flat, its arm past the arbor and in front of the 34,
  the arbor up into it, the arm wider than the arbor (`venusBracketStandsOnSpokeCsFlatAndHoldsItsArbor`); Mercury's arbor in
  Spoke A's flat and through b1, its pipe spanning 72 and 89
  (`mercurysPipeTurnsOnAnArborFixedInSpokeAsFlat`). The bracket's post set on b1's face instead
  of the flat failed the bracket test (one-off, step 16b).
- `FragmentDTests`: the arbor's square inside its round section, flush with the disk's back and
  round where it leaves r1; the pin in front of the D-plate with metal beyond it; the tip inside
  the Strap's thickness; the Strap's hole wider than the pin, in the Strap's metal and clear of
  its central hole and the short pillars; the rivets between the arbor and r1's teeth, evenly
  spaced, their heads lower than the gap between layers.
- `FragmentDShapeTests`: the arbor, pin and rivets hold what their sizes say; the disk's and
  r1's faces are a solid one's less the square; the letters, Greek and English, lie on the
  D-plate clear of its edges and both arbors. `PiercedLugShapeTests`: the block 5.5 mm at the
  base and 5.0 mm at the top, its hole 1.4 mm across at the published height, open on both sides.
- `FrontLayoutTests/retainingPinsLieOnThePlatesInThePillarsEnds`: each pin just in front of its
  plate, metal over and beside its hole, no wider than its pillar.
  `CircularPlateLayoutTests/nothingCollides` has the eight pins among its parts.
- `StrapHoleTests`: the Strap's hole and the D-plate's bearing, turned into place, are over the
  arbor, for r1's place and for one off the Strap's axis. With the frame mirrored across the
  Strap, it failed for both plates (one-off, step 36).
- Looked at, in the window over the control channel with the hypothetical parts hidden: the
  block's taper and hole from the side; a short and a long pillar's pierced end with its pin on
  the plate; the domed tip and pin in the Strap's hole; the three rivet heads on the disk's back
  in the exploded view. The letters weren't seen: the Strap covers them, and no camera angle
  tried in the exploded view got between the two plates (one-off, step 36).
- `FrontGearMeshTests`: each meshing pair's teeth, at their angles, never cross at 241 moments.
- `FrontDialStackTests`: b0 clears the lunar-day pointer's and the Dragon Hand's hubs below it
  and stays under the Moon pointer, with every combination of the optional pointers.
- `FrontLayoutTests/shortPillarsCarryTheStrap`: the Strap 11° anticlockwise of Spoke B.
- A pin set on the wrong side of its gear (180° off) failed `followerPointsWhereTheRingDoes`, the
  ring wandering up to 79° from its follower (one-off, step 7c).
- 51 ~ 72 with the paper's 0.1 mm clearance failed `FrontGearMeshTests` at 83 of 241 moments,
  which is why it uses the 0.25 mm allowance (one-off, step 7c).
- Looked at, in the window over the control channel with the plates hidden: from the front, three
  quarters above and edge on (the stack between b1 and the Strap, the long pillars past it), and
  close on Mercury's 89 and 40 meshing (one-off, step 7c).
- `PhaseDeviceTests`: at 60 dates from 500 BC to about AD 1100, with the 365 and 354 rings, every
  tip of q1 in mesh reaches between b0's root and pitch circles and sits in the middle fifth of
  a gap of b0's (`q1sTipsSitInB0sGaps`); q1's turn and the sphere's keep the same difference
  (`sphereTurnsWithQ1`); q1 and the sphere clear in their openings, the axle from q1 to the
  sphere's center (`q1AndTheSphereTurnInTheirOpenings`). q1 set half a tooth off failed the first;
  q1 turned the wrong way failed both (one-off, step 16a).
- The bracket and Mercury's pipe weren't seen by eye: the Circular Plate's gears hide them from
  every angle tried with the plates hidden (one-off, step 16b).
- Looked at: b1 from the back with `--train date` and `--train venus`: the hub's hole round the
  hollow fixed tube, the two spoke holes, Venus's arbor filling Spoke C's (one-off, step 32).
- Looked at, in the window with the plates hidden: q1 in its opening, the axle along the pointer,
  the sphere in its ring, and from the side b0 meshing q1 under the hub, the Dragon Hand clear
  below (one-off, step 16a).

## Not checked

- The layer order against the 2021 model's own 3D model, which isn't published: only its
  outputs' order [F2021-SI §6.2.3] and the evidence pictures [F2021-SI Fig. S22] constrain it.
- b0's and q1's teeth as solids: the test checks q1's tips sit in b0's gaps, not that the crown's
  teeth never touch b0's away from the tips.

Pale bronze marks the hypothetical parts: the gears but r1, the arbors but r1's, Mercury's pipe,
Venus's bracket, the planets' pins, followers, Mercury's disk, the bar, b0, the tubes and the
Strap. Bronze marks what survives: r1, Venus's disk, the D-plate, their arbor and rivets
(Fragment D), Spoke D's block, Spoke C's raised flat and bearing ring, b1's central disk and rivets, the pillars,
and q1 (Fragment C). The pillars' pins and the arbor's cross pin are lost, reconstructed from
their holes, and bronze too; the evidence view tints them blue.

## Known limits

- With Carman & Di Cocco's phase setting b0 and q1 are hidden, and the mean Sun's tube ends under
  the Moon pointer with nothing on it.

- The axle has no bearings, straps or groove drawn: it lies half sunk in the pointer's front face.
- Both pin gears stand on the Strap's center line, where the 2021 model has them over their
  spokes, 11° clockwise of it: r1 over Spoke D and Mercury's 20 over Spoke B, on the plan
  [F2021-SI Fig. S21a] and in the text [F2021-SI Fig. S22 caption, §6.2.5, §6.2.8]. So Venus's
  idler 26 is drawn 11.25 mm from the axis, 13.6 mm on the plan, and the tubes' 0.35 mm walls
  are thinner than they need be. Checked on 2026-12-11; step 38 moves them (owner, 2026-12-11); moving them was
  tried and undone ([research.md](../research.md#dimensions-and-rendering-references),
  "Mercury's and Venus's gears in the 2021 figures").
- The stack is looser than the text's: every layer stands 0.175 mm from the next, where the
  paper has Venus's disk and r1 "riveted together", the D-plate "soldered to the Strap", and a
  "close-packed design" throughout [F2021-SI §5.4, §5.5.2]. The D-plate is a rectangle
  with r1's bearing on its middle line; the paper reconstructs it "as asymmetrical", its straight edge
  about 3 mm longer on one side of the arbor, to carry the idler 26. Mercury's 40 and 20 arbors end at the Strap's back face; the paper lets them come
  through. The mean Sun's bar lies flat across the top of Spoke D's block, 2 mm above the
  block's hole, with no pin. Checked on 2026-12-11; step 38 joins them, the other gaps staying (owner, 2026-12-11); the
  two joins were tried and undone ([research.md](../research.md#dimensions-and-rendering-references), "The
  2021 text read line by line against the model").
- Venus's bracket is a plain post and arm: its shape isn't published. Spoke A's countersink
  isn't drawn (owner, 2026-12-08).
- r1's arbor is drawn whole: its cross hole is where the pin passes through it. How the arbor
  changes from square to round inside r1 isn't published; here r1's hole is square all through
  and the arbor's round half no wider than the square.
- The letters "ME" can't be seen with the machine assembled: they are on the face the Strap
  covers. FJ2012 §3.6.2 reads them on the gear and the disk instead; the 2021 text is followed.
- One-train view draws a train's parts and what holds them, so it leaves out the pillars' pins,
  the arbor's cross pin, the rivets and the letters, though it shows their holes
  ([tweaks.md](../tweaks.md)).
- Calibrating a pin gear by whole teeth re-meshes it on the original; here the pin moves on its
  disk and the gear's teeth stay put.
- The Circular Plate and the true Sun's gearing are on their own page
  ([circular-plate.md](circular-plate.md)), and so are Mars's, Jupiter's and Saturn's trains.
- The 354 ring's lunar-day pointer train is not drawn ([lunar-ring.md](lunar-ring.md)).

## Decisions

- **The Strap's B end turned anticlockwise, towards Spoke A,** as F2021-SI Fig. S21 draws it,
  which puts both pin gears on its axis; step 3b had chosen clockwise (step 7c).
- **The layers are chosen** so the outputs nest in the published order and nothing collides:
  each follower behind its disk [F2021 Fig. 5c], Mercury's gears turning in the Strap and Venus's
  in the D-plate. No paper gives the order (step 7c).
- **51 ~ 72 at 0.25 mm beyond the pitch circles,** not the paper's 0.1 mm: with modules 0.53 and
  0.5 the teeth cross at 0.1. 72's module comes out 0.495 instead of about 0.500 (step 7c).
- **q1 in the Moon pointer, b0 under it,** as W2006 finds the crown gear in Fragment C (step 7c),
  at its measured size since step 28: tips at 5.3 mm [F2006-SN Notes 3, p.14], a 4.82 mm pitch
  radius, and b0 the same, as a flat gear meshing a crown gear of as many teeth must be. Step 7c
  had chosen 2.9 mm to fit under the pointer; the larger pair lifts the Moon's parts about 2 mm
  and needs the taller dome ([ring-markings.md](ring-markings.md)). b0 and q1
  hidden with Carman & Di Cocco's phase setting, whose four gears aren't drawn
  ([ideas.md](../ideas.md)) (step 7c).
- **The lunar-day pointer's train isn't drawn:** BTDR2020 mount it on Spoke D's block, which the
  2021 model uses for the mean Sun's bar, and it needs about three more layers in a space the 2021
  trains fill; the train has drawn little interest beyond the 354-hole count (owner, 2026-12-07).
- **Venus's bracket's arm at the D-plate's depth,** not in a layer of its own: adding a layer
  would move every depth in the 15.0 mm; the D-plate lies along the Strap, clear of Spoke C, so
  the depth is free there (step 16b).
- **The tubes hollow, 0.35 mm thick inside, 0.1 mm apart,** round one 4.2 mm arbor, so the nest
  passes Venus's idler 26 (owner, 2026-12-11, step 32). Before, they were drawn as solid
  shafts 2.1, 2.7, 3.3 and 3.9 mm in radius round a 1.5 mm arbor.
- **Fragment D's arbor at the sizes Fig. S14 draws,** 5.2 mm round and 3.6 mm square, in place
  of a chosen 1.2 mm; three rivets, as FJ2012 counts them; the cross pin and the pillars' pins
  drawn in their holes; "ME" engraved where the 2021 text puts it, though the Strap hides it
  (owner, 2026-12-11, step 36). The arbor is classed as surviving, with the rest of Fragment D;
  it was hypothetical with the other arbors. `FragmentDTests` and `StrapHoleTests` hold the fit;
  the Strap's hole follows r1's place, so step 38 can move r1.
- **Mercury's arbor fixed, its gears on a pipe,** as F2021-SI §6.2.8 has it, not the arbor turning
  with its gears as from step 7c to 16a (step 16b).
- **The Strap is drawn pale:** none survives, only the short pillars it sat on (step 7c). Its
  evidence class is reconstructed, inferred from the pillars [F2021-SI §5.2]: the evidence view
  tints it blue ([evidence-view.md](evidence-view.md), step 11).
- The gearing on b1's front: each gear's turns relative to b1 from its teeth in `FrontGearing`,
  its axis and layer in `FrontGearLayout`, its angle in `FrontGearAngles`. A change must keep
  `FrontGearingTests` passing (pin gears at the period relations, each follower agreeing with its
  ring) and `FrontGearLayoutTests` (bearings, layers in the 15.0 mm, nothing colliding) and
  `FrontGearMeshTests` (teeth never cross). The fixings on b1's spokes (Venus's bracket, Mercury's
  pipe, the central disk and rivets) are in `FrontGearLayout`, the spokes' measured flats in
  `GearSpec.b1.flats`, Spoke A's cut into b1 as a pocket (`GearShapeTests`,
  `FrontGearLayoutTests/venusBracketStandsOnSpokeCsFlatAndHoldsItsArbor`,
  `mercurysPipeTurnsOnAnArborFixedInSpokeAsFlat`).
