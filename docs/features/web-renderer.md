# The renderer in WebGPU

## What it does

Draws the mechanism in a web browser the way the Mac app draws it. The Mac's Metal renderer is
ported by hand to WebGPU and its shading language, WGSL, with no libraries. The web viewer's
mechanism is lit by the same photographed studio, with the same materials, finishes,
bronze age, ambient occlusion and shadows as the Mac app ([lighting.md](lighting.md)). The
viewer around it, its bar and camera, is [web-viewer.md](web-viewer.md).

Mac app (left) and Chrome (right), the front at the epoch with occlusion and shadows, drawn at
960 × 600 by `Web/renderer/check.py` (scaled to 1200 wide), which also measured how far apart
they are:

![The Mac's picture and the web's](web-renderer.png)

| Case | Occlusion and shadows | Mean difference over 4 × 4 blocks (of 255) | Blocks off by more than 16 | Pixels off by more than 16 |
|---|---|---|---|---|
| Front, the epoch | off | 0.64 | 0.08% | 2.4% |
| Back, the epoch | off | 0.67 | 0.07% | 2.3% |
| Side, 2026-12-14 | off | 0.09 | 0.02% | 0.1% |
| Front, 2026-12-14, used bronze | off | 0.51 | 0.02% | 2.1% |
| Front, the epoch | on | 0.66 | 0.09% | 2.3% |
| Back, the epoch | on | 0.83 | 0.12% | 3.0% |
| Side, 2026-12-14 | on | 0.09 | 0.02% | 0.1% |
| Front, 2026-12-14, used bronze | on | 0.54 | 0.03% | 1.9% |
| Front, 92 days after the epoch | on | 0.65 | 0.08% | 2.3% |
| Back, 92 days after the epoch | on | 0.83 | 0.12% | 3.0% |
| Front, the same, 354-day ring | on | 0.65 | 0.08% | 2.3% |
| Front, the Dragon Hand's case | on | 0.65 | 0.08% | 2.3% |

The last four are the stored reference pictures' dates and options (`ReferenceImageTests`). The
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
  side is easy to carry to the other. The other three WGSL files are `environment.wgsl` (the
  studio's blur and DFG table, from `Environment.metal`), `tone.wgsl` (Khronos PBR Neutral) and
  `mapping.wgsl` (the equirectangular mapping both need, put in front of each by `renderer.js`).
  The comments explaining *why* stay in the Metal files.
- **The passes**, as `FrameRenderer` draws one window frame: the shadow maps, if the parts
  moved; the occlusion's half-size distances, estimate and blur; the parts lit into a 4×
  multisampled half-float image, resolved, then tone-mapped over the background into an sRGB
  view of the target. The canvas itself is plain 8-bit; its `-srgb` view converts on write, as the
  Mac's `bgra8Unorm_srgb` target does. One uniform buffer holds every part's uniforms, each picked
  by a dynamic offset.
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

## Files

- In `Web/renderer/`: `renderer.js` (the device, the studio's preparation, the meshes, the
  passes), `studio.js`, `camera.js`, the occlusion's and shadows' files (above), the WGSL files,
  and the check (`check.py`, `check.html`, `check-cases.json`). `studio_small_09_2k.hdr` there is a link to the Renderer's
  copy. The page is `Web/index.html`.
- What the page draws comes from the core, `Web/core/core.js` ([web-core.md](web-core.md)).
- Tests: `UniformLayoutTests` (in AppTests) lays out each struct by Metal's rules and WGSL's,
  reads the JavaScript's offset tables, and compares all three with Swift's layout, the
  occlusion's and shadows' structs included; it also holds the constants the web copies
  (exposure, studio turn, background, samples, blur levels, the occlusion's reach, the shadow
  maps' size and bias, the shadow lights' threshold and count).

## Known limits

- No cut, so no cutaway (step 78). Occlusion and shadows are on unless the address turns them off
  (`?shadows=off`, `?occlusion=off`: [web-viewer.md](web-viewer.md#measuring-its-speed)); step 77
  brings the switches.
- The three shadow maps take 192 MB of GPU memory, made at load and kept, where the Mac lets
  them go when Shadows is turned off. A device short of memory fails at load, unless the page
  is opened with `?shadows=off` ([web-viewer.md](web-viewer.md#measuring-its-speed)), which never
  makes them. Desktop first; an iPhone 18 Pro drew with them (step 76d), other phones untried.
- One pass and no history, as the Mac's window: a line thinner than a pixel, such as the
  engraved dividers between the back dials' cells at 960 × 600, breaks into dots where the
  Mac's 8-pass still shows a faint line. The Mac's window draws one pass too, so it should break
  up alike at that size in pixels (a guess: the window was looked at only at 4080 × 2420, where
  the dividers are solid lines).
- Checked in Chrome on this Mac (Apple GPU, Metal) only; Safari on this Mac and on an iPhone 18 Pro
  only run through the benchmark ([web-viewer.md](web-viewer.md#measuring-its-speed)), its pictures not compared. Edge,
  Firefox and other GPUs are untested. Safari is 5 to 9 times slower than it could be under the
  4× multisampling, which it shades a sample at a time (WebKit bug 326660; measured in
  [web-viewer.md](web-viewer.md#measuring-its-speed); step 76f). A browser with no `navigator.gpu` at all shows the message but wasn't tried.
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
- **The studio file linked, not copied** (step 75a): one file in the repository, so the web and
  the Mac can't light from different images.
