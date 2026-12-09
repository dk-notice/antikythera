# The case

## What it does

Draws the wooden box the plates sit in, and what holds each plate in it, as the evidence gives
it:

- **The box:** four walls, 4 mm thick, round the plates' face. The back plate's back face and the
  front plates' front face are flush with the walls' edges.
- **The back plate:** in a rebate (a step cut along the inside of the walls), resting against a
  ledge in front of it.
- **The Main Plate:** on a wooden batten (strip of wood) under each side edge, fixed to the side
  walls.
- **The Parapegma Plates:** riveted to a wooden rail across the box, behind each plate's edge
  beside the dial.
- **The Dial Plate:** held by four sliding catches, one in each corner. A thumb button on the
  front slides a bolt on the back into a bearing on the back of a Parapegma Plate.
- **The crank:** its axle turns in a hole in the right wall, with the knob outside.

The case is shown by default. Wood survives in Fragments A, F and 14 [FJ2012 §1.4.1; W2006
p.324–325], as do one batten, one catch, one Parapegma Plate bearing and one rivet. The box's
shape is the 2021 model's, and the rails are this project's interpretation.

![The case from the front, with the front plates hidden](case.png)

*From the front, 205 BC August 12, 13:21 UT, with the front plates hidden (`--plates
back,main,circular,display,case`). The rails cross the box above and below the dial; the
battens run down the sides of the Main Plate behind. The knob is outside the right wall.*

## How to use it

```
.build/release/Antikythera --render case.png --date -204-08-12T13:21 --view front --plates back,main,circular,display,case   # the picture above
.build/release/Antikythera --render side.png --view side --plates back,front,circular,display,main                         # the gearing from the side, case hidden
scripts/control.sh plates back,front,circular,display,main                                                                # a running window: hide the case
```

In the window: View → Plates → Case. Hiding it hides the walls, the battens and the rails. The
rivets and catches stay with the front plates. With the case shown, the side view shows the
right wall with the crank's knob, and hiding the case shows the gearing.

In the exploded view the case stays where it is, with its battens and rails. The plates and the
gearing come out of it, front and back.

## How it works

All of it is in `Case` (Mechanism), drawn by `CaseShape` (Geometry), the rivets as shafts
(`ShaftShape`).

- **The box** (`Case.inside`, `Case.outside`, `Case.depth`):
  - **Inside:** the back plate's rectangle, 171 × 314.5 mm [IAM2016 §1.5 (9)]. The front plates
    are 170.5 mm wide, so they stand 0.25 mm clear of the sides.
  - **Walls:** 4 mm thick, the back plate's wooden frame "about 4 mm thick on all sides"
    [J2017 ch.3 p.52], so the box is 179 × 322.5 mm outside. Other estimates: about
    180 × 330 mm [IAM2016 §1.1], 184 mm wide [FJ2012 §2.3.1], 315 × 190 × 100 mm, "uncertain"
    [F2006].
  - **Depth:** front to back the walls run from the back plate's back face to the front plates'
    front face, 61.3 mm. The covers, step 23b, stand beyond both.
  - **Construction:** the top and bottom walls run the whole width, with the side walls between
    them.
- **The back plate's ledge** (`Case.ledgeWidth`, `ledgeDepth`): a 3 mm square strip round the
  inside of the walls, on the plate's front face.
- **The battens** (`Case.battenX`, `battenSpan`): 4 mm deep on the Main Plate's back. Each runs
  from 5 mm under the plate's side edge out to the wall, the box's whole height. Wright found
  one stuck to the plate's back along its surviving side, and puts them fixed to the case's sides
  [W2006 p.324–325]. The Main Plate's ends reach the top and bottom walls.
- **The rails** (`Case.railY`, `railSpan`, `rivet`):
  - **Evidence:** the Parapegma Plates were "riveted to the wooden frame housing the gearwork",
    and Fragment 20's rivet was at the exact middle of the lower plate's upper edge [IAM2016
    §3.9]. That is the middle of the front, beside the dial, so there was wood there.
  - **Drawn:** a rail 10 mm tall and 6 mm deep crosses the box from wall to wall behind each
    plate's dial-side edge. It starts 1.5 mm from the edge, leaving room for the catch
    bearings.
  - **Rivets:** one through the middle of each plate into its rail. The upper one is taken to
    match the lower.
- **The catches** (`Case.catches`, `CaseShape.dialPlateCatch`, `catchBearing`):
  - **Evidence:** the Dial Plate's surviving corner has a thumb button on the front, joined
    through a hole to a flat bolt on the back that slides a few millimeters in a bearing
    riveted along the plate's edge. "There were probably such catches in all four corners"
    [IAM2016 §3.2]. A bearing on the back of the upper Parapegma Plate, at its bottom right, is
    where the upper right catch's bolt would go. It juts past the plate's edge, which would stop
    the Dial Plate falling into the gearing when unlocked [IAM2016 §3.9].
  - **Drawn:** four catches, 8 mm in from the plate's sides, each with its bolt engaged 1.2 mm
    past the edge. The bearings have a cheek either side of the bolt; the Parapegma Plate's has
    a bridge behind it too.
- **The crank's hole** (`Case.crankHole`, `crankHoleRadius`): on a1's axis, 0.2 mm wider than
  the axle in radius. It is cut in a small square block of the right wall, so that the hole's many thin
  triangles stay in the block. A ray along one long, thin triangle's edge was counted twice by
  `GearLabelTests`' inside check, which then found a label "inside the case".
- **What holds what** (`Connections`):
  - The case holds itself (`--connections` prints "itself"): every chain of holders now ends
    at it.
  - It holds the back plate, the battens, the rails and the crank's axle.
  - The battens hold the Main Plate, the rails the rivets, and the rivets the Parapegma Plates.
  - The Parapegma Plates hold the catch bearings, the bearings the catches, and the catches the
    Dial Plate.
- **Evidence classes** (`Evidence.Part`):
  - The wood, battens, rivets, catches and catch bearings survive.
  - The rails are reconstructed.
  - In the evidence view, wood keeps its color where it survives and turns blue where
    reconstructed (`EvidenceView.tinted`).
- **The exploded view** (`ExplodedView.anchors`): the case, battens and rails stay with b1.
  Stretched with the layers, the wall's hole would slide off the crank's axle. The catches,
  catch bearings and rivets go with their plates, rather than making thin layers of their own.
- **Drawing:** the box, battens and rails are `Plate.woodenCase` (`case` on the command line) in
  `Material.wood`, a matte brown chosen by eye. The rivets, catches and bearings are bronze,
  with the front plates.

## Files

- `Sources/Mechanism/Case.swift`; `Connections.swift`, `Evidence.swift` (the case's parts);
  `BackLayout.swift` (`backPlateFront`, `backPlateBack`); `FrontLayout.swift` (`plateFront`,
  `plateBack`)
- `Sources/Geometry/CaseShape.swift`
- `Sources/Renderer/Material.swift` (`wood`)
- `Sources/AntikytheraApp/MechanismScene.swift`, `Plate.swift` (`woodenCase`),
  `SavedSettings.swift` (`laterPlates`), `ExplodedView.swift` (`anchors`), `EvidenceView.swift`

## How it was checked

- `CaseTests/outsideIsWithinThePublishedEstimates`: the outside within 5 mm of IAM2016's
  180 mm width and 10 mm of its 330 mm height, and no wider than FJ2012's 184 mm.
- `CaseTests/backPlateSitsInItsRebate`, `mainPlateRestsOnBattensFixedToTheSides`,
  `parapegmaPlatesAreRivetedToTheirRails`, `dialPlateIsHeldByItsCatches` (each bolt's end inside
  its bearing, each bearing past its plate's edge and short of the rail, each catch clear of the
  dial's hole), `crankTurnsInAHoleInTheRightWall` (the axle through the wall, a1 and the knob
  clear of it).
- `CaseTests/nothingThatTurnsTouchesTheWood`: every back gear's tip circle, and k1 and k2 swept
  round e, at least 0.3 mm inside the walls, and clear of the ledge and battens wherever their
  depths meet. `railsLieBeyondEverythingOnB1`.
- `ConnectionAuditTests/everyChainOfHoldersEndsAtTheCase`; `printsEveryDrawnPartAndItsGaps` (no
  step-23 gaps left).
- `ExplodedViewTests/caseStaysAndItsFixingsGoWithTheirPlates`;
  `EvidenceViewTests/tintColorsEachMetalPartByItsClass` (the rails blue, the walls wood).
- `CutawayTests/everyDrawnMeshIsClosed`, `GearLabelTests`, `PartLabelTests` with the case drawn;
  `SavedSettingsTests/aPlateListKeptBeforeTheMainPlateShowsIt` (a list saved before this step
  shows the case); `LaunchOptionsTests`, `ControlChannelTests/platesCommandShowsAndHidesThePlates`
  with `case`.
- `ReferenceImageTests`' four pictures re-approved with the case's border and the catches'
  buttons (owner, 2026-12-08).
- Looked at and used in the window by hand: looks good, feels fine (owner, 2026-12-08).
- Faults planted in `Case`: a batten not reaching under the plate, a 30 mm ledge, a rail moved
  over the Dial Plate; `CaseTests` failed for each (one-off, step 23a).
- Rendered from the front, back and side, exploded and cut away. A running window was driven over
  the control channel: `plates` without and with `case`, a three-quarter `camera` view, `crank
  1`, captures (one-off, step 23a).

## Not checked

- Nothing checks that the front plates' parts behind them (catches, bearings, rails) clear the
  gearing at every date: they lie beyond b1's reach, which `railsLieBeyondEverythingOnB1`
  checks for the rails only.

## Known limits

- Every size here is chosen except the inside (the plates') and the walls' 4 mm.
- The front and back covers are step 23b; until then the dials stand open.
- No nails, pins or corner joints are drawn; the walls are plain slabs.
- The catches are always drawn engaged; they don't slide.
- The wood is one flat brown, with no grain.

## Decisions

- The 2021 model's simple box: front and back faces the plates' size, not Price's and Wright's
  stepped case, which leaves no room for the Parapegma Plates [F2021-SI §6.1.3] (step 23a).
- Shown by default, one more item under View → Plates (owner, 2026-12-08).
- Rails behind the Parapegma Plates' dial-side edges, as the rivet at the middle of that edge
  needs wood behind it (step 23a).
- The case stays put in the exploded view, so the crank stays in its hole (step 23a).
- A plate list saved before this step shows the case, as before step 22's did the Main Plate
  (step 23a).
