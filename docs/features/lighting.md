# Lighting

## What it does

The mechanism is lit by a photographed studio, "Studio Small 09" by Sergej Majboroda (Poly Haven,
CC0; `StudioEnvironment`; how each part takes its light: [Window, render and
commands](window-and-commands.md#how-it-works)). On top of that light:

- **Ambient occlusion** (step 59): where nearby parts close a point in, less of the studio reaches
  it. The gaps between gears, the roots of teeth, the spiral slots, the case's inner corners and
  the plate under a gear go darker. A gear lying flat on a larger one shows by its edge, even
  from straight behind, where before both read as one bronze disc. A polished face loses the
  reflection that points into a gap and keeps the one that points past the part beside it.
- **Shadows** (step 60): the studio's three brightest lights, its large softbox and two small
  lamps, cast shadows. The softbox's shadows are broad and very soft, the lamps' sharper; a
  shadow is softer the farther it falls from what casts it. The pointers shade the dial, the
  Moon phase ball shades the plate beside it, a gear shades the plate or gear behind it. On a
  polished part a shadow shows only where it hides the light's own reflection.
- **Supersampled stills and movies** (step 59): `--render` and each movie frame are drawn 8
  times, each shifted by a fraction of a pixel, and averaged. Edges and fine lettering come out
  smooth. The window draws once a frame.

Gears face to face seen from straight behind, the plates hidden, shadows off (the window with
`--control --defaults --credit off`, `date 2026-12-13T22:45`, `plates none`, `shadows off`,
`camera 180 0 260`, `capture` with `occlusion off`, then `occlusion on`; of the 4080 × 2420
frame, 1562 × 937 at x 1281, y 783, scaled to 750 × 450), without and with occlusion: the gears
on b1 were invisible without it.

![Without occlusion](lighting-occlusion-off.png)
![With occlusion](lighting-occlusion-on.png)

The front at the epoch (`--render … --view front --date -204-05-12 --shadows off|on --credit off`, scaled to
750 × 468), without and with shadows:

![Without shadows](lighting-shadows-off.png)
![With shadows](lighting-shadows-on.png)

## How to use it

Ambient occlusion and shadows are both on by default. To turn either off (on a Mac where the
window stutters):

- View → Ambient Occlusion or View → Shadows, or the Settings panel's View tab, "Light";
- `--occlusion off` or `--shadows off` for the window, `--render` and `--video`;
- `scripts/control.sh occlusion off` or `scripts/control.sh shadows off` for a running window.

The window keeps the choices between launches, and every exported picture and movie records
them in its settings.

```
.build/release/Antikythera --render gears.png --view back --plates none                   # occlusion and shadows
.build/release/Antikythera --render flat.png --view back --plates none --occlusion off --shadows off   # the studio light alone
```

## How it works

Adapted from the renderer of [Lepine](https://github.com/dk-notice/lepine), a sister project, which has the same studio and material model.

- **Ambient occlusion** (`ScreenSpaceOcclusion`, `AmbientOcclusion.metal`): screen-space
  "ground-truth ambient occlusion" (GTAO, Jimenez et al. 2016, laid out as Intel's XeGTAO). Each
  frame, the scene's distances from the camera are drawn at half size; for each pixel, in two
  directions across the image, the highest surface within 6 mm on each side is found, and the
  share of the sky between those two horizons is integrated exactly. A blur that stays on one
  surface smooths it. The studio-lit pass then reads it (`occlusionAt` in `AmbientOcclusion.h`):
  the diffuse light is multiplied by the open share.
- **Specular occlusion:** one more direction, along the reflection, gives the share of a narrow
  cone (about 6°) round the mirror direction that is open, at any slant
  (`reflectionsAreOccludedAtASlant`). Polished parts (roughness 0.2 and
  under) darken their reflection by it; rougher ones by Lagarde and de Rousiers's rule from the
  diffuse share (2014), with a blend between 0.2 and 0.6.
- **Off** binds a one-pixel image that reads as open everywhere: both shares are then exactly 1,
  so the same shader draws the studio light alone, as before step 59. Nothing of an earlier
  occluded frame carries over (`offDrawsTheStudioLightAlone`).
- **Shadow lights** (`ShadowLights`, copied from Lepine): the studio image's pixels brighter than
  10 times its mean, grouped into connected patches; the three most powerful are the softbox and
  the two lamps, and each takes all its pixels' light. For each the direction, the long and short
  axes and half-widths across the sky, and its share of the diffuse light are worked out once.
- **Shadow maps** (`ShadowMaps`, `ShadowMaps.metal`): each light draws the scene's depth, seen
  along its direction, into a 4096² map spanning the scene's bounding sphere (438 mm across for
  the whole machine, so a texel is about 0.11 mm), one render pass a light. The studio is fixed
  to the world, so the maps are drawn again only when an item, its place or the cut changes:
  orbiting costs nothing, cranking redraws them. With a cut, the removed wedge casts no shadow.
- **Soft edges** (`CastShadows.h`): percentage-closer soft shadows (Fernando, NVIDIA, 2005), as in
  Lepine. The mean depth of the blockers near a point gives their distance; that times the
  light's width gives the edge's width, filtered with 32 samples on a Vogel spiral. The studio
  pass takes each light's share away and gives it back as far as its map lets it reach, so in
  the open the light is exactly the studio's. A reflection is shadowed only where the part of the
  light it shows is blocked. The occlusion darkens only the rest of the studio's light: the shadow
  lights' light is left to the maps.
- **The sample pattern:** the window draws one pass with no history, so its spiral is the same
  in every pixel, and nothing crawls over the shadows as the parts turn. A supersampled still or
  movie frame turns the spiral in each pixel by interleaved gradient noise, differently in each of
  its 8 passes, and the average smooths the edges further.
- **Supersampling** (`Supersampling`): each pass shifts the camera's projection by a point of the
  Halton sequence (bases 2 and 3) within the pixel. Each pass is tone-mapped, then added into a
  half-float sum weighted by 1/8, and the sum is copied to the picture. Averaging after tone
  mapping blends a bright highlight's edge as the eye sees it. Every pass also keeps the 4×
  multisampling the window has.
- **Cost**, measured on an M4 Max: occlusion adds about 0.4 ms of GPU time a frame at
  2560 × 1600 and 0.7 ms at 3456 × 2160, roughly doubling a frame (step 59); a 4-second 1080p
  movie took 1.4 s to write against 1.0 s before. Shadows add about 0.8 ms at 2560 × 1600 and
  1.2 ms at 3456 × 2160 more, and about 0.35 ms on a frame whose parts moved, for drawing the
  maps (step 60, the front view). The three maps take 192 MB of GPU memory, made when a frame is
  drawn with shadows and let go when the window's Shadows goes off, so turning it off saves
  both (a movie written from the window with shadows makes them again).

Only Metal features WebGPU also has, so the web version can port it (`CLAUDE.md`,
"Architecture"): render and compute passes, half-float textures, additive blending, depth texture arrays drawn
one slice a pass, and comparison samplers.

## Files

- In the Renderer: the occlusion in `ScreenSpaceOcclusion` and its shaders; the shadows in
  `ShadowLights` and `ShadowMaps`, their soft edges in `CastShadows.h`, each light blurred as the
  studio image is (`StudioEnvironment`); `Supersampling`; the passes in
  `FrameRenderer.renderFrame`; the switches `RenderScene.occlusion` and `RenderScene.shadows`.
- The switches, in App: `LaunchOptions`, `ControlCommand` and `Viewer`, the View menu and
  `SettingsPanel`'s Light group, `SavedSettings`, `ExportRecord`; the passes for `--render` in
  `AntikytheraMain` and for movies in `Movie`.
- Tests: `AmbientOcclusionTests` (gaps darkened, a wall's foot on a made-up block and plate,
  slanted reflections, the cut, off, supersampling's brightness; drawn without shadows),
  `ShadowTests` (the three lights, shadows only darkening, the maps following the parts and let
  go), `StudioLightTests` (the studio image in half floats), `ReferenceImageTests` (the stored
  pictures, drawn with both, all bronze); the switches in `LaunchOptionsTests` (both on unless
  turned off), `ControlChannelTests`, `SavedSettingsTests`, `ExportCreditTests`.

## Known limits

- Screen-space: only what the camera sees can occlude. A part hidden behind another, or outside
  the picture, darkens nothing, so occlusion can change a little as the camera turns.
- No part reflects another: bronze reflects the studio, never bronze. Reflections need ray
  tracing (`docs/ideas.md`). Only the three brightest lights cast shadows; the rest of the studio
  is darkened by the occlusion alone.
- In the window, zoomed in close, a wide soft edge shows faint bands, copies of the blocker's edge
  from the fixed 32-sample pattern, and a lamp's sharp edge can show the map's 0.11 mm steps.
  Stills and movies smooth the bands; a still zoomed in as close still shows the steps
  ([labels.png](labels.png), a 960 × 600 crop of a 3840 × 2400 render, round g1 and the Saros
  pointer's bracket). Cranking in the window showed no flicker in a check by eye (2026-12-13).
- Only a surface within the 6 mm reach of a point occludes it, fading from 4.2 mm (`traceSlice`
  in `AmbientOcclusion.metal`). Seen from straight above, a wall taller than about 6 mm darkens
  nothing at its foot: only its top shows, and that is out of reach; seen at a slant, its face
  is in reach and does. The gaps between gears and plates are a few millimeters, within it
  (`darkeningFallsAtTheFootOfAWall`, step 66).
- At the whole machine's view a half-size pixel is about 1 mm, so gaps much under a millimeter
  show only when zoomed in.
- A supersampled picture is not always the same to the byte: drawn again with nothing changed,
  about one render in 200 to 700 had 1 to 5 pixels one level out of 255 (2,000 renders a
  variant on an M4 Max, 2026-12-14; shadows and occlusion on or off alike; none in 2,000
  single-pass renders). The eight passes are summed in 16-bit floats, and the GPU's last bit
  sometimes tips a pixel's rounding to 8 bits. Tests that two renders match allow that much
  (`GPUNoise`), and `scripts/compare-outputs.sh` keeps each version of a picture that differs.
- Not seen on an M1: the 6 mm reach and the cost were judged on an M4 Max. The M1 estimate
  (occlusion roughly 3 to 6 ms a frame at 2560 × 1600, shadows about 5 to 6 ms more, from its GPU being
  6 to 8 times slower) is a guess; the maps' 192 MB, while shadows are on, come out of an M1's shared memory.

## Decisions

- **Screen-space GTAO, not ray tracing** (owner, 2026-12-10, for batch 8): the web version must
  light the same, and WebGPU has no hardware ray tracing.
- **A 6 mm reach** (step 59, chosen): at Lepine's 3 mm, set there for a watch, the stacked gears
  under the Circular Plate stayed flat at the whole machine's view.
- **An off switch, on by default** (recommended, owner OK'd, 2026-12-13): for slower Macs; v0.8 ran on
  an M1 with macOS 15 (2026-12-13), felt as fast as on the M4 Max (the owner, 2026-12-15; not
  measured).
- **No reflection capture** (owner, 2026-12-13): one captured from the mechanism's center sees
  only the inside of b1 and the plates, so every polished part would reflect the same close
  bronze. The specular occlusion darkens blocked reflections instead.
- **8 passes for stills and movies** (step 59, chosen): against 16, a 1920 × 1080 still differs
  by more than 3 levels a channel in 1.2% of its pixels, at three-quarters of the time.
- **One occlusion pattern for every pass** (recommended, owner OK'd, 2026-12-13): a still's
  passes share the occlusion's 4 × 4 pattern, as their shifts are under a pixel. Turning it in
  each pass was tried and left out: at 640 × 400 on the back gearing, an 8-pass still's
  darkening was measured at the pattern's periods (4 and 8 pixels, across, down and diagonal),
  and the turn moved it no more than chance, up at some periods and down at others (8 pixels
  across: 0.0026 of the total without, 0.0038 with; down: 0.0105 without, 0.0089 with). The
  blur already removes the pattern.
- **Shadow maps with percentage-closer soft shadows, not ray tracing** (step 60, adapted from
  Lepine): the web version must cast the same shadows. Each light's map in a pass of its own, as
  WebGPU can't choose the slice in a vertex shader.
- **4096² maps** (step 60, chosen): at 2048 the window's close-ups showed the shadows' edges
  stepped texel by texel. The bias, 0.02 mm, is Lepine's 0.005 mm scaled with the texel.
- **One sample pattern for the window** (step 59's finding; recommended, owner OK'd,
  2026-12-13): Lepine's spiral turned in each pixel suits passes that are averaged; in one pass
  the noise would crawl over the shadows. 32 filter samples, not Lepine's 16, so the bands it
  leaves are faint (step 60).
- **No contact shadows** (step 60): the plan allowed them if gears lying face to face still read
  as one disc; with the occlusion and the shadows together they don't (`camera 180 0 260`, plates
  hidden), so none were added.
- **A Shadows switch, on by default** (recommended, owner OK'd, 2026-12-13): for slower Macs.
- **The window and `capture` draw one pass** (step 59): `capture` must show what the window does.
  A test that looks at single pixels of a `--render` picture draws one pass
  (`AntikytheraMain.frame(…, passes: 1)`, as `CutawayTests` does), or the averaged edges move it.
- **The studio as Lepine set it** (step 1): its turn (1.0 rad) and exposure (1.15) are kept as
  they were chosen there.
- **The studio light decoded as half floats** (step 57), which every Apple GPU filters, on every
  Mac alike, so every Mac lights the parts from the same image the reference pictures were made
  with. Lepine's 32-bit floats only M3 and later filter. The image itself loses nothing: the
  `.hdr` file's 8-bit mantissas fit half floats exactly and its brightest lamp is 548, against
  half floats' 65,504 (`StudioLightTests`, which fails if a new studio image doesn't fit). Its
  blurred levels are averaged in half floats, so pictures differed from the 32-bit ones by at
  most 1 in 255 on under 2% of channels.
