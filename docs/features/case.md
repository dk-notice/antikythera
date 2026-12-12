# The case and its covers

## What it does

Draws the wooden box the plates sit in, what holds each plate in it, and the bronze covers over
the dials, as the evidence gives them:

- **The box:** four walls, 4 mm thick, round the plates' face. The front plates' front face and
  the Back Cover's back face are flush with the walls' edges; the back plate sits 11.1 mm inside.
- **The back plate:** in a rebate (a step cut along the inside of the walls), resting against a
  ledge in front of it.
- **The Main Plate:** on a wooden batten (strip of wood) under each side edge, fixed to the side
  walls.
- **The Parapegma Plates:** riveted to a wooden rail across the box, behind each plate's edge
  beside the dial.
- **The Dial Plate:** held by four sliding catches, one in each corner. A thumb button on the
  front slides a bolt on the back into a bearing on the back of a Parapegma Plate.
- **The crank:** its axle turns in a hole in the right wall, with the knob outside.
- **The Back Cover:** a 2 mm bronze plate over the whole back, in the box's back, held just off
  the back dials by their pointers, as the cover was found [IAM2016 §5.1]. A sliding catch in
  each corner bolts it into a slot in the top or bottom wall.
- **The Front Cover:** the 2021 model's: a 128.8 mm square bronze plate over the dial only, in a
  bronze moulding standing on the Dial Plate, clear of every pointer [F2021-SI §2.4.2]. The
  Parapegma Plates above and below stay open.

The case is shown by default, the covers hidden: shown, they hide the dials. The Back Cover
carries its inscription on its inside face ([back-cover-inscription.md](back-cover-inscription.md));
the Front Cover carries its inscription on its outside face ([front-cover-inscription.md](front-cover-inscription.md)). Wood survives in Fragments A, F and 14 [FJ2012 §1.4.1; W2006
p.324–325], as do one batten, one catch, one Parapegma Plate bearing and one rivet, the lower plate's. The box's
shape is the 2021 model's, and the rails are this project's interpretation.

![The case from the front, with the front plates hidden](case.png)

*From the front, 205 BC August 12, 13:21 UT, with the front plates hidden (`--plates
back,main,circular,display,case,dome`). The rails cross the box above and below the dial; the
battens run down the sides of the Main Plate behind. The knob is outside the right wall.*

![The Front Cover over the dial](covers.png)

*The same moment with the Front Cover shown (`--plates back,front,circular,display,main,case,dome,front-cover`):
the plate in its moulding over the dial, the Parapegma Plates open above and below.*

## How to use it

```
.build/release/Antikythera --render case.png --date -204-08-12T13:21 --view front --plates back,main,circular,display,case,dome   # the picture above
.build/release/Antikythera --render side.png --view side --plates back,front,circular,display,main                         # the gearing from the side, case hidden
scripts/control.sh plates back,front,circular,display,main                                                                # a running window: hide the case
.build/release/Antikythera --render covers.png --date -204-08-12T13:21 --view front --plates back,front,circular,display,main,case,dome,front-cover   # the second picture
scripts/control.sh plates back,front,circular,display,main,case,front-cover,back-cover                                    # a running window: both covers on
```

In the window: View → Plates → Case, Front Cover, Back Cover. Hiding the case hides the walls,
the ledge, the battens and the rails. The rivets and catches stay with the front plates. With the case
shown, the side view shows the right wall with the crank's knob, and hiding the case shows the
gearing. The Front Cover goes with its moulding, the Back Cover with its catches; the slots for
the Back Cover's bolts stay in the walls.

In the exploded view the walls stay where they are, a sleeve round b1 and the crank. The plates
and the gearing slide out of it, front and back, the covers furthest: the battens go with the
Main Plate, the ledge with the back plate, the rails with the Parapegma Plates, and the Back
Cover's bolts slide back out of their slots first ([exploded-view.md](exploded-view.md)).

## How it works

All of it is in `Case` (Mechanism), drawn by `CaseShape` (Geometry), the rivets as shafts
(`ShaftShape`).

- **The box** (`Case.inside`, `Case.outside`, `Case.depth`):
  - **Inside:** the back plate's rectangle, 171 × 314.5 mm [IAM2016 §1.5 (9)]. The front plates
    are 170.5 mm wide, so they stand 0.25 mm clear of the sides. It reaches 150 mm above b1's
    center and 164.5 mm below, so the bottom wall and the Back Cover's bottom catches are placed
    from the bottom edge (`Case.wallFace`, `Case.backCoverEdge(side:)`), not mirrored from the top.
  - **Walls:** 4 mm thick, the back plate's wooden frame "about 4 mm thick on all sides"
    [J2017 ch.3 p.52], so the box is 179 × 322.5 mm outside. Other estimates: about
    180 × 330 mm [IAM2016 §1.1], 184 mm wide [FJ2012 §2.3.1], 315 × 190 × 100 mm, "uncertain"
    [F2006].
  - **Depth:** front to back the walls run from the Back Cover's back face to the front plates'
    front face, 66.35 mm: 11.1 mm behind the back plate, for the Back Cover (step 23b; 7.4 mm
    before step 35 stood the spiral pointers on their caps). The Front
    Cover stands beyond the front.
  - **Construction:** the top and bottom walls run the whole width, with the side walls between
    them.
- **The back plate's ledge** (`Case.ledgeWidth`, `ledgeDepth`): a 3 mm square strip round the
  inside of the walls, on the plate's front face. A part of its own, "Back Plate ledge", in the
  same wood (step 44), so the exploded view can take it out with the back plate.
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
    match the lower, and is named apart: "Parapegma rivet, lower plate" survives, "Parapegma
    rivet" is reconstructed (step 45).
- **The catches** (`Case.catches`, `CaseShape.dialPlateCatch`, `catchBearing`):
  - **Evidence:** the Dial Plate's surviving corner has a thumb button on the front, joined
    through a hole to a flat bolt on the back that slides a few millimeters in a bearing
    riveted along the plate's edge. "There were probably such catches in all four corners"
    [IAM2016 §3.2]. A bearing on the back of the upper Parapegma Plate, at its bottom right, is
    where the upper right catch's bolt would go. It juts past the plate's edge, which would stop
    the Dial Plate falling into the gearing when unlocked [IAM2016 §3.9].
  - **Drawn:** four catches, 8 mm in from the plate's sides, each with its bolt engaged 1.2 mm
    past the edge. The bearings have a cheek either side of the bolt; the Parapegma Plate's has
    a bridge behind it too. The surviving ones are named apart, "Dial Plate catch, lower left"
    (the extant catch is the lower left one [IAM2016 §3.9]) and "Parapegma catch bearing, upper
    right", so the evidence view shows them bronze and the other three of each blue (`Case.catchName`,
    `catchBearingName`; step 27e). The Back Cover's bottom right catch seen from the back,
    Fragment F's, is named apart the same way (`Case.backCoverCatchName`).
- **The crank's hole** (`Case.crankHole`, `crankHoleRadius`): on a1's axis, 0.2 mm wider than
  the axle in radius. It is cut in a small square block of the right wall, so that the hole's many thin
  triangles stay in the block. A ray along one long, thin triangle's edge was counted twice by
  `GearLabelTests`' inside check, which then found a label "inside the case".
- **The Back Cover** (`Case.backCover`, `backCoverSpan`, `backCoverCatches`):
  - **Evidence:** a bronze plate "about two millimeters thick", inscribed on its inside face,
    lay against the back, "not flush" with the back plate because the back dials' pointers held
    it off [IAM2016 §5.1]. No hinges have been found [IAM2016 §5.1]. Fragment F has a sliding
    catch in the cover's bottom right corner, like the Dial Plate's [FJ2012 §1.4.1, §3.9]; IAM2016
    §5.2 notes that piece bears no inscription and may come from another plate.
  - **Drawn:** the box's inside less 0.25 mm all round, 2 mm thick, its inside face 9.1 mm
    behind the back plate: 0.3 mm clear of the deepest back part, the tops of the spiral
    pointers' brackets, 8.8 mm behind it (5.4 and 5.1 mm before step 35 stood the pointers on
    their caps, [back-dials-3d.md](back-dials-3d.md)). Four catches, built as the Dial Plate's (`CaseShape.sliding`), 8 mm in from
    the cover's sides, the buttons on its back face and the bolts on its inside face, each bolt
    1.2 mm past the cover's edge into a slot 1.15 mm deep in the top or bottom wall. The walls are
    built as slabs round the slots (`CaseShape.slottedWall`).
- **The Front Cover** (`Case.frontCoverSide`, `frontCoverSpan`, `mouldingOutside`, `mouldingDepth`):
  - **Evidence:** the Front Cover's plate and inscription survive in Fragment G and small
    fragments [IAM2016 §6.1]. The 2021 authors propose a detachable plate over the dial only,
    128.8 mm square, framed by a moulding like the one in Fragment 3, 38.3 mm high [F2021-SI
    §2.4.2, p.12]. Its profile and how it was held on aren't published.
  - **Drawn:** the plate, 128.8 mm square and 2 mm thick (the Back Cover's thickness), in the
    moulding's opening, 0.5 mm behind the lip's face. The moulding stands 38.3 mm in front of the
    Dial Plate, Fragment 3's height (step 40; 25 mm before, chosen), the bead 1 mm more. Its
    shape is the reconstruction's in [F2021-SI Fig. S5c] (owner, 2026-12-11): a 1.3 mm wall
    standing on the Dial Plate round a 165 mm square (the Dial Plate's height), a 1.3 mm lip
    across the front from the wall to the plate, a 3 × 1 mm bead round the opening, and the
    wall's outside moulded. From the Dial Plate forward: a flat band 21 mm high, a hollow that
    steps in 4 mm, a narrow flat, and a round of 4 mm radius at the front edge (these four sizes
    by eye on Fig. S5c, a perspective picture). Under the hollow the wall's inside slopes in too.
    The tallest part on the front is the Earth's dome: with the Dragon Hand and the 354 ring's
    lunar-day pointer both lifting the Moon's parts it stands 31.2 mm out, and the plate's back
    35.8 mm (`CoverClearanceTests` keeps at least 0.3 mm in its four option sets). The wall stands 0.2 mm outside the calendar ring's
    sink, 0.7 mm outside the Dial Plate's thumb buttons, and outside every pointer's reach, so it
    covers the Dial Plate's catches: the cover comes off before the Dial Plate can.
- **What holds what** (`Connections`):
  - The case holds itself (`--connections` prints "itself"): every chain of holders now ends
    at it.
  - It holds the back plate, the ledge, the battens, the rails and the crank's axle.
  - The battens hold the Main Plate, the rails the rivets, and the rivets the Parapegma Plates.
  - The Parapegma Plates hold the catch bearings, the bearings the catches, and the catches the
    Dial Plate.
  - The case holds the Back Cover's catches, and they hold the Back Cover. The Dial Plate holds
    the Front Cover's moulding, and the moulding the Front Cover.
- **Evidence classes** (`Evidence.Part`):
  - The wood, battens, the lower plate's rivet and both covers survive; the upper plate's rivet is
    reconstructed. Of the catches, only three do: the Dial
    Plate's lower left, the Parapegma Plate's upper right bearing, and the Back Cover's bottom
    right (Fragment F); the other three of each kind are reconstructed.
  - The rails and the Front Cover's moulding are reconstructed: Fragment 3 survives, but its
    place round the cover is the 2021 model's suggestion.
  - In the evidence view, wood keeps its color where it survives and turns blue where
    reconstructed (`EvidenceView.tinted`).
- **The exploded view** (`ExplodedView.anchors`): the walls stay with b1.
  Stretched with the layers, the right wall's hole would slide off the crank's axle. The battens
  go with the Main Plate, the ledge with the back plate and the rails with the Parapegma Plates
  (step 44). The catches,
  catch bearings and rivets go with their plates, rather than making thin layers of their own.
  The covers' catches and moulding go with their covers: the moulding reaches from the Dial
  Plate past the front's pointers, and as a layer would hold them all together. Each Back Cover
  catch is drawn as two meshes of one name, its bearing and its button with the bolt
  (`CaseShape.backCoverCatch`), so the bolt can slide back out of its slot.
- **Drawing:** the box, ledge, battens and rails are `Plate.woodenCase` (`case` on the command line) in
  `Material.wood`, a matte brown chosen by eye. The rivets, catches and bearings are bronze,
  with the front plates. The covers are `Plate.frontCover` and `Plate.backCover`
  (`front-cover`, `back-cover`), in bronze, not in `Plate.shownByDefault`.

## Files

- `Sources/Mechanism/Case.swift`; `Connections.swift`, `Evidence.swift` (the case's parts);
  `BackLayout.swift` (`backPlateFront`, `backPlateBack`); `FrontLayout.swift` (`plateFront`,
  `plateBack`)
- `Sources/Geometry/CaseShape.swift`
- `Sources/Renderer/Material.swift` (`wood`); `FrameRenderer.swift` (`reach(of:)`: the circle a
  turning part sweeps, for the checks against the wood)
- `Tests/AppTests/CoverClearanceTests.swift` (`wood`: the case's wood as boxes; `sweptBox`)
- `Sources/AntikytheraApp/MechanismScene.swift`, `Plate.swift` (`woodenCase`, `frontCover`, `backCover`),
  `SavedSettings.swift` (`laterPlates`), `ExplodedView.swift` (`anchors`), `EvidenceView.swift`

## How it was checked

- `CoverClearanceTests/nothingThatTurnsReachesTheWood` (step 44): every drawn part that isn't
  fixed, but the crank, at 40 dates in the four option sets, at least 0.3 mm from each wall,
  each side of the ledge, the battens and the rails; a part on an axis along b1's by its box
  cut to the circle it sweeps. `ExplodedViewTests/nothingPassesThroughTheWoodComingApart`:
  coming apart, nothing goes through the wood ([exploded-view.md](exploded-view.md)).
- `CoverTests/backCoverFillsTheCasesBack`, `backCoverIsHeldByItsCatches` (each bolt's end in its
  slot, the slot in the wall), `frontCoverIsThe2021PlateInItsMoulding` (128.8 mm, the wall clear
  of the calendar ring, the thumb buttons and every pointer's reach).
- `CaseShapeTests`: the drawn box fills `Case.outside` and `Case.depth`, no wall crosses the
  plates, and each Back Cover bolt ends in its own wall's slot, top and bottom; the Front Cover's
  moulding is one closed piece, 38.3 mm high, moulded on its outside
  (`frontCoverMouldingIsClosedAndMoulded`). The first three were added after the
  bottom wall and the bottom catches were found drawn 14.5 mm too high (mirrored from the top),
  the wall across the Saros dial; all three failed before the fix.
- `CoverClearanceTests/everythingStaysClearOfTheCovers`: with every plate shown, at 40 dates and
  with the Dragon Hand on and off, the 354 ring and Carman & Di Cocco's Moon phase, every drawn
  part but the case and the covers' own parts, by its bounding box, at least 0.3 mm behind the Front Cover, and any front part as high as the moulding's sloping inside wall well inside it; the deepest back part between 0.3 and 1.0 mm in
  front of the Back Cover ("held apart" by the pointers), and at least 0.25 mm from the Back
  Cover Inscription's letters, 0.05 mm proud of its face; nothing at the Back Cover catches'
  depth reaching them.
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
- `ExplodedViewTests/wallsStayAndEveryPlateTakesWhatHoldsIt` (the covers' catches and moulding
  with their covers, the covers coming out beyond the plates);
  `EvidenceViewTests/tintColorsEachMetalPartByItsClass` (the rails blue, the walls wood).
- `CutawayTests/everyDrawnMeshIsClosed`, `GearLabelTests`, `PartLabelTests` with the case and the covers drawn;
  `SavedSettingsTests/aPlateListKeptBeforeTheMainPlateShowsIt` (a list saved before this step
  shows the case); `LaunchOptionsTests`, `ControlChannelTests/platesCommandShowsAndHidesThePlates`
  with `case`, and with `back-cover` (the Back Cover changes the back's picture); `LaunchOptionsTests`
  parses both covers.
- `ReferenceImageTests`' back picture re-approved with the walls standing 7.4 mm behind the back
  plate (owner, 2026-12-08), and with the case 6.05 mm shallower, the back plate nearer (owner,
  2026-12-11, step 33).
- `ReferenceImageTests`' four pictures re-approved with the case's border and the catches'
  buttons (owner, 2026-12-08).
- Looked at and used in the window by hand: looks good, feels fine (owner, 2026-12-08).
- Faults planted in `Case`: a batten not reaching under the plate, a 30 mm ledge, a rail moved
  over the Dial Plate; `CaseTests` failed for each (one-off, step 23a).
- Rendered from the front, back and side, exploded and cut away. A running window was driven over
  the control channel: `plates` without and with `case`, a three-quarter `camera` view, `crank
  1`, captures (one-off, step 23a).
- Faults planted: the Back Cover 0.5 mm nearer the back plate, the moulding 3 mm lower, its wall
  1.2 mm thicker; one of `CoverTests` or `CoverClearanceTests` failed for each (one-off, step 23b).
- Rendered with both covers from the front, back and side, exploded and cut away; a running window
  driven over the control channel with `plates` naming both covers, three-quarter `camera` views
  and captures (one-off, step 23b).

## Not checked

- Nothing checks that the front plates' catches and bearings clear the
  gearing at every date: they lie beyond b1's reach. The rails are checked, from the numbers
  (`railsLieBeyondEverythingOnB1`) and against every turning part drawn
  (`CoverClearanceTests/nothingThatTurnsReachesTheWood`).

## Known limits

- Every size here is chosen except the inside (the plates'), the walls' 4 mm, the Back Cover's 2 mm
  thickness and the Front Cover's 128.8 mm side.
- The Front Cover's moulding follows the picture in [F2021-SI Fig. S5c] by eye, not Fragment 3's
  own section (Fig. S5b), and all its sizes but the 38.3 mm are chosen. Nothing fixes the Front Cover to the Dial Plate: how it was held isn't known.
- The Back Cover is one plate; it may have been two [IAM2016 §5.1].
- No nails, pins or corner joints are drawn; the walls are plain slabs.
- The catches are always drawn engaged, and the covers don't open; only the exploded view
  slides the Back Cover's bolts back.
- The wood is one flat brown, with no grain.

## Decisions

- The 2021 model's simple box: front and back faces the plates' size, not Price's and Wright's
  stepped case, which leaves no room for the Parapegma Plates [F2021-SI §6.1.3] (step 23a).
- The case shown by default, one more item under View → Plates (owner, 2026-12-08).
- Rails behind the Parapegma Plates' dial-side edges, as the rivet at the middle of that edge
  needs wood behind it (step 23a).
- The walls stay put in the exploded view, so the crank stays in its hole (step 23a); the
  ledge, battens and rails leave them with the plates they hold (owner, 2026-12-11, step 44).
- A plate list saved before this step shows the case, as before step 22's did the Main Plate
  (step 23a).
- The covers hidden by default, each its own item under View → Plates (owner, 2026-12-08). Not in
  `SavedSettings.laterPlates`, which would show them to anyone with an older saved list.
- The Back Cover held off by the pointers, in the case's back, the walls running on behind the
  back plate to hold it; by four sliding catches, as Fragment F's, not hinges, of which none has
  been found (owner, 2026-12-08, step 23b).
- The 2021 Front Cover over the dial only; the whole-face cover some have proposed is not offered
  (owner, 2026-12-08; not wanted, owner, 2026-12-09): the evidence doesn't settle it [FJ2012
  §1.4.1], and the inscription fits the 2021 cover ([front-cover-inscription.md](front-cover-inscription.md)).
- The case (`Case`) holds every plate and the crank's axle; it is the one part with no holder
  and no gap, and every chain of holders ends at it
  (`ConnectionAuditTests/everyChainOfHoldersEndsAtTheCase`). A change to a plate's size, a back
  gear's place or depth must keep `CaseTests` passing (each plate held, nothing
  turning within 0.3 mm of the wood). The plates aren't centered top to bottom (150 mm above b1's
  center, 164.5 below): a case part at the bottom is placed from the bottom edge, never mirrored
  from the top (`CaseShapeTests` checks the drawn meshes). The case and its fixings move in the
  exploded view by `ExplodedView.anchors`, never stretched
  (`ExplodedViewTests/wallsStayAndEveryPlateTakesWhatHoldsIt`), and a new piece of wood joins
  `CoverClearanceTests.wood`, so the turning parts and the exploded view are checked against it.
- The moulding stands 38.3 mm, read as how far the frame stands from the Dial Plate (owner,
  2026-12-10, step 30), and its outside stays the Dial Plate's edge. Fragment 3's own section,
  stood 38.3 mm high as printed in [F2021-SI Fig. S5b], runs 18.8 mm sideways from foot to tip
  (measured in step 40), and the plate's edge is 18.1 mm in from the Dial Plate's here. The
  28 mm that step 30 read off the same figure is the picture's whole width with the flared foot.
- The moulding's shape is Fig. S5c's, the authors' reconstruction, not a trace of the corroded
  section in Fig. S5b (owner, 2026-12-11, step 40).
- The Front Cover's place is a fixed number in `Case` (`mouldingDepth`), not worked out from
  the parts; the Back Cover's follows the spiral pointers' brackets
  (`backCoverStandOff` is `SpiralPointerFixing.reach` and 0.3 mm, step 35). A change that makes
  the front's stack taller, another back part deeper than the brackets or a pointer longer
  must keep `CoverClearanceTests` and `CoverTests` passing (owner,
  2026-12-08: covers hidden by default, the Back Cover on catches into the walls).
- The catches that survive are named apart by corner (`Case.catchName`, `catchBearingName`,
  `backCoverCatchName`), so each takes its own evidence class.
