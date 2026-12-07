# The Circular Plate and the true Sun

## What it does

Draws the Circular Plate on b1's long pillars and the true Sun's gearing on it, as the 2021 model
has it [F2021-SI §6.3, Fig. S23; F2021 Fig. 6]: the fixed 56 at the center, riveted to a fixed
sub-plate; the 52 and the true Sun's 56, which the plate carries round it; behind the plate, the
true Sun's pin and the follower that tracks it and turns the true Sun's ring. The nested output
tubes run from their followers (the Date tube from the plate's front) to their rings, the Date tube outermost. Mars's,
Jupiter's and Saturn's trains come in step 7e.

![The Circular Plate at the epoch, front plate hidden](circular-plate.png)

Front to back, from the Front Plate:

| Depth | Parts | Thickness |
|---|---|---|
| sub-plate | fixed, against the Front Plate's back face; 13.5 mm radius, hole radius 9.0 mm | 1.9 mm |
| front layer | the fixed 56 (center), the 52, the true Sun's 56 | 1.3 mm |
| the Circular Plate | on the long pillars' shoulders, 27.5 mm in front of b1 | 2.0 mm |
| layers 5 to 3 | empty until step 7e | 1.3 mm each |
| layer 2 | the crank on the true Sun's arbor, carrying the pin | 1.0 mm |
| layer 1 | the true Sun's follower | 0.8 mm |
| the Strap | | 1.6 mm |

The front layer starts 0.3 mm in front of the plate. The five layers share the 9.7 mm between the
Strap and the plate [F2021-SI §6.2.2], 0.53 mm apart.

## How to use it

The Circular Plate is a plate like the front and back ones: shown by default, hidden by leaving it
out of the plates list. Everything else on this page (the gears, the sub-plate, the arbors, crank, pin, follower and tubes) is drawn either way.

```
.build/release/Antikythera --render plate.png --date -204-05-12T13:21 --view front --plates back,circular
.build/release/Antikythera --render gearing.png --date -204-05-12T13:21 --view front --plates back
scripts/control.sh plates back,circular     # in a window started with --control
scripts/control.sh camera 20 -30 300        # three quarters from above
```

View → Plates has a checkbox for it.

## How it works

**The true Sun's train.** The plate turns with b1, once a year. The fixed 56 stands still, so
relative to the plate it goes back one turn a year. The 52 turns 56/52 the other way, and the
true Sun's 56 turns back again by 52/56: −1 turn a year relative to the plate, none at all seen
from outside. So the true Sun's 56 keeps one direction in space all year, which is the 2021
model's period relation (1, 1) [F2021-SI Fig. S23]. `FrontGearing` holds the three gears with
their turns relative to b1, like the gears between b1 and the Strap.

**The pin and follower.** The true Sun's arbor runs back through the plate to a crank. The crank's
pin stands 1/24 of the gear's distance from the center away from the gear's axis: Hipparchos'
eccentricity [Almagest III.4], 1.72 mm. Since the gear keeps its direction, the pin always points
the same way from its axis: towards the solar apogee (65.5°), turned as far as the gear's axis
stands from the Date pointer on b1. The axis goes round with the mean Sun, so the pin is the Sun
on Hipparchos' eccentre, turned by that same fixed angle. A slotted follower pivoted on the center
points at the pin, and its tube turns the true Sun's ring. This is the drawn form of what `Sun`
computes ([sun-and-calendar.md](sun-and-calendar.md)).

**Where the gears stand.** No paper gives the places. They are measured on F2021 Fig. 6a: all
three gears come out at about module 0.5 (tip radii 14.2, 12.8 and about 14 mm against the
plate's 65 mm). The true Sun's 56 stands 41.2 mm out. The 2021 model lines its outputs up with
b1's spokes for calibration [F2021-SI p.51], so the true Sun's 56 is put on Spoke D's line. The
52 stands where it meshes both 56s, on the clockwise side as Fig. 6a draws it, at the same 0.25 mm
allowance as every other mesh. Saturn's 61 will ride on the 52's arbor behind the plate (step 7e).

**The sub-plate** holds the fixed 56 and is the bearing for the Date tube [F2021-SI p.50]. Its
radius is the 56's root circle, so the 52 passes clear of it as the plate carries it round. The
fixed 56 is a solid ring with a hole of 9.0 mm radius, big enough for every output tube.

**The tubes.** The Circular Plate's outputs nest outside Venus's in the order of the rings: the
true Sun's, Mars's, Jupiter's and Saturn's, then the Date tube, fixed to the plate's front, whose
outside is the output system's 8.8 mm radius [F2021-SI p.19]. They are spread evenly from Venus's
3.9 mm to 8.8 mm, 0.98 mm apart. The true Sun's tube starts at its follower, the Date tube at the
plate's front face, and each runs to its ring's disc. Mercury's and Venus's tubes now run on from
the Strap to their rings too.

## Files

- `Sources/Mechanism/FrontGearing.swift`: the fixed 56, the 52 and the true Sun's 56, their turns
  and meshes.
- `Sources/Mechanism/CircularPlateLayout.swift`: the plate's depths, the front layer, the
  sub-plate, the five layers behind the plate, the axes, the arbors, the crank, pin and follower,
  the tubes.
- `Sources/Mechanism/FrontGearAngles.swift`: `trueSunPin`, `trueSunFollower`.
- `Sources/Mechanism/FrontGearLayout.swift`: the Circular Plate's gears' axes and depth, through
  `CircularPlateLayout`.
- `Sources/Geometry/GearShape.swift`: the fixed 56 drawn as a solid ring round its hole.
- `Sources/AntikytheraApp/CircularPlate.swift`: draws the plate, the sub-plate, the arbors, the
  crank, pin and follower, and the true Sun's and Date tubes. `FrontGearTrains.swift` draws the
  three gears.
- `Sources/AntikytheraApp/Plate.swift`: `circular` in the plates setting.

## How it was checked

- `FrontGearingTests/trueSunPinGearKeepsItsDirection`: the true Sun's 56 turns −1 relative to b1,
  as `Sun.pinGearTurnsPerYear` has it, and stands at the same angle at 61 dates from 500 BC to
  about AD 2065.
- `FrontGearingTests/trueSunFollowerPointsWhereThePointerDoes`: at those dates the follower,
  worked out from where its pin is, keeps the same angle to the true Sun's pointer within 1e-6°.
- `FrontGearingTests/fixedGearsDontTurn` covers the fixed 56.
- `CircularPlateLayoutTests`: the true Sun's 56 on Spoke D at 41.2 mm, with the 52 clockwise of
  it; the front layer and sub-plate between the plate and the Front Plate, the five layers in the
  9.7 mm; the pin inside the follower's slot and the follower within asin(1/24) of its gear's
  direction at 401 dates; nothing touching what it shouldn't at those dates (gears, arbors, sub-plate, crank, pin, follower, tubes, the long pillars and their
  tenons, the short pillars' tenons above the Strap); everything inside the plate's edge.
- `FrontGearLayoutTests/meshingGearsAreTheirPitchRadiiApart` and `FrontGearMeshTests` cover the
  two new meshes.
- `ControlChannelTests/platesCommandShowsAndHidesThePlates`: all three plates shown at first;
  hiding the Circular Plate from the front changes the frame.
- Four reference pictures re-approved (owner, 2026-12-07): the tubes at the front's center, and
  the plate showing pale through the back's spiral slots.
- The pin set on the wrong side of its gear (180° off) failed
  `trueSunFollowerPointsWhereThePointerDoes`, the pointer wandering 6.3° from its follower
  (one-off, step 7d).
- Looked at, in the window over the control channel: from the front and three quarters above with
  the plate shown and hidden, edge on, and at 2000 March 20 (one-off, step 7d).

## Not checked

- The gears' places against the 2021 model's own 3D model, which isn't published: only F2021
  Fig. 6a, a perspective render, was measured.
- That step 7e's trains fit around the 52 as placed here.

## Known limits

- Mars's, Jupiter's and Saturn's trains and tubes aren't drawn yet (step 7e): their rings have
  nothing turning them, and layers 3 to 5 behind the plate are empty.
- The sub-plate sits in the Dial Plate's cutout (66.5 mm radius) with nothing fixed holding it: the paper
  doesn't say how it is fixed behind the Front Plate.
- No holes are cut in the plate for the arbors or the pillars' tenons; the rivets aren't drawn.
- The true Sun's pin is on a crank whose size is chosen; F2021 Fig. 6c shows a pin on the arbor's
  end without giving sizes.

## Decisions

- **Gear places measured on F2021 Fig. 6a,** module 0.5 for all three gears and the true Sun's 56
  41.2 mm out, fitted to the 0.25 mm mesh allowance (step 7d).
- **The true Sun's 56 on Spoke D's line,** since the 2021 model lines the outputs up with the
  spokes [F2021-SI p.51]; which spoke is chosen, Fig. 6 showing none (step 7d).
- **The Circular Plate is a plate in the plates setting,** shown by default, so the gearing on b1
  can still be seen (owner, 2026-12-07).
- **The tubes spread evenly from Venus's 3.9 mm to the Date tube's 8.8 mm** [F2021-SI p.19], 0.98
  mm apart, where 7c's are 0.6 mm apart (step 7d).
- **Split from the superior planets** (owner, 2026-12-07): the 52 is placed here, so step 7e
  builds Saturn's train around it rather than moving it.
