// The web renderer (step 75a): the Mac's `FrameRenderer` (Sources/Renderer/FrameRenderer.swift)
// ported by hand to WebGPU, so both draw the mechanism alike. It draws the parts the core places
// (core.js) with their meshes, lit by the studio (studio.js, environment.wgsl), into a 4×
// multisampled high-range image, then tone-maps it into an sRGB target (mesh.wgsl, tone.wgsl).
// Without multisampling (Safari, step 76f: multisampling-check.js), the tone-mapped picture is
// smoothed by FXAA on its way to the target (fxaa.wgsl).
// Since step 75b, the ambient occlusion (occlusion.js) and the shadows (shadows.js) as the Mac
// draws them. One pass, as the Mac's window draws; no supersampling, as the web version exports
// no stills. Since step 78c, the cut (the cutaway view) as the Mac draws it.
//
// No libraries. Shader files are fetched next to this one.

import { decodeRadiance, mipLevels, irradianceTerms, IRRADIANCE_LEVEL } from './studio.js';
import { viewProjection } from './camera.js';
import { ScreenSpaceOcclusion } from './occlusion.js';
import { shadowLights, LIGHT_COUNT } from './shadow-lights.js';
import { ShadowMaps, SHADOWS } from './shadows.js';

// The Mac's constants, copied (each checked against its Swift twin by `UniformLayoutTests`).
export const EXPOSURE = 1.15;               // FrameRenderer.exposure
export const ENVIRONMENT_TURN = 1.0;        // FrameRenderer.environmentTurn
export const BACKGROUND_SRGB = [30, 30, 32]; // FrameRenderer.backgroundSRGB
export const SAMPLE_COUNT = 4;              // FrameRenderer.sampleCount
export const PREFILTERED_LEVELS = 6;        // StudioEnvironment.prefilteredLevels
export const PREFILTERED_WIDTH = 1024;      // StudioEnvironment.prefilteredWidth
export const DFG_SIZE = 128;                // StudioEnvironment.dfgSize
const PREFILTER_SAMPLES = 512, DFG_SAMPLES = 1024; // as StudioEnvironment encodes them

// Byte offsets of the uniforms' fields, Metal's layout (MeshShading.h, Shaders.metal), which
// the WGSL structs repeat with @align(16): `UniformLayoutTests` checks the three agree.
export const FRAME = { viewProjection: 0, cameraPosition: 64, environmentTurn: 80, prefilteredLevels: 84,
                       cutPoint: 96, cutAxis: 112, cutNormal0: 128, cutNormal1: 144, cutFills: 160, cutLine: 192,
                       hatchSpacing: 208, size: 224 };
export const DRAW = { model: 0, baseColor: 64, metallic: 80, roughness: 84, reflectance: 88, cutHatch: 92,
                      cutFill: 96, finish: 100, finishSeed: 104, boardCount: 108, boardMin: 112, boardMax: 176,
                      boardGrain: 240, rubbedColor: 304, worn: 320, size: 336 };
export const TONE = { exposure: 0, weight: 4, background: 16, size: 32 };
export const PREFILTER = { roughness: 0, sampleCount: 4, sourceTexelSolidAngle: 8, size: 12 };

const SCENE_FORMAT = 'rgba16float', DEPTH_FORMAT = 'depth32float';
// The tone-mapped picture FXAA reads, without multisampling (step 76f): 8 bits as the screen's.
const TONED_FORMAT = 'rgba8unorm-srgb';
// Position and normal, three floats each, as `GPUMesh` interleaves them.
const VERTEX_BUFFERS = [{ arrayStride: 24, attributes: [{ shaderLocation: 0, offset: 0, format: 'float32x3' },
                                                        { shaderLocation: 1, offset: 12, format: 'float32x3' }] }];

// Why a page can't draw, in words for the reader, not a stack trace.
export class NoWebGPU extends Error {}

function linearFromSRGB(c) {
    return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;  // Material.linear(fromSRGB:)
}

// A cut face's sRGB color as the light that the exposure and tone mapping turn back into exactly
// that color (`FrameUniforms.init`'s `light`, with `FrameRenderer.beforeToneMapping`).
function cutLight(srgb) {
    const linear = srgb.map(linearFromSRGB);
    const darkest = Math.min(...linear);
    // Above 0.04 the offset is 0.04; below, the darkest channel c before is the root of
    // 6.25 c² = darkest, and the offset c − 6.25 c².
    const offset = darkest >= 0.04 ? 0.04 : Math.sqrt(darkest / 6.25) - darkest;
    return linear.map(c => (c + offset) / EXPOSURE);
}

async function text(url) {
    const response = await fetch(url);
    if (!response.ok) throw new Error(`${url}: ${response.status}`);
    return response.text();
}

export class Renderer {
    // Asks the browser for a GPU, compiles the shaders and prepares the studio light (decoded,
    // mipmapped, blurred for each roughness). `studioURL` is the `.hdr` file. With `shadows`
    // false the shadow maps (192 MB) aren't made at load, only when a frame is first drawn with
    // shadows: a phone short of memory can still draw (step 76d's `?shadows=off`). `samples` is the lit
    // pass's multisampling, 4 as on the Mac or 1; `useSamples` changes it later (step 76f).
    static async create(studioURL = new URL('studio_small_09_2k.hdr', import.meta.url),
                        { shadows = true, samples = SAMPLE_COUNT } = {}) {
        if (!navigator.gpu) throw new NoWebGPU('This browser has no WebGPU, which the model needs to draw it. Recent versions of Chrome, Edge and Safari have it.');
        // The studio image is kept in half floats (studio.js), as on the Mac.
        if (typeof Float16Array === 'undefined') throw new NoWebGPU('This browser is too old to draw the model: please update it.');
        const adapter = await navigator.gpu.requestAdapter();
        if (!adapter) throw new NoWebGPU('WebGPU is turned off or this GPU isn\'t supported, so the model can\'t be drawn.');
        const device = await adapter.requestDevice();
        // Which GPU the browser gave, for the benchmark's table: a user agent says "Intel Mac" on
        // every Mac. Fields the browser keeps back are empty strings.
        const info = adapter.info ?? {};
        const gpu = [info.vendor, info.architecture, info.description].filter(Boolean).join(', ') || 'not reported';
        const here = name => new URL(name, import.meta.url);
        const names = ['mapping', 'mesh', 'environment', 'tone', 'fxaa', 'occlusion', 'occlusion-passes', 'shadows', 'shadow-maps'];
        const [studio, ...sources] = await Promise.all([
            fetch(studioURL).then(r => { if (!r.ok) throw new Error(`${studioURL}: ${r.status}`); return r.arrayBuffer(); }),
            ...names.map(name => text(here(`${name}.wgsl`)))]);
        const wgsl = Object.fromEntries(names.map((name, i) => [name, sources[i]]));
        // Each module is its file with the shared files it needs put in front, as Metal includes headers.
        const renderer = new Renderer(device, samples, {
            mesh: wgsl.mapping + wgsl.occlusion + wgsl.shadows + wgsl.mesh,
            environment: wgsl.mapping + wgsl.environment, tone: wgsl.tone, fxaa: wgsl.fxaa,
            occlusionPasses: wgsl.occlusion + wgsl['occlusion-passes'], shadowMaps: wgsl.shadows + wgsl['shadow-maps'] });
        const image = decodeRadiance(studio);
        await renderer.#prepareStudio(image, shadowLights(image), shadows);
        renderer.gpu = gpu;
        return renderer;
    }

    constructor(device, sampleCount, shaders) {
        this.device = device;
        this.sampleCount = sampleCount;
        this.meshes = [];  // the GPU's copy of the core's meshes, in its order, so an index names both
        this.boxes = [];   // each mesh's { min, max }, for the shadow maps' bounds
        this.drawStride = Math.ceil(DRAW.size / device.limits.minUniformBufferOffsetAlignment)
            * device.limits.minUniformBufferOffsetAlignment;
        const module = code => device.createShaderModule({ code });
        this.modules = { mesh: module(shaders.mesh), environment: module(shaders.environment), tone: module(shaders.tone),
                         fxaa: module(shaders.fxaa),
                         occlusionPasses: module(shaders.occlusionPasses), shadowMaps: module(shaders.shadowMaps) };
        this.frameLayout = device.createBindGroupLayout({ entries: [
            { binding: 0, visibility: GPUShaderStage.VERTEX | GPUShaderStage.FRAGMENT, buffer: {} },
            { binding: 1, visibility: GPUShaderStage.FRAGMENT, buffer: {} },
            { binding: 2, visibility: GPUShaderStage.FRAGMENT, texture: {} },
            { binding: 3, visibility: GPUShaderStage.FRAGMENT, texture: {} },
            { binding: 4, visibility: GPUShaderStage.FRAGMENT, sampler: {} },
            { binding: 5, visibility: GPUShaderStage.FRAGMENT, sampler: {} },
            { binding: 6, visibility: GPUShaderStage.FRAGMENT, buffer: {} },  // the target's size
            { binding: 7, visibility: GPUShaderStage.FRAGMENT, texture: { sampleType: 'unfilterable-float' } },  // occlusion
        ] });
        // The shadow lights' inputs (mesh.wgsl, group 2), given to both studio-lit pipelines.
        this.shadowLayout = device.createBindGroupLayout({ entries: [
            { binding: 0, visibility: GPUShaderStage.FRAGMENT, buffer: {} },
            { binding: 1, visibility: GPUShaderStage.FRAGMENT, buffer: {} },
            { binding: 2, visibility: GPUShaderStage.FRAGMENT, texture: { viewDimension: '2d-array' } },
            { binding: 3, visibility: GPUShaderStage.FRAGMENT, texture: { sampleType: 'depth', viewDimension: '2d-array' } },
            { binding: 4, visibility: GPUShaderStage.FRAGMENT, sampler: { type: 'non-filtering' } },
            { binding: 5, visibility: GPUShaderStage.FRAGMENT, sampler: { type: 'comparison' } },
        ] });
        this.drawLayout = device.createBindGroupLayout({ entries: [
            { binding: 0, visibility: GPUShaderStage.VERTEX | GPUShaderStage.FRAGMENT,
              buffer: { hasDynamicOffset: true, minBindingSize: DRAW.size } },
        ] });
        this.meshPipelines = this.#meshPipelines(sampleCount);
        // Smoothing without multisampling: 'fxaa', or 'none' to compare pictures (check.html).
        this.smoothing = 'fxaa';
        this.occlusion = new ScreenSpaceOcclusion(device, this.modules.mesh, this.modules.occlusionPasses,
                                                  this.frameLayout, this.drawLayout, VERTEX_BUFFERS);
        this.frameBuffer = device.createBuffer({ size: FRAME.size, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
        this.toneBuffer = device.createBuffer({ size: TONE.size, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
        const tone = new DataView(new ArrayBuffer(TONE.size));
        tone.setFloat32(TONE.exposure, EXPOSURE, true);
        tone.setFloat32(TONE.weight, 1, true);
        BACKGROUND_SRGB.forEach((c, i) => tone.setFloat32(TONE.background + 4 * i, linearFromSRGB(c / 255), true));
        device.queue.writeBuffer(this.toneBuffer, 0, tone.buffer);
        this.drawBuffer = null;
        this.tonePipelines = new Map();  // by target format
        this.targets = null;             // the multisampled and resolved images, for one size
    }

    // The studio, as `StudioEnvironment.init` prepares it: the image with its mip levels at half
    // floats, the diffuse light's terms from level 3, then on the GPU the blur for each
    // roughness and the DFG table. Then the shadow lights, as `ShadowMaps.init`: each light alone
    // blurred the same way into its own layer, and the maps they draw into.
    async #prepareStudio(image, lights, withShadowMaps) {
        const device = this.device;
        const used = [];  // destroyed once the GPU is done with them
        // An image and its mip levels, made on the CPU (WebGPU has no `generateMipmaps`).
        const upload = levels => {
            const texture = device.createTexture({ size: [levels[0].width, levels[0].height], format: 'rgba16float',
                mipLevelCount: levels.length, usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.COPY_DST });
            levels.forEach((level, mipLevel) => device.queue.writeTexture({ texture, mipLevel }, level.pixels,
                { bytesPerRow: level.width * 8 }, [level.width, level.height]));
            used.push(texture);
            return texture;
        };
        const levels = mipLevels(image);
        this.irradiance = device.createBuffer({ size: 144, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
        device.queue.writeBuffer(this.irradiance, 0, irradianceTerms(levels[IRRADIANCE_LEVEL]));

        this.environmentSampler = device.createSampler({ magFilter: 'linear', minFilter: 'linear', mipmapFilter: 'linear',
                                                         addressModeU: 'repeat', addressModeV: 'clamp-to-edge' });
        this.tableSampler = device.createSampler({ magFilter: 'linear', minFilter: 'linear' });
        const blurred = layers => device.createTexture({ size: [PREFILTERED_WIDTH, PREFILTERED_WIDTH / 2, layers],
            format: 'rgba16float', mipLevelCount: PREFILTERED_LEVELS,
            usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
        this.prefiltered = blurred(1);
        const lightPrefiltered = blurred(LIGHT_COUNT);
        this.dfg = device.createTexture({ size: [DFG_SIZE, DFG_SIZE], format: 'rgba16float',
            usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });

        const prefilter = device.createComputePipeline({ layout: 'auto',
            compute: { module: this.modules.environment, entryPoint: 'prefilterEnvironment' } });
        const integrate = device.createComputePipeline({ layout: 'auto',
            compute: { module: this.modules.environment, entryPoint: 'integrateDFG' } });
        const encoder = device.createCommandEncoder();
        const pass = encoder.beginComputePass();
        pass.setPipeline(prefilter);
        // `source` blurred for every roughness into layer `layer` of `target`, as
        // `StudioEnvironment.encodePrefilter`.
        const encodePrefilter = (source, target, layer) => {
            for (let level = 0; level < PREFILTERED_LEVELS; level++) {
                const parameters = new DataView(new ArrayBuffer(16));
                parameters.setFloat32(PREFILTER.roughness, level / (PREFILTERED_LEVELS - 1), true);
                parameters.setUint32(PREFILTER.sampleCount, PREFILTER_SAMPLES, true);
                parameters.setFloat32(PREFILTER.sourceTexelSolidAngle, 4 * Math.PI / (source.width * source.height), true);
                const buffer = device.createBuffer({ size: 16, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
                device.queue.writeBuffer(buffer, 0, parameters.buffer);
                used.push(buffer);
                pass.setBindGroup(0, device.createBindGroup({ layout: prefilter.getBindGroupLayout(0), entries: [
                    { binding: 0, resource: source.createView() },
                    { binding: 1, resource: target.createView({ dimension: '2d', baseMipLevel: level, mipLevelCount: 1,
                                                                baseArrayLayer: layer, arrayLayerCount: 1 }) },
                    { binding: 2, resource: { buffer } },
                    { binding: 3, resource: this.environmentSampler },
                ] }));
                const width = PREFILTERED_WIDTH >> level, height = (PREFILTERED_WIDTH / 2) >> level;
                pass.dispatchWorkgroups(Math.ceil(width / 16), Math.ceil(height / 16));
            }
        };
        encodePrefilter(upload(levels), this.prefiltered, 0);
        lights.forEach((light, k) =>
            encodePrefilter(upload(mipLevels({ width: image.width, height: image.height, pixels: light.pixels })),
                            lightPrefiltered, k));
        const samples = device.createBuffer({ size: 16, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
        device.queue.writeBuffer(samples, 0, new Uint32Array([DFG_SAMPLES, 0, 0, 0]));
        used.push(samples);
        pass.setPipeline(integrate);
        pass.setBindGroup(0, device.createBindGroup({ layout: integrate.getBindGroupLayout(0), entries: [
            { binding: 0, resource: this.dfg.createView() },
            { binding: 1, resource: { buffer: samples } },
        ] }));
        pass.dispatchWorkgroups(DFG_SIZE / 16, DFG_SIZE / 16);
        pass.end();
        device.queue.submit([encoder.finish()]);
        await device.queue.onSubmittedWorkDone();
        used.forEach(resource => resource.destroy());

        this.shadowMaps = new ShadowMaps(device, lights, lightPrefiltered, this.modules.shadowMaps,
                                         this.drawLayout, ENVIRONMENT_TURN, this.frameBuffer);
        const samplers = [device.createSampler({ magFilter: 'nearest', minFilter: 'nearest' }),
                          device.createSampler({ magFilter: 'linear', minFilter: 'linear', compare: 'less-equal' })];
        const shadowGroup = (uniforms, irradiance, prefiltered, maps) => device.createBindGroup({
            layout: this.shadowLayout, entries: [
                { binding: 0, resource: { buffer: uniforms } }, { binding: 1, resource: { buffer: irradiance } },
                { binding: 2, resource: prefiltered.createView({ dimension: '2d-array' }) },
                { binding: 3, resource: maps.createView({ dimension: '2d-array' }) },
                { binding: 4, resource: samplers[0] }, { binding: 5, resource: samplers[1] }] });
        // The maps' bind group, made again whenever the maps are (`draw`).
        this.makeShadowGroup = () => shadowGroup(this.shadowMaps.uniforms, this.shadowMaps.irradiance,
                                                 lightPrefiltered, this.shadowMaps.maps);
        this.shadowGroup = null;
        if (withShadowMaps) { this.shadowMaps.make(); this.shadowGroup = this.makeShadowGroup(); }
        // Without shadows the pipeline still takes group 2 (mesh.wgsl says why): a stand-in of the
        // smallest size, never read.
        const tiny = (format, size) => device.createTexture({ size: [1, 1, LIGHT_COUNT], format,
                                                              usage: GPUTextureUsage.TEXTURE_BINDING });
        const zeros = size => device.createBuffer({ size, usage: GPUBufferUsage.UNIFORM });
        this.noShadowGroup = shadowGroup(zeros(SHADOWS.size), zeros(LIGHT_COUNT * 144), tiny('rgba16float'),
                                         tiny('depth32float'));
    }

    // Copies to the GPU the core's meshes added since the last call, up to `count` (what
    // `parts()` reports): each once, when first needed, as `FrameRenderer.catchUp` does.
    catchUp(core, count) {
        while (this.meshes.length < count) {
            const { positions, normals, indices } = core.mesh(this.meshes.length);
            if (positions.length !== normals.length || indices.length % 3 !== 0 || indices.length === 0
                || indices.some(i => i >= positions.length / 3)) {
                throw new Error(`mesh ${this.meshes.length} doesn't make whole triangles of its vertices`);
            }
            const interleaved = new Float32Array(positions.length * 2);
            for (let v = 0; v < positions.length / 3; v++) {
                interleaved.set(positions.subarray(3 * v, 3 * v + 3), 6 * v);
                interleaved.set(normals.subarray(3 * v, 3 * v + 3), 6 * v + 3);
            }
            const buffer = (data, usage) => {
                const b = this.device.createBuffer({ size: data.byteLength, usage: usage | GPUBufferUsage.COPY_DST });
                this.device.queue.writeBuffer(b, 0, data);
                return b;
            };
            this.meshes.push({ vertices: buffer(interleaved, GPUBufferUsage.VERTEX),
                               indices: buffer(indices, GPUBufferUsage.INDEX), indexCount: indices.length });
            const box = { min: [Infinity, Infinity, Infinity], max: [-Infinity, -Infinity, -Infinity] };
            for (let i = 0; i < positions.length; i++) {
                box.min[i % 3] = Math.min(box.min[i % 3], positions[i]);
                box.max[i % 3] = Math.max(box.max[i % 3], positions[i]);
            }
            this.boxes.push(box);
        }
    }

    // The studio-lit pipelines for `sampleCount`, by whether they cast shadows (`castShadows`, as
    // the Mac's function constant), then whether something is cut: `[shadows][cut]`, as the Mac's
    // `StudioPipeline`. The cutting one leaves out the wedge, which costs the GPU its early
    // depth test, so it is used only when something is cut.
    #meshPipelines(sampleCount) {
        const device = this.device;
        return [false, true].map(castShadows => [false, true].map(cut => device.createRenderPipeline({
            layout: device.createPipelineLayout({ bindGroupLayouts: [this.frameLayout, this.drawLayout, this.shadowLayout] }),
            vertex: { module: this.modules.mesh, entryPoint: 'meshVertex', buffers: VERTEX_BUFFERS },
            fragment: { module: this.modules.mesh, entryPoint: cut ? 'meshCutFragment' : 'meshFragment',
                        targets: [{ format: SCENE_FORMAT }], constants: { castShadows: castShadows ? 1 : 0 } },
            // Meshes are closed, so back faces are never seen, except through a cut, where they
            // are the cut faces.
            primitive: { topology: 'triangle-list', frontFace: 'ccw', cullMode: cut ? 'none' : 'back' },
            depthStencil: { format: DEPTH_FORMAT, depthWriteEnabled: true, depthCompare: 'less' },
            multisample: { count: sampleCount },
        })));
    }

    // Draws the lit pass with `count` samples a pixel from the next frame on: 4, or 1 with FXAA
    // (step 76f). The pipelines and targets are made again; nothing else changes.
    useSamples(count) {
        if (count === this.sampleCount) return;
        this.sampleCount = count;
        this.meshPipelines = this.#meshPipelines(count);
        this.#dropTargets();
    }

    // Lets the shadow maps (192 MB) go until a frame is next drawn with shadows: called when the
    // Shadows setting goes off, not on every frame without them, as the Mac's
    // `FrameRenderer.letGoOfShadowMaps` (the benchmark switches shadows setup by setup).
    letGoOfShadowMaps() {
        this.shadowMaps.letGo();
        this.shadowGroup = null;
    }

    // Draws `scene` ({ parts, camera, finishes, occlusion, shadows, cut }) into `view`, a texture
    // view of an sRGB format (`format`), `width` × `height`; occlusion and shadows are on unless
    // `false`, as in the Mac app; `cut` is the core's (`core.cut`), nothing cut if absent or its
    // `cut` is false. Returns once the commands are submitted. As
    // `FrameRenderer.renderFrame` with one pass: the shadow maps if the parts moved, the
    // occlusion, the studio-lit parts, then the tone mapping.
    draw(scene, view, format, width, height) {
        const device = this.device;
        const targets = this.#targets(width, height);
        const occluded = scene.occlusion !== false, shadowed = scene.shadows !== false;
        if (shadowed && this.shadowMaps.make()) this.shadowGroup = this.makeShadowGroup();
        const cut = scene.cut?.cut ? scene.cut : null;
        // The frame: the camera, the studio's turn and blur levels, and the cut (`FrameUniforms.init`).
        const frame = new DataView(new ArrayBuffer(FRAME.size));
        const f32 = (offset, values) => values.forEach((v, i) => frame.setFloat32(offset + 4 * i, v, true));
        const matrix = viewProjection(scene.camera, width / Math.max(height, 1));
        f32(FRAME.viewProjection, matrix);
        f32(FRAME.cameraPosition, scene.camera.position);
        f32(FRAME.environmentTurn, [ENVIRONMENT_TURN]);
        f32(FRAME.prefilteredLevels, [PREFILTERED_LEVELS]);
        if (cut) {
            f32(FRAME.cutPoint, cut.point);
            f32(FRAME.cutAxis, cut.axis);
            f32(FRAME.cutNormal0, cut.normals[0]);
            f32(FRAME.cutNormal1, cut.normals[1]);
            f32(FRAME.cutFills, cutLight(cut.fills[0]));
            f32(FRAME.cutFills + 16, cutLight(cut.fills[1]));
            f32(FRAME.cutLine, cutLight(cut.line));
            f32(FRAME.hatchSpacing, [cut.hatchSpacing]);
        }
        device.queue.writeBuffer(this.frameBuffer, 0, frame.buffer);

        // Each part's uniforms, one slot each in one buffer, picked by a dynamic offset.
        const { parts } = scene;
        const size = Math.max(parts.length, 1) * this.drawStride;
        if (!this.drawBuffer || this.drawBuffer.size < size) {
            this.drawBuffer?.destroy();
            this.drawBuffer = device.createBuffer({ size, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
            this.drawGroup = device.createBindGroup({ layout: this.drawLayout,
                entries: [{ binding: 0, resource: { buffer: this.drawBuffer, size: DRAW.size } }] });
        }
        const draws = new DataView(new ArrayBuffer(size));
        parts.forEach((part, i) => this.#writeDraw(draws, i * this.drawStride, part, scene.finishes));
        device.queue.writeBuffer(this.drawBuffer, 0, draws.buffer);
        // Every part, its uniforms bound, into a pass whose pipeline and group 0 are set.
        const drawParts = pass => parts.forEach((part, i) => {
            const mesh = this.meshes[part.mesh];
            if (!mesh) throw new Error(`part ${part.name} draws mesh ${part.mesh}, not copied yet: call catchUp first`);
            pass.setBindGroup(1, this.drawGroup, [i * this.drawStride]);
            pass.setVertexBuffer(0, mesh.vertices);
            pass.setIndexBuffer(mesh.indices, 'uint32');
            pass.drawIndexed(mesh.indexCount);
        });

        const encoder = device.createCommandEncoder();
        const mapped = shadowed ? this.shadowMaps.encode(encoder, parts, this.boxes, drawParts, cut) : null;
        let frameGroup = targets.openGroup;
        if (occluded) {
            this.occlusion.encode(encoder, { camera: scene.camera, viewProjection: matrix, width, height, cut: !!cut,
                drawParts: pass => { pass.setBindGroup(0, targets.openGroup); drawParts(pass); } });
            frameGroup = targets.occludedGroup;
        }
        const light = encoder.beginRenderPass({
            colorAttachments: [targets.samples
                ? { view: targets.samples, resolveTarget: targets.resolved, loadOp: 'clear', clearValue: [0, 0, 0, 0],
                    storeOp: 'discard' }
                : { view: targets.resolved, loadOp: 'clear', clearValue: [0, 0, 0, 0], storeOp: 'store' }],
            depthStencilAttachment: { view: targets.depths, depthLoadOp: 'clear', depthClearValue: 1,
                                      depthStoreOp: 'discard' },
        });
        light.setPipeline(this.meshPipelines[shadowed ? 1 : 0][cut ? 1 : 0]);
        light.setBindGroup(0, frameGroup);
        light.setBindGroup(2, shadowed ? this.shadowGroup : this.noShadowGroup);
        drawParts(light);
        light.end();

        // Without multisampling, the tone mapping goes into a picture FXAA smooths on its way to `view`.
        const smoothed = targets.toned && this.smoothing === 'fxaa';
        const tone = encoder.beginRenderPass({ colorAttachments: [{ view: smoothed ? targets.toned : view,
            loadOp: 'clear', clearValue: [0, 0, 0, 1], storeOp: 'store' }] });
        tone.setPipeline(this.#tonePipeline(smoothed ? TONED_FORMAT : format));
        tone.setBindGroup(0, targets.toneGroup);
        tone.draw(3);
        tone.end();
        if (smoothed) {
            const fxaa = encoder.beginRenderPass({ colorAttachments: [{ view, loadOp: 'clear', clearValue: [0, 0, 0, 1],
                                                                        storeOp: 'store' }] });
            fxaa.setPipeline(this.#fxaaPipeline(format));
            fxaa.setBindGroup(0, targets.fxaaGroup);
            fxaa.draw(3);
            fxaa.end();
        }
        device.queue.submit([encoder.finish()]);
        this.shadowMaps?.submitted(mapped);
    }

    // Draws `scene` offscreen and reads it back: { width, height, pixels } with pixels RGBA,
    // 8 bits a channel, sRGB, top row first, as the Mac's `renderOffscreen` writes a picture.
    async capture(scene, width, height) {
        const device = this.device;
        const format = 'rgba8unorm-srgb';
        const texture = device.createTexture({ size: [width, height], format,
            usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.COPY_SRC });
        this.draw(scene, texture.createView(), format, width, height);
        const bytesPerRow = Math.ceil(width * 4 / 256) * 256;
        const buffer = device.createBuffer({ size: bytesPerRow * height,
                                             usage: GPUBufferUsage.COPY_DST | GPUBufferUsage.MAP_READ });
        const encoder = device.createCommandEncoder();
        encoder.copyTextureToBuffer({ texture }, { buffer, bytesPerRow }, [width, height]);
        device.queue.submit([encoder.finish()]);
        await buffer.mapAsync(GPUMapMode.READ);
        const padded = new Uint8Array(buffer.getMappedRange());
        const pixels = new Uint8Array(width * height * 4);
        for (let y = 0; y < height; y++) pixels.set(padded.subarray(y * bytesPerRow, y * bytesPerRow + width * 4), y * width * 4);
        buffer.unmap();
        buffer.destroy();
        texture.destroy();
        return { width, height, pixels };
    }

    // One part's `DrawUniforms` at `at`, as `DrawUniforms.init` fills them. Finishes off, the
    // part is drawn plain but keeps its seed, so used bronze's blotches still differ part by part.
    #writeDraw(view, at, part, finishes) {
        const f32 = (offset, values) => values.forEach((v, i) => view.setFloat32(at + offset + 4 * i, v, true));
        const u32 = (offset, v) => view.setUint32(at + offset, v, true);
        f32(DRAW.model, part.transform);
        f32(DRAW.baseColor, part.material.baseColor);
        f32(DRAW.metallic, [part.material.metallic]);
        f32(DRAW.roughness, [part.material.roughness]);
        f32(DRAW.reflectance, [part.material.reflectance]);
        f32(DRAW.cutHatch, [part.cutPattern.hatch]);
        f32(DRAW.cutFill, [part.cutPattern.fill]);
        u32(DRAW.finish, finishes ? part.finish.kind : 0);
        u32(DRAW.finishSeed, part.finish.seed);
        const boards = finishes ? part.finish.boards : [];
        u32(DRAW.boardCount, boards.length);
        boards.forEach((board, i) => {
            f32(DRAW.boardMin + 16 * i, board.min);
            f32(DRAW.boardMax + 16 * i, board.max);
            f32(DRAW.boardGrain + 16 * i, board.grain);
        });
        f32(DRAW.rubbedColor, part.rubbedColor);
        u32(DRAW.worn, part.worn ? 1 : 0);
    }

    // The multisampled light and depth images and the resolved light, for one target size, made
    // again when the size changes; and the frame's bind groups, which hold the target's size and
    // the occlusion at that size (or the open stand-in, with occlusion off).
    #targets(width, height) {
        if (this.targets?.width === width && this.targets?.height === height) return this.targets;
        this.#dropTargets();
        const make = (format, sampleCount, usage) =>
            this.device.createTexture({ size: [width, height], format, sampleCount, usage });
        // Without multisampling the light is drawn straight into the resolved image.
        const multisampled = this.sampleCount > 1;
        const samplesTexture = multisampled ? make(SCENE_FORMAT, this.sampleCount, GPUTextureUsage.RENDER_ATTACHMENT) : null;
        const depthsTexture = make(DEPTH_FORMAT, this.sampleCount, GPUTextureUsage.RENDER_ATTACHMENT);
        const resolvedTexture = make(SCENE_FORMAT, 1, GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING);
        const resolved = resolvedTexture.createView();
        const tonedTexture = multisampled ? null
            : make(TONED_FORMAT, 1, GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING);
        const sizeBuffer = this.device.createBuffer({ size: 16, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
        this.device.queue.writeBuffer(sizeBuffer, 0, new Float32Array([width, height, 0, 0]));
        const frameGroup = occlusion => this.device.createBindGroup({ layout: this.frameLayout, entries: [
            { binding: 0, resource: { buffer: this.frameBuffer } },
            { binding: 1, resource: { buffer: this.irradiance } },
            { binding: 2, resource: this.prefiltered.createView({ dimension: '2d' }) },
            { binding: 3, resource: this.dfg.createView() },
            { binding: 4, resource: this.environmentSampler },
            { binding: 5, resource: this.tableSampler },
            { binding: 6, resource: { buffer: sizeBuffer } },
            { binding: 7, resource: occlusion },
        ] });
        this.targets = {
            width, height, samplesTexture, depthsTexture, resolvedTexture, tonedTexture, sizeBuffer,
            openGroup: frameGroup(this.occlusion.open.createView()),
            occludedGroup: frameGroup(this.occlusion.view(width, height)),
            samples: samplesTexture?.createView(), depths: depthsTexture.createView(), resolved,
            toneGroup: this.device.createBindGroup({ layout: this.#tonePipeline('rgba8unorm-srgb').getBindGroupLayout(0),
                entries: [{ binding: 0, resource: resolved }, { binding: 1, resource: { buffer: this.toneBuffer } }] }),
            toned: tonedTexture?.createView(),
            fxaaGroup: tonedTexture && this.device.createBindGroup({ layout: this.#fxaaPipeline('rgba8unorm-srgb').getBindGroupLayout(0),
                entries: [{ binding: 0, resource: tonedTexture.createView() },
                          { binding: 1, resource: this.fxaaSampler ??= this.device.createSampler({ magFilter: 'linear', minFilter: 'linear' }) }] }),
        };
        return this.targets;
    }

    #dropTargets() {
        if (this.targets) for (const t of ['samplesTexture', 'depthsTexture', 'resolvedTexture', 'tonedTexture', 'sizeBuffer']) this.targets[t]?.destroy();
        this.targets = null;
    }

    #fxaaPipeline(format) {
        this.fxaaPipelines ??= new Map();  // by target format
        if (!this.fxaaPipelines.has(format)) {
            this.fxaaPipelines.set(format, this.device.createRenderPipeline({
                layout: this.fxaaLayout ??= this.device.createPipelineLayout({ bindGroupLayouts: [
                    this.device.createBindGroupLayout({ entries: [
                        { binding: 0, visibility: GPUShaderStage.FRAGMENT, texture: {} },
                        { binding: 1, visibility: GPUShaderStage.FRAGMENT, sampler: {} }] })] }),
                vertex: { module: this.modules.fxaa, entryPoint: 'screenVertex' },
                fragment: { module: this.modules.fxaa, entryPoint: 'fxaaFragment', targets: [{ format }] },
            }));
        }
        return this.fxaaPipelines.get(format);
    }

    #tonePipeline(format) {
        if (!this.tonePipelines.has(format)) {
            this.tonePipelines.set(format, this.device.createRenderPipeline({
                layout: this.toneLayout ??= this.device.createPipelineLayout({ bindGroupLayouts: [
                    this.device.createBindGroupLayout({ entries: [
                        { binding: 0, visibility: GPUShaderStage.FRAGMENT, texture: { sampleType: 'unfilterable-float' } },
                        { binding: 1, visibility: GPUShaderStage.FRAGMENT, buffer: {} }] })] }),
                vertex: { module: this.modules.tone, entryPoint: 'screenVertex' },
                fragment: { module: this.modules.tone, entryPoint: 'toneMapFragment', targets: [{ format }] },
            }));
        }
        return this.tonePipelines.get(format);
    }
}
