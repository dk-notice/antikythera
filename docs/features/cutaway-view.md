# Cutaway view

## What it does

Cuts a wedge out of the mechanism along b1's axis, so the nested tubes on that axis can be seen
from their gears to their rings. A **half-section** removes everything on one side of a plane
through the axis; a **quarter-section** removes a 90° wedge. Where a part is cut, its cut face is
filled in a flat red with dark hatching, a modern mark no part of the mechanism shares; each part
is hatched at its own angle, so parts that touch (tubes nested one in another, a gear on its tube)
can be told apart, as on an engineering drawing.

![The whole machine cut in half along b1's axis, seen from the crank's side: the cut faces of the
plates, gears, pillars and the nested central tubes in hatched red, the uncut bronze behind
them](cutaway-view.png)

(The window with `epoch`, `train all`, `cutaway half 90`, `camera 70 15 110 0 0 15`, then, a
second or more later, once the cut has eased open, `capture`.)

The cut can be turned to any angle round the axis and eased open and closed. It works with
everything else shown: one train ([one-train.md](one-train.md)), the exploded view
([exploded-view.md](exploded-view.md)), the evidence view and the plates. The parts keep turning
with the date under the cut.

## How to use it

- In the window: View → Cutaway (⌥⌘K) eases the cut open, or closed, over a second; it reopens
  the last kind and angle (half, facing 90°, at first). The Settings
  panel's **Cutaway** group picks None, Half or Quarter, and **Facing** turns the cut in 15°
  steps. The window opens with nothing cut at each launch.
- Over the control channel: `scripts/control.sh cutaway half`, `cutaway quarter 45`,
  `cutaway half 300 0.5`, `cutaway off`. The angle is the middle of the removed wedge, in degrees
  clockwise from 12 o'clock seen from the front; left out, it stays as it was (90 at first: 3
  o'clock, the crank's side, facing the Side view). The last number is how far open, 0 to 1 (1
  if left out); 0 is closed, so `cutaway half 45 0` only sets the angle and replies `cutaway off`.
  The reply echoes kind, angle and amount; as with `explode`, a `capture` sent at once still shows
  it closed.
- Pictures: `--render out.png --view side --cutaway quarter --cut-angle 45` (`--cut-open 0.5` for
  part of the wedge).
- Movies: `--video … --cutaway half --cut-open 0:1` opens over the movie, the first frame uncut and
  the last fully open (`1:0` closes it). The `video` command takes `cutaway half 45` (the angle 90
  if left out) and `cut-open 0:1` (1 if left out); without them, a movie from the window is cut as the window is
  ([video.md](video.md)).

Look at an angle to the cut: straight at the cut plane, little but cut faces shows; along it,
little is cut.

## How it works

- **The cut is data** (`Cut`, in the Renderer): a line (b1's axis) and two planes through it, each
  with a normal pointing into the wedge. A point is removed when it is on the normal side of both.
  Equal normals make one plane, a half-section. The App's `Cutaway` turns a kind, an angle and an
  amount open into this; a ray tracer, if one is built, can take the same value.
- **Opening:** the wedge widens about its middle from nothing to its full 180° or 90° as the amount
  goes from 0 to 1. Each normal is the wedge's middle direction turned by half the wedge's width
  less 90°, one way for each plane, so at 180° both equal the middle direction.
- **Drawing:** with a cut, the renderer uses a second fragment function (`meshCutFragment`) and
  draws back faces too. Fragments in the wedge are discarded. Every mesh is closed, so a back face
  that is still seen must be seen through the opening: it is the inside of the part's far wall,
  and it is drawn as the cut face, flat and unlit, at its own depth, so a nearer part still hides
  it. Without a cut nothing changes: the usual pipeline, back faces culled.
- **Hatching** is laid out on the cut plane itself, where the ray from the camera crossed it, in
  millimeters along the axis and across it: lines 0.8 mm apart, smoothed over a pixel, and faded
  out where they would be as they close in: full strength down to 5 pixels apart, gone at about 3.3. Each item drawn takes its own angle
  (spread by the golden ratio) and one of two fills, by its place in the scene's list
  (`Cut.pattern(ofItem:)`).
- **Exact colors:** the cut colors are written as the light that the exposure and the tone
  mapping turn back into exactly the sRGB chosen (`FrameRenderer.beforeToneMapping`).
- **Closed meshes:** `Mesh.edgeProblems(touchingShells:)` finds edges not used as often one way as
  the other. Closed pieces that touch along an edge, as the drilled calendar ring's wedges do,
  pass. The crown gears' (a1's, q1's) tooth bands had no floor; they are closed solids now,
  reaching down into the disc.
- **The window's easing** (`Viewer.shownCutaway`) eases only the amount open, as the exploded view
  eases its amount (smoothstep, a second for the whole way); kind and angle change at once.
- **A movie's amount open** at frame *i* of *n* is the start plus (end − start) × *i* / (*n* − 1)
  (`Movie.cutaway(ofFrame:)`, with `Ramp`, the type the exploded view's movie ramp uses too).

## Files

- `Sources/Renderer/Cut.swift`: the cut, its colors, hatching spacing and per-item pattern.
- `Sources/Renderer/Shaders.metal` (`meshCutFragment`), `MeshShading.h` (the uniforms),
  `FrameRenderer.swift` (the cut pipeline, culling, `beforeToneMapping`, `uploadedMesh`),
  `RenderScene.swift` (`cut`), `GPUMesh.swift` (`readBack`).
- `Sources/AntikytheraApp/Cutaway.swift`: kind, angle, amount open, the wedge's planes.
- `Sources/AntikytheraApp/Ramp.swift`: a 0-to-1 amount over a movie.
- `Sources/AntikytheraApp/Viewer.swift` (the `cutaway` command and the easing),
  `ControlCommand.swift`, `LaunchOptions.swift`, `AntikytheraMain.swift`, `Movie.swift`,
  `MechanismScene.swift`, `SettingsPanel.swift`, `AntikytheraApp.swift` (View → Cutaway),
  `SavedSettings.swift` (not kept).
- `Sources/Geometry/Mesh.swift` (`edgeProblems`), `CrownGearShape.swift` (closed tooth bands).
- `Tests/AppTests/CutawayTests.swift`.

## How it was checked

`CutawayTests`:

- `everyDrawnMeshIsClosed`: every mesh the scene uploads, read back from the GPU, is closed
  (touching closed pieces allowed), named by part in a failure.
- `theWedgeIsWhereItsAngleSays`: closed, no cut; a half-section at 90° removes the +x side and
  keeps the other; a quarter at 45° only the 90° about it; half open, a 90° wedge.
- `cutFacesShowOnlyWhereSomethingIsCut`: pixels within a few levels of a cut fill: none uncut,
  many cut in half, some with a quarter, the evidence view and no plates; cut with the amount 0,
  the uncut picture exactly.
- `cutawayCommandEasesTheWindowOpen`: on the window's clock, closed at once, between after half a
  second, open after a second; `cutaway off` gives back the uncut frame, keeping kind and angle;
  `defaults` closes it; bad words, angles and amounts refused.
- `renderAndVideoTakeTheCut`: the flags' values; a movie's ramp from its first frame to its last;
  `video … cutaway … cut-open`; a movie from the window takes the window's cut; the refusals.
- `cutawayIsNotKeptBetweenLaunches`: `cutaway` saves nothing.

- `onlyTheCentralArborAndWhatIsFixedOnItIsSolidOnTheAxis`: on the meshes as drawn, no triangle of
  any other part covers a point 0.4 mm off the axis, or any of four points just inside the
  arbor's surface (2.0 mm out), between the arbor's ends, with each option set. Only the central
  arbor and what is fixed on it (b3, the Moon phase cylinder) may, so the cut shows the arbor
  inside hollow tubes, not one part's metal across another's.

`FrontDialStackTests/b0AndTheDragonHandHaveHolesForWhatPassesThrough` checks b0's and the
Dragon Hand's holes, so the cut shows the central arbor and the mean Sun's tube passing through ([front-dial.md](front-dial.md)).

One-off checks:

- The first version drew each cut face at the cut plane's depth; a side view of Mars's train
  exploded showed whole gear faces in cut red in front of the bronze, so cut faces now keep their
  own depth (one-off, step 19b).
- Faults planted to prove the axis test: the Circular Plate's tubes made solid, b1 and b2 without
  their holes, and the allowed list cut to the arbor alone. The test named the five outer tubes,
  b1, b2, b3, the Moon pointer and the Moon disc, as the parts then were (one-off, step 32).
- The machine cut in half from the side (`--render … --view side --plates none --cutaway half
  --cut-angle 90`, at 7200x4500 and cropped to the axis): one hatched arbor from b3 to the Moon
  pointer inside thin-walled tubes, each gear's cut face stopping at its tube (one-off, step 32).
- Pictures looked at: the whole machine cut in half and in a quarter from the side; Mars's train
  exploded and cut; the Moon's train close up in the window with a quarter cut (hatching at
  different angles on neighbouring parts); `cutaway off` back to the uncut window; a three-frame
  PNG movie of the Saros train with `--cut-open 0:1` (one-off, step 19b).

By hand in the window (owner, 2026-12-08): View → Cutaway and its shortcut, the Cut picker and
the Facing slider, the easing, and the hatching telling touching parts apart, all good.

## Not checked

- No test covers the window's menu item and Settings panel controls, nor the look of the easing
  and hatching: checked once by hand, above.

## Known limits

- The cut is through b1's axis. The back dials' axes are off it, so they are cut off-center.
- Where two solids overlap off the central axis (a tube's end inside the hub it is fixed to, such
  as the Dragon Hand's disc), the cut shows one patch across both, with the hatching of whichever is nearer.
- Each part's pattern comes from its place in the list drawn, so it changes when the parts shown
  change (one train, the evidence view's hidden parts); two neighbours can still get similar
  angles.
- From exactly along the cut plane the cut faces are edge-on and hard to see.

## Decisions

- Cut faces hatched at each part's own angle on a flat red fill, not one flat color, so touching
  parts (the nested tubes) stay apart (owner, 2026-12-08, step 19b proposal).
- Cut faces drawn at their own depth, not the cut plane's: the plane's depth brought them in front
  of nearer parts (step 19b).
- The wedge opens by widening about its middle, from 0° to 180° or 90°, so one amount animates both
  kinds (step 19b).
- Not kept between launches: the window opens with nothing cut (owner, 2026-12-08).
- Default angle 90°, facing the Side view (step 19b).
- Cut colors are exact through the tone mapping (`FrameRenderer.beforeToneMapping`); a change to
  `pbrNeutral` must keep `CutawayTests/cutFacesShowOnlyWhereSomethingIsCut` passing.
