# Exploded view

## What it does

Pulls the mechanism's layers apart along b1's axis, so each plate, each pointer and each group of
gears that turn at one depth stands at its own depth with clear space in front and behind. Gears
packed face to face come apart too, in the rows of the 2008 gearing diagram. Shafts, tubes and
pillars stretch so they still join the layers they join assembled, and the gears stay on them.
The case's walls stay round b1 as a sleeve, and the plates slide out of it front and back, each
with the wood that holds it. An amount from 0 (assembled) to 1 (fully apart) says how far, so
the parts can be seen coming apart.

![The whole machine fully apart, seen from the right side: the back plate and the back gearing
in their rows on the right, the Main Plate and b1 in the middle, the gearing on b1's front, the
Circular Plate and the front plate on the left, joined by stretched pillars and shafts; the case
hidden, as its walls stay put and would hide the middle, and the crank's knob, which would stand
in front of b1](exploded-view.png)

(`--render exploded-view.png --date -100-03-01 --view side --explode 1 --plates back,front,circular,display,main --parts "hide crank knob" --size 960x600 --credit off`.)

It works with everything else shown: one train ([one-train.md](one-train.md)) explodes on its
own layers, so it stays compact, and the plates, evidence view and date work as usual. The parts
keep turning with the date while apart.

## How to use it

- In the window: View → Exploded View (⌥⌘X) eases the parts apart, or back together, over a
  second. The Settings panel's **Exploded view** slider sets any amount between Assembled and
  Exploded. The window opens assembled at each launch.
- Over the control channel: `scripts/control.sh explode 1` (`0.5`, `0`). The reply echoes the
  amount; the window then eases there over up to a second, so a `capture` sent at once still shows
  the parts nearly assembled, and one sent half a second later shows them on their way.
- Pictures: `--render out.png --view side --train mars --explode 1`.
- Movies: `--video … --explode 1` stays apart; `--explode 0:1` comes apart over the movie, the
  first frame assembled and the last fully apart (`1:0` goes back together). The `video` command
  takes `explode` the same way; without it, a movie from the window is as far apart as the window
  is set to ([video.md](video.md)).

Look from the side or at an angle: from the front or back, the near layers come towards the
camera and the far ones go away, so little looks different.

## How it works

`ExplodedView` works out each part's new depth from the parts drawn (as they stand at the epoch,
below), after the train and the evidence view have chosen them, never from fixed depths, so step 22's frame, which moved the
back's depths, needed only the spacers added to the joining kinds.

- **Each part is sorted into one of three kinds**, from its transform and its mesh's box (which the
  renderer keeps for every mesh it uploads):
  - **Joining parts** run between layers: anything longer along b1's axis than it is wide, as
    drawn, or named as a shaft, arbor, tube, pillar, post, pin, stud, pipe, axle, peg, hub,
    bracket, rivet, spacer, bridge or lug (some are no longer than they are wide, such as a
    pillar's tenon; a spacer reaches past the gears between the Main Plate and b1, and as a layer
    would merge them, as k2's bridge and lug would k2 and e4).
  - **Crosswise parts** turn about an axis across b1's: the crank (a1, its axle and knob) and the
    phase device (q1, its axle and the phase sphere), which rides on the Moon phase cylinder, as
    the Moon pointer and the cylinder's spacer do; and the pin across each superior planet's stud
    end, which goes with the gear it keeps on. They are named, with what they sit on, in
    `ExplodedView.anchors`, with the other parts that move whole with what they are fixed to
    (below); any other part tilted across b1's axis counts as crosswise too, and moves with the
    depth of its own origin, as a named one does when what it sits on isn't drawn (the case's
    wood, built with its origin at b1's, with its own middle's depth).
  - **Layer parts** are the rest: gears, plates, pointers, discs, spheres.
- **Layers** (step 44): taken from the back forward by their back faces, a layer part joins the
  layer before it if the two share depth, and starts a new layer if not. They share depth when
  what they have in common is at least 0.45 of the thinner one's depth
  (`ExplodedView.sharing`). Gears that mesh share all of it and stay together. Fragment A's
  back gears, packed face to face and staggered ([back-gearing-3d.md](back-gearing-3d.md),
  "Depth"), share less (0.41 at most), so they come apart in as many layers as the 2008 diagram
  has rows [F2008-SI Fig. 14]. A part less than 0.1 mm deep is a marking (engraved lines and
  letters) and goes with the plate it is cut into, however little they share. Until step 44
  any two parts whose depths overlapped were one layer, which chained the back gearing into a
  few groups.
- **How far each layer moves:** the layer holding b1's center (or failing that the one nearest
  it) stays put. Each layer in front of it moves on from the layer behind by the amount ×
  (3 mm plus whatever depth the two shared assembled), so fully apart 3 mm is clear between
  them; each behind it moves back the same way. Layers keep their order, so no part passes
  another.
- **Moving each part:**
  - A layer part moves with its layer.
  - A joining part is stretched along the axis between its two ends. It *meets* the layer parts
    it reaches in depth (touching counts) and crosses seen along the axis, by their boxes. An
    end in or on a part it meets moves with that part's layer, so a pillar standing on b1 still
    stands on it. An end that stands free past the last part it meets moves with that part's
    layer too, so it keeps its length: Mercury's arbors end 1.0 mm in front of the Strap apart
    as assembled, though the true Sun's follower turns beside them at that depth. Any other end
    (one that carries another joining part, such as a bracket's top under its arbor), and a
    joining part that meets no layer, goes by the map from depth to depth: moved with the layer
    whose depth it lies in, and between two layers stretched evenly.
  - A crosswise part moves with the part it sits on: the crank with b1, whose rim it meshes, and
    the phase device and the Moon pointer with the Moon phase cylinder. A crosswise part's own axis may lie along b1's for a
    moment (the phase sphere's at each new and full moon), so it is sorted by name first.
  - **The case** (steps 23a, 44): the four walls stay with b1, a sleeve, so the crank stays in
    the right wall's hole. Everything else slides out of the sleeve, front or back, with the
    wood that holds it: the battens with the Main Plate, the back plate's ledge with the back
    plate, the rails with the Parapegma Plates riveted to them. The Dial Plate's catches and the
    Parapegma Plates' rivets and catch bearings go with their plates, the Back Cover's catches
    with the Back Cover, and the Front Cover's molding with the Front Cover, since as a layer
    it would span the front's pointers (step 23b).
  - **The Back Cover's bolts** are drawn back out of their slots in the walls over the first
    0.05 of the amount (`ExplodedView.boltsBackBy`): each slides 1.2 mm along the cover, until
    its end is level with the cover's edge. Each catch is two meshes for this, its bearing and
    its button with the bolt (`ScenePart.drawnBack`).
  - Each spiral pointer's bracket goes with its pointer (step 35): its sides stand past the bar
    towards the Back Cover, and as a joining part it would stretch into the space that opens
    before the cover, off the bar that passes through its holes.
  - Spoke D's block and its pin stay on b1, and the mean Sun's bar's fork, astride the block,
    goes with the bar (step 44). The block stands 5 mm tall and the fork as deep: as layers
    they held every gear between b1 and the bar together.
- **Worked out once, kept while the date runs** (2026-12-12): the layout above is worked out
  from the parts as they stand at the epoch, and each part keeps that move and stretch at every
  date (`ExplodedView.Layout`, kept by `MechanismScene` until the plates, options, evidence
  view, train or lettering change). Laid out afresh every frame, which layers a shaft meets
  was judged by boxes that grow and shrink as parts turn (a disc's box is widest at 45°) or
  ride round on b1 and the lunar table, so b1's brackets, a long pillar, the fixed gear's
  rivets and the lunar table block's peg popped 1.5 to 3 mm back and forth while running.
  Every move is along b1's axis, so a part turning about it keeps its depth and the same change
  fits it at any angle; partly apart, each move and stretch is that fraction of the full one.
  Parts that don't match the kept layout one for one by name are laid out afresh
  (`ExplodedView.Layout.fits`).
- **The stretch** is a scale along the world's z axis multiplied onto the part's transform. The
  shader turns normals with the transform and normalizes them, which is exact for cylinders and
  boxes: their normals lie along the axis or across it.
- **The window's easing** (`Viewer.shownExploded`): the `explode` command sets the amount aimed
  at and remembers the amount shown and the time; each frame shows the amount eased between them
  (smoothstep), taking one second for the whole way from 0 to 1, less for a smaller change. It
  uses the window's clock, as running does, so a test can set the time.
- **A movie's amount** at frame *i* of *n* is the start plus (end − start) × *i* / (*n* − 1)
  (`Movie.exploded(ofFrame:)`, with `Ramp`), like its dates, so the last frame is exactly the end amount.

## Files

- `Sources/AntikytheraApp/ExplodedView.swift`: the kinds, the layers, the joining parts' ends and the anchors;
  `Ramp.swift`: the amount's text and the movie's ramp, shared with the cutaway ([cutaway-view.md](cutaway-view.md)).
- `Sources/AntikytheraApp/MechanismScene.swift` (`shownParts`, the Back Cover's bolts),
  `ScenePart.swift` (`drawnBack`), `FrontGearTrains.swift` (the bar's fork under its own name),
  `Sources/Mechanism/Connections.swift` (`barFork`, "Back Plate ledge"), `Trains.swift`
  (one train draws the fork with the bar), `Sources/Renderer/FrameRenderer.swift`
  (`bounds(of:)`; `reach(of:)`, for the tests' swept circles), `Sources/Renderer/RenderScene.swift` (`DrawItem.transform` allows a stretch),
  `Sources/Geometry/CaseShape.swift` (the ledge and each Back Cover catch's two meshes).
- `Sources/AntikytheraApp/Viewer.swift` (the `explode` command and the easing),
  `ControlCommand.swift`, `LaunchOptions.swift`, `AntikytheraMain.swift`, `Movie.swift`,
  `SettingsPanel.swift` (the slider), `AntikytheraApp.swift` (View → Exploded View),
  `SavedSettings.swift` (not kept).
- `Tests/AppTests/ExplodedViewTests.swift`; `CoverClearanceTests.wood` (the case's wood as boxes).

- Tests: `ExplodedViewTests`: assembled at 0 and halfway at 0.5;
  `fullyApartEveryLayerIsClearAndEveryShaftStillReaches` (for the whole machine and every train,
  each option set, two dates: layers clear and in order, every joining part still reaching what
  it reached and crosses, b1 still); `backGearsComeApartInTheDiagramsRows`;
  `stubsKeepTheirLengthAndSpokeDsBlockHoldsNoLayerTogether`; `noPartJumpsAsTheDateRuns` (the
  whole machine and two trains with each option set, moments 0.37 days apart: every part's move
  and stretch the same, the parts drawn the epoch's); `aTrainExplodesOnItsOwnLayers`;
  `everyCrosswisePartHasAnAnchor` and `phaseSphereStaysCrosswiseAtNewMoon`;
  `spiralPointerBracketsMoveWholeWithTheirPointers`; `wallsStayAndEveryPlateTakesWhatHoldsIt`;
  `nothingPassesThroughTheWoodComingApart` (a part on an axis along b1's taken as the circle it
  sweeps, `CoverClearanceTests.sweptBox`); the command's easing, `--render` and `--video`, and
  nothing kept between launches.

## Known limits

- Every layer gets the same gap, however thin, so the whole machine fully apart is a little over
  twice as deep as assembled (worked out from the layers, not measured on a picture); one train
  is the main use.
- Gears that mesh stay together, and so does anything that shares 0.45 or more of its depth with
  a layer. Two back gears that are not on Fragment A's CT, n3 and o1, are in row 7 of the 2008
  diagram but are drawn just behind m3, at e4's and f1's depth, so they stand in row 6's layer.
- What stands inside a deep part's depth goes with it: Carman & Di Cocco's three gears stay in
  the Moon phase cylinder.
- A shaft whose ends' layers the epoch's box test judged differently from another date's (one of
  the parts above) keeps the epoch's choice: a pillar's end may stand 3 mm short of or past
  where another date would put it, but it never changes while running.
- Only parts on axes along b1's are pulled apart; the crank and the phase device move with b1 and
  the Moon phase cylinder, not along their own axes.
- The case's walls stay with b1 and are not taken apart; the ledge, a strip of the same box,
  leaves them with the back plate.
- Below 0.05 of the way the Back Cover's bolts, on their way back, still stand in the wood
  behind their slots. The Dial Plate's catches stay engaged: the Dial Plate and the Parapegma
  Plates move together.
- A joining part's box, not its shape, says which layer parts it meets: an arbor's end inside
  the box of a part it doesn't touch (an arm reaching past it) is treated as held by it, and
  moves with that part's layer.
- A stretched part with sloping faces (a rounded rivet head) is lit as if its faces sloped less.
- From the front or back the change is hard to see; look from the side or at an angle.
- Not verified by hand: how View → Exploded View, its shortcut and the slider look and feel in
  the window, and whether the easing looks smooth to the eye.

## Decisions

- Layers come from the parts drawn, not fixed depths, so one train explodes on its own layers and
  a moved layer needs no change (owner, 2026-12-08, step 19a proposal).
- Shafts, tubes and pillars stretch to keep joining their layers instead of sliding with one of
  them, so no gear floats off its shaft (owner, 2026-12-08).
- Not kept between launches: the window opens assembled (owner, 2026-12-08).
- 3 mm between layers fully apart (step 44): at 4 mm, with the packed gears in their own
  layers, the whole machine ran off the side view at 960 by 600 (4 mm from step 19a, when 6 mm
  ran off).
- Layer parts are one layer when they share 0.45 of the thinner one's depth, not whenever they
  overlap (step 44; recommended, owner OK'd, 2026-12-11, over the 2008 diagram's rows as fixed
  data, which cover only the back gears). The nearest cases are 0.41 (g2 and h1 against h2 and
  i1, apart) and 0.50 (the back plate and the spiral pointers, whose pins ride in its slots,
  together): a change to those depths needs
  `ExplodedViewTests/backGearsComeApartInTheDiagramsRows` to keep passing.
- The case comes apart as a sleeve (owner, 2026-12-11, step 44, over hiding the case when
  apart): the walls stay, and the battens, ledge and rails go with the plates they hold; the
  Back Cover's bolts slide back first. Until then the Main Plate passed through its battens
  into the ledge and the bolts through the walls
  (`ExplodedViewTests/nothingPassesThroughTheWoodComingApart`).
- A joining part's free end keeps its length, and Spoke D's block, its pin and the bar's fork
  move whole by `ExplodedView.anchors` (step 44, step 38's two bugs).
- The crank and phase device move with what they sit on, listed by name: placing them by their
  own origin's depth pulled the crank off b1's rim in the Sun's train (step 19a).
- The spiral pointers' brackets move whole with their pointers, by `ExplodedView.anchors`,
  though "bracket" is a joining kind: stretched, the bracket's holes left the bar
  (`ExplodedViewTests/spiralPointerBracketsMoveWholeWithTheirPointers`, which failed before the
  entry was added; step 35).
- Each part's depth is worked out from the parts drawn, never fixed depths. A new part turning
  about an axis across b1's needs an entry in `ExplodedView.anchors`
  (`ExplodedViewTests/everyCrosswisePartHasAnAnchor`); every name there, key and value, is a
  drawn part's (`everyAnchorNamesADrawnPart`), so a renamed part can't drop out of it unnoticed.
