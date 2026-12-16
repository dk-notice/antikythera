# The renderer in WebGPU

## What it does

Draws the mechanism in a web browser the way the Mac app draws it. The Mac's Metal renderer is
ported by hand to WebGPU and its shading language, WGSL, with no libraries. The web viewer's
mechanism is lit by the same photographed studio, with the same materials, finishes,
bronze age, ambient occlusion and shadows as the Mac app ([lighting.md](lighting.md)), and cut
away as the Mac cuts it ([cutaway-view.md](cutaway-view.md)). The
viewer around it, its bar and camera, is [web-viewer.md](web-viewer.md).

Mac app (left) and Chrome (right), the front at the epoch with occlusion and shadows, drawn at
960 × 600 by `Web/renderer/check.py` (scaled to 1200 wide), which also measured how far apart
they are:

![The Mac's picture and the web's](web-renderer.png)

| Case | Occlusion and shadows | Mean difference over 4 × 4 blocks (of 255) | Blocks off by more than 16 | Pixels off by more than 16 |
|---|---|---|---|---|
| Front, the epoch | off | 0.71 | 0.10% | 2.7% |
| Back, the epoch | off | 0.68 | 0.07% | 2.3% |
| Side, 2026-12-14 | off | 0.09 | 0.02% | 0.1% |
| Front, 2026-12-14, used bronze | off | 0.55 | 0.03% | 2.3% |
| Front, the epoch | on | 0.72 | 0.10% | 2.6% |
| Back, the epoch | on | 0.84 | 0.12% | 3.0% |
| Side, 2026-12-14 | on | 0.09 | 0.02% | 0.1% |
| Front, 2026-12-14, used bronze | on | 0.60 | 0.03% | 2.1% |
| Front, 92 days after the epoch | on | 0.71 | 0.09% | 2.6% |
| Back, 92 days after the epoch | on | 0.84 | 0.12% | 3.1% |
| Front, the same, 354-day ring | on | 0.71 | 0.09% | 2.6% |
| Front, the Dragon Hand's case | on | 0.72 | 0.09% | 2.6% |
| Side, the epoch, used bronze, half cut facing 90° | on | 0.90 | 1.22% | 2.6% |
| Side, the epoch, used bronze, quarter cut facing 45° | on | 0.19 | 0.10% | 0.4% |
| The same quarter cut, with FXAA | on | 0.22 | 0.16% | 0.5% |

(Measured 2026-12-15, step 78c.) The four rows from "92 days after the epoch" to "the Dragon Hand's case" use the stored reference pictures' dates and options (`ReferenceImageTests`); the first eight use the epoch and 2026-12-14, and the cuts the epoch in used bronze. The
pixels that differ lie on edges: thin lines, letters and the rims of rings. The Mac's `--render`
averages 8 slightly shifted passes, and the web draws one, as the Mac's window does.

## How to use it

The page that uses it is the web viewer: how to serve and open it is in
[web-viewer.md](web-viewer.md#how-to-use-it). It draws in used bronze, the Mac app's default. A
browser without WebGPU, or with it turned off, shows a sentence saying so instead.

To compare with the Mac, run `Web/renderer/check.py` (below).

## How it works

- **One port, kept parallel.** `mesh.wgsl` is `Shaders.metal`'s studio-lit path with
  `MeshShading.h` and `Finishes.h`, function for function in the same order, so a change on one
  side is easy to carry to the other. Among the other WGSL files are `environment.wgsl` (the
  studio's blur and DFG table, from `Environment.metal`), `tone.wgsl` (Khronos PBR Neutral) and
  `mapping.wgsl` (the equirectangular mapping both need, put in front of each by `renderer.js`);
  only `fxaa.wgsl` has no Metal twin (below).
  The comments explaining *why* stay in the Metal files.
- **The passes**, as `FrameRenderer` draws one window frame: the shadow maps, if the parts
  moved; the occlusion's half-size distances, estimate and blur; the parts lit into a 4×
  multisampled half-float image, resolved, then tone-mapped over the background into an sRGB
  view of the target (or, where 4× is slow, one sample a pixel, then FXAA: below). The canvas itself is plain 8-bit; its `-srgb` view converts on write, as the
  Mac's `bgra8Unorm_srgb` target does. One uniform buffer holds every part's uniforms, each picked
  by a dynamic offset.
- **Without multisampling where it is slow** (step 76f). Safari shades every sample of a
  multisampled pass, four times a pixel (WebKit bug 326660), so its frames were 5 to 9 times
  slower than without ([web-viewer.md](web-viewer.md#measuring-its-speed)). Once the page has
  opened, `multisampling-check.js` times the real scene, offscreen at the screen's full size
  (the largest the window can become), one untimed frame, then the quicker of two; a check
  during which the page went out of view is run again. At 4× under 25 ms (Chrome: 1 to 3 ms), it stops there. Slower, it times the
  scene without multisampling too, and keeps that only if at least twice as fast; a slow GPU
  without the bug keeps 4×. Safari on this Mac: 46 ms at 4×, 7 ms without. The browser's name is
  never read, so a fixed Safari gets 4× back by itself.
- **FXAA without multisampling** (`fxaa.wgsl`): the tone mapping then goes into an 8-bit sRGB
  picture, which FXAA 3.11's quality algorithm (Timothy Lottes, NVIDIA, 2011) smooths on its way
  to the screen: it finds a jump in brightness, follows the edge to its ends and blends across it.
  Its softening of single-pixel specks is turned down from Lottes's 0.75 to 0.25: at 0.75 the
  dials' engraved ticks and letters came out washed out at density 2. Web only: the Mac keeps 4×
  multisampling, so this pass has no Metal twin.
- **The studio light** (`studio.js`): the same `studio_small_09_2k.hdr`, decoded by our own reader
  of Radiance's RGBE format into half floats. Each value is mantissa · 2^(exponent − 136), which is
  how Apple's ImageIO decodes it: all 6.3 million values of this file came out equal. WebGPU has
  no `generateMipmaps`, so the mip levels are made on the CPU, each texel the mean of four. The
  diffuse light's nine terms are summed from level 3, as on the Mac. The GPU then blurs the image
  for each roughness and integrates the DFG table, as `StudioEnvironment` does.
- **What the core gives:** each part's aged material, whether it shows wear, and its wood's
  grain come from WebCore (`PartWords`), so the age's and finishes' rules stay in Scene
  ([web-core.md](web-core.md)). New meshes (lettering is built the first time it is drawn) are
  copied to the GPU after each `parts`, as `FrameRenderer.catchUp` does.
- **The cut** (step 78c): `meshCutFragment`, the occlusion's `meshCutDistanceFragment` and the
  shadow maps' `shadowMapCutFragment`, ported as the rest, each pass drawn with a cutting
  pipeline only while something is cut, as `FrameRenderer` does; the lit and distance passes
  then draw back faces, while the shadow maps keep only the faces towards each light. The
  cut's planes and colors come from the core (`core.cut`), each part's hatching from its words;
  only turning the colors into the light the tone mapping gives back exactly
  (`FrameRenderer.beforeToneMapping`) is copied into `renderer.js`. WGSL lets `fwidth` run only
  where every pixel of a quad takes the same path, so the Metal loop's `continue` became an
  `if`, with the same arithmetic. The shadow maps read the frame's uniforms as far as the cut's
  planes (`FrameCut`) and are drawn again when the cut changes.
- **Ambient occlusion** (`occlusion.js`, `occlusion.wgsl`, `occlusion-passes.wgsl`): the Mac's
  screen-space GTAO, pass for pass ([lighting.md](lighting.md#how-it-works)). WebGPU has no
  sampler that reads zero outside an image, so the distances are read with a bounds check, as
  the Metal file already does for this port.
- **Shadows** (`shadow-lights.js`, `shadows.js`, `shadows.wgsl`, `shadow-maps.wgsl`): the
  softbox and two lamps found in the studio image as `ShadowLights` finds them, each blurred as
  the studio is into a layer of its own, and three 4096² depth maps drawn one layer a pass,
  again only when a part or its place changes. The lights are worked out in doubles where Swift
  uses 32-bit floats; they come out as the Mac's (softbox half-widths about 13° × 11°, 25° up; lamps about
  2.7° × 1.2°, 13° up). WGSL counts the shadow bindings as used even where `castShadows` is off,
  so the pipeline without shadows is given a stand-in of 1 × 1 textures.
- **Shared WGSL.** As Metal includes a header, `renderer.js` puts the shared files in front of
  each module: `mapping.wgsl`, `occlusion.wgsl` and `shadows.wgsl` before `mesh.wgsl`.
- **Uniforms laid out as Metal's.** Metal gives a `float3` 16 bytes, WGSL a `vec3f` 12, so a
  scalar after one lands 4 bytes apart. Each such WGSL field carries `@align(16)`, and the
  byte offsets JavaScript writes are one table per struct in `renderer.js`.
- **The camera** (`camera.js`) is `OrbitCamera`'s named views and `CameraMatrices`' matrices.
  WebGPU's depth range is Metal's, 0 to 1.

### Checked against the Mac

`Web/renderer/check.py` builds the core and the Mac app and has the Mac render each case of
`check-cases.json` with `--render`, with occlusion and shadows and the options as the case says. It serves `Web/` on a loopback
port for the check's length and opens `check.html` in Chrome without a window. The page draws
the same cases in WebGPU and measures each against the Mac's picture. Chrome is driven through
its DevTools pipe (`--remote-debugging-pipe`), not a port, since its "virtual time" doesn't wait
for the GPU. Both pictures of each case are left in `Web/renderer/.check/`.

Each case says whether occlusion and shadows are on; the cases at the stored reference
pictures' dates are drawn in the default look, all bronze, on both sides. A case passes when, over 4 × 4 blocks, the mean difference
is at most 1.0 of 255 and at most 0.25% of blocks are off by more than 16. Lowering the exposure
by 4% gave a mean of 1.8 to 2.5 on the front and back, so the check catches an error of that
size; the side view is mostly background and caught it only weakly (0.68). It catches the web
drawing without shadows or without occlusion on every front and back case, but not on the side.

Three cases are marked `fxaa` and drawn a second time without multisampling, with FXAA, as Safari
draws them, and compared with the same Mac picture (`<name>-fxaa`). Their limits are looser,
a mean of 3.0 and 5% of blocks off by more than 16: one sample a pixel at 960 × 600, where the dials' ticks are
thinner than a pixel, against the Mac's 8-pass average (measured on the front and back 1.27 and 2.16, 1.3% and 3.5%).
They catch a broken pass, not a shade; how FXAA looks was judged in pictures at density 2. The
page's multisampling check also runs on the first case and must keep Chrome at 4×.

Two cases are cut away (`cut`), as `--cutaway` and `--cut-angle` draw them, within their own
limits, a mean of 1.0 and 2% of blocks (the quarter's FXAA pass keeps the FXAA limit): where a surface lies in the cut plane, the Mac's 8
passes average a sliver the web's one pass draws whole. Against a one-pass Mac render (set by
hand, once), the half cut differed by a mean of 0.01 and 0.01% of blocks, as every other case
did, so the port draws what Metal draws.

One case is the Saros guide card from the back (`guide`, step 80b), as `--guide` draws it, within
its own limits, a mean of 1.0 and 1% of blocks: the spotlight draws what shows through the back
plate's spiral slots nearly black, so the slots' edges are sharp black on bright bronze, where
the Mac's 8 passes and the web's one differ most (measured 0.85 and 0.61%; the same view without
the guide 0.86 and 0.13%). Against a one-pass Mac render (set by hand, once), it differed by 0.03
and 0.00%.

## Files

- In `Web/renderer/`: `renderer.js` (the device, the studio's preparation, the meshes, the
  passes), `studio.js`, `camera.js`, the occlusion's and shadows' files (above),
  `multisampling-check.js` and `fxaa.wgsl` (step 76f), the WGSL files,
  and the check (`check.py`, `check.html`, `check-cases.json`). `studio_small_09_2k.hdr` there is a link to the Renderer's
  copy. The page is `Web/index.html`.
- What the page draws comes from the core, `Web/core/core.js` ([web-core.md](web-core.md)).
- Tests: `UniformLayoutTests` (in AppTests) lays out each struct by Metal's rules and WGSL's,
  reads the JavaScript's offset tables, and compares all three with Swift's layout, the
  occlusion's and shadows' structs included, and the shadow maps' partial copy of the frame's
  (`FrameCut`); it also holds the constants the web copies
  (exposure, studio turn, background, samples, blur levels, the occlusion's reach, the shadow
  maps' size and bias, the shadow lights' threshold and count).

## Known limits

- Occlusion and shadows are switched in the Settings drawer
  (step 77a), kept between visits, or off from the start by a link (`?shadows=off`, `?occlusion=off`:
  [web-viewer.md](web-viewer.md#links)).
- The three shadow maps take 192 MB of GPU memory, made at load (with `?shadows=off`, only when
  Shadows is first turned on) and let go when Shadows is turned off (`letGoOfShadowMaps`), as the Mac does (step 77a). A device
  short of memory fails at load, unless the page is opened with `?shadows=off`
  ([web-viewer.md](web-viewer.md#links)) or Shadows was kept off, which doesn't make them. Desktop first; an iPhone 18 Pro drew with them (step 76d), other phones untried.
- One pass and no history, as the Mac's window: a line thinner than a pixel, such as the
  engraved dividers between the back dials' cells at 960 × 600, breaks into dots where the
  Mac's 8-pass still shows a faint line. The Mac's window draws one pass too, so it should break
  up alike at that size in pixels (a guess: the window was looked at only at 4080 × 2420, where
  the dividers are solid lines).
- Checked in Chrome on this Mac (Apple GPU, Metal) only; Safari on this Mac and on an iPhone 18 Pro
  only run through the benchmark ([web-viewer.md](web-viewer.md#measuring-its-speed)), its pictures not compared. Firefox
  with WebGPU turned on, on Linux with an NVIDIA RTX 4090, and Safari on a MacBook and an iPhone
  reported working (the owner, 2026-12-15), their pictures not compared; Edge untested. Firefox
  on Linux without WebGPU shows the message saying the browser has no WebGPU (the owner,
  2026-12-15).
- Safari draws without multisampling, so its edges are FXAA's, not the Mac's: lines thinner than
  a pixel break up more, and at density 1 the dials' ticks are darker dots where the Mac shows
  faint lines. At the density of Apple's screens (2 or 3) they read as in Chrome. Safari's
  pictures were looked at on this Mac, not compared by `check.py`.
- The multisampling check costs a Safari visitor six frames at load, three of them slow (about
  a sixth of a second on this Mac), and it is repeated at every load. A frame slowed by something else at
  that moment (another program on the GPU) could keep 4× in Safari, or, if the 4× frames alone
  were slowed, drop it in Chrome; neither was seen. The page's density is set when it opens, so
  moving the window to a screen of another density isn't checked again.
- `check.py` needs Chrome at its usual place in `/Applications`, and runs only by hand: no test
  in `scripts/test.sh` drives a browser.
- `UniformLayoutTests` lives in AppTests, which needs Metal, so it runs only in the Mac's
  `scripts/test.sh`, not in the Linux CI ([ci-and-site.md](ci-and-site.md#decisions)).

## Decisions

- **A hand port to WGSL, no libraries** (owner, 2026-12-10; re-confirmed 2026-12-14): Three.js
  and a WebGL fallback were declined, so both sides draw alike from the same shader logic.
- **Split in two** (recommended, owner OK'd, 2026-12-14): 75a the studio-lit mechanism, 75b
  occlusion and shadows, each checked against the Mac.
- **4096² shadow maps everywhere** (recommended, owner OK'd, 2026-12-14): WebGPU guarantees
  textures up to 8192 on every device, so the planned fallback to 2048 was dropped; one size
  draws the same shadows as the Mac.
- **The reference pictures' cases against a fresh Mac render** (recommended, owner OK'd,
  2026-12-14): not against the stored pictures, which are 640 × 400; the same dates and
  options, in the default look, all bronze, on both sides (since owner, 2026-12-14).
- **No supersampling on the web** (recommended, owner OK'd, 2026-12-14): the web version exports
  no stills, and the window draws one pass.
- **WGSL structs laid out as Metal's** (step 75a): with `@align(16)`, JavaScript writes the same
  offsets Swift does, and one test compares all four.
- **The tolerance over 4 × 4 blocks** (recommended, owner OK'd, 2026-12-14): pixel by pixel, 2%
  of a picture differs at edges from the passes alone; over blocks, a wrong light or color still
  shows. The limits are above.
- **Chrome driven over its DevTools pipe** (step 75a): `--dump-dom` with a virtual-time budget
  returned before the GPU had drawn, and a pipe opens no port.
- **The mip levels on the CPU** (step 75a): WebGPU has no `generateMipmaps`, and level 3 is
  needed on the CPU for the diffuse light anyway.
- **The scene itself decides multisampling** (owner, 2026-12-15, from Gemini's suggestion):
  not the browser's name, so a fixed Safari gets 4× back. Two probes on a small test drawing
  were tried first and failed in Chrome: counting the shader's runs with a storage-buffer counter
  (the write itself made Chrome shade every sample: 4 a pixel) and reading each sample's position
  (it stays at the pixel's center even when shading per sample). Anything that shows per-sample
  shading also causes it.
- **The FXAA cases' looser limit** (recommended, owner OK'd, 2026-12-15): a mean of 3.0 and 5%
  of blocks, to catch a broken pass; one sample a pixel can't meet the 8-pass Mac average's.
- **The cut cases' limit** (recommended, owner OK'd, 2026-12-15, step 78c): a mean of 1.0 and
  2% of blocks, for the slivers in the cut plane (measured 0.90 and 1.22%). Rejected: a
  `--passes` option for the Mac's stills, and testing the half cut only at a facing where few
  surfaces lie in the plane.
- **The guide cases' limit** (recommended, owner OK'd, 2026-12-16, step 80b): a mean of 1.0
  and 1% of blocks, for the spiral slots' black edges (measured 0.85 and 0.61%). Rejected:
  dropping the picture case and relying on the core check's colors alone.
- **FXAA, not a higher density** (step 76f): drawing at twice the density shades four times the
  pixels, the very cost being removed. FXAA's softening at 0.25 (Lottes: 0.75), chosen in pictures
  at densities 1 and 2.
- **The studio file linked, not copied** (step 75a): one file in the repository, so the web and
  the Mac can't light from different images.
