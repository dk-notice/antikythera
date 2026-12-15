// The web renderer (step 75a): the Mac's `FrameRenderer` (Sources/Renderer/FrameRenderer.swift)
// ported by hand to WebGPU, so both draw the mechanism alike. It draws the parts the core places
// (core.js) with their meshes, lit by the studio (studio.js, environment.wgsl), into a 4×
// multisampled high-range image, then tone-maps it into an sRGB target (mesh.wgsl, tone.wgsl).
// One pass, as the Mac's window draws; no supersampling, as the web version exports no stills.
// Not yet: ambient occlusion and shadows (step 75b), the cut (step 78).
//
// No libraries. Shader files are fetched next to this one.

import { decodeRadiance, mipLevels, irradianceTerms, IRRADIANCE_LEVEL } from './studio.js';
import { viewProjection } from './camera.js';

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

// Why a page can't draw, in words for the reader, not a stack trace.
export class NoWebGPU extends Error {}

function linearFromSRGB(c) {
    return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;  // Material.linear(fromSRGB:)
}

async function text(url) {
    const response = await fetch(url);
    if (!response.ok) throw new Error(`${url}: ${response.status}`);
    return response.text();
}

export class Renderer {
    // Asks the browser for a GPU, compiles the shaders and prepares the studio light (decoded,
    // mipmapped, blurred for each roughness). `studioURL` is the `.hdr` file.
    static async create(studioURL = new URL('studio_small_09_2k.hdr', import.meta.url)) {
        if (!navigator.gpu) throw new NoWebGPU('This browser has no WebGPU, which the model needs to draw it. Recent versions of Chrome, Edge and Safari have it.');
        // The studio image is kept in half floats (studio.js), as on the Mac.
        if (typeof Float16Array === 'undefined') throw new NoWebGPU('This browser is too old to draw the model: please update it.');
        const adapter = await navigator.gpu.requestAdapter();
        if (!adapter) throw new NoWebGPU('WebGPU is turned off or this GPU isn\'t supported, so the model can\'t be drawn.');
        const device = await adapter.requestDevice();
        const here = name => new URL(name, import.meta.url);
        const [mapping, mesh, environment, tone, studio] = await Promise.all([
            text(here('mapping.wgsl')), text(here('mesh.wgsl')), text(here('environment.wgsl')), text(here('tone.wgsl')),
            fetch(studioURL).then(r => { if (!r.ok) throw new Error(`${studioURL}: ${r.status}`); return r.arrayBuffer(); })]);
        const renderer = new Renderer(device, { mesh: mapping + mesh, environment: mapping + environment, tone });
        await renderer.#prepareStudio(decodeRadiance(studio));
        return renderer;
    }

    constructor(device, shaders) {
        this.device = device;
        this.meshes = [];  // the GPU's copy of the core's meshes, in its order, so an index names both
        this.drawStride = Math.ceil(DRAW.size / device.limits.minUniformBufferOffsetAlignment)
            * device.limits.minUniformBufferOffsetAlignment;
        const module = code => device.createShaderModule({ code });
        this.modules = { mesh: module(shaders.mesh), environment: module(shaders.environment), tone: module(shaders.tone) };
        this.frameLayout = device.createBindGroupLayout({ entries: [
            { binding: 0, visibility: GPUShaderStage.VERTEX | GPUShaderStage.FRAGMENT, buffer: {} },
            { binding: 1, visibility: GPUShaderStage.FRAGMENT, buffer: {} },
            { binding: 2, visibility: GPUShaderStage.FRAGMENT, texture: {} },
            { binding: 3, visibility: GPUShaderStage.FRAGMENT, texture: {} },
            { binding: 4, visibility: GPUShaderStage.FRAGMENT, sampler: {} },
            { binding: 5, visibility: GPUShaderStage.FRAGMENT, sampler: {} },
        ] });
        this.drawLayout = device.createBindGroupLayout({ entries: [
            { binding: 0, visibility: GPUShaderStage.VERTEX | GPUShaderStage.FRAGMENT,
              buffer: { hasDynamicOffset: true, minBindingSize: DRAW.size } },
        ] });
        this.meshPipeline = device.createRenderPipeline({
            layout: device.createPipelineLayout({ bindGroupLayouts: [this.frameLayout, this.drawLayout] }),
            vertex: { module: this.modules.mesh, entryPoint: 'meshVertex', buffers: [{
                // Position and normal, three floats each, as `GPUMesh` interleaves them.
                arrayStride: 24,
                attributes: [{ shaderLocation: 0, offset: 0, format: 'float32x3' },
                             { shaderLocation: 1, offset: 12, format: 'float32x3' }] }] },
            fragment: { module: this.modules.mesh, entryPoint: 'meshFragment', targets: [{ format: SCENE_FORMAT }] },
            // Meshes are closed, so back faces are never seen (until the cut, step 78).
            primitive: { topology: 'triangle-list', frontFace: 'ccw', cullMode: 'back' },
            depthStencil: { format: DEPTH_FORMAT, depthWriteEnabled: true, depthCompare: 'less' },
            multisample: { count: SAMPLE_COUNT },
        });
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
    // roughness and the DFG table.
    async #prepareStudio(image) {
        const device = this.device;
        const levels = mipLevels(image);
        const source = device.createTexture({ size: [image.width, image.height], format: 'rgba16float',
            mipLevelCount: levels.length, usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.COPY_DST });
        levels.forEach((level, mipLevel) => device.queue.writeTexture({ texture: source, mipLevel }, level.pixels,
            { bytesPerRow: level.width * 8 }, [level.width, level.height]));
        this.irradiance = device.createBuffer({ size: 144, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
        device.queue.writeBuffer(this.irradiance, 0, irradianceTerms(levels[IRRADIANCE_LEVEL]));

        this.environmentSampler = device.createSampler({ magFilter: 'linear', minFilter: 'linear', mipmapFilter: 'linear',
                                                         addressModeU: 'repeat', addressModeV: 'clamp-to-edge' });
        this.tableSampler = device.createSampler({ magFilter: 'linear', minFilter: 'linear' });
        this.prefiltered = device.createTexture({ size: [PREFILTERED_WIDTH, PREFILTERED_WIDTH / 2], format: 'rgba16float',
            mipLevelCount: PREFILTERED_LEVELS, usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
        this.dfg = device.createTexture({ size: [DFG_SIZE, DFG_SIZE], format: 'rgba16float',
            usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });

        const prefilter = device.createComputePipeline({ layout: 'auto',
            compute: { module: this.modules.environment, entryPoint: 'prefilterEnvironment' } });
        const integrate = device.createComputePipeline({ layout: 'auto',
            compute: { module: this.modules.environment, entryPoint: 'integrateDFG' } });
        const encoder = device.createCommandEncoder();
        const pass = encoder.beginComputePass();
        const used = [source];  // destroyed once the GPU is done with them
        pass.setPipeline(prefilter);
        for (let level = 0; level < PREFILTERED_LEVELS; level++) {
            const parameters = new DataView(new ArrayBuffer(16));
            parameters.setFloat32(PREFILTER.roughness, level / (PREFILTERED_LEVELS - 1), true);
            parameters.setUint32(PREFILTER.sampleCount, PREFILTER_SAMPLES, true);
            parameters.setFloat32(PREFILTER.sourceTexelSolidAngle, 4 * Math.PI / (image.width * image.height), true);
            const buffer = device.createBuffer({ size: 16, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
            device.queue.writeBuffer(buffer, 0, parameters.buffer);
            used.push(buffer);
            pass.setBindGroup(0, device.createBindGroup({ layout: prefilter.getBindGroupLayout(0), entries: [
                { binding: 0, resource: source.createView() },
                { binding: 1, resource: this.prefiltered.createView({ baseMipLevel: level, mipLevelCount: 1 }) },
                { binding: 2, resource: { buffer } },
                { binding: 3, resource: this.environmentSampler },
            ] }));
            const width = PREFILTERED_WIDTH >> level, height = (PREFILTERED_WIDTH / 2) >> level;
            pass.dispatchWorkgroups(Math.ceil(width / 16), Math.ceil(height / 16));
        }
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

        this.frameGroup = device.createBindGroup({ layout: this.frameLayout, entries: [
            { binding: 0, resource: { buffer: this.frameBuffer } },
            { binding: 1, resource: { buffer: this.irradiance } },
            { binding: 2, resource: this.prefiltered.createView() },
            { binding: 3, resource: this.dfg.createView() },
            { binding: 4, resource: this.environmentSampler },
            { binding: 5, resource: this.tableSampler },
        ] });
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
        }
    }

    // Draws `scene` ({ parts, camera, finishes }) into `view`, a texture view of an sRGB format
    // (`format`), `width` × `height`. Returns once the commands are submitted.
    draw(scene, view, format, width, height) {
        const device = this.device;
        const targets = this.#targets(width, height);
        // The frame: the camera, the studio's turn and blur levels; the cut's fields stay zero.
        const frame = new DataView(new ArrayBuffer(FRAME.size));
        viewProjection(scene.camera, width / Math.max(height, 1))
            .forEach((v, i) => frame.setFloat32(FRAME.viewProjection + 4 * i, v, true));
        scene.camera.position.forEach((v, i) => frame.setFloat32(FRAME.cameraPosition + 4 * i, v, true));
        frame.setFloat32(FRAME.environmentTurn, ENVIRONMENT_TURN, true);
        frame.setFloat32(FRAME.prefilteredLevels, PREFILTERED_LEVELS, true);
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

        const encoder = device.createCommandEncoder();
        const light = encoder.beginRenderPass({
            colorAttachments: [{ view: targets.samples, resolveTarget: targets.resolved, loadOp: 'clear',
                                 clearValue: [0, 0, 0, 0], storeOp: 'discard' }],
            depthStencilAttachment: { view: targets.depths, depthLoadOp: 'clear', depthClearValue: 1,
                                      depthStoreOp: 'discard' },
        });
        light.setPipeline(this.meshPipeline);
        light.setBindGroup(0, this.frameGroup);
        parts.forEach((part, i) => {
            const mesh = this.meshes[part.mesh];
            if (!mesh) throw new Error(`part ${part.name} draws mesh ${part.mesh}, not copied yet: call catchUp first`);
            light.setBindGroup(1, this.drawGroup, [i * this.drawStride]);
            light.setVertexBuffer(0, mesh.vertices);
            light.setIndexBuffer(mesh.indices, 'uint32');
            light.drawIndexed(mesh.indexCount);
        });
        light.end();

        const tone = encoder.beginRenderPass({ colorAttachments: [{ view, loadOp: 'clear', clearValue: [0, 0, 0, 1],
                                                                   storeOp: 'store' }] });
        tone.setPipeline(this.#tonePipeline(format));
        tone.setBindGroup(0, targets.toneGroup);
        tone.draw(3);
        tone.end();
        device.queue.submit([encoder.finish()]);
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
    // again when the size changes.
    #targets(width, height) {
        if (this.targets?.width === width && this.targets?.height === height) return this.targets;
        if (this.targets) for (const t of ['samplesTexture', 'depthsTexture', 'resolvedTexture']) this.targets[t].destroy();
        const make = (format, sampleCount, usage) =>
            this.device.createTexture({ size: [width, height], format, sampleCount, usage });
        const samplesTexture = make(SCENE_FORMAT, SAMPLE_COUNT, GPUTextureUsage.RENDER_ATTACHMENT);
        const depthsTexture = make(DEPTH_FORMAT, SAMPLE_COUNT, GPUTextureUsage.RENDER_ATTACHMENT);
        const resolvedTexture = make(SCENE_FORMAT, 1, GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING);
        const resolved = resolvedTexture.createView();
        this.targets = {
            width, height, samplesTexture, depthsTexture, resolvedTexture,
            samples: samplesTexture.createView(), depths: depthsTexture.createView(), resolved,
            toneGroup: this.device.createBindGroup({ layout: this.#tonePipeline('rgba8unorm-srgb').getBindGroupLayout(0),
                entries: [{ binding: 0, resource: resolved }, { binding: 1, resource: { buffer: this.toneBuffer } }] }),
        };
        return this.targets;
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
