# The Circular Plate, the true Sun and the superior planets

## What it does

Draws the Circular Plate on b1's long pillars and all the gearing on it, as the 2021 model has it
[F2021-SI §6.3, Fig. S23; F2021 Fig. 6]: the fixed 56 at the center, riveted to a fixed
sub-plate; in front of the plate, the 52, the true Sun's 56 and the 64, which the plate carries
round it; behind the plate, the true Sun's pin and the follower that tracks it, and Mars's,
Jupiter's and Saturn's trains, each ending in a pin-and-slot and an output gear at the center. The
nested output tubes run from their followers and output gears (the Date tube from the plate's
front) to their rings, the Date tube outermost. Every part is hypothetical: nothing on the plate
survives.

![The Circular Plate at the epoch, front plate hidden](circular-plate.png)

![The gearing behind the Circular Plate at the epoch, the plate hidden](circular-plate-gearing.png)

Front to back, from the Front Plate:

| Depth | Parts | Thickness |
|---|---|---|
| sub-plate | fixed, against the Front Plate's back face; 13.5 mm radius, hole radius 9.0 mm; its bar (below) in its front 0.7 mm | 1.9 mm |
| front layer | the fixed 56 (center), the 52, the true Sun's 56, the 64 | 1.3 mm |
| the Circular Plate | on the long pillars' shoulders, 27.5 mm in front of b1 | 2.0 mm |
| layer 5 | Jupiter's 45, idler 40 and pin gear 43; Saturn's 61, idler 40 and pin gear 68 | 1.3 mm |
| layer 4 | Saturn's slot gear 86 and output gear 86; Mars's 38, idler 40 and pin gear 71 | 1.3 mm |
| layer 3 | Jupiter's slot gear 65 and output gear 65 | 1.3 mm |
| layer 2 | the crank on the true Sun's arbor, carrying the pin; Mars's slot gear 80 and output gear 80 | 1.0 mm (crank), 1.3 mm (gears) |
| layer 1 | the true Sun's follower | 0.8 mm |
| the Strap | | 1.6 mm |

The front layer starts 0.3 mm in front of the plate. The five layers share the 9.7 mm between the
Strap and the plate [F2021-SI §6.2.2], 0.53 mm apart.

## How to use it

The Circular Plate is a plate like the front and back ones: shown by default, hidden by leaving it
out of the plates list. Everything else on this page (the gears, the sub-plate and its bar, the
arbors, studs, crank, pins, follower and tubes) is drawn either way. From the front, the ring
display covers it all too: the commands below leave `display` out of the list.

```
.build/release/Antikythera --render plate.png --date -204-05-12T13:21 --view front --plates back,circular
.build/release/Antikythera --render gearing.png --date -204-05-12T13:21 --view front --plates back
scripts/control.sh plates back,circular     # in a window started with --control
scripts/control.sh camera 20 -30 300        # three quarters from above
scripts/control.sh plates back              # then:
scripts/control.sh camera -55 20 200        # the layers behind the plate, from the side
```

View → Plates has a checkbox for it.

## How it works

**The true Sun's train.** The plate turns with b1, once a year. The fixed 56 stands still, so
relative to the plate it goes back one turn a year. The 52 turns 56/52 the other way, and the
true Sun's 56 turns back again by 52/56: −1 turn a year relative to the plate, none at all seen
from outside. So the true Sun's 56 keeps one direction in space all year, which is the 2021
model's period relation (1, 1) [F2021-SI Fig. S23]. `FrontGearing` holds the gears with their
turns relative to b1, like the gears between b1 and the Strap.

**The true Sun's pin and follower.** The true Sun's arbor runs back through the plate to a crank.
The crank's pin stands 1/24 of the gear's distance from the center away from the gear's axis:
Hipparchos' eccentricity [Almagest III.4], 1.72 mm. Since the gear keeps its direction, the pin
always points the same way from its axis: towards the solar apogee (65.5°), turned as far as the
gear's axis stands from the Date pointer on b1. The axis goes round with the mean Sun, so the pin
is the Sun on Hipparchos' eccentre, turned by that same fixed angle. A slotted follower pivoted on
the center points at the pin, and its tube turns the true Sun's ring. This is the drawn form of
what `Sun` computes ([sun-and-calendar.md](sun-and-calendar.md)).

**The superior planets' trains** [F2021-SI §4.3.3, Fig. S23]. Each is seven gears: the fixed 56
turns the second gear in front of the plate (the 64 for Mars and Jupiter, the 52 for Saturn);
its arbor carries the third gear behind the plate (38, 45, 61), which turns the pin gear (71, 43,
68) through an idler 40. From the teeth alone, the pin gear turns σ/Y a year relative to the plate,
the planet's period relation: Mars 56·38/(64·71) = 133/284. A pin on it, at the distance d from
its axis, runs in a radial slot in the slot gear (80, 65, 86), whose axis stands the offset o
away [F2021-SI Table S9]: Mars d = 10.00, o = 6.58 mm. The slot gear meshes an equal output gear
at the center, whose tube turns the planet's ring.

Why that is the planet: the output gear turns back, relative to the plate, as far as the slot
gear turns forward, so it points along the plate's turn less the slot's direction. The slot points
along the offset plus the pin's arm, so the output points along the offset turning with the plate
(the Sun) plus the arm, d / o times as long, turning at the planet's own rate round the Sun: the
deferent and epicycle that `Planet` computes ([planets.md](planets.md)). The pin is set on its
gear so that at conjunction it points along the offset, away from the slot gear's axis
(`FrontGearAngles.superiorPinDirection`).

**Studs.** Each pin-and-slot pair turns on a stepped stud fixed to the plate: a hub for the pin
gear, which is the one nearer the plate, and on the hub's end, the offset o away, a stud for the
slot gear. The hub's radius is o plus 1 mm, so the stud fits on it: 7.58 mm for Mars, whose pin
gear is a ring round it, 2.58 and 2.5 mm for Jupiter and Saturn. The pin, d from the hub's axis,
passes outside the hub. Mars's and Jupiter's slot gears are two layers from their pin gears, so
their studs and pins reach across the layer between. The idlers turn on studs from the plate; the
64's and the 52's arbors run back through the plate to the third gears, Mars's 38 and Jupiter's
45 stacked on the 64's.

**Where the gears stand.** No paper gives the places. Measured on F2021 Fig. 6a: the three gears
of the true Sun at about module 0.5 (tip radii 14.2, 12.8 and about 14 mm against the plate's 65
mm), the true Sun's 56 41.2 mm out, the 64 about 30 mm out, 136° anticlockwise of the true Sun's 56.
The 2021 model lines its outputs up with b1's spokes for calibration [F2021-SI p.51], so the true
Sun's 56 is on Spoke D and the slot gears on the others. Seen from the back, Mars, Jupiter and
Saturn follow the true Sun clockwise [F2021-SI p.51; F2021 Fig. 6b], so seen from the front they
are on Spokes C, B and A. Each slot gear stands where it meshes its output gear; each pin gear the
offset o from it, straight out along the spoke, as [F2021-SI Fig. S23a] draws all three; each idler where it meshes both its neighbors. The 52 meshes both 56s on the
clockwise side of the true Sun's 56, as Fig. 6a draws it; the 64 is where it meshes the fixed 56.

**Layers.** The text gives the order of the outputs from the Strap to the plate: the true Sun,
Mars, Jupiter, Saturn [F2021-SI §6.2.3], which is also how the tubes must nest. [F2021 Fig. 6b]
shows each slot gear on the Strap's side of its pin gear. The paper's Supplementary Video S1
builds the plate's gearing up part by part (0:42 to 1:40): each pin gear goes on at the plate,
on a wide hub, and its slot gear on top; Mars's 38 and Jupiter's 45 share one arbor at the plate;
the output gears stack at the center, the largest (Saturn's) first. The video is in perspective:
it shows the order, not which layer each gear stands in. (Its captions "Jupiter" and "Saturn"
appear over the other planet's gears, going by their sizes: the train with the 61 and 68 is
captioned Jupiter.) With the outputs in layers 2, 3 and 4, every pin gear nearer the plate
than its slot gear, and Mars's 38 and Jupiter's 45 in different layers on their shared arbor,
four ways are left to place the pin gears; only the one in the table above fits.

**Modules.** No module is published; [F2021-SI Fig. S23a] draws these gears at about 0.5. The
modules are the largest, in steps of 0.01, that leave every part at least 0.4 mm clear (the
tests check only that nothing touches):

| Planet | Third gear, idler, pin gear | Slot and output gears |
|---|---|---|
| Mars | 0.48 | 0.49 |
| Jupiter | 0.50 | 0.50 |
| Saturn | 0.46 | 0.46 |

The surviving gears run from 0.42 to 0.58 [F2021-SI Table S8]. What keeps Mars's and Saturn's
under 0.5:

- With every gear at 0.5, Saturn's slot gear reaches 0.25 mm past the plate's edge, and Mars's
  38, on the 64's arbor 30.25 mm out, overlaps Saturn's output gear by 1.75 mm in layer 4,
  which they share. As built they pass 0.41 mm apart. The two trade against each other: Mars's
  train at 0.42 would allow Saturn's slot and output gears 0.48.
- Saturn's 61 and 68 share layer 5, their axes 31.2 mm apart once the slot gear is placed: at
  0.46 they pass 0.64 mm apart, at 0.47 they touch.
- Mars's pin gear, out on Spoke C in a layer the crank's gear a1 reaches, must pass inside a1's
  teeth: with Mars's slot and output gears at 0.50 it reaches 0.35 mm past them, at 0.49 it
  passes 0.45 mm inside (`CrankTests/a1ClearsWhatTurnsOnB1`).

**The sub-plate** holds the fixed 56 and is the bearing for the Date tube [F2021-SI p.50]. Its
radius is the 56's root circle, so the 52 and the 64 pass clear of it as the plate carries them
round. The fixed 56 is a solid ring with a hole of 9.0 mm radius, big enough for every output tube,
riveted to the sub-plate by three rivets 11.25 mm out, their low heads (1.6 mm across, 0.15 mm
high) on the 56's back face, 0.15 mm clear of the turning plate.

**The sub-plate's bar** (step 8e, our interpretation): F2021-SI says only that the fixed 56 is
"rivetted to a fixed Sub-Plate (not shown)" behind the Front Plate. Here the Dial Plate's cutout
(66.54 mm) is open for the ring display, so a flat bar, 6.0 mm wide and 0.7 mm thick, lies against
the Front Plate's back face from 12.5 mm out (inside the sub-plate's edge) straight down to 73.0
mm, held by two rivets 70.5 mm out on solid plate, beyond b1's teeth and the Circular Plate. It
passes 0.3 mm over the long pillars' tops, the only parts turning below it that reach that far out
(`CircularPlateLayout.subPlateBar…`). All sizes and the direction are chosen; pale bronze.

**The tubes.** The Circular Plate's outputs nest outside Venus's in the order of the rings: the
true Sun's, Mars's, Jupiter's and Saturn's, then the Date tube, fixed to the plate's front, whose
outside is the output system's 8.8 mm radius [F2021-SI §3.4]. All nine tubes are spread evenly from the
central arbor to 8.8 mm, 0.744 mm apart, and drawn hollow with 0.5 mm walls (chosen): from Venus's 5.08 mm, the true Sun's 5.82,
Mars's 6.57, Jupiter's 7.31, Saturn's 8.06, the Date's 8.8 mm in outside radius. Each starts at its follower or output gear (the Date tube at the
plate's front face) and runs to its ring's hub, where the ring's arms meet (step 28); each output gear is a solid ring round its own
tube. Mercury's and Venus's tubes run on from the Strap to their rings too.

## Files

- `Sources/Mechanism/FrontGearing.swift`: the Circular Plate's gears, their turns and meshes; the
  superior planets' modules and labels (`superiorTrain`).
- `Sources/Mechanism/CircularPlateLayout.swift`: the plate's depths, the front layer, the
  sub-plate, the five layers behind the plate, the axes and layers of every gear, the arbors and
  studs, the true Sun's crank, pin and follower, the slots, the pins' depths, the tubes.
- `Sources/Mechanism/FrontGearAngles.swift`: `trueSunPin`, `trueSunFollower`, `superiorPin`, and
  the slot and output gears' uneven angles.
- `Sources/Mechanism/FrontGearLayout.swift`: the Circular Plate's gears' axes and depths, through
  `CircularPlateLayout`.
- `Sources/Geometry/GearShape.swift`: the fixed 56 and the output gears drawn as solid rings round
  their holes; the slot gears with their slots.
- `Sources/AntikytheraApp/CircularPlate.swift`: draws the plate, the sub-plate, its bar and the
  rivets' heads, the arbors and studs, the crank, the pins, the follower and the tubes. `FrontGearTrains.swift` draws the gears.
- `Sources/AntikytheraApp/Plate.swift`: `circular` in the plates setting.

## How it was checked

- `FrontGearingTests/trueSunPinGearKeepsItsDirection`: the true Sun's 56 turns −1 relative to b1,
  as `Sun.pinGearTurnsPerYear` has it, and stands at the same angle at 61 dates from 500 BC to
  about AD 2065.
- `FrontGearingTests/trueSunFollowerPointsWhereThePointerDoes`: at those dates the follower,
  worked out from where its pin is, keeps the same angle to the true Sun's pointer within 1e-6°.
- `FrontGearingTests/superiorPinGearsTurnAtThePeriodRelations`: each pin gear turns σ/Y relative
  to the plate, the synodic angle's rate reversed; each output gear's mean the reverse.
- `FrontGearingTests/superiorOutputPointsWhereTheRingDoes`: at those 61 dates each output gear,
  worked out from where its pin is in the slot, keeps the same angle to its planet's ring within
  1e-6°, with either planet calibration, faithful or re-anchored.
- `FrontGearingTests/fixedGearsDontTurn` covers the fixed 56.
- `CircularPlateLayoutTests`: the true Sun's 56 on Spoke D at 41.2 mm, with the 52 clockwise of
  it; the 64 30.25 mm out, 136° from it; each slot gear on its spoke, each pin gear the offset o
  from it, straight out along the spoke; the outputs in the order Mars, Jupiter, Saturn from the
  follower, each slot gear on the Strap's side of its pin gear, every module within 0.42 to 0.58
  (`superiorLayersFollowThe2021OrderAtSurvivingSizes`, step 39); each superior pin inside its gear's root circle and in its slot, 0.3 mm short of either
  end, the slot pointing at the pin, the slot inside the teeth and clear of the stud or hub; the
  front layer and sub-plate between the plate and the Front Plate, the five layers in the 9.7 mm;
  the true Sun's pin inside its follower's slot and the follower within asin(1/24) of its gear's
  direction at 401 dates; nothing touching what it shouldn't at those dates (gears, arbors,
  studs, hubs, sub-plate, its bar and every rivet head, crank, pins, follower, tubes, the long
  pillars and their tenons, the short pillars' tenons above the Strap); everything but the bar and
  its rivets inside the plate's edge. `FrontGearLayoutTests/tubesNestRoundTheCentralArborOutToThePublishedRadius`
  covers the nest from the arbor out to 8.8 mm, the Circular Plate's five included. `subPlateIsHeldByItsBar` (step 8e): the bar overlaps the
  sub-plate, lies against the Front Plate's back face, at least 0.5 mm thick and a gap over every
  long pillar's top; its rivets on the bar and on solid plate beyond the cutout, b1's teeth and the
  Circular Plate; the 56's rivet heads 0.1 mm or more clear of the plate, between its bore and root.
  Planting the bar flush on the pillars' tops made it fail (one-off, step 8e).
- `FrontGearLayoutTests/meshingGearsAreTheirPitchRadiiApart` and `FrontGearMeshTests` cover every
  mesh on the plate, the output gears' included.
- `ControlChannelTests/platesCommandShowsAndHidesThePlates`: every plate (the Earth's dome too) shown at first except the two covers;
  hiding the Circular Plate from the front changes the frame.
- Four reference pictures re-approved in step 7d (owner, 2026-12-07), the three front ones again in
  step 8e for the ring display's discs (owner, 2026-12-07) and in step 28 for its open rings; steps 7e and 39 left them unchanged,
  the front plate covering this gearing.
- The pin set on the wrong side of its gear (180° off) failed
  `trueSunFollowerPointsWhereThePointerDoes`, the pointer wandering 6.3° from its follower
  (one-off, step 7d).
- The superior pins' direction set with the synodic angle's sign reversed failed
  `superiorOutputPointsWhereTheRingDoes`: Mars's ring wandered 127° from its output gear,
  Jupiter's 30°, Saturn's 17° (one-off, step 7e).
- Looked at, in the window over the control channel: from the front and three quarters above with
  the plate shown and hidden, edge on, and at 2000 March 20 (one-off, step 7d); the layers behind
  the plate from two sides at the epoch and on 205 BC November 20, the gears turned and the pins in
  their slots (one-off, step 7e).

## Not checked

- The gears' places against the 2021 model's own 3D model, which isn't published: only F2021
  Fig. 6a and 6b, perspective renders, were measured.
- The 2021 model's own modules for the superior planets, and which layer each of their gears
  stands in: not published. Video S1 gives the order only.

## Known limits

- The sub-plate's bar is our interpretation: the paper doesn't say how the sub-plate is fixed
  behind the Front Plate.
- No holes are cut in the Circular Plate or the Sub-Plate for the arbors, studs, the pillars' tenons or the rivets (Part 2);
  only the rivets' heads are drawn, at the back.
- The true Sun's pin is on a crank whose size is chosen; F2021 Fig. 6c shows a pin on the arbor's
  end without giving sizes.
- Calibrating a superior planet by whole teeth re-meshes its pin gear on the original; here the
  pin moves on its gear and the teeth stay put, as for Mercury and Venus.
- Saturn's gears are at module 0.46, Mars's small ones at 0.48 and its slot and output gears at
  0.49, where [F2021-SI Fig. S23a] draws about 0.5 (by eye): Saturn's 86 is 20.2 mm in radius
  to the tips against about 22 there.
- Mars's and Jupiter's pins and slot-gear studs are 3.7 mm long, across a layer: the 2021 model
  may avoid that with layers of its own that the video doesn't show.
- The studs' ends are plain: [F2021 Fig. 6b] and Video S1 draw each ending in a boss with a pin
  across it.

## Decisions

- **Gear places measured on F2021 Fig. 6a,** module 0.5 for the true Sun's three gears and the
  64, the true Sun's 56 41.2 mm out, fitted to the 0.25 mm mesh allowance (steps 7d, 7e).
- **The true Sun's 56 on Spoke D's line,** since the 2021 model lines the outputs up with the
  spokes [F2021-SI p.51]; the spoke is [F2021 Fig. 3f]'s, whose first column carries on Fig. 3e's
  spokes: D the true Sun, C Mars, B Jupiter, A Saturn (step 7d; the figure read on 2026-12-11). Mars, Jupiter and
  Saturn then on Spokes C, B and A, in the paper's order (step 7e).
- **The superior planets' layers follow the 2021 model where Video S1 shows them** (recommended,
  owner OK'd, 2026-12-11, step 39): every slot gear on the Strap's side of its pin gear, the
  outputs Mars, Jupiter, Saturn from the Strap, Mars's 38 and Jupiter's 45 on one arbor at the
  plate. The pin gears' layers (Mars 4, Jupiter and Saturn 5) are chosen: the only way of four
  that fits. Step 7e's layers had Saturn's pair the other way round and needed Mars's train at
  0.38 and Jupiter's slot and output gears at 0.40, below the surviving gears' 0.42.
- **Modules 0.46 to 0.50** (table above), the largest that fit (owner OK'd, 2026-12-11, step 39,
  from a trial; the build then took Mars's slot and output gears from 0.50 to 0.49 so its pin
  gear passes a1). Moving the 52 or the 64 instead would undo the measured places (step 7e).
- **Jupiter's pin gear straight out along Spoke B** (owner, 2026-12-11, step 39), as [F2021-SI
  Fig. S23a] draws it; turned 235° from step 7e until then.
- **Stepped studs** for the pin-and-slot pairs, the pin gear on the hub (step 7e for Mars and
  Jupiter; Saturn's since step 39).
- **The Circular Plate is a plate in the plates setting,** shown by default, so the gearing on b1
  can still be seen (owner, 2026-12-07).
- **The sub-plate held by a bar riveted to the Front Plate's back,** always drawn, pale, as our
  interpretation, not a switch; rivet heads where something is riveted, holes in Part 2 (owner,
  2026-12-07).
- **All nine tubes spread evenly from the central arbor to the Date tube's 8.8 mm** [F2021-SI §3.4],
  0.744 mm apart, hollow with 0.5 mm walls (owner, 2026-12-11, step 38). From step 7d these five
  were spread from Venus's 3.9 mm, 0.98 mm apart, while the inner four stood closer.
- **Split from the superior planets** (owner, 2026-12-07): the 52 was placed in step 7d, and step
  7e built Saturn's train around it rather than moving it.
- On the Circular Plate, `FrontGearing`'s list holds its gears, `CircularPlateLayout` their
  places, layers, studs, the pins, slots and follower and the tubes; a change must keep
  `CircularPlateLayoutTests` passing, the true Sun's follower on its pointer and each superior
  output gear on its ring (`FrontGearingTests/trueSunFollowerPointsWhereThePointerDoes`,
  `superiorOutputPointsWhereTheRingDoes`). The sub-plate's bar is in `CircularPlateLayout`
  (`CircularPlateLayoutTests/subPlateIsHeldByItsBar`, `CircularPlateLayoutTests/nothingCollides`).
