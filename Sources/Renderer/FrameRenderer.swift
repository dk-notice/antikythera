import Scene
import Foundation
import Geometry
import Metal
import simd

/// Draws frames with Metal (the Metal 3 API: `MTLCommandQueue` and `MTLCommandBuffer`; see
/// CLAUDE.md, "Architecture"). Owns the device, the command queue, the shader pipelines and the
/// uploaded meshes, and draws a `RenderScene` into any texture: a window's drawable or an
/// offscreen image.
///
/// Adapted from Lepine's `FrameRenderer`: its studio-lit picture, with its screen-space ambient
/// occlusion since step 59 and its shadow maps since step 60; its ray tracing, temporal antialiasing and depth of field are left
/// out. Edges are smoothed by 4× multisampling, which needs no history between frames, so a
/// window frame and an offscreen picture of one pass are drawn exactly alike; stills and movie
/// frames average several shifted passes (`Supersampling`).
public final class FrameRenderer {
    /// Both the window and offscreen images use an sRGB format, so the GPU works in linear color
    /// and converts on write.
    public static let colorPixelFormat = MTLPixelFormat.bgra8Unorm_srgb
    static let depthPixelFormat = MTLPixelFormat.depth32Float
    /// The scene is drawn first into this high-range format, in the light's own units, then
    /// tone-mapped into the sRGB target: the studio's lamps reflect hundreds of times brighter
    /// than the walls.
    static let scenePixelFormat = MTLPixelFormat.rgba16Float
    /// Samples per pixel for smoothing edges.
    static let sampleCount = 4

    /// The plain background behind the mechanism: a neutral dark gray, sRGB (30, 30, 32), as in
    /// Lepine.
    public static let backgroundSRGB: (red: UInt8, green: UInt8, blue: UInt8) = (30, 30, 32)

    /// How the studio is turned about +Y (the camera's up), and how bright it is taken to be
    /// before tone mapping: Lepine's values, chosen by eye there (Lepine step 7a); kept until the
    /// bronze is judged by eye here.
    static let environmentTurn: Float = 1.0
    static let exposure: Float = 1.15

    public let device: MTLDevice
    let commandQueue: MTLCommandQueue
    private let library: MTLLibrary
    /// The studio-lit pipelines, by whether they cast shadows and whether something is cut. With
    /// a cut (`Cut`) the fragment function leaves out the removed wedge, which costs the GPU its
    /// early depth test, so it is used only when something is cut.
    private let studioPipelines: [StudioPipeline: MTLRenderPipelineState]
    private struct StudioPipeline: Hashable {
        let shadows: Bool
        let cut: Bool
    }
    private let toneMapPipeline: MTLRenderPipelineState
    /// Tone mapping into the sum of a supersampled picture's passes, by additive blending, and
    /// the copy of that sum into the target.
    private let toneSumPipeline: MTLRenderPipelineState
    private let supersampledPipeline: MTLRenderPipelineState
    private let depthState: MTLDepthStencilState
    private let environment: StudioEnvironment
    private let occlusion: ScreenSpaceOcclusion
    /// Made when a frame is drawn with shadows, and let go when the window's Shadows goes off
    /// (`letGoOfShadowMaps`): its maps take 192 MB, a lot on an 8 GB Mac, and take only a
    /// moment to make again.
    private var shadowMaps: ShadowMaps?
    /// Whether the shadow maps are held now (a test's view of `shadowMaps`).
    var holdsShadowMaps: Bool { shadowMaps != nil }

    /// Lets the shadow maps go until a frame is next drawn with shadows. Called when the Shadows
    /// setting goes off, not on every frame drawn without them: a movie written from the window
    /// shares this renderer and may draw with the other setting, and alternating frames would
    /// make the maps anew each time. A command buffer still in flight keeps its own hold on them.
    public func letGoOfShadowMaps() {
        shadowMaps = nil
    }
    private var meshes: [GPUMesh] = []
    /// Each uploaded mesh's box in its own frame, by handle (`bounds(of:)`).
    private var meshBounds: [(min: SIMD3<Float>, max: SIMD3<Float>)] = []
    private var meshReaches: [Float] = []
    /// The resolved high-range image for each target size in use, reused frame to frame.
    private var resolvedTargets: [SIMD2<Int>: MTLTexture] = [:]
    /// The sum of a supersampled picture's passes, by target size.
    private var sumTargets: [SIMD2<Int>: MTLTexture] = [:]
    /// The pixel format of the passes' sum: half floats, which every Apple GPU (and WebGPU) can
    /// blend into; eight or sixteen shares of a value up to 1 keep it within a 10-bit step.
    static let sumPixelFormat = MTLPixelFormat.rgba16Float

    public init() throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw RendererError.noMetalDevice }
        guard device.supportsFamily(.metal3) else { throw RendererError.noMetal3 }
        guard let queue = device.makeCommandQueue() else {
            throw RendererError.setupFailed("command queue")
        }
        // The .metal files are compiled at build time into this module's resource bundle.
        let library = try device.makeDefaultLibrary(bundle: Bundle.module)
        var studioPipelines: [StudioPipeline: MTLRenderPipelineState] = [:]
        for shadows in [false, true] {
            for cut in [false, true] {
                let mesh = MTLRenderPipelineDescriptor()
                mesh.vertexFunction = library.makeFunction(name: "meshVertex")
                mesh.fragmentFunction = try ShadowMaps.studioFunction(cut ? "meshCutFragment" : "meshFragment",
                                                                      castShadows: shadows, library: library)
                mesh.colorAttachments[0].pixelFormat = Self.scenePixelFormat
                mesh.depthAttachmentPixelFormat = Self.depthPixelFormat
                mesh.rasterSampleCount = Self.sampleCount
                studioPipelines[StudioPipeline(shadows: shadows, cut: cut)] = try device.makeRenderPipelineState(descriptor: mesh)
            }
        }
        let toneMap = MTLRenderPipelineDescriptor()
        toneMap.vertexFunction = library.makeFunction(name: "screenVertex")
        toneMap.fragmentFunction = library.makeFunction(name: "toneMapFragment")
        toneMap.colorAttachments[0].pixelFormat = Self.colorPixelFormat
        let toneSum = toneMap.copy() as! MTLRenderPipelineDescriptor
        toneSum.colorAttachments[0].pixelFormat = Self.sumPixelFormat
        toneSum.colorAttachments[0].isBlendingEnabled = true
        toneSum.colorAttachments[0].sourceRGBBlendFactor = .one
        toneSum.colorAttachments[0].destinationRGBBlendFactor = .one
        toneSum.colorAttachments[0].sourceAlphaBlendFactor = .one
        toneSum.colorAttachments[0].destinationAlphaBlendFactor = .one
        let supersampled = toneMap.copy() as! MTLRenderPipelineDescriptor
        supersampled.fragmentFunction = library.makeFunction(name: "supersampledFragment")
        let depth = MTLDepthStencilDescriptor()
        depth.depthCompareFunction = .less
        depth.isDepthWriteEnabled = true
        guard let depthState = device.makeDepthStencilState(descriptor: depth) else {
            throw RendererError.setupFailed("depth state")
        }
        self.device = device
        self.commandQueue = queue
        self.library = library
        self.studioPipelines = studioPipelines
        self.toneMapPipeline = try device.makeRenderPipelineState(descriptor: toneMap)
        self.toneSumPipeline = try device.makeRenderPipelineState(descriptor: toneSum)
        self.supersampledPipeline = try device.makeRenderPipelineState(descriptor: supersampled)
        self.depthState = depthState
        self.environment = try StudioEnvironment(device: device, queue: queue, library: library)
        self.occlusion = try ScreenSpaceOcclusion(device: device, library: library)
    }

    /// Copies a mesh to the GPU once; draw it by its handle in any later frame.
    public func upload(_ mesh: Mesh) throws -> MeshHandle {
        meshes.append(try GPUMesh(mesh, device: device))
        meshReaches.append(mesh.positions.reduce(0) { max($0, simd_length(SIMD2($1.x, $1.y))) })
        meshBounds.append(mesh.positions.dropFirst().reduce((mesh.positions[0], mesh.positions[0])) {
            (simd_min($0.0, $1), simd_max($0.1, $1))
        })
        return MeshHandle(index: meshes.count - 1)
    }

    /// The smallest box round a mesh, in its own frame (millimeters): the exploded view
    /// (step 19a) works out from it how deep each part is.
    public func bounds(of handle: MeshHandle) -> (min: SIMD3<Float>, max: SIMD3<Float>) {
        meshBounds[handle.index]
    }

    /// How far a mesh reaches from its own z axis (millimeters): the circle a part sweeps as it
    /// turns about that axis, which its box overstates at the corners (step 44, the check of
    /// the turning parts against the case).
    public func reach(of handle: MeshHandle) -> Float {
        meshReaches[handle.index]
    }

    /// Every mesh uploaded so far, by handle.
    public var uploadedHandles: [MeshHandle] { meshes.indices.map { MeshHandle(index: $0) } }

    /// A mesh read back from its GPU buffers, as uploaded: for checks such as the cutaway's need
    /// for closed meshes (step 19b). Slow; not for drawing.
    public func uploadedMesh(_ handle: MeshHandle) -> Mesh {
        meshes[handle.index].readBack()
    }

    /// Draws `scene` into `target` (of `colorPixelFormat`) and commits it; with a `drawable`,
    /// presents it. Returns the command buffer, so a caller that reads the result can wait for it.
    ///
    /// With shadows, the shadow maps are drawn first if the parts moved (`ShadowMaps`). Each pass:
    /// with occlusion, the scene's distances are drawn at half size and the occlusion estimated
    /// from them (`ScreenSpaceOcclusion`); the meshes are lit by the studio into a
    /// multisampled high-range image, kept only in tile memory and resolved (averaged) as the pass
    /// ends; then one screen-covering triangle tone-maps the resolved light, blended over the
    /// background by how much of each pixel the parts cover. One pass is tone-mapped straight into
    /// `target`; with more (`Supersampling`), each is shifted within the pixel and added into a
    /// sum, copied into `target` at the end.
    ///
    /// `completed`, if given, is called once the GPU has finished the frame, with the GPU's error
    /// if it couldn't (on Metal's thread): a caller that doesn't wait, as the window doesn't,
    /// otherwise never learns that a frame was dropped.
    @discardableResult
    public func renderFrame(_ scene: RenderScene, into target: MTLTexture,
                            drawable: MTLDrawable? = nil, passes: Int = 1,
                            completed: (@Sendable (RendererError?) -> Void)? = nil) throws -> MTLCommandBuffer {
        precondition(passes >= 1, "a picture needs at least one pass")
        for item in scene.items {
            let problems = item.material.problems
            guard problems.isEmpty else { throw RendererError.badMaterial(problems.joined(separator: "; ")) }
        }
        let width = target.width, height = target.height
        let resolved = try resolvedTarget(width: width, height: height)
        let (samples, depths) = try multisampleTargets(width: width, height: height)
        let sum = passes > 1 ? try sumTarget(width: width, height: height) : nil
        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            throw RendererError.setupFailed("command buffer")
        }
        let aspectRatio = Float(width) / Float(max(height, 1))
        let viewProjection = scene.camera.projectionMatrix(aspectRatio: aspectRatio) * scene.camera.viewMatrix
        var shadows: ShadowUniforms?
        if scene.shadows {
            if shadowMaps == nil { shadowMaps = try ShadowMaps(device: device, queue: commandQueue, library: library) }
            let frame = FrameUniforms(viewProjection: viewProjection, cameraPosition: scene.camera.position,
                                      environmentTurn: Self.environmentTurn,
                                      prefilteredLevels: Float(StudioEnvironment.prefilteredLevels), cut: scene.cut)
            shadows = try shadowMaps!.encode(scene, meshes: meshes, spheres: spheres(of: scene), frame: frame,
                                             commandBuffer: commandBuffer)
            // One pass keeps the sample pattern the same in every pixel; more turn it in each
            // pixel, differently each pass, and average the noise away (CastShadows.h).
            shadows!.turned = passes > 1 ? 1 : 0
        }
        for pass in 0..<passes {
            shadows?.seed = UInt32(pass)
            let shifted = Supersampling.shifted(viewProjection, by: Supersampling.offset(pass, of: passes),
                                                width: width, height: height)
            var frame = FrameUniforms(
                viewProjection: shifted, cameraPosition: scene.camera.position, environmentTurn: Self.environmentTurn,
                prefilteredLevels: Float(StudioEnvironment.prefilteredLevels), cut: scene.cut)
            let occluded = scene.occlusion
                ? try encodeOcclusion(scene, frame: &frame, width: width, height: height, commandBuffer: commandBuffer)
                : occlusion.open
            try encodeLight(scene, frame: &frame, occlusion: occluded, shadows: shadows, samples: samples, depths: depths,
                            resolved: resolved, width: width, height: height, commandBuffer: commandBuffer)

            let screenPass = MTLRenderPassDescriptor()
            screenPass.colorAttachments[0].texture = sum ?? target
            // One pass writes every pixel; a sum starts from zero and adds each pass.
            screenPass.colorAttachments[0].loadAction = sum == nil ? .dontCare : (pass == 0 ? .clear : .load)
            screenPass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
            screenPass.colorAttachments[0].storeAction = .store
            guard let toneEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: screenPass) else {
                throw RendererError.setupFailed("tone-mapping encoder")
            }
            var tone = ToneUniforms(exposure: Self.exposure, weight: 1 / Float(passes), background: Self.backgroundLinear)
            toneEncoder.setRenderPipelineState(sum == nil ? toneMapPipeline : toneSumPipeline)
            toneEncoder.setFragmentTexture(resolved, index: 0)
            toneEncoder.setFragmentBytes(&tone, length: MemoryLayout<ToneUniforms>.stride, index: 0)
            toneEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
            toneEncoder.endEncoding()
        }
        if let sum {
            let copyPass = MTLRenderPassDescriptor()
            copyPass.colorAttachments[0].texture = target
            copyPass.colorAttachments[0].loadAction = .dontCare  // every pixel is written
            copyPass.colorAttachments[0].storeAction = .store
            guard let copyEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: copyPass) else {
                throw RendererError.setupFailed("supersampling encoder")
            }
            copyEncoder.setRenderPipelineState(supersampledPipeline)
            copyEncoder.setFragmentTexture(sum, index: 0)
            copyEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
            copyEncoder.endEncoding()
        }

        if let drawable { commandBuffer.present(drawable) }
        if let completed {
            commandBuffer.addCompletedHandler { buffer in
                completed(buffer.error.map { RendererError.gpuFailed($0.localizedDescription) })
            }
        }
        commandBuffer.commit()
        return commandBuffer
    }

    /// Draws the scene's distances at half size and encodes the occlusion's estimate and blur;
    /// returns the occlusion for the studio-lit pass.
    private func encodeOcclusion(_ scene: RenderScene, frame: inout FrameUniforms, width: Int, height: Int,
                                 commandBuffer: MTLCommandBuffer) throws -> MTLTexture {
        guard let encoder = commandBuffer.makeRenderCommandEncoder(
            descriptor: try occlusion.distancePass(width: width, height: height)) else {
            throw RendererError.setupFailed("distance encoder")
        }
        encoder.setRenderPipelineState(scene.cut == nil ? occlusion.distancePipeline : occlusion.cutDistancePipeline)
        encoder.setDepthStencilState(depthState)
        encoder.setFrontFacing(.counterClockwise)
        encoder.setCullMode(scene.cut == nil ? .back : .none)
        encoder.setVertexBytes(&frame, length: MemoryLayout<FrameUniforms>.stride, index: 1)
        encoder.setFragmentBytes(&frame, length: MemoryLayout<FrameUniforms>.stride, index: 1)
        drawItems(scene, encoder: encoder)
        encoder.endEncoding()
        return try occlusion.encode(camera: scene.camera, viewProjection: frame.viewProjection, width: width,
                                    height: height, commandBuffer: commandBuffer)
    }

    /// The studio-lit pass: the meshes lit into the multisampled image, resolved into `resolved`.
    private func encodeLight(_ scene: RenderScene, frame: inout FrameUniforms, occlusion occluded: MTLTexture,
                             shadows: ShadowUniforms?, samples: MTLTexture, depths: MTLTexture, resolved: MTLTexture, width: Int, height: Int,
                             commandBuffer: MTLCommandBuffer) throws {
        let lightPass = MTLRenderPassDescriptor()
        lightPass.colorAttachments[0].texture = samples
        lightPass.colorAttachments[0].resolveTexture = resolved
        lightPass.colorAttachments[0].loadAction = .clear
        lightPass.colorAttachments[0].storeAction = .multisampleResolve
        lightPass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        lightPass.depthAttachment.texture = depths
        lightPass.depthAttachment.loadAction = .clear
        lightPass.depthAttachment.storeAction = .dontCare
        lightPass.depthAttachment.clearDepth = 1
        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: lightPass) else {
            throw RendererError.setupFailed("render encoder")
        }
        var irradiance = environment.irradiance
        var targetSize = SIMD2(Float(width), Float(height))
        encoder.setRenderPipelineState(studioPipelines[StudioPipeline(shadows: shadows != nil, cut: scene.cut != nil)]!)
        encoder.setDepthStencilState(depthState)
        encoder.setFrontFacing(.counterClockwise)
        // Meshes are closed, so back faces are never seen, except through a cut, where they are
        // the cut faces.
        encoder.setCullMode(scene.cut == nil ? .back : .none)
        encoder.setVertexBytes(&frame, length: MemoryLayout<FrameUniforms>.stride, index: 1)
        encoder.setFragmentBytes(&frame, length: MemoryLayout<FrameUniforms>.stride, index: 1)
        encoder.setFragmentBytes(&irradiance, length: MemoryLayout<SIMD4<Float>>.stride * irradiance.count, index: 3)
        encoder.setFragmentBytes(&targetSize, length: MemoryLayout<SIMD2<Float>>.stride, index: 4)
        encoder.setFragmentTexture(environment.prefiltered, index: 0)
        encoder.setFragmentTexture(environment.dfg, index: 1)
        encoder.setFragmentTexture(occluded, index: 2)
        if var shadows, let shadowMaps {
            var lightIrradiance = shadowMaps.irradiance
            encoder.setFragmentBytes(&shadows, length: MemoryLayout<ShadowUniforms>.stride, index: 5)
            encoder.setFragmentBytes(&lightIrradiance, length: MemoryLayout<SIMD4<Float>>.stride * lightIrradiance.count,
                                     index: 6)
            encoder.setFragmentTexture(shadowMaps.prefiltered, index: 3)
            encoder.setFragmentTexture(shadowMaps.maps, index: 4)
        }
        drawItems(scene, encoder: encoder)
        encoder.endEncoding()
    }

    /// A sphere round each item, in the world: its mesh's box, placed by the item's transform
    /// (which may stretch it along z, in the exploded view).
    private func spheres(of scene: RenderScene) -> [(center: SIMD3<Float>, radius: Float)] {
        scene.items.map { item in
            let box = meshBounds[item.mesh.index]
            let corners = (0..<8).map { i -> SIMD3<Float> in
                let corner = SIMD3(i & 1 == 0 ? box.min.x : box.max.x, i & 2 == 0 ? box.min.y : box.max.y,
                                   i & 4 == 0 ? box.min.z : box.max.z)
                let world = item.matrix * SIMD4(corner, 1)
                return SIMD3(world.x, world.y, world.z)
            }
            let center = corners.reduce(.zero, +) / 8
            return (center, corners.map { simd_distance($0, center) }.max()!)
        }
    }

    /// Every item of the scene, with its own transform and material.
    private func drawItems(_ scene: RenderScene, encoder: MTLRenderCommandEncoder) {
        for (index, item) in scene.items.enumerated() {
            let mesh = meshes[item.mesh.index]
            let (material, worn) = scene.age.aged(item.material)
            // Finishes off still keep each part's seed, so used bronze's blotches differ part by part.
            var draw = DrawUniforms(model: item.matrix, material: material, cutPattern: Cut.pattern(ofItem: index),
                                    finish: scene.finishes ? item.finish : Finish(.plain, seed: item.finish.seed), worn: worn)
            encoder.setVertexBuffer(mesh.vertices, offset: 0, index: 0)
            encoder.setVertexBytes(&draw, length: MemoryLayout<DrawUniforms>.stride, index: 2)
            encoder.setFragmentBytes(&draw, length: MemoryLayout<DrawUniforms>.stride, index: 2)
            encoder.drawIndexedPrimitives(type: .triangle, indexCount: mesh.indexCount, indexType: .uint32,
                                          indexBuffer: mesh.indices, indexBufferOffset: 0)
        }
    }

    /// The sum of a supersampled picture's passes for a target of this size, made on first use.
    private func sumTarget(width: Int, height: Int) throws -> MTLTexture {
        let size = SIMD2(width, height)
        if let texture = sumTargets[size] { return texture }
        if sumTargets.count >= 4 { sumTargets.removeAll() }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: Self.sumPixelFormat, width: width, height: height, mipmapped: false)
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private
        guard let texture = device.makeTexture(descriptor: descriptor) else {
            throw RendererError.setupFailed("supersampling texture")
        }
        sumTargets[size] = texture
        return texture
    }

    /// The resolved high-range image for a target of this size, made on first use. A window
    /// resized many times would leave old sizes behind, so the cache is emptied when it grows.
    private func resolvedTarget(width: Int, height: Int) throws -> MTLTexture {
        let size = SIMD2(width, height)
        if let texture = resolvedTargets[size] { return texture }
        if resolvedTargets.count >= 4 { resolvedTargets.removeAll() }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: Self.scenePixelFormat, width: width, height: height, mipmapped: false)
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private
        guard let texture = device.makeTexture(descriptor: descriptor) else {
            throw RendererError.setupFailed("scene texture")
        }
        resolvedTargets[size] = texture
        return texture
    }

    /// The multisampled light and depth images. Memoryless: they live only in tile memory during
    /// the pass, so they cost no memory and are cheap to make each frame.
    private func multisampleTargets(width: Int, height: Int) throws -> (MTLTexture, MTLTexture) {
        func make(_ format: MTLPixelFormat) -> MTLTexture? {
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: format, width: width, height: height, mipmapped: false)
            descriptor.textureType = .type2DMultisample
            descriptor.sampleCount = Self.sampleCount
            descriptor.usage = .renderTarget
            descriptor.storageMode = .memoryless
            return device.makeTexture(descriptor: descriptor)
        }
        guard let samples = make(Self.scenePixelFormat), let depths = make(Self.depthPixelFormat) else {
            throw RendererError.setupFailed("multisample textures")
        }
        return (samples, depths)
    }

    /// The color that Khronos PBR Neutral (Shaders.metal, `pbrNeutral`) maps to `linear`, for a
    /// color it doesn't compress (each channel's offset taken away, the peak then below 0.76):
    /// the tone mapping takes the darkest channel's offset off every channel, so this adds it back.
    static func beforeToneMapping(_ linear: SIMD3<Float>) -> SIMD3<Float> {
        let darkest = linear.min()
        // Above 0.04 the offset is 0.04; below, the darkest channel c before is the root of
        // 6.25 c² = darkest, and the offset c − 6.25 c².
        let offset: Float = darkest >= 0.04 ? 0.04 : (darkest / 6.25).squareRoot() - darkest
        return linear + offset
    }

    /// The background in linear RGB: the GPU writes sRGB targets from linear values.
    static var backgroundLinear: SIMD3<Float> {
        let (r, g, b) = backgroundSRGB
        return Material.linear(fromSRGB: SIMD3(Float(r), Float(g), Float(b)) / 255)
    }
}

/// Twins of the structs in MeshShading.h and Shaders.metal; field order and types must match.
struct FrameUniforms {
    var viewProjection: simd_float4x4
    var cameraPosition: SIMD3<Float>
    var environmentTurn: Float
    var prefilteredLevels: Float
    var cutPoint = SIMD3<Float>.zero
    var cutAxis = SIMD3<Float>(0, 0, 1)
    var cutNormal0 = SIMD3<Float>(1, 0, 0)
    var cutNormal1 = SIMD3<Float>(1, 0, 0)
    var cutFill0: SIMD3<Float>
    var cutFill1: SIMD3<Float>
    var cutLine: SIMD3<Float>
    var hatchSpacing = Cut.hatchSpacing

    init(viewProjection: simd_float4x4, cameraPosition: SIMD3<Float>, environmentTurn: Float, prefilteredLevels: Float,
         cut: Cut?) {
        self.viewProjection = viewProjection
        self.cameraPosition = cameraPosition
        self.environmentTurn = environmentTurn
        self.prefilteredLevels = prefilteredLevels
        // The cut faces' colors are written as the light that the exposure and tone mapping turn
        // back into exactly the colors chosen (`FrameRenderer.beforeToneMapping`).
        func light(_ srgb: SIMD3<Float>) -> SIMD3<Float> {
            FrameRenderer.beforeToneMapping(Material.linear(fromSRGB: srgb)) / FrameRenderer.exposure
        }
        cutFill0 = light(Cut.fillsSRGB.0)
        cutFill1 = light(Cut.fillsSRGB.1)
        cutLine = light(Cut.lineSRGB)
        if let cut {
            cutPoint = cut.point
            cutAxis = cut.axis
            (cutNormal0, cutNormal1) = cut.normals
        }
    }
}

struct DrawUniforms {
    var model: simd_float4x4
    var baseColor: SIMD3<Float>
    var metallic: Float
    var roughness: Float
    var reflectance: Float
    var cutHatch: Float
    var cutFill: Float
    var finish: UInt32
    var finishSeed: UInt32
    // The finish's boards (`Finish.boards`), `Finish.maxBoards` of them, the first `boardCount` used.
    var boardCount: UInt32 = 0
    var boardMin: (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) = (.zero, .zero, .zero, .zero)
    var boardMax: (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) = (.zero, .zero, .zero, .zero)
    var boardGrain: (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) = (.zero, .zero, .zero, .zero)
    // Used bronze (`Age.used`): the color its rubbed edges show, and 1 if it is worn at all.
    var rubbedColor: SIMD3<Float> = .zero
    var worn: UInt32 = 0

    init(model: simd_float4x4, material: Material, cutPattern: (hatch: Float, fill: Float), finish: Finish = .plain,
         worn: Bool = false) {
        self.model = model
        baseColor = material.baseColor
        metallic = material.metallic
        roughness = material.roughness
        reflectance = material.reflectance
        (cutHatch, cutFill) = cutPattern
        self.finish = finish.kind.rawValue
        finishSeed = finish.seed
        boardCount = UInt32(finish.boards.count)
        if worn {
            self.worn = 1
            rubbedColor = Material.bronze.baseColor
        }
        // Swift has no fixed arrays to hand Metal: written through a pointer into each tuple.
        for (i, board) in finish.boards.enumerated() {
            withUnsafeMutableBytes(of: &boardMin) { $0.storeBytes(of: board.min, toByteOffset: i * 16, as: SIMD3<Float>.self) }
            withUnsafeMutableBytes(of: &boardMax) { $0.storeBytes(of: board.max, toByteOffset: i * 16, as: SIMD3<Float>.self) }
            withUnsafeMutableBytes(of: &boardGrain) {
                $0.storeBytes(of: Finish.grain(of: board), toByteOffset: i * 16, as: SIMD3<Float>.self)
            }
        }
    }
}

struct ToneUniforms {
    var exposure: Float
    var weight: Float
    var background: SIMD3<Float>
}

public enum RendererError: Error, CustomStringConvertible {
    case noMetalDevice
    case noMetal3
    case setupFailed(String)
    case badMaterial(String)
    case gpuFailed(String)
    case imageWriteFailed(String)

    public var description: String {
        switch self {
        case .noMetalDevice: "No Metal device found."
        case .noMetal3: "This Mac's GPU doesn't support Metal 3 (Apple silicon is needed)."
        case .setupFailed(let what): "Metal setup failed: couldn't create the \(what)."
        case .badMaterial(let problems): "A material can't be drawn: \(problems)."
        case .gpuFailed(let reason): "The GPU couldn't finish the frame: \(reason)"
        case .imageWriteFailed(let path): "Couldn't write the image to \(path)."
        }
    }
}
