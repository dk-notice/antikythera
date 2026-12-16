// Cast shadows for the web (step 75b): the Mac's `ShadowMaps` (Sources/Renderer/ShadowMaps.swift)
// ported to WebGPU. The studio's softbox and two lamps (shadow-lights.js) each draw the scene's
// depth into a shadow map (shadow-maps.wgsl), and the studio-lit pass takes away each light's
// share where its map shows something in the way (shadows.wgsl). The studio is fixed to the
// world, so the maps are drawn again only when a part, its mesh or its place changes, not when
// the camera moves.

import { LIGHT_COUNT } from './shadow-lights.js';

// The Mac's constants, copied (checked against their Swift twins by `UniformLayoutTests`).
// 4096 texels across, as on the Mac: WebGPU guarantees textures up to 8192 on every device, so it
// always fits (recommended, owner OK'd, 2026-12-14). The three maps take 192 MB.
export const SHADOW_MAP_SIZE = 4096;   // ShadowMaps.size
export const SHADOW_BIAS = 0.02;       // ShadowMaps.bias, mm

// Byte offsets of `ShadowLight` and `ShadowUniforms`, Metal's layout (CastShadows.h).
export const SHADOW_LIGHT = { toMap: 0, direction: 64, spread: 80, texelsPerMM: 88, depthPerMM: 92, size: 96 };
export const SHADOWS = { lights: 0, seed: 288, turned: 292, bias: 296, size: 304 };

export class ShadowMaps {
    // `lights` from `shadowLights`; `prefiltered` the lights blurred as the studio is, one layer
    // each (the renderer makes it, as it makes the studio's); `module` holds `shadowMapVertex`
    // and `shadowMapCutFragment`; `frameBuffer` the renderer's frame uniforms, for the cut.
    constructor(device, lights, prefiltered, module, drawLayout, environmentTurn, frameBuffer) {
        if (lights.length !== LIGHT_COUNT) {
            throw new Error(`shadow lights: the studio has ${lights.length} bright patches, not ${LIGHT_COUNT}`);
        }
        this.device = device;
        // Only what the maps need: each light's own image (16 MB) is let go once it is blurred.
        this.lights = lights.map(({ direction, axes, halfWidths }) => ({ direction, axes, halfWidths }));
        this.prefiltered = prefiltered;
        this.environmentTurn = environmentTurn;
        // The maps themselves (192 MB) are made when first drawn with shadows (`make`), and let go
        // while Shadows is off (`letGo`), as the Mac's `FrameRenderer` holds its `ShadowMaps`.
        this.maps = null;
        this.uniforms = device.createBuffer({ size: SHADOWS.size, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
        this.irradiance = device.createBuffer({ size: LIGHT_COUNT * 144, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
        lights.forEach((light, k) => device.queue.writeBuffer(this.irradiance, 144 * k, light.irradiance));
        const mapLayout = device.createBindGroupLayout({ entries: [
            { binding: 0, visibility: GPUShaderStage.VERTEX, buffer: {} },
            { binding: 1, visibility: GPUShaderStage.VERTEX, buffer: {} },
            { binding: 2, visibility: GPUShaderStage.FRAGMENT, buffer: {} },  // the frame, for the cut
        ] });
        // Without a cut, depth only; with one, a fragment stage leaves the wedge out (step 78c).
        const pipeline = cut => device.createRenderPipeline({
            layout: device.createPipelineLayout({ bindGroupLayouts: [mapLayout, drawLayout] }),
            vertex: { module, entryPoint: 'shadowMapVertex', buffers: [{
                arrayStride: 24, attributes: [{ shaderLocation: 0, offset: 0, format: 'float32x3' }] }] },
            ...(cut ? { fragment: { module, entryPoint: 'shadowMapCutFragment', targets: [] } } : {}),
            // Only the faces towards the light, which the map's turned handedness makes clockwise;
            // the slope bias keeps a surface the light grazes from shadowing itself (ShadowMaps.swift).
            primitive: { topology: 'triangle-list', frontFace: 'cw', cullMode: 'back' },
            depthStencil: { format: 'depth32float', depthWriteEnabled: true, depthCompare: 'less',
                            depthBias: 0, depthBiasSlopeScale: 1.5, depthBiasClamp: 0.01 },  // chosen in Lepine
        });
        this.pipeline = pipeline(false);
        this.cutPipeline = pipeline(true);
        // One bind group a light: the uniforms and that light's index (Metal's buffer(3)).
        this.mapGroups = lights.map((_, k) => {
            const index = device.createBuffer({ size: 16, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
            device.queue.writeBuffer(index, 0, new Uint32Array([k, 0, 0, 0]));
            return device.createBindGroup({ layout: mapLayout, entries: [
                { binding: 0, resource: { buffer: this.uniforms } }, { binding: 1, resource: { buffer: index } },
                { binding: 2, resource: { buffer: frameBuffer } }] });
        });
        this.drawnFor = null;  // the parts' meshes and transforms, and the cut, the maps were last drawn for
    }

    // Makes the maps if they aren't held; true if it made them (their bind group is then new).
    make() {
        if (this.maps) return false;
        this.maps = this.device.createTexture({ size: [SHADOW_MAP_SIZE, SHADOW_MAP_SIZE, LIGHT_COUNT], format: 'depth32float',
                                                usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING });
        this.drawnFor = null;
        return true;
    }

    // Lets the maps go; work already submitted keeps them until it is done (WebGPU's `destroy`).
    letGo() {
        this.maps?.destroy();
        this.maps = null;
        this.drawnFor = null;
    }

    // Draws the maps for `parts` unless they were last drawn for the same meshes in the same
    // places with the same cut (`cut`, the core's, or null; its planes are in the frame's
    // uniforms, written before the commands are submitted). `boxes[mesh]` is each mesh's { min, max }; `drawParts(pass)` draws every part with
    // its draw uniforms bound, the pipeline already set. Returns what was drawn, or null if
    // nothing was; the maps count as drawn only once the caller has submitted the commands and
    // passed that to `submitted`, so a frame that throws before its submit leaves them to be
    // drawn again, as the Mac's `drawnBy` does. A failure on the GPU itself WebGPU reports
    // by losing the device, after which nothing draws.
    encode(encoder, parts, boxes, drawParts, cut = null) {
        const key = [...(cut ? [1, ...cut.point, ...cut.normals.flat()] : [0]),
                     ...parts.map(part => [part.mesh, ...part.transform]).flat()];
        if (this.drawnFor && this.drawnFor.length === key.length && this.drawnFor.every((v, i) => v === key[i])) return null;
        const bounds = boundsOf(parts.map(part => sphereOf(boxes[part.mesh], part.transform)));
        const uniforms = new DataView(new ArrayBuffer(SHADOWS.size));
        this.lights.forEach((light, k) => writeLight(uniforms, k * SHADOW_LIGHT.size, light, bounds, this.environmentTurn));
        uniforms.setUint32(SHADOWS.seed, 0, true);
        uniforms.setUint32(SHADOWS.turned, 0, true);  // one pass, as the Mac's window
        uniforms.setFloat32(SHADOWS.bias, SHADOW_BIAS, true);
        this.device.queue.writeBuffer(this.uniforms, 0, uniforms.buffer);
        for (let k = 0; k < LIGHT_COUNT; k++) {
            const pass = encoder.beginRenderPass({ colorAttachments: [], depthStencilAttachment: {
                view: this.maps.createView({ dimension: '2d', baseArrayLayer: k, arrayLayerCount: 1 }),
                depthLoadOp: 'clear', depthClearValue: 1, depthStoreOp: 'store' } });
            pass.setPipeline(cut ? this.cutPipeline : this.pipeline);
            pass.setBindGroup(0, this.mapGroups[k]);
            drawParts(pass);
            pass.end();
        }
        return key;
    }

    // The commands `encode` made for `drawn` were submitted: the maps now hold it.
    submitted(drawn) {
        if (drawn) this.drawnFor = drawn;
    }
}

// Swift's `rounded()`: halves away from zero, where Math.round takes them up.
const roundAway = x => Math.sign(x) * Math.round(Math.abs(x));

// A sphere round a part: its mesh's box placed by its transform (16 floats, column by column),
// as `FrameRenderer.spheres(of:)`.
function sphereOf(box, t) {
    const corners = [];
    for (let i = 0; i < 8; i++) {
        const c = [i & 1 ? box.max[0] : box.min[0], i & 2 ? box.max[1] : box.min[1], i & 4 ? box.max[2] : box.min[2]];
        corners.push([0, 1, 2].map(r => t[r] * c[0] + t[4 + r] * c[1] + t[8 + r] * c[2] + t[12 + r]));
    }
    const center = [0, 1, 2].map(r => corners.reduce((sum, c) => sum + c[r], 0) / 8);
    return { center, radius: Math.max(...corners.map(c => Math.hypot(c[0] - center[0], c[1] - center[1], c[2] - center[2]))) };
}

// A sphere round every part, its center and radius rounded to whole millimeters so the maps'
// scale doesn't change as parts turn (`ShadowMaps.bounds(of:)`).
function boundsOf(spheres) {
    if (!spheres.length) return { center: [0, 0, 0], radius: 1 };
    const low = [0, 1, 2].map(r => Math.min(...spheres.map(s => s.center[r] - s.radius)));
    const high = [0, 1, 2].map(r => Math.max(...spheres.map(s => s.center[r] + s.radius)));
    const center = [0, 1, 2].map(r => roundAway((low[r] + high[r]) / 2));
    const radius = Math.max(...spheres.map(s => Math.hypot(s.center[0] - center[0], s.center[1] - center[1],
                                                           s.center[2] - center[2]) + s.radius));
    return { center, radius: Math.max(Math.ceil(radius), 1) };
}

// One light's map covering the sphere (`ShadowLight.init`): looking along the light, its long
// axis across the map, the center moved to the nearest texel.
function writeLight(view, at, light, { center, radius }, environmentTurn) {
    const c = Math.cos(environmentTurn), s = Math.sin(environmentTurn);
    const world = d => [c * d[0] + s * d[2], d[1], -s * d[0] + c * d[2]];  // the inverse of `inStudio`
    const toLight = world(light.direction), u = world(light.axes.long), v = world(light.axes.short);
    const w = toLight.map(x => -x);  // depth grows away from the light
    const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
    const span = 2 * radius, texel = span / SHADOW_MAP_SIZE;
    const cu = roundAway(dot(center, u) / texel) * texel, cv = roundAway(dot(center, v) / texel) * texel;
    const cw = dot(center, w);
    // Rows u, v and depth, each from −radius … radius about the center to 0 … 1; stored by column.
    const rows = [[...u.map(x => x / span), 0.5 - cu / span], [...v.map(x => x / span), 0.5 - cv / span],
                  [...w.map(x => x / span), 0.5 - cw / span], [0, 0, 0, 1]];
    for (let col = 0; col < 4; col++) for (let row = 0; row < 4; row++) {
        view.setFloat32(at + SHADOW_LIGHT.toMap + 4 * (4 * col + row), rows[row][col], true);
    }
    toLight.forEach((x, i) => view.setFloat32(at + SHADOW_LIGHT.direction + 4 * i, x, true));
    light.halfWidths.forEach((x, i) => view.setFloat32(at + SHADOW_LIGHT.spread + 4 * i, x, true));
    view.setFloat32(at + SHADOW_LIGHT.texelsPerMM, SHADOW_MAP_SIZE / span, true);
    view.setFloat32(at + SHADOW_LIGHT.depthPerMM, 1 / span, true);
}
