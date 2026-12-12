# Exploded view

## What it does

Pulls the mechanism's layers apart along b1's axis, so each plate, each pointer and each group of
gears that share depth stands at its own depth with clear space in front and behind. Shafts, tubes and pillars stretch so they still
join the layers they join assembled, and the gears stay on them. An amount from 0 (assembled) to
1 (fully apart) says how far, so the parts can be seen coming apart.

![The whole machine fully apart, seen from the right side: the back plate and back gearing on the
right, the Main Plate and b1 in the middle, the gearing on b1's front, the Circular Plate and the
front plate on the left, joined by stretched pillars and shafts; the case hidden, as it stays put
and would hide the middle](exploded-view.png)

(`--render exploded-view.png --date -100-03-01 --view side --explode 1 --plates back,front,circular,display,main --size 960x600`.)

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

`ExplodedView` works out each part's new depth from the parts drawn, after the train and the
evidence view have chosen them, never from fixed depths, so step 22's frame, which moved the
back's depths, needed only the spacers added to the joining kinds.

- **Each part is sorted into one of three kinds**, from its transform and its mesh's box (which the
  renderer keeps for every mesh it uploads):
  - **Joining parts** run between layers: anything longer along b1's axis than it is wide, as
    drawn, or named as a shaft, arbor, tube, pillar, post, pin, stud, pipe, axle, peg, hub,
    bracket, rivet, spacer, bridge or lug (some are no longer than they are wide, such as a
    pillar's tenon; a spacer reaches past the gears between the Main Plate and b1, and as a layer
    would merge them, as k2's bridge and lug would k2 and e4).
  - **Crosswise parts** turn about an axis across b1's: the crank (a1, its axle and knob) and the
    phase device (q1, its axle and the phase sphere), which rides on the Moon phase cylinder, as the Moon pointer and the cylinder's spacer do.
    They are named, with what they sit on, in
    `ExplodedView.anchors`, with the case's parts, the covers' fixings and the spiral
    pointers' brackets, which move whole with what they are fixed to (below); any other part tilted across b1's axis counts as crosswise
    too, and moves with the depth of its own origin, as a named one does when what it sits on
    isn't drawn.
  - **Layer parts** are the rest: gears, plates, pointers, discs, spheres.
- **Layers:** the layer parts' spans of depth, merged where they overlap by more than 0.001 mm.
  Spans that only touch stay two layers, so two gears face to face come apart.
- **The map from depth to exploded depth:** the layer holding b1's center (or failing that the one nearest it) stays put; the n-th
  layer in front of it moves forward n × 4 mm × the amount, the n-th behind it back the same.
  Between two layers the depths are stretched evenly, so the map only ever rises: no part passes
  another.
- **Moving each part:**
  - A layer part moves with its layer, found by its middle (its ends may touch the next layer).
  - A joining part's two ends go through the map, and it is stretched along the axis to fit. An
    end on a layer's face stays on that face, so a pillar standing on b1 still stands on it,
    though the next layer begins at the same depth.
  - A crosswise part moves with the part it sits on: the crank with b1, whose rim it meshes, and
    the phase device and the Moon pointer with the Moon phase cylinder. A crosswise part's own axis may lie along b1's for a
    moment (the phase sphere's at each new and full moon), so it is sorted by name first.
  - The case's parts move whole with a part too (step 23a): the box, its battens and rails stay
    with b1, so the crank stays in the wall's hole and the plates and gearing come out of the
    box; the Dial Plate's catches and the Parapegma Plates' rivets and catch bearings go with
    their plates. The Back Cover's catches go with the Back Cover, and the Front Cover's moulding
    with the Front Cover, since as a layer it would span the front's pointers (step 23b). Each
    spiral pointer's bracket goes with its pointer (step 35): its sides stand past the bar
    towards the Back Cover, and as a joining part it would stretch into the space that opens
    before the cover, off the bar that passes through its holes.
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

- `Sources/AntikytheraApp/ExplodedView.swift`: the kinds, the layers, the map and the anchors;
  `Ramp.swift`: the amount's text and the movie's ramp, shared with the cutaway ([cutaway-view.md](cutaway-view.md)).
- `Sources/AntikytheraApp/MechanismScene.swift` (`shownParts`), `Sources/Renderer/FrameRenderer.swift`
  (`bounds(of:)`), `Sources/Renderer/RenderScene.swift` (`DrawItem.transform` allows a stretch).
- `Sources/AntikytheraApp/Viewer.swift` (the `explode` command and the easing),
  `ControlCommand.swift`, `LaunchOptions.swift`, `AntikytheraMain.swift`, `Movie.swift`,
  `SettingsPanel.swift` (the slider), `AntikytheraApp.swift` (View → Exploded View),
  `SavedSettings.swift` (not kept).
- `Tests/AppTests/ExplodedViewTests.swift`.

## How it was checked

`ExplodedViewTests`:

- `spiralPointerBracketsMoveWholeWithTheirPointers`: fully apart with every plate and cover
  shown, each spiral pointer's bracket is unstretched and as far from its pointer as assembled.
- `assembledLeavesEveryPartWhereItIs`: at 0, every part's transform is unchanged.
- `fullyApartEveryLayerIsClearAndEveryShaftStillReaches`: at 1, for the whole machine and every
  train, with every set in `ExplodedViewTests.optionSets` at two dates: as many layers as assembled, each at least the
  gap from the next; no part passes another front to back; every joining part still reaches every
  part it reached; b1 doesn't move.
- `halfwayIsHalfway`: at 0.5 every part's depth is halfway between assembled and fully apart.
- `aTrainExplodesOnItsOwnLayers`: the Saros train apart is shallower than its parts placed as the
  whole machine apart places them.
- `everyCrosswisePartHasAnAnchor`: every crosswise part names a layer part it moves with; in the
  Moon's train the crank stays beside b1 and the phase sphere, q1 and the Moon pointer on the Moon phase cylinder.
- `phaseSphereStaysCrosswiseAtNewMoon`: the phase sphere is crosswise even with its axis along b1's.
- `caseStaysAndItsFixingsGoWithTheirPlates`: the case, battens, rails and crank don't move; the
  front and back plates come out; the catches, bearings and rivets keep their places on their
  plates (step 23a); the covers' catches and moulding keep theirs on their covers, and each cover
  moves further than the plate behind it (step 23b).
- `explodeCommandEasesTheWindowApart`: on the window's clock, at once still assembled, after half
  a second between, after a second apart; `explode 0` gives back the same frame; `defaults`
  assembles; bad amounts refused.
- `renderAndVideoTakeTheAmount`: `--render --explode 1` draws a different frame, `--explode 0` the
  same; a movie's ramp from its first frame to its last; `video … explode 1:0`; the refusals.
- `explodedIsNotKeptBetweenLaunches`: `explode` saves nothing.

One-off checks:

- Three faults planted one at a time each failed the suite: a joining part's end not kept on a
  face, crosswise parts not following their anchor, a layer part placed by its lower end
  (one-off, step 19a).
- Side views of the whole machine at 0 and 1 (6 mm and 4 mm gaps), and of the Moon's, Mars's and
  Saros trains, looked at; the front and back views at 1 too. A window driven over the control
  channel (`train moon`, `camera`, `explode 1`, `capture` at once and after a second, `explode 0`).
  A three-frame PNG movie of the Saros train with `--explode 0:1` (one-off, step 19a).

## Not checked

- How View → Exploded View, its shortcut and the slider look and feel in the window.
- Whether the easing looks smooth to the eye.

## Known limits

- Every layer gets the same gap, however thin, so the whole machine fully apart is nearly three
  times as deep as assembled (measured before the frame and case: 77 mm to about 217 mm); one train
  is the main use.
- Gears that share depth stay together. Since step 33 the back gears stand packed as in
  Fragment A, each sharing depth with gears beside it
  ([back-gearing-3d.md](back-gearing-3d.md), "Depth"), so the back gearing comes apart in
  fewer groups than the 2008 diagram has rows (planned for step 44).
- Only parts on axes along b1's are pulled apart; the crank and the phase device move with b1 and
  the Moon phase cylinder, not along their own axes, and the case with its battens and rails stays with b1.
- A stretched part with sloping faces (a rounded rivet head) is lit as if its faces sloped less.
- From the front or back the change is hard to see; look from the side or at an angle.

## Decisions

- Layers come from the parts drawn, not fixed depths, so one train explodes on its own layers and
  a moved layer needs no change (owner, 2026-12-08, step 19a proposal).
- Shafts, tubes and pillars stretch to keep joining their layers instead of sliding with one of
  them, so no gear floats off its shaft (owner, 2026-12-08).
- Not kept between launches: the window opens assembled (owner, 2026-12-08).
- 4 mm between layers fully apart: at 6 mm the whole machine ran off the side view (step 19a).
- The crank and phase device move with what they sit on, listed by name: placing them by their
  own origin's depth pulled the crank off b1's rim in the Sun's train (step 19a).
- The spiral pointers' brackets move whole with their pointers, by `ExplodedView.anchors`,
  though "bracket" is a joining kind: stretched, the bracket's holes left the bar
  (`ExplodedViewTests/spiralPointerBracketsMoveWholeWithTheirPointers`, which failed before the
  entry was added; step 35).
- Each part's depth is worked out from the parts drawn, never fixed depths. A new part turning
  about an axis across b1's needs an entry in `ExplodedView.anchors`
  (`ExplodedViewTests/everyCrosswisePartHasAnAnchor`).
