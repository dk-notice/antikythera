# Lighting

## What it does

The mechanism is lit by a photographed studio, "Studio Small 09" by Sergej Majboroda (Poly Haven,
CC0; `StudioEnvironment`, [Window, render and commands](window-and-commands.md)). On top of that light:

- **Ambient occlusion** (step 59): where nearby parts close a point in, less of the studio reaches
  it. The gaps between gears, the roots of teeth, the spiral slots, the case's inner corners and
  the plate under a gear go darker. A gear lying flat on a larger one shows by its edge, even
  from straight behind, where before both read as one bronze disc. A polished face loses the
  reflection that points into a gap and keeps the one that points past the part beside it.
- **Supersampled stills and movies** (step 59): `--render` and each movie frame are drawn 8
  times, each shifted by a fraction of a pixel, and averaged. Edges and fine lettering come out
  smooth, and the occlusion's dither pattern is averaged away. The window draws once a frame.

Gears face to face seen from straight behind, the plates hidden (`camera 180 0 260`), without and
with occlusion: the gears on b1 were invisible without it.

![Without occlusion](lighting-occlusion-off.png)
![With occlusion](lighting-occlusion-on.png)

## How to use it

Ambient occlusion is on by default. To turn it off (on a Mac where the window stutters):

- View → Ambient Occlusion, or the Settings panel's View tab, "Light";
- `--occlusion off` for the window, `--render` and `--video`;
- `scripts/control.sh occlusion off` for a running window.

The window keeps the choice between launches, and every exported picture and movie records it
in its settings.

```
.build/release/Antikythera --render gears.png --view back --plates none                   # with occlusion
.build/release/Antikythera --render flat.png --view back --plates none --occlusion off    # the studio light alone
```

## How it works

Adapted from Lepine's renderer, which has the same studio and material model.

- **Ambient occlusion** (`ScreenSpaceOcclusion`, `AmbientOcclusion.metal`): screen-space
  "ground-truth ambient occlusion" (GTAO, Jimenez et al. 2016, laid out as Intel's XeGTAO). Each
  frame, the scene's distances from the camera are drawn at half size; for each pixel, in two
  directions across the image, the highest surface within 6 mm on each side is found, and the
  share of the sky between those two horizons is integrated exactly. A blur that stays on one
  surface smooths it. The studio-lit pass then reads it (`occlusionAt` in `AmbientOcclusion.h`):
  the diffuse light is multiplied by the open share.
- **Specular occlusion:** one more direction, along the reflection, gives the share of a narrow
  cone (about 6°) round the mirror direction that is open. Polished parts (roughness 0.2 and
  under) darken their reflection by it; rougher ones by Lagarde and de Rousiers's rule from the
  diffuse share (2014), with a blend between 0.2 and 0.6.
- **Off** binds a one-pixel image that reads as open everywhere: both shares are then exactly 1,
  so the same shader draws the studio light alone, as before step 59. Nothing of an earlier
  occluded frame carries over (`offDrawsTheStudioLightAlone`).
- **Supersampling** (`Supersampling`): each pass shifts the camera's projection by a point of the
  Halton sequence (bases 2 and 3) within the pixel. Each pass is tone-mapped, then added into a
  half-float sum weighted by 1/8, and the sum is copied to the picture. Averaging after tone
  mapping blends a bright highlight's edge as the eye sees it. Every pass also keeps the 4×
  multisampling the window has.
- **Cost**, measured on an M4 Max (step 59): occlusion adds about 0.4 ms of GPU time a frame at
  2560 × 1600 and 0.7 ms at 3456 × 2160, roughly doubling a frame. A 4-second 1080p movie took
  1.4 s to write against 1.0 s before.

Only Metal features WebGPU also has, so the web version can port it (`CLAUDE.md`,
"Architecture"): render and compute passes, half-float textures, additive blending.

## Files

- `Sources/Renderer/`: `ScreenSpaceOcclusion.swift`, `AmbientOcclusion.metal`,
  `AmbientOcclusion.h`, `Supersampling.swift`; the passes in `FrameRenderer.swift`
  (`renderFrame`'s `passes`), the shading in `Shaders.metal`; `RenderScene.occlusion`
- `Sources/AntikytheraApp/`: `--occlusion` in `LaunchOptions.swift`, the `occlusion` command in
  `ControlCommand.swift` and `Viewer.swift`, the menu item in `AntikytheraApp.swift`, the
  panel's "Light" in `SettingsPanel.swift`, `SavedSettings.swift`, `ExportRecord.swift`; the
  passes for `--render` in `AntikytheraMain.frame` and for movies in `Movie.write`
- Tests: `AmbientOcclusionTests` (with `renderFollowsTheOcclusionOption`), `ReferenceImageTests` (the stored pictures, drawn with both),
  `LaunchOptionsTests/occlusionIsOnUnlessTurnedOff`, `ControlChannelTests`,
  `SavedSettingsTests`, `ExportCreditTests`

## Known limits

- Screen-space: only what the camera sees can occlude. A part hidden behind another, or outside
  the picture, darkens nothing, so occlusion can change a little as the camera turns.
- No part shadows another from the studio's lamps, and no part reflects another: bronze reflects
  the studio, never bronze. Shadows are step 60; reflections need ray tracing (`docs/ideas.md`).
- At the whole machine's view a half-size pixel is about 1 mm, so gaps much under a millimeter
  show only when zoomed in.
- Not seen on an M1: the 6 mm reach and the cost were judged on an M4 Max. The M1 estimate
  (roughly 3 to 6 ms a frame at 2560 × 1600, from its GPU being 6 to 8 times slower) is a guess.

## Decisions

- **Screen-space GTAO, not ray tracing** (owner, 2026-12-10, for batch 8): the web version must
  light the same, and WebGPU has no hardware ray tracing.
- **A 6 mm reach** (step 59, chosen): at Lepine's 3 mm, set there for a watch, the stacked gears
  under the Circular Plate stayed flat at the whole machine's view.
- **An off switch, on by default** (recommended, owner OK'd, 2026-12-13): for slower Macs, the
  M1 not yet seen running.
- **No reflection capture** (owner, 2026-12-13): one captured from the mechanism's center sees
  only the inside of b1 and the plates, so every polished part would reflect the same close
  bronze. The specular occlusion darkens blocked reflections instead.
- **8 passes for stills and movies** (step 59, chosen): against 16, a 1920 × 1080 still differs
  by more than 3 levels a channel in 1.2% of its pixels, at three-quarters of the time.
- **The window and `capture` draw one pass** (step 59): `capture` must show what the window does.
  A test that looks at single pixels of a `--render` picture draws one pass
  (`AntikytheraMain.frame(…, passes: 1)`, as `CutawayTests` does), or the averaged edges move it.
