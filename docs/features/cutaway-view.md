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

(The window, started with `--control --defaults --credit off`, with `epoch`, `train all`, `cutaway half 90`,
`camera 70 15 200 0 -20 15`, then, a second or more later, once the cut has eased open,
`capture`; the frame scaled to 960 × 570.)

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
- Movies: `--video … --cutaway half --cut-open 0:1` opens over the movie; the options, and the
  `video` command's `cutaway` and `cut-open`: [video.md](video.md#how-to-use-it).
- On the web (step 78c): the Views drawer's **Cutaway**, None, Half or Quarter, with **Facing**
  while cut; it eases open as the window's does ([web-viewer.md](web-viewer.md#how-to-use-it)).
- Opening a cut from a face seen straight on turns the camera 35° towards the side the wedge
  faces, in the window and on the web; changing Facing doesn't
  ([window-and-commands.md](window-and-commands.md#how-to-use-it)).

Look at an angle to the cut: straight at the cut plane, little but cut faces shows; along it,
little is cut.

## How it works

- **The cut is data** (`Cut`, in Scene): a line (b1's axis) and two planes through it, each
  with a normal pointing into the wedge. A point is removed when it is on the normal side of both.
  Equal normals make one plane, a half-section. Scene's `Cutaway` turns a kind, an angle and an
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
- **Solid on the axis:** only the central arbor, b3 and the Moon phase cylinder are solid on
  b1's axis; every other part there is hollow, so the cut shows the arbor inside hollow tubes,
  not one part's metal across another's. b0 and the Dragon Hand have holes that let the central
  arbor and the mean Sun's tube through ([front-dial.md](front-dial.md)).
- **Exact colors:** the cut colors are written as the light that the exposure and the tone
  mapping turn back into exactly the sRGB chosen (`FrameRenderer.beforeToneMapping`).
- **Closed meshes:** `Mesh.edgeProblems(touchingShells:)` finds edges not used as often one way as
  the other. Closed pieces that touch along an edge, as the drilled calendar ring's wedges do,
  pass. The crown gears' (a1's, q1's) tooth bands had no floor; they are closed solids now,
  reaching down into the disc.
- **The window's easing** (`Viewer.shownCutaway`) eases only the amount open, as the exploded view
  eases its amount (smoothstep, a second for the whole way); kind and angle change at once.
- **On the web** the core works out the cut from the same `Cutaway` and hands each part its
  pattern, and the cut's three shader functions are ported to WGSL
  ([web-renderer.md](web-renderer.md#how-it-works)).
- **A movie's amount open** at frame *i* of *n* is the start plus (end − start) × *i* / (*n* − 1)
  (`Movie.cutaway(ofFrame:)`, with `Ramp`, the type the exploded view's movie ramp uses too).

## Files

- The cut as data in `Cut` (colors, hatching, each item's pattern) and the kind, angle, amount
  open and the wedge's planes in `Cutaway`, in Scene; meshes closed by `Mesh.edgeProblems` and
  `CrownGearShape`, in Geometry.
- Drawn by `FrameRenderer` (the cut pipeline, culling, `beforeToneMapping`) and the shader
  function `meshCutFragment`, with the cut in `RenderScene`, in Renderer.
- In App: the `cutaway` command and the easing in `Viewer`, read by `ControlCommand`,
  `LaunchOptions` and `AntikytheraMain`; written as text by `Cutaway.text`; a movie's ramp in
  `Movie` and `Ramp`; the menu item in `AntikytheraApp` and the Views drawer's section in
  `ViewsDrawer`; `SavedSettings` keeps none of it.
- On the web: `CutWords`, in WebCore; the WGSL twins in `mesh.wgsl` and `shadow-maps.wgsl`; the
  drawer's section in `Web/index.html`.

- Tests: `CutawayTests` (every drawn mesh closed; the wedge where its angle says; cut faces only
  where something is cut, and the uncut picture exactly at amount 0; only what is fixed on the
  central arbor solid on the axis; the command's easing on the window's clock; `--render` and
  `--video` taking the cut; nothing kept between launches), `FrontDialStackTests` (b0's and the
  Dragon Hand's holes), `CutWordsTests` (the web's codes and words); the web's pictures against
  the Mac's in `Web/renderer/check.py`'s cut cases.

## Known limits

- The cut is through b1's axis. The back dials' axes are off it, so they are cut off-center.
- Where two solids overlap off the central axis (a tube's end inside the hub it is fixed to, such
  as the Dragon Hand's disc), the cut shows one patch across both, with the hatching of whichever is nearer.
- Each part's pattern comes from its place in the list drawn, so it changes when the parts shown
  change (one train, the evidence view's hidden parts); two neighbors can still get similar
  angles.
- From exactly along the cut plane the cut faces are edge-on and hard to see.
- No test covers the window's menu item and Views drawer controls, nor the look of the easing
  and hatching; they were checked once by hand (owner, 2026-12-08). The web's drawer likewise,
  in the in-app browser at desktop and phone sizes (step 78c).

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
  `pbrNeutral` must keep `CutawayTests/cutFacesShowOnlyWhereSomethingIsCut` passing, and reach
  the web's copy of `beforeToneMapping` in `renderer.js` (`cutLight`), which only
  `Web/renderer/check.py`'s cut cases hold to it.
