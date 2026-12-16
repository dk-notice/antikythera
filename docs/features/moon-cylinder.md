# The Moon phase cylinder

## What it does

Draws the Moon's indicator at the center of the front dial: a shallow bronze drum on the end of
the central arbor, the size of the piece that survives in Fragment C, with the half-silver phase
sphere at its edge and the Moon pointer fixed to its rim. The Earth's dome stands on its face. It
turns with the Moon, and the phase device turns the sphere. The sphere is carried in one of two
ways:

- **A rod across the front** (the default): as the 2021 model's pictures draw it [F2021 Figs. 6f,
  7], the sphere stands on the drum's face and a rod runs to it from under the dome.
- **An arbor behind the disc** (a setting): as Wright found the piece in Fragment C [W2006], the
  sphere sits in a hole at the drum's edge and its arbor is hidden behind the disc.

![The Moon phase cylinder with the rod across its front](moon-cylinder.png)

*205 BC June 3, a waxing crescent, the default: the drum with the Earth's dome on it, the rod
from under the dome to the phase sphere on the face, mostly dark, and the Moon pointer leaving the
rim along the same radius. The rod is pale, as every hypothetical part. From the window
(`--control --defaults --credit off`, `date -204-06-03T06:00`, `view front`, `camera 35 -5 170 12 0 30`,
`capture`), scaled to 1400 × 831.*

![The same with the dome hidden](moon-cylinder-rod.png)

*The dome hidden: the crown gear q1 comes up through its hole in the disc and turns the rod.
(The same, after `plates back,front,circular,display,main,case,cylinder`.)*

![The cylinder as Fragment C has it](moon-cylinder-wright.png)

*The setting: the sphere in its hole at the edge, nothing on the face but the dome. (The first
picture's recipe, after `moon-cylinder wright`.)*

![The cylinder from behind](moon-cylinder-behind.png)

*The setting from behind, with everything else hidden: the rim, the part-circle spacer, b0 on the
mean Sun's tube meshing the crown gear q1, and the sphere's arbor running out between its two
cheeks to the sphere. (The same window after `parts only Moon phase cylinder, Moon phase
cylinder spacer, b0, q1, Moon phase sphere arbor, Moon phase sphere, mean Sun output tube` and
`camera 200 25 120 0 -8 30`, scaled to 1000 × 593.)*

## How to use it

It is drawn by default and hidden by its own plates entry (View → Plates → Moon phase cylinder;
`cylinder` in `--plates`); the Moon pointer and the phase sphere stay either way. The arrangement is the Settings
panel's "Moon phase cylinder" group, under Alternative reconstructions, and it is kept between
launches:

```
.build/release/Antikythera --moon-cylinder wright      # the window, --render, --video, --connections, --train on its own
scripts/control.sh moon-cylinder wright                # reply: moon-cylinder Fragment C, the sphere's arbor behind the disc (Wright 2006)
scripts/control.sh moon-cylinder 2021                  # reply: moon-cylinder 2021 model, the sphere's rod across the front
```

To see inside it:

```
.build/release/Antikythera --render behind.png --date -204-06-03T06:00 --view back --plates cylinder --moon-cylinder wright \
  --parts "only Moon phase cylinder,Moon phase cylinder spacer,Moon pointer,Moon phase sphere,Moon phase sphere arbor,q1,b0,central arbor"
.build/release/Antikythera --render cut.png --date -204-05-12T13:21 --view side --cutaway half --plates front,display,dome,cylinder
```

In a window, `scripts/control.sh parts only …` does the same ([single-parts.md](single-parts.md)).
Leaving `dome` out of `--plates` hides the Earth's dome, so q1 shows where it comes through the
disc. Leaving `cylinder` out (View → Plates → Moon phase cylinder) hides the drum, its spacer
and the dome on it, so b0, q1 and the phase gearing under the disc show, turning; the Moon
pointer, the phase sphere and its rod or arbor stay. The phase gearing is a setting
([moon.md](moon.md)).

The gearing under the disc, with the cylinder hidden (the dome stands on the cylinder, so it
goes too):

```
.build/release/Antikythera --render gearing.png --date -204-06-03T06:00 --view front --plates front,back,circular,display,main,case
```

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

**The 2021 pictures** draw the same piece differently: a rod about 3.7 mm across from under the
dome to a sphere on the drum's face, 28.8 mm out on a drum 68.5 mm across ([F2021 Fig. 7],
measured by eye at 7.9 pixels a millimeter from the dome's 12 mm radius), and no hole, cheeks or groove.
[F2021 Fig. 6f] shows the rod from the side, thinner (about 2 mm) and lifted off the face. The
2021 text describes neither.

**In both arrangements** (`FrontDialLayout`, "The Moon phase cylinder"; `MoonCylinderShape`):

- **The disc faces the front and the rim stands back towards the dial,** as in Wright's
  reconstruction [W2006 Figs. 10, 11]. The disc is 1.26 mm thick: Carman & Di Cocco's 1.4 mm on
  the CT times the 0.9 of their note 8 [CDC2016 §1, note 8], as every size of theirs drawn here is.
- **The squared hole** sits on the central arbor's squared end, which stands 0.5 mm proud of the
  disc under the dome. Corner to corner the hole is 3.8 mm; the arbor is 4.2 mm across. Its sides
  are turned 19.5° from the sphere's radius, clockwise seen from the front [CDC2016 §1], and the
  arbor's squared end with them.
- **q1,** the crown gear, turns in a rectangular hole in the disc and comes up through it, its
  teeth on a band 1.89 mm wide (the contrate's 11.2 and 7 mm across, times 0.9 [CDC2016 §1]). b0,
  on the mean Sun's tube, meshes the band's outer part from below, its middle 0.5 mm in from q1's
  tips, inside the drum ([front-gearing.md](front-gearing.md)). The sphere's arbor reaches 0.72 mm
  out of q1's back towards the center (0.8 × 0.9 [CDC2016 §1]).
- **The phase sphere** is 25.2 mm from the axis, and turns about its arbor by the Moon's phase
  ([front-dial.md](front-dial.md)).
- **The Moon pointer** is a bar from the middle of the rim's wall out to the zodiac, along the
  sphere's radius, its front face 0.02 mm behind the disc's.
- **The spacer** on the disc's back is lost; the solder that held it survives as a part-circular
  trace [F2021-SI §5.5.2, Fig. S16d]. It is drawn where Carman & Di Cocco measured the trace,
  times 0.9: a part-circle 12.8 to 14.8 mm in radius about a point 3.8 mm out towards the sphere,
  open 41.5° either side of the sphere's radius, where the arbor runs when it is behind the disc
  [CDC2016 §1]. It reaches past the rim to 0.02 mm above the part below, the Dragon Hand by
  default.
- **The Earth's dome** stands on the disc's face over q1: a half sphere 12 mm in radius on a
  1 mm collar, as [F2021 Fig. 6f] draws it from the side ([ring-markings.md](ring-markings.md)).
- **Mercury's ring** reaches in to 30.1 mm, just outside the drum. Its stone and marks stay on
  the band measured on [F2021 Fig. 7], 34.5 to 38.9 mm.

**With the rod across the front** (the default, `ReconstructionOptions.MoonCylinder.rodOnFront`):

- **The face is plain** round the dome: only the squared hole and q1's hole, both under the dome.
- **The rod** is 3.7 mm across and runs from q1 to the sphere's center, its middle 2.59 mm above
  the disc's front face, so it clears the face by 0.74 mm. It is the sphere's arbor: q1 is fixed on it.
- **The rod's middle, and q1 on it, stand 3.85 mm above the disc's inside face**
  (`FrontDialLayout.phaseRodRise`), with b0 below: as high as b0 can go and still turn 0.3 mm
  under the disc. q1 still passes down through its
  hole to b0.
- **The sphere stands on the face,** its lowest 0.41 mm inside the disc (no seat is cut): 25.2 mm
  out, where Fig. 7's 28.8 mm falls when its 68.5 mm drum is scaled to 60 mm.

**With the arbor behind the disc** (`--moon-cylinder wright`, `.arborBehind`):

- **The round hole** at the edge, 7.6 mm across, touches the rim's inner face; the sphere is
  centered in it, so a little more than half of it shows above the disc.
- **The sphere's arbor,** 1.53 mm across (1.7 × 0.9 [CDC2016 §1]), runs from q1 out to the
  sphere's center between the two cheeks, its middle 0.19 mm in front of the disc's inside face,
  in its groove (none drawn), so the cross-pin passes 0.1 mm over it (`phaseArborSunk`, chosen).
- **The cheeks** stand at Wright's 2.5 mm apart [W2006 p.326], with Carman & Di Cocco's sizes
  times 0.9 [CDC2016 §1]: each 2.88 mm wide and 1.08 mm high, from 9.0 to 18.0 mm out, ending
  in a holder 2.61 mm high and 3.3 mm long (their 3.96, cut 0.1 mm short of Wright's smaller
  sphere hole, chosen), 0.54 mm narrower on the arbor's side. The cross-pin,
  0.63 mm across, goes through the holders 0.99 mm from the disc, 1.89 mm past the holders'
  start, through a piece between them over the arbor.

**With Carman & Di Cocco's phase gearing** (`--moon-phase carman-di-cocco`, in either
arrangement): b0 is not drawn, q1 is turned round in its hole, and three hypothetical gears
take b0's place ([moon.md](moon.md#how-it-works)). They lie under the disc with the rod on the
front and, with the arbor behind, between q1's edge and the rim's edge, 0.1 mm from q1's and
0.29 mm from the rim's. Their stud stands in the spacer's opening.

**Depths.** The rim is the lowest of the Moon's parts. It stands 0.3 mm above the golden sphere,
or above the Dragon Hand or the lunar-day pointer when they are fitted
(`FrontDial.moonReach`, `FrontDial.lifts`). With the Dragon Hand (the default) the disc's face is
17.4 mm in front of the Dial Plate and the dome's top 30.4 mm.

**Evidence.** The cylinder is drawn as surviving in both arrangements: the piece and its size
are Fragment C's. The spacer, the pointer and the sphere are reconstructed, the dome hypothetical.
The arbor behind the disc ("Moon phase sphere arbor") is reconstructed; the rod across the front
("Moon phase sphere rod") is a part of its own, hypothetical, since the fragment has the arbor's
groove behind the disc and nothing on the front ([evidence-view.md](evidence-view.md)).

## Files

- In Mechanism: the setting in `ReconstructionOptions`, the sizes in `FrontDialLayout`, the parts'
  entries and evidence classes in `Connections` and `Evidence`, and the Moon's train, ending in the
  pointer and the sphere, in `Trains`. Shaped by `MoonCylinderShape` and `SphereShape` (the dome
  with its collar), in Geometry; placed, with the depths, by `FrontDial`, and anchored in the
  exploded view by `ExplodedView`, in Scene; the setting taken and kept by `LaunchOptions`,
  `ControlCommand`, `Viewer`, `SettingsPanel` and `SavedSettings`, in App.
- Tests: `FrontDialStackTests` (the stack under and inside the drum), `PhaseDeviceTests` (q1, b0
  and the rod), `FrontDialShapeTests`, `CutawayTests`, `GearLabelTests`, `ExplodedViewTests`, and
  the settings' `SettingsPanelTests`, `SavedSettingsTests`, `ControlChannelTests` and
  `LaunchOptionsTests`.

## Known limits

- **The cheeks' size and place, the disc's thickness and the spacer's size are chosen.** Wright's
  sketch of the piece [W2006 Fig. 8] has more dimensions than his text; they weren't read from it.
- **q1 has 20 teeth,** the 2021 model's count; Wright estimated about 24 [W2006 p.327].
- **With the arbor behind the disc, no groove is drawn for it:** it overlaps the disc's inside
  face by its radius.
- **With hypothetical parts hidden, the rod goes too,** and q1 and the sphere are left on
  nothing: `--connections` marks both "held only by a hypothetical part"
  ([evidence-view.md](evidence-view.md)).
- **The rod passes through the dome's wall** with no notch cut for it, and nothing holds its
  outer end; [F2021 Fig. 6f] draws a small lug by the sphere, which isn't drawn.
- **The sphere on the face has no seat cut:** its lowest 0.41 mm overlaps the disc, because the
  disc is 1.26 mm thick while b0's mesh, and so the rod's height, are unchanged (recommended,
  owner OK'd, 2026-12-12).
- **The rod's thickness is Fig. 7's,** 3.7 mm; Fig. 6f draws it nearer 2 mm.
- **Nothing holds the cylinder on the arbor** but the squared end; Wright's model has a cotter.
- **Seen at a low angle, the gearing shows under the rim:** the drum's rim stands 8.5 to 10.7 mm above
  the rings (9.6 mm with the Dragon Hand), and nothing fills the middle below it.
- **Four of Carman & Di Cocco's measurements are not drawn** [CDC2016 §1]: q1 about 4.7 mm
  deep in all, its window in the disc (four parts, the arbor's among them), the slot across the
  arbor, and its collar and keeper pipe (not drawn: the design locked, owner, 2026-12-12).
- **In the exploded view b0, or Carman & Di Cocco's gears, stay inside the drum,** since they stand inside its depth
  ([exploded-view.md](exploded-view.md)).

## Decisions

- Twelve sizes are Carman & Di Cocco's CT measurements of the piece [CDC2016
  §1] times the 0.9 of their note 8, not chosen: the disc's thickness, the squared hole's 19.5° turn, the
  cheeks' width, height (with their holders), place along the arbor and cross-pin, the spacer's
  radii, center and opening, the arbor's tip beyond q1, the sphere's arbor, and q1's band of
  teeth. Not taken (the design locked since, owner, 2026-12-12): q1 about 4.7 mm deep in all, its window in the disc, the
  arbor's slot, its collar and pipe (recommended, owner OK'd, 2026-12-12;
  `PublishedSizesTests/theMoonCylinderIsCarmanAndDiCoccos`; the comparison is in
  `docs/testing.md`, "The parts audit").
- b0 meshes q1's wider band 0.5 mm in from q1's tips, not the band's middle,
  so the rod on the front keeps its rise (3.85 mm above the inside face), its clearance over the
  thicker disc 0.74 mm; the sphere on
  the rod sits 0.41 mm into the face (recommended, owner OK'd, 2026-12-12, step 50).
- The cylinder at Wright's 60 mm and 6.3 mm, not IAM2016's 65 and 7 or the 69 mm of the 2021
  pictures (owner, 2026-12-10).
- The sphere's arbor behind the disc, in its groove between the cheeks, as Wright describes the
  fragment; the 2021 pictures draw a rod across the disc's front, which their text doesn't
  mention. The cited paper's words outrank a render (recommended, owner OK'd, 2026-12-11).
  The 2021 look is the default and Wright's arrangement a setting (owner, 2026-12-11).
- The default follows the 2021 pictures for this part, where the reference-set rule
  otherwise doesn't copy a render for a shape the text doesn't describe (step 42's rays, disc
  and four arms are the other exceptions: [research.md](../research.md#the-reference-set-which-source-settles-a-part)): no other model shows
  the cylinder Wright's way, and the 2021 look is what people know (owner, 2026-12-11, step 41).
  The drum stays Fragment C's 60 mm in both.
- With the rod on the front: the sphere at 25.2 mm, not Fig. 7's 28.8 mm, which would hang
  1.8 mm over the 60 mm drum's edge; q1 moved up under the dome to drive the rod, b0 with it;
  the dome's plates entry still hides only the dome; the rod classed hypothetical, the drum
  still surviving (recommended, owner OK'd, 2026-12-11, step 41).
- The rod rises `phaseRodRise`, set by b0 keeping a gap under the disc
  (`FrontDialStackTests/b0ClearsTheHubsBelowIt`,
  `rodOnTheFrontClearsTheFaceAndCarriesTheSphereOnIt`): a change to b0's or q1's size moves the
  sphere against the face.
- The Moon pointer fixed to the rim and the sphere at the edge (in the edge hole, with the arbor
  behind the disc) [F2021-SI pp.8–9; W2006 p.328].
- Mercury's ring widened inward to meet the 60 mm drum, its stone and marks left where Fig. 7
  has them, not a 4.4 mm open slot round the drum (owner, 2026-12-11, step 40).
- The spacer between the cylinder and the Dragon Hand (owner, 2026-12-11), a hair above the part
  below it: the one place on the front where a part stands closer than the 0.3 mm gap.
- The cylinder has its own plates entry, `cylinder`, shown by default (owner, 2026-12-15):
  hidden, it takes its spacer and the dome standing on it, never leaving the dome floating, and
  leaves the pointer, the sphere with its rod or arbor, and the phase gearing, so the gearing
  can be watched (`PhaseDeviceTests/hidingTheCylinderShowsThePhaseGearing`). The `dome` entry
  hides only the dome.
- The Moon's parts hang from `FrontDial.cylinderBack`, the disc's inside face, down to
  `moonReach`, the rim (the sphere's arbor is `phaseAxleMiddle`, 0.19 mm in front of that face
  (`phaseArborSunk`) or, as the rod, 3.85 mm above it); a new part inside the drum must stay above the rim's edge, and a change
  to the stack below must keep `FrontDialStackTests` passing. Carman & Di Cocco's gears are the
  tightest fit: 0.1 mm under q1's edge and 0.29 mm above the rim's (`MoonPhaseAnomalyTests/gearsFitInsideTheCylinder`;
  their decisions are in [moon.md](moon.md)).
