# The renderer in WebGPU

## What it does

Draws the mechanism in a web browser the way the Mac app draws it. The Mac's Metal renderer is
ported by hand to WebGPU and its shading language, WGSL, with no libraries. A page shows the
front at a typed date, lit by the same photographed studio, with the same materials, finishes and
bronze age as the Mac app with ambient occlusion and shadows off. Those two, and every control
of the viewer, come in steps 75b and 76 (`docs/plan.md`, batch 11).

Mac app (left) and Chrome (right), the front at the epoch, drawn at 960 × 600 by
`Web/renderer/check.py` (scaled to 1200 wide), which also measured how far apart they are:

![The Mac's picture and the web's](web-renderer.png)

| Case | Mean difference over 4 × 4 blocks (of 255) | Blocks off by more than 16 | Pixels off by more than 16 |
|---|---|---|---|
| Front, the epoch | 0.64 | 0.08% | 2.4% |
| Back, the epoch | 0.67 | 0.07% | 2.3% |
| Side, 2026-12-14 | 0.09 | 0.02% | 0.1% |
| Front, 2026-12-14, used bronze | 0.51 | 0.02% | 2.1% |

The pixels that differ lie on edges: thin lines, letters and the rims of rings. The Mac's
`--render` averages 8 slightly shifted passes, and the web draws one, as the Mac's window does.

## How to use it

Build the core once (`Web/core/build.sh`; toolchain: [howto.md](../howto.md#webassembly-toolchain)),
then serve `Web/` on this Mac only and open it in a browser with WebGPU (checked in Chrome):

```
python3 -m http.server 8765 --bind 127.0.0.1 --directory Web
```

`http://127.0.0.1:8765/` loads the core, builds the scene and draws the front at the epoch, in used
bronze, the Mac app's default. Type a
date in the app's form (`-204-05-12`, `2026-12-14T18:30`) and press Show. Stop the server when
done. A browser without WebGPU, or with it turned off, shows a sentence saying so instead.

To compare with the Mac, run `Web/renderer/check.py` (below).

## How it works

- **One port, kept parallel.** `mesh.wgsl` is `Shaders.metal`'s studio-lit path with
  `MeshShading.h` and `Finishes.h`, function for function in the same order, so a change on one
  side is easy to carry to the other. The other three WGSL files are `environment.wgsl` (the
  studio's blur and DFG table, from `Environment.metal`), `tone.wgsl` (Khronos PBR Neutral) and
  `mapping.wgsl` (the equirectangular mapping both need, put in front of each by `renderer.js`).
  The comments explaining *why* stay in the Metal files.
- **The passes**, as `FrameRenderer` draws one window frame: the parts lit into a 4×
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
- **Uniforms laid out as Metal's.** Metal gives a `float3` 16 bytes, WGSL a `vec3f` 12, so a
  scalar after one lands 4 bytes apart. Each such WGSL field carries `@align(16)`, and the
  byte offsets JavaScript writes are one table per struct in `renderer.js`.
- **The camera** (`camera.js`) is `OrbitCamera`'s named views and `CameraMatrices`' matrices.
  WebGPU's depth range is Metal's, 0 to 1.

### Checked against the Mac

`Web/renderer/check.py` builds the core and the Mac app and has the Mac render each case of
`check-cases.json` with `--render` (occlusion and shadows off). It serves `Web/` on a loopback
port for the check's length and opens `check.html` in Chrome without a window. The page draws
the same cases in WebGPU and measures each against the Mac's picture. Chrome is driven through
its DevTools pipe (`--remote-debugging-pipe`), not a port, since its "virtual time" doesn't wait
for the GPU. Both pictures of each case are left in `Web/renderer/.check/`.

A case passes when, over 4 × 4 blocks, the mean difference is at most 1.0 of 255 and at most
0.25% of blocks are off by more than 16. Lowering the exposure by 4% gave a mean of 1.8 to 2.5
on the front and back, so the check catches an error of that size; the side view is mostly
background and caught it only weakly (0.68).

## Files

- In `Web/renderer/`: `renderer.js` (the device, the studio's preparation, the meshes, the
  passes), `studio.js`, `camera.js`, the four WGSL files, and the check (`check.py`,
  `check.html`, `check-cases.json`). `studio_small_09_2k.hdr` there is a link to the Renderer's
  copy. The page is `Web/index.html`.
- What the page draws comes from the core, `Web/core/core.js` ([web-core.md](web-core.md)).
- Tests: `UniformLayoutTests` (in AppTests) lays out each struct by Metal's rules and WGSL's,
  reads `renderer.js`'s tables, and compares all three with Swift's layout; it also holds the
  constants `renderer.js` copies (exposure, studio turn, background, samples, blur levels).

## Known limits

- No ambient occlusion and no shadows yet (step 75b); no cut, so no cutaway (step 78). The page
  shows only the front at a typed date (step 76 brings the viewer).
- Checked in Chrome on this Mac (Apple GPU, Metal) only. Safari, Edge, Firefox and other GPUs
  are untested. A browser with no `navigator.gpu` at all shows the message but wasn't tried.
- `check.py` needs Chrome at its usual place in `/Applications`, and runs only by hand: no test
  in `scripts/test.sh` drives a browser.
- `UniformLayoutTests` lives in AppTests, which needs Metal, so step 76's Linux CI can't run it
  as it stands.
- The site isn't published: step 76 publishes it, and must copy the studio image, since a
  symbolic link may not survive the copy.

## Decisions

- **A hand port to WGSL, no libraries** (owner, 2026-12-10; re-confirmed 2026-12-14): Three.js
  and a WebGL fallback were declined, so both sides draw alike from the same shader logic.
- **Split in two** (recommended, owner OK'd, 2026-12-14): 75a the studio-lit mechanism, 75b
  occlusion and shadows, each checked against the Mac.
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
