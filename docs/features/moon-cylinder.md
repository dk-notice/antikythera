# The Moon phase cylinder

## What it does

Draws the Moon's indicator at the center of the front dial as the piece that survives in
Fragment C: a shallow bronze drum on the end of the central arbor, with the half-silver phase
sphere in a hole at its edge and the Moon pointer fixed to its rim. The Earth's dome stands on its
face. It turns with the Moon; inside it, the phase device turns the sphere.

![The Moon phase cylinder on the front dial](moon-cylinder.png)

*205 BC June 3, a waxing crescent: the drum with the Earth's dome on it, the phase sphere in its
hole at the edge, mostly dark, and the Moon pointer leaving the rim along the same radius.*

![The cylinder from behind](moon-cylinder-behind.png)

*The same from behind, with everything else hidden: the rim, the part-circle spacer, b0 on the
mean Sun's tube meshing the crown gear q1, and the sphere's arbor running out between its two
cheeks to the sphere.*

## How to use it

It is always drawn, with the Moon pointer and the phase sphere. To see inside it:

```
.build/release/Antikythera --render behind.png --date -204-06-03T06:00 --view back --plates none \
  --parts "only Moon phase cylinder,Moon phase cylinder spacer,Moon pointer,Moon phase sphere,Moon phase sphere arbor,q1,b0,central arbor"
.build/release/Antikythera --render cut.png --date -204-05-12T13:21 --view side --cutaway half --plates front,display,dome
```

In a window, `scripts/control.sh parts only …` does the same ([single-parts.md](single-parts.md)).
Leaving `dome` out of `--plates` hides the Earth's dome, so q1 shows where it comes through the
disc. The phase gearing is a setting ([moon.md](moon.md)).

## How it works

**What survives** [W2006 pp.326–328; IAM2016 §3, pp.73–74; F2021-SI pp.8–9, §5.5.2]:

| Part | Size | Source |
|---|---|---|
| The disc | about 60 mm across | [W2006 p.326] |
| The raised rim | about 6.3 mm high | [W2006 p.326] |
| The rim's wall | 1 mm thick | [IAM2016 §3, p.73] |
| The squared hole at the center | 2.7 mm a side | [W2006 p.326] |
| The round hole at the edge, touching the rim's inner face | 7.6 mm across | [W2006 p.326] |
| Two cheeks between the holes, with a cross-pin | 2.5 mm apart | [W2006 p.326] |
| The phase sphere (lost) | about 6 mm | [F2021-SI p.8] |

IAM2016 gives the same piece, its "Moon Casing", as 65 mm across with a wall standing 7 mm;
Wright's sizes are the ones built, since W2006 is the paper F2021 cites for the device. The 2021
pictures draw the drum larger, about 69 mm across on [F2021 Fig. 7].

**As drawn** (`FrontDialLayout`, "The Moon phase cylinder"; `MoonCylinderShape`):

- **The disc faces the front and the rim stands back towards the dial,** as in Wright's
  reconstruction [W2006 Figs. 10, 11]. The disc is 1.0 mm thick (chosen: the wall's).
- **The squared hole** sits on the central arbor's squared end, which stands 0.5 mm proud of the
  disc under the dome. Corner to corner the hole is 3.8 mm; the arbor is 4.2 mm across.
- **q1,** the crown gear, turns in a rectangular hole in the disc and comes up through it. b0, on
  the mean Sun's tube, meshes it from below, inside the drum
  ([front-gearing.md](front-gearing.md)).
- **The sphere's arbor** runs from q1 out to the sphere's center, half sunk in the disc's inside
  face, between the two cheeks. The cheeks are 1.5 mm thick, 2.0 mm high and 6 mm long (chosen),
  with a pin across them and a small piece between them over the arbor.
- **The phase sphere** is centered in the round hole, 25.2 mm from the axis, so half of it shows
  above the disc. It turns about the arbor by the Moon's phase ([front-dial.md](front-dial.md)).
- **The Moon pointer** is a bar from the middle of the rim's wall out to the zodiac, along the
  sphere's radius, its front face flush with the disc's.
- **The spacer** on the disc's back is lost; the solder that held it survives as a part-circular
  trace round the axis [F2021-SI §5.5.2, Fig. S16d]. It is drawn as a part-circle 10.5 to 12.5 mm
  from the axis, open for a quarter turn where the arbor runs (sizes chosen, by eye from Wright's
  model [W2006 Fig. 11]). It reaches past the rim to 0.02 mm above the part below, the Dragon
  Hand by default.
- **The Earth's dome** stands on the disc's face over q1: a half sphere 12 mm in radius on a
  1 mm collar, as [F2021 Fig. 6f] draws it from the side ([ring-markings.md](ring-markings.md)).
- **Mercury's ring** reaches in to 30.1 mm, just outside the drum. Its stone and marks stay on
  the band measured on [F2021 Fig. 7], 34.5 to 38.9 mm.

**Depths.** The rim is the lowest of the Moon's parts. It stands 0.3 mm above the golden sphere,
or above the Dragon Hand or the lunar-day pointer when they are fitted
(`FrontDial.moonReach`, `FrontDial.lifts`). With the Dragon Hand (the default) the disc's face is
15.1 mm in front of the Dial Plate and the dome's top 28.1 mm.

**Evidence.** The cylinder is drawn as surviving; the spacer, the pointer, the sphere and its
arbor as reconstructed; the dome as hypothetical ([evidence-view.md](evidence-view.md)).

## Files

- `Sources/Mechanism/FrontDialLayout.swift` ("The Moon phase cylinder", "The phase device in the
  cylinder", "The Earth's dome"), `Connections.swift`, `Evidence.swift` (`moonCylinder`,
  `moonCylinderSpacer`), `Trains.swift` (the Moon's train ends in the pointer and the sphere)
- `Sources/Geometry/MoonCylinderShape.swift`, `SphereShape.swift` (`dome`, with its collar)
- `Sources/AntikytheraApp/FrontDial.swift` (the depths; the cylinder, spacer and arbor's end
  drawn with the central parts), `ExplodedView.swift` (`anchors`)
- `Tests/AppTests/FrontDialStackTests.swift`, `PhaseDeviceTests.swift`, `CutawayTests.swift`,
  `GearLabelTests.swift`, `ExplodedViewTests.swift`;
  `Tests/GeometryTests/FrontDialShapeTests.swift`

## Known limits

- **The cheeks' size and place, the disc's thickness and the spacer's size are chosen.** Wright's
  sketch of the piece [W2006 Fig. 8] has more dimensions than his text; they weren't read from it.
- **q1 has 20 teeth,** the 2021 model's count; Wright estimated about 24 [W2006 p.327].
- **The sphere's arbor has no groove drawn:** it overlaps the disc's inside face by its radius.
- **Nothing holds the cylinder on the arbor** but the squared end; Wright's model has a cotter.
- **Seen at a low angle, the gearing shows under the rim:** the drum's rim stands 6.5 to 8.7 mm above
  the rings (7.6 mm with the Dragon Hand), and nothing fills the middle below it.
- **In the exploded view b0 stays inside the drum,** since their depths overlap
  ([exploded-view.md](exploded-view.md)).

## Decisions

- The cylinder at Wright's 60 mm and 6.3 mm, not IAM2016's 65 and 7 or the 69 mm of the 2021
  pictures (owner, 2026-12-10, step 30; built in step 40).
- The sphere's arbor behind the disc, in its groove between the cheeks, as Wright describes the
  fragment; the 2021 pictures draw a rod across the disc's front, which their text doesn't
  mention. The cited paper's words outrank a render (recommended, owner OK'd, 2026-12-11,
  step 40). On seeing it the owner chose the 2021 look for the default and this arrangement
  for a setting (owner, 2026-12-11): step 41 in `docs/plan.md`.
- The Moon pointer fixed to the rim and the sphere in the edge hole [F2021-SI pp.8–9; W2006
  p.328]. Until step 40 the pointer ran from the center and carried the sphere 20 mm out.
- Mercury's ring widened inward to meet the 60 mm drum, its stone and marks left where Fig. 7
  has them, not a 4.4 mm open slot round the drum (owner, 2026-12-11, step 40).
- The spacer between the cylinder and the Dragon Hand (owner, 2026-12-11), a hair above the part
  below it: the one place on the front where a part stands closer than the 0.3 mm gap.
- The cylinder is always drawn, with the pointer and sphere fixed to it; the `dome` plates entry
  hides only the dome. Until step 40 it hid the flat Moon disc too (step 40).
- The Moon's parts hang from `FrontDial.phaseAxleMiddle`, the disc's inside face, down to
  `moonReach`, the rim; a new part inside the drum must stay above the rim's edge, and a change
  to the stack below must keep `FrontDialStackTests` passing.
