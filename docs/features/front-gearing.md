# The gearing from b1 to the Strap

## What it does

Draws the gearing that rides on b1's front face, as the 2021 model has it [F2021-SI §6.2.5–6.2.8,
Fig. S21]: the four long and four short pillars, the Strap, the mean Sun's bar, the Dragon Hand's
train, and Mercury's and Venus's trains with their pins and slotted followers. Every part turns
with the date, from the same tooth counts that set the front dial's pointers.

![The gearing on b1 at the epoch, plates hidden, Dragon Hand fitted](front-gearing.png)

(`--render front-gearing.png --date -204-05-12T13:21 --view front --plates none --credit off`; the Moon phase
cylinder, in front of the Strap, hides its middle.)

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

The layers fill the 15.0 mm between b1's central disk and the Strap [F2021-SI §6.2.2]. Two pairs
are joined, as the text has them: Venus's disk lies on r1 ("riveted together") and the D-plate on
the Strap ("soldered to the Strap") [F2021-SI §5.4], each drawn a hair apart, 0.02 mm. The other
gaps share what is left, 0.206 mm each: above b1's central disk and between each other pair.
F2021-SI counts nine
layers there, the disks and the D-plate among them [F2021-SI §6.2.2]; the two more here are the
followers, each in a layer of its own (chosen: the paper doesn't say where its followers lie). In the Moon phase cylinder, b0 on the mean Sun's tube turns
the crown gear q1 set in the cylinder's disc, which turns the phase sphere's axle [F2021-SI §6.2.6; W2006].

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
for the nodes, on a fixed tube that comes through b1 from the Main Plate [F2021-SI §6.2.6]; it is round and 8.7 mm
across (CT) up to 0.5 mm behind b1's middle, then square, 6.0 mm a side, on to the front of the
fixed 49 (`FrontGearLayout.fixedPipeRadius`, `fixedPipeSquare`), and the fixed 51 and 49 sit on the square with square holes. A gear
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
center [F2021-SI Table S9], each over its spoke: Mercury's 20 over Spoke B, 36.0 mm out, turning
in the Strap [F2021 Fig. 5d]; Venus's r1 over Spoke D, 27.8 mm out, turning in the D-plate
[F2021-SI §5.4]. Their pins are 1 mm in radius and each follower's slot reaches 0.1 mm past
the pin at each end of its travel, Freeth & Jones's "minimum length + 0.2 mm" [FJ2012 §4.2.3] (step 50; 0.5 mm and a millimeter
of slot to spare at each end before, chosen). The plan draws them there [F2021-SI Fig. S21a] and the text agrees: Mercury's
disk is "above Spoke B" and Venus's "above Spoke D" [F2021-SI Fig. S22 caption]. The Strap is 11°
anticlockwise of those spokes, so both stand 5 to 7 mm off its center line, under it. Each idler
(40, 26) stands where it meshes both neighbors, on the side nearer the center, as Fig. S21 draws
them: Venus's 26 is 13.75 mm from the axis (13.6 on the plan) and Mercury's 40 is 23.1 mm out.
The modules are the paper's: 0.53 for 51, 0.54 for 44, 0.521 for 34 and 26 (r1's), 0.482 and
0.478 for the nodes' pairs [F2021-SI pp.25, 36]. Mercury's 89, 40 and 20 are at 0.51 (chosen:
none is published; at 0.5 they are 0.15 mm short of reaching from Spoke A to Spoke B). Gears
with no published distance stand their pitch radii plus 0.25 mm apart, as behind b1.

Mercury's idler and pin gear turn "directly in the Strap" [F2021 Fig. 5d], and their arbors come
through it: each turns in a round hole in the Strap and ends 1.0 mm in front of it (chosen). They
"do not need to be recessed below the level of the Strap because there is no mechanism directly
in front of the Strap on the line of Spoke B" [F2021-SI §6.2.8].

**The fixings on b1's spokes** (step 16b). Venus's 34 must sit just behind the Strap, so its
arbor is long, and a bracket holds its top end; F2021-SI §5.4 finds the bracket's foot in Spoke
C's raised flat, 46.2 mm out. Here a square post 6.3 mm wide (the arbor's width and a millimeter of metal either side,
chosen) rises from the flat and an arm as wide runs back
along Spoke C over the 34 to the arbor, at the D-plate's depth, where the D-plate is clear
of Spoke C (`FrontGearLayout.venusBracket`). Mercury's 89 is too big to leave room for a bracket,
so its arbor is fixed: riveted through Spoke A's depressed flat (cut into b1,
[main-drive-wheel.md](main-drive-wheel.md)), ending flush with b1's back, with 72 and 89 joined
by a hollow pipe, 1.1 mm in outside radius, that turns on it [F2021-SI §6.2.8] (`FrontGearLayout.mercuryPipe`).
b1's central disk and its spoke rivets ([main-drive-wheel.md](main-drive-wheel.md)) fill the 1.2 mm under the first layer.

**Fragment D's arbor, and the pierced ends** (step 36). r1, Venus's disk and the D-plate are
Fragment D's, and so is the arbor that joins them, drawn as the supplement describes it
[F2021-SI §5.4, Fig. S14] (`FragmentD`):

- The disk and r1 "have square holes at their centre matching squared sections on one end of the
  arbor". The arbor is 3.6 mm square from the disk's back face, where it ends flush, to the
  middle of r1; round and no wider for the rest of r1; then 4.6 mm round through the D-plate,
  which has a round hole for it (0.05 mm play, chosen). The text gives no width. The round
  section is measured on the paper's CT slices [F2021-SI Fig. S13c–e], scaled by r1's 16.9 mm
  tips (4.6 ± 0.3, step 51; drawn since step 52); the square on the 2021 model, Fig. S14, and
  agrees with the slices' 3.5 ± 0.2. So the square's corners (5.1 mm apart) stand a little past
  the round section, as on the slices. Until step 36 the arbor was 1.2 mm, chosen; until step 52
  the round section was Fig. S14's 5.2.
- Beyond the plate a cross pin, 0.8 mm across and 7.4 mm long, lies 0.15 mm clear of the plate's
  front ("a cross hole through the arbor where a pin would have held the plate in place"), and
  the tip is "finished in a shallow dome", 0.4 mm high. The pin is near what Fig. S14 draws
  (about 0.7 by 7.5 mm); the dome's height is chosen.
- The tip ends 1.5 mm beyond the D-plate, inside the Strap's 1.6 mm: Venus's arbors are
  "recessed below the level of the Strap" [F2021-SI §6.2.8]. So the Strap has a round hole over
  it, 4.0 mm in radius, wide enough for the pin to turn in (chosen; no source draws the hole).
  With the D-plate on the Strap, the pin turns inside that hole.
- The D-plate is 1.0 mm thick and 25.3 mm wide [F2021-SI p.36]. Its outline is the 2021
  reconstruction's [F2021-SI Fig. S14; F2021 Fig. 5c]: round about r1's arbor, 25.3 mm across,
  its sides running straight in to a round lobe, 3.0 mm in radius (chosen), that holds the idler
  26's bearing. The text reconstructs it "as asymmetrical, so that the missing part can serve as
  ... a bearing for an idler gear 26" [F2021-SI §5.4]. With r1 off the Strap's center line, the
  round end reaches about 5 mm past the Strap's edge on one side
  (`FrontGearLayout.dPlateRoundRadius`, `FragmentDShape.plateOutline`).
- Three rivets join the disk to r1 [FJ2012 §3.6.2: "three rivets ... pass through both disk and
  gear"], 120° apart, 11.9 mm from the axis and 2.0 mm across as the slices show them (11.3 to
  12.2 out, 1.8 to 2.2 across; until step 52 Fig. S14's 11.0 and 1.1), their heads 0.1 mm proud
  of each face (chosen), less than the gap the follower runs in.
- The letters "ME" are engraved on the D-plate's face against the Strap, the side the text says
  was soldered [F2021-SI §5.5.1]: 45 as a Greek numeral [FJ2012 §3.6.2], "45" with English
  lettering. 2.0 mm high, halfway between r1's bearing and the idler's, tops towards the idler
  (chosen). They are sunk into the face but for 0.01 mm, inside the join.

Spoke D's block is 5.5 mm long at its base and 5.0 mm at its top, 5.0 mm high and 3.4 mm deep,
with a 1.4 mm hole centered 2.3 mm above b1's face [F2021-SI Fig. S12d]
(`FrontGearLayout.blockSize`, `blockHole`). Its length is taken along the spoke, as the lug lies
in that figure's photograph, so the hole runs across the spoke.

**The mean Sun's bar on the block** (step 38). The bar "bridges the fixed gears", so it lies
4.4 to 5.9 mm above b1's face, while the block's hole, "pierced to accommodate a fixing pin", is
2.3 mm above it [F2021-SI §6.2.6, Fig. S12d]. The figures draw the bar's end coming down at the
block with a pin across it [F2021 Fig. 5a; F2021-SI Fig. S22c]. Here the end is a fork: a cheek
1.0 mm thick either side of the block, from 1.0 mm above the spoke up to the bar's top, joined
over the block's top, starting 1.0 mm before the block. A pin 1.3 mm across and 7.5 mm long goes
through both cheeks and the block's hole, across the spoke. Every size of the fork and the pin is
chosen (`FrontGearLayout.barFork`, `MeanSunBarShape`).

Each pillar's end is pierced "for
retaining pins" [F2021-SI §5.2]: a 1 mm hole [FJ2012 §2.7] across the tenon, with a 1.0 mm pin
filling it that rests on the front of the plate the pillar carries [FJ2012 §4.2.1, §4.2.2:
"Pin thickness: 1.0 mm", and "Shoulder to bottom of pin" the plate's thickness], a millimeter
proud either side (the hole's direction and the pin's length chosen; `FrontLayout.pillarPinHole`).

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
to the Moon phase cylinder ([back-gearing-3d.md](back-gearing-3d.md)). Round it the nine tubes are spaced
evenly out to the Date tube's 8.8 mm [F2021-SI §3.4], 0.744 mm from one to the next, with 0.5 mm
walls and 0.24 mm between them (chosen). Outside radii: the mean Sun's tube
2.84 mm, the nodes' 3.59, Mercury's 4.33, Venus's 5.08; the Circular Plate's five go on from
there ([circular-plate.md](circular-plate.md)). Mercury's and Venus's tubes run on through the Strap to their rings, inside the Circular
Plate's outputs ([circular-plate.md](circular-plate.md)). The fixed tube is not one of the nine: it is the thicker pipe behind them, its bore the mean Sun's
tube's. The gears on the axis have a hole: b1 9.3 mm across (CT), b2 as wide as the fixed tube's
8.7, the fixed 51 and 49 a square hole round the tube's square, the nodes' 48 as wide as its own
tube's bore (`FrontGearLayout.centralBore`). The mean Sun's tube runs on to b0 inside the
Moon phase cylinder, the nodes' to the Dragon Hand.

**b0 and q1.** q1, the 20-tooth crown gear found in Fragment C, sits in the Moon phase cylinder
with its axle along the Moon pointer's radius and its teeth facing the center [W2006; F2021-SI
§6.2.4]. b0, 20 teeth on the mean Sun's tube [F2021-SI §6.2.6], meshes it from below, inside the
cylinder. As the cylinder turns against the mean Sun, q1 turns the phase sphere by the Moon's
phase. q1 turns in a rectangular hole in the cylinder's disc, on the sphere's arbor: by default the
rod across the cylinder's front, 3.7 mm across, its middle 3.85 mm above the disc's inside face;
with the cylinder as Fragment C has it (`--moon-cylinder wright`), an arbor 1.53 mm across (1.7 ×
0.9 [CDC2016 §1]), its middle 0.19 mm in front of the disc's inside face, from q1 out to the
sphere's center
(step 16a; in the cylinder since step 40, the two arrangements step 41: [moon-cylinder.md](moon-cylinder.md)). q1's turn is set from b0's angle and the pointer's, so a tip of q1 always sits in a
gap of b0's; 20 teeth each, so q1 turns as far as the pointer turns against b0.

**Colors.** Pale bronze marks the hypothetical parts: the gears but r1, the arbors but r1's, Mercury's pipe,
Venus's bracket, the planets' pins, followers, Mercury's disk, the bar, b0, the tubes but the fixed one and the
Strap. Bronze marks what survives: r1, Venus's disk, the D-plate, their arbor and rivets
(Fragment D), Spoke D's block, Spoke C's raised flat and bearing ring, b1's central disk and rivets, the pillars, the fixed tube
[FJ2012 §3.5; F2021-SI §6.2.6] (step 45),
and q1 (Fragment C). The pillars' pins, the arbor's cross pin and the bar's pin are lost,
reconstructed from their holes, and bronze too; the evidence view tints them blue.

## Files

- `Sources/Mechanism/FrontGearing.swift`: each gear's spec, which part it belongs to and its turns
  relative to b1; the meshes; each planet's pin gear.
- `Sources/Mechanism/FrontGearLayout.swift`: the axes on b1, the layers and their depths, the
  arbors, disks, pins and followers, the bar with its fork and pin, Spoke D's block, the D-plate,
  the Strap's bearings for Mercury's arbors, the tubes; the
  fixings on b1's spokes (`venusBracket`, `mercuryPipe`, the central disk and spoke rivets).
- `Sources/Mechanism/FragmentD.swift`: Fragment D's arbor, cross pin, rivets and letters, and the
  Strap's hole over the arbor's end; the pillars' pin holes are in `FrontLayout.swift`.
- `Sources/Mechanism/FrontGearAngles.swift`: each gear's angle at a moment, the pins and the
  followers.
- `Sources/Geometry/FragmentDShape.swift` (the arbor, pin, rivets, the disk and r1 with
  their square hole, and the D-plate), `Sources/Geometry/PiercedLugShape.swift` (Spoke D's block
  and the pillars' pierced ends), `Sources/Geometry/MeanSunBarShape.swift` (the bar's fork).
- `Sources/Geometry/CrownGearShape.swift` (q1), `Sources/Geometry/FollowerShape.swift`,
  `Sources/Geometry/MoonCylinderShape.swift` (the cylinder with q1's hole and the sphere's);
  the phase device's sizes in `Sources/Mechanism/FrontDialLayout.swift`.
- `Sources/AntikytheraApp/FrontGearTrains.swift`: draws the pillars, Strap and gearing, and the
  fixings on b1's spokes with Spoke C's flat;
  `FrontDial.swift` draws b0, q1, the phase sphere's axle and the mean Sun's and nodes' tubes.

- Tests: `FrontGearingTests` (the trains' rates, each follower agreeing with its ring),
  `FrontGearLayoutTests` (bearings and pin gears in their places, the layers and the two joins,
  the tubes, the D-plate, the bar's fork and pin, Mercury's arbors through the Strap, Venus's
  bracket, Mercury's pipe, nothing colliding at 401 dates), `FrontGearMeshTests` (teeth never
  cross), `FragmentDTests` and `FragmentDShapeTests` (Fragment D's arbor, pin, rivets, plate and
  letters), `PiercedLugShapeTests`, `StrapHoleTests` (the Strap's hole and the D-plate's bearing
  over r1's arbor; `theFixedGearsSquareHolesSitOnTheTubesSquare`), `FrontLayoutTests` (the pillars, their pins, the Strap's 11°),
  `PhaseDeviceTests` and `FrontDialStackTests` (b0 and q1),
  `CircularPlateLayoutTests/nothingCollides` (the pillars' pins and Mercury's arbor ends among
  what stands in front of the Strap).

## Known limits

- With Carman & Di Cocco's phase setting b0 is not drawn: the mean Sun's tube carries their
  input gear in its place, a layer lower ([moon.md](moon.md)).

- The axle has no bearings, straps or groove drawn: it lies half sunk in the pointer's front face.
- The layer order isn't the 2021 model's own, which isn't published: only its outputs' order
  [F2021-SI §6.2.3] and the evidence pictures [F2021-SI Fig. S22] constrain it. The paper packs
  nine layers "closely" in the 15.0 mm [F2021-SI §5.5.2, §6.2.2]; here the followers have layers
  of their own and every pair but the two joined ones stands 0.206 mm apart (owner, 2026-12-11).
- The joined faces are a hair apart, 0.02 mm, not in contact.
- The D-plate's lobe, the bar's fork and pin, and how far Mercury's arbors stand in front of the
  Strap are chosen: the figures show each, no text sizes them. The idler's bearing in the lobe is
  1.3 mm across, for the 1.2 mm arbor chosen for it; Fig. S14 draws a wider hole.
- Mercury's pin gear has a plain arbor and an unriveted disk, where Venus's has Fragment D's
  squared arbor, cross pin and rivets; the text gives the two "a similar design" [F2021-SI
  §6.2.8] ([ideas.md](../ideas.md), "Not taken").
- b0's and q1's teeth as solids aren't tested: the test checks q1's tips sit in b0's gaps, not
  that the crown's teeth never touch b0's away from the tips.
- Venus's bracket is a plain post and arm: its shape isn't published. Spoke A's countersink
  isn't drawn (owner, 2026-12-08).
- r1's arbor is drawn whole: its cross hole is where the pin passes through it. How the arbor
  changes from square to round inside r1 isn't published; here r1's hole is square all through
  and the arbor's round half no wider than the square.
- The letters "ME" can't be seen with the machine assembled: they are on the face
  soldered to the Strap. Drawn alone (`parts only D-plate, D-plate letters`,
  [single-parts.md](single-parts.md)) they show, and read "ME" from the front when the plate's
  narrow end is up; they turn with b1, so at the epoch they are upside down. Whether they show in the exploded view, where the two plates part,
  wasn't looked at. FJ2012 §3.6.2 reads them on the gear and the disk instead; the 2021 text is followed.
- One-train view draws a train's parts and what holds them, so it leaves out the pillars' pins,
  the arbor's cross pin, the bar's pin, the rivets and the letters, though it shows their holes
  ([ideas.md](../ideas.md), "Tools").
- Calibrating a pin gear by whole teeth re-meshes it on the original; here the pin moves on its
  disk and the gear's teeth stay put.
- The Circular Plate and the true Sun's gearing are on their own page
  ([circular-plate.md](circular-plate.md)), and so are Mars's, Jupiter's and Saturn's trains.
- The 354 ring's lunar-day pointer train is not drawn ([lunar-ring.md](lunar-ring.md)).

## Decisions

- **The pins 1 mm in radius and the slots their minimum length plus 0.2 mm** (0.1 mm past the
  pin at each end of its travel), Freeth & Jones's [FJ2012
  §4.2.3, §4.2.4], for every front pin-and-slot (the inferior planets, the true Sun and the
  superior planets: `FrontGearLayout.slot(forTravel:)`), where they had been 0.5 mm, chosen
  (step 50, `PublishedSizesTests/theFrontPlatesHoleAndPinsAreFreethAndJoness`).

- **The Strap's B end turned anticlockwise, towards Spoke A,** as F2021-SI Fig. S21 draws it;
  step 3b had chosen clockwise (step 7c). Fragment A's CT bears out its 11°: the two short
  pillars standing at Spoke B have their middle 9.7° ± 2° anticlockwise of it (step 51,
  `FragmentACTReadingsTests`).
- **The pillars on Fragment A's CT** (step 51; docs/research.md, "The CT checks"): three stand,
  all at Spoke B, one long and two short, and a long one's 4 mm remnant lies between B and C.
  The short pillars' section agrees (`FragmentACTReadingsTests`). Their places, chosen under the
  Strap's corners until step 52 (20.3 mm apart), are the CT's since then: 3.9° and 15.9°
  anticlockwise of Spoke B, 59.5 and 56.0 mm out, 12.6 mm apart; the nearer one to b is moved
  out to 58.2 mm so it stands on the drawn rim, which begins at FJ2012's 56.0 (12.4 mm apart).
  The pair at Spoke D, where none survives, is the B pair turned half round (step 52). Kept by the ranking, a paper outranking this project's reading
  (recommended, owner OK'd, 2026-12-12): the long pillar's 9.1 × 7.0 mm [F2021-SI §6.2.2]
  against the CT's 7.2 × 5.2, its place 45° from the spokes [FJ2012 §2.7.2] against the CT's
  4° off, and the short pillars' 20.4 mm [F2021-SI §6.2.2] against the CT's and FJ2012's 21.9.
- **Spoke D's block at [F2021-SI Fig. S12d]'s size and place:** on the CT its long side runs
  along the spoke and its hole across it, as drawn, and its height and depth agree
  (`FragmentACTReadingsTests`); its length, 7.2 mm (FJ2012's lug 7.3) where Fig. S12d has 5.5
  tapering to 5.0, its place 30.8 mm out against 31.8, and its hole, 1.0 against 1.4, are kept
  at F2021-SI's, which outranks this project's reading (recommended, owner OK'd, 2026-12-12;
  step 51).
- **The pin gears over Spokes B and D,** as the plan and the text have them, not on the Strap's
  center line as from step 7c; Mercury's 89, 40 and 20 at module 0.51 so they reach (owner,
  2026-12-11, step 38). The Strap's hole and the D-plate follow r1's place.
- **Two joins, a hair apart:** Venus's disk on r1 and the D-plate on the Strap, 0.02 mm apart
  as the packed back gears are, so each face keeps its place in the exploded view and the
  cutaway; in true contact the exploded view's order test failed. The other layers keep their
  gaps and the followers their own layers (owner, 2026-12-11, step 38).
- **The D-plate's outline from Fig. S14,** round about r1 and narrowing to the idler's lobe, in
  place of a rectangle along the Strap; **the bar forked astride the block and pinned through its
  hole,** as Fig. 5a and Fig. S22c suggest, in place of a flat bar across the block's top;
  **Mercury's arbors through the Strap,** 1.0 mm proud; the letters "ME" kept, sunk into the
  join (recommended, owner OK'd, 2026-12-11, step 38).
- **Mercury's pin gear not built like Fragment D's** in step 38: no source gives its form
  (recommended, owner OK'd, 2026-12-11).
- **The layers are chosen** so the outputs nest in the published order and nothing collides:
  each follower behind its disk [F2021 Fig. 5c], Mercury's gears turning in the Strap and Venus's
  in the D-plate. No paper gives the order (step 7c).
- **51 ~ 72 at 0.25 mm beyond the pitch circles,** not the paper's 0.1 mm: with modules 0.53 and
  0.5 the teeth cross at 0.1. 72's module comes out 0.495 instead of about 0.500 (step 7c).
- **q1 in the Moon phase cylinder's disc (the Moon pointer's hub until step 40), b0 under it,** as W2006 finds the crown gear in Fragment C (step 7c),
  at its measured size since step 28: tips at 5.3 mm [F2006-SN Notes 3, p.14], a 4.82 mm pitch
  radius, and b0 the same, as a flat gear meshing a crown gear of as many teeth must be. Step 7c
  had chosen 2.9 mm to fit under the pointer; the larger pair lifts the Moon's parts about 2 mm
  and needs the taller dome ([ring-markings.md](ring-markings.md)). b0 is
  hidden with Carman & Di Cocco's phase setting, which draws its own gears and turns q1 round
  (step 43, [moon.md](moon.md)).
- **The lunar-day pointer's train isn't drawn:** BTDR2020 mount it on Spoke D's block, which the
  2021 model uses for the mean Sun's bar, and it needs about three more layers in a space the 2021
  trains fill; the train has drawn little interest beyond the 354-hole count (owner, 2026-12-07).
- **Venus's bracket's arm at the D-plate's depth,** not in a layer of its own: adding a layer
  would move every depth in the 15.0 mm; the D-plate, from r1 over Spoke D in to the idler,
  is clear of Spoke C, so the depth is free there (step 16b).
- **The fixed tube at the CT's sizes** (step 46): 8.7 mm across where round, 6.0 mm square from 0.5 mm
  behind b1's middle plane, in place of the nine's innermost size; Price's "6.3 mm square" [P1974 p.28]
  differs by 0.3 mm, within the CT's error. In the fragment the square ends 0.8 mm in front of b1's hub;
  here it runs on to carry the fixed 51 and 49 on square holes [W2005c p.2; FJ2012 §3] (owner, 2026-12-12).
- **The nine tubes hollow, spaced evenly from the 4.2 mm arbor to 8.8 mm, with 0.5 mm walls**
  as FJ2012's own model has [FJ2012 §3.8] (owner, 2026-12-11, step 38). From step 32 the inner
  four had 0.35 mm walls, to pass Venus's idler 26 where it stood until step 38.
- **Fragment D's arbor at the sizes Fig. S14 draws,** 3.6 mm square, and round at the CT
  slices' 4.6 mm since step 52 (5.2 on Fig. S14), in place of a chosen 1.2 mm; three rivets, as FJ2012 counts them; the cross pin and the pillars' pins
  drawn in their holes; "ME" engraved where the 2021 text puts it, though the Strap hides it
  (owner, 2026-12-11, step 36). The arbor is classed as surviving, with the rest of Fragment D;
  it was hypothetical with the other arbors. `FragmentDTests` and `StrapHoleTests` hold the fit;
  the Strap's hole follows r1's place.
  Checked in step 51 on [F2021-SI Fig. S13]'s CT slices, scaled by gear 63's 16.9 mm tips: the
  square agrees (3.5 ± 0.2, `FragmentACTReadingsTests`); the round is 4.6 ± 0.3 and the rivets
  11.9 mm out and about 2.0 across, against Fig. S14's 11.0 and 1.1, so step 52 redrew them,
  a scaled slice outranking a render (`CTRedrawsTests`). With the round at 4.6 the square's
  corners stand past it, as on the slices: `FragmentDTests` holds the square narrower across its
  flats, no longer its corners inside the round. The cross pin has no scaled view.
- **Mercury's arbor fixed, its gears on a pipe,** as F2021-SI §6.2.8 has it, not the arbor turning
  with its gears as from step 7c to 16a (step 16b).
- **The Strap 25.3 mm wide,** the D-plate's measured width, which F2021-SI calls
  "commensurate with the assumed width of the Strap, based on the separation of the short
  pillars" [F2021-SI p.36]. The surviving pair on Fragment A's CT is closer: 12.6 mm between
  centers, about 17.4 mm across their outer faces, and not laid out as two corners of a Strap end
  (step 51). Kept at 25.3, with the pillars standing inside its outline, since the D-plate
  soldered to it is that wide and the 2021 gears under it are laid out for it (recommended,
  owner OK'd, 2026-12-12, step 52).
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
