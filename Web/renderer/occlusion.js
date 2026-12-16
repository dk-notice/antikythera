// Screen-space ambient occlusion for the web (step 75b): the Mac's `ScreenSpaceOcclusion`
// (Sources/Renderer/ScreenSpaceOcclusion.swift) ported to WebGPU. The scene's distances from the
// camera are drawn at half size, two compute passes estimate the occlusion from them and blur it
// (occlusion-passes.wgsl), and the studio-lit pass reads it (occlusion.wgsl, `occlusionAt`).

import { invert } from './camera.js';

// The Mac's constants, copied (checked against their Swift twins by `UniformLayoutTests`).
export const OCCLUSION_RADIUS = 6;          // ScreenSpaceOcclusion.radius, mm
export const LARGEST_PIXEL_RADIUS = 48;     // ScreenSpaceOcclusion.largestPixelRadius

// Byte offsets of `OcclusionUniforms`, Metal's layout (AmbientOcclusion.h).
export const OCCLUSION = { inverseViewProjection: 0, cameraPosition: 64, forward: 80, right: 96, up: 112,
                           tanHalfFieldOfView: 128, radius: 132, largestPixelRadius: 136, size: 144 };

const DISTANCE_FORMAT = 'r32float', DEPTH_FORMAT = 'depth32float', OCCLUSION_FORMAT = 'rgba16float';

export class ScreenSpaceOcclusion {
    // `meshModule` holds `meshVertex`, `meshDistanceFragment` and `meshCutDistanceFragment`, drawn
    // with the renderer's frame and draw layouts; `passesModule` the estimate and the blur.
    constructor(device, meshModule, passesModule, frameLayout, drawLayout, vertexBuffers) {
        this.device = device;
        // With a cut (step 78c), the wedge left out and back faces drawn, as the cutting pass draws them.
        const distancePipeline = cut => device.createRenderPipeline({
            layout: device.createPipelineLayout({ bindGroupLayouts: [frameLayout, drawLayout] }),
            vertex: { module: meshModule, entryPoint: 'meshVertex', buffers: vertexBuffers },
            fragment: { module: meshModule, entryPoint: cut ? 'meshCutDistanceFragment' : 'meshDistanceFragment',
                        targets: [{ format: DISTANCE_FORMAT }] },
            primitive: { topology: 'triangle-list', frontFace: 'ccw', cullMode: cut ? 'none' : 'back' },
            depthStencil: { format: DEPTH_FORMAT, depthWriteEnabled: true, depthCompare: 'less' },
        });
        this.distancePipeline = distancePipeline(false);
        this.cutDistancePipeline = distancePipeline(true);
        const compute = (entryPoint, entries) => device.createComputePipeline({
            layout: device.createPipelineLayout({ bindGroupLayouts: [device.createBindGroupLayout({ entries })] }),
            compute: { module: passesModule, entryPoint } });
        const read = binding => ({ binding, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: 'unfilterable-float' } });
        const write = binding => ({ binding, visibility: GPUShaderStage.COMPUTE,
                                    storageTexture: { access: 'write-only', format: OCCLUSION_FORMAT } });
        const uniform = binding => ({ binding, visibility: GPUShaderStage.COMPUTE, buffer: {} });
        this.estimatePipeline = compute('estimateOcclusion', [read(0), write(1), uniform(2)]);
        this.blurPipeline = compute('blurOcclusion', [read(3), write(4), uniform(5)]);
        this.uniforms = device.createBuffer({ size: OCCLUSION.size, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
        // The blur's two directions, across then down.
        this.steps = [[1, 0], [0, 1]].map(step => {
            const buffer = device.createBuffer({ size: 16, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
            device.queue.writeBuffer(buffer, 0, new Int32Array([...step, 0, 0]));
            return buffer;
        });
        // What the studio-lit pass reads when occlusion is off: one pixel of background
        // (distance 0), which `occlusionAt` takes as open everywhere.
        this.open = device.createTexture({ size: [1, 1], format: OCCLUSION_FORMAT,
                                           usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.COPY_DST });
        device.queue.writeTexture({ texture: this.open }, new Float16Array([1, 0, 1, 0]), { bytesPerRow: 8 }, [1, 1]);
        this.images = null;  // the half-size images, for one target size
    }

    // Draws the distances at half size (`drawParts(pass)` draws every part with the distance
    // pipeline set), then estimates and blurs the occlusion. Returns the occlusion's view for the
    // studio-lit pass. `viewProjection` is the frame's, `camera` its camera; `cut` whether
    // something is cut (its planes are in the frame's uniforms).
    encode(encoder, { camera, viewProjection, width, height, drawParts, cut = false }) {
        const images = this.#images(width, height);
        const distance = encoder.beginRenderPass({
            colorAttachments: [{ view: images.distance.createView(), loadOp: 'clear', clearValue: [0, 0, 0, 0], storeOp: 'store' }],
            depthStencilAttachment: { view: images.depth.createView(), depthLoadOp: 'clear', depthClearValue: 1,
                                      depthStoreOp: 'discard' },
        });
        distance.setPipeline(cut ? this.cutDistancePipeline : this.distancePipeline);
        drawParts(distance);
        distance.end();

        const sub = (a, b) => a.map((v, i) => v - b[i]);
        const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
        const normalize = a => { const l = Math.hypot(...a); return a.map(v => v / l); };
        const forward = normalize(sub(camera.target, camera.position));
        const right = normalize(cross(forward, camera.up));
        const uniforms = new DataView(new ArrayBuffer(OCCLUSION.size));
        const f32 = (offset, values) => values.forEach((v, i) => uniforms.setFloat32(offset + 4 * i, v, true));
        f32(OCCLUSION.inverseViewProjection, invert(viewProjection));
        f32(OCCLUSION.cameraPosition, camera.position);
        f32(OCCLUSION.forward, forward);
        f32(OCCLUSION.right, right);
        f32(OCCLUSION.up, cross(right, forward));
        f32(OCCLUSION.tanHalfFieldOfView, [Math.tan(camera.fieldOfView / 2)]);
        f32(OCCLUSION.radius, [OCCLUSION_RADIUS]);
        f32(OCCLUSION.largestPixelRadius, [LARGEST_PIXEL_RADIUS]);
        this.device.queue.writeBuffer(this.uniforms, 0, uniforms.buffer);

        const pass = encoder.beginComputePass();
        const groups = [Math.ceil(images.halfWidth / 8), Math.ceil(images.halfHeight / 8)];
        pass.setPipeline(this.estimatePipeline);
        pass.setBindGroup(0, images.estimateGroup);
        pass.dispatchWorkgroups(...groups);
        pass.setPipeline(this.blurPipeline);
        for (const group of images.blurGroups) {
            pass.setBindGroup(0, group);
            pass.dispatchWorkgroups(...groups);
        }
        pass.end();
        return images.result;
    }

    // The occlusion's view for a target of this size, for the frame's bind group: the images are
    // made now if the size is new, and `encode` writes into the same ones.
    view(width, height) {
        return this.#images(width, height).result;
    }

    #images(width, height) {
        if (this.images?.width === width && this.images?.height === height) return this.images;
        if (this.images) for (const t of this.images.textures) t.destroy();
        const halfWidth = Math.max((width + 1) >> 1, 1), halfHeight = Math.max((height + 1) >> 1, 1);
        const make = (format, usage) => this.device.createTexture({ size: [halfWidth, halfHeight], format, usage });
        const distance = make(DISTANCE_FORMAT, GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING);
        const depth = make(DEPTH_FORMAT, GPUTextureUsage.RENDER_ATTACHMENT);
        // (visibility, distance, mirror visibility): estimated into the first, blurred across
        // into the second and back, so the first holds the result.
        const occlusion = [0, 1].map(() => make(OCCLUSION_FORMAT, GPUTextureUsage.STORAGE_BINDING | GPUTextureUsage.TEXTURE_BINDING));
        const group = (pipeline, entries) => this.device.createBindGroup({ layout: pipeline.getBindGroupLayout(0), entries });
        this.images = {
            width, height, halfWidth, halfHeight, distance, depth, textures: [distance, depth, ...occlusion],
            result: occlusion[0].createView(),
            estimateGroup: group(this.estimatePipeline, [
                { binding: 0, resource: distance.createView() }, { binding: 1, resource: occlusion[0].createView() },
                { binding: 2, resource: { buffer: this.uniforms } }]),
            blurGroups: [[0, 1], [1, 0]].map(([from, to], i) => group(this.blurPipeline, [
                { binding: 3, resource: occlusion[from].createView() }, { binding: 4, resource: occlusion[to].createView() },
                { binding: 5, resource: { buffer: this.steps[i] } }])),
        };
        return this.images;
    }
}
