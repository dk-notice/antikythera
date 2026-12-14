import Scene
import Metal
import simd

/// Cast shadows (step 60, adapted from Lepine's step 13b-1): the studio's softbox and two lamps
/// (`ShadowLights`) each draw the scene's depth into a shadow map, and the studio-lit pass takes
/// away each light's share where its map shows something in the way, with soft edges as wide as
/// the light. How: CastShadows.h.
///
/// The studio is fixed to the world (`FrameRenderer.environmentTurn`), so the maps depend only on
/// where the parts are: they are drawn again only when an item, its place or the cut changes,
/// not when the camera moves.
final class ShadowMaps {
    /// Texels across each map. The map spans the scene's bounding sphere: 438 mm across for the
    /// whole machine in its case, so a texel is about 0.11 mm (0.06 mm with the plates hidden).
    /// Chosen (step 60): at 2048 a close-up in the window showed the shadows' edges stepped
    /// texel by texel. Three maps of 4096² 32-bit depths take 192 MB.
    static let size = 4096  // chosen (step 60)
    /// How much nearer the light than the point a blocker must be, in millimeters.
    static let bias: Float = 0.02  // chosen (step 60): Lepine's 0.005 mm scaled with the texel

    /// Each light blurred as `StudioEnvironment.prefiltered`, one slice a light.
    let prefiltered: MTLTexture
    /// Each light's nine irradiance terms, one after another.
    let irradiance: [SIMD4<Float>]
    /// The depth maps, one slice a light.
    let maps: MTLTexture
    private let lights: [ShadowLights.Light]
    private let mapPipeline: MTLRenderPipelineState
    private let cutMapPipeline: MTLRenderPipelineState
    private let mapDepthState: MTLDepthStencilState
    /// What the maps were last drawn for, and the uniforms they were drawn with.
    private var drawnFor: (items: [ShadowKey], cut: Cut?)?
    private var drawnUniforms: ShadowUniforms?
    /// The command buffer that drew them: if the GPU failed it, or the frame threw before
    /// committing it, the maps are cleared or never drawn, and are drawn again rather than kept
    /// while nothing moves (fresh-eyes review and code review, step 64).
    private var drawnBy: MTLCommandBuffer?

    /// An item as the maps see it: its mesh and where it is.
    struct ShadowKey: Equatable {
        let mesh: Int
        let transform: simd_float4x4  // the item's, as Apple's type
    }

    init(device: MTLDevice, queue: MTLCommandQueue, library: MTLLibrary) throws {
        let image = try StudioEnvironment.studioImage.get()
        lights = try StudioEnvironment.shadowLights.get().lights
        guard lights.count == ShadowLights.count else {
            throw RendererError.setupFailed("shadow lights: the studio has \(lights.count) bright patches, not \(ShadowLights.count)")
        }
        irradiance = lights.flatMap(\.irradiance)

        let map = MTLRenderPipelineDescriptor()
        map.vertexFunction = library.makeFunction(name: "shadowMapVertex")
        map.depthAttachmentPixelFormat = .depth32Float
        mapPipeline = try device.makeRenderPipelineState(descriptor: map)
        map.fragmentFunction = library.makeFunction(name: "shadowMapCutFragment")
        cutMapPipeline = try device.makeRenderPipelineState(descriptor: map)
        let depth = MTLDepthStencilDescriptor()
        depth.depthCompareFunction = .less
        depth.isDepthWriteEnabled = true
        guard let mapDepthState = device.makeDepthStencilState(descriptor: depth) else {
            throw RendererError.setupFailed("shadow map depth state")
        }
        self.mapDepthState = mapDepthState

        let mapsDescriptor = MTLTextureDescriptor()
        mapsDescriptor.textureType = .type2DArray
        mapsDescriptor.pixelFormat = .depth32Float
        mapsDescriptor.width = Self.size
        mapsDescriptor.height = Self.size
        mapsDescriptor.arrayLength = ShadowLights.count
        mapsDescriptor.usage = [.renderTarget, .shaderRead]
        mapsDescriptor.storageMode = .private
        // As `StudioEnvironment.prefiltered`, a slice a light.
        let prefilteredDescriptor = MTLTextureDescriptor()
        prefilteredDescriptor.textureType = .type2DArray
        prefilteredDescriptor.pixelFormat = .rgba16Float
        prefilteredDescriptor.width = StudioEnvironment.prefilteredWidth
        prefilteredDescriptor.height = StudioEnvironment.prefilteredWidth / 2
        prefilteredDescriptor.arrayLength = ShadowLights.count
        prefilteredDescriptor.mipmapLevelCount = StudioEnvironment.prefilteredLevels
        prefilteredDescriptor.usage = [.shaderRead, .shaderWrite]
        prefilteredDescriptor.storageMode = .private
        guard let maps = device.makeTexture(descriptor: mapsDescriptor),
              let prefiltered = device.makeTexture(descriptor: prefilteredDescriptor) else {
            throw RendererError.setupFailed("shadow map textures")
        }
        self.maps = maps
        self.prefiltered = prefiltered
        try StudioEnvironment.prefilter(lights.map(\.pixels), width: image.width, height: image.height,
                                        into: prefiltered, device: device, queue: queue, library: library)
    }

    /// A studio-lit fragment function (`meshFragment`, `meshCutFragment`) with its function
    /// constant `castShadows` set: Metal refuses one left unset.
    static func studioFunction(_ name: String, castShadows: Bool, library: MTLLibrary) throws -> MTLFunction {
        let constants = MTLFunctionConstantValues()
        var value = castShadows
        constants.setConstantValue(&value, type: .bool, index: 0)
        return try library.makeFunction(name: name, constantValues: constants)
    }

    /// Draws the maps for this scene, unless they were last drawn for the same items in the same
    /// places, and returns the uniforms the studio-lit pass reads them with. `spheres` holds a
    /// sphere round each item, world millimeters; `frame` carries the cut, if any.
    func encode(_ scene: RenderScene, meshes: [GPUMesh], spheres: [(center: SIMD3<Float>, radius: Float)],
                frame: FrameUniforms, commandBuffer: MTLCommandBuffer) throws -> ShadowUniforms {
        let key = scene.items.map { ShadowKey(mesh: $0.mesh.index, transform: $0.matrix) }
        if let drawnFor, let drawnUniforms, drawnFor.items == key, drawnFor.cut == scene.cut,
           drawnBy.map({ $0.status != .error && $0.status != .notEnqueued }) ?? true {
            return drawnUniforms
        }
        var uniforms = ShadowUniforms(bounds: Self.bounds(of: spheres), lights: lights,
                                      environmentTurn: FrameRenderer.environmentTurn)
        var frame = frame
        for light in 0..<ShadowLights.count {
            let pass = MTLRenderPassDescriptor()
            pass.depthAttachment.texture = maps
            pass.depthAttachment.slice = light
            pass.depthAttachment.loadAction = .clear
            pass.depthAttachment.storeAction = .store
            pass.depthAttachment.clearDepth = 1
            guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: pass) else {
                throw RendererError.setupFailed("shadow map encoder")
            }
            encoder.setRenderPipelineState(scene.cut == nil ? mapPipeline : cutMapPipeline)
            encoder.setDepthStencilState(mapDepthState)
            // Only the faces towards the light: the meshes are closed, so a part's far side lies
            // behind its near one. The map turns the world's handedness over (its axes u, v and
            // away from the light, with v down the texture), so those faces come out clockwise.
            // The slope bias keeps a surface the light grazes from shadowing itself;
            // CastShadows.h adds a normal offset.
            encoder.setFrontFacing(.clockwise)
            encoder.setCullMode(.back)
            encoder.setDepthBias(0, slopeScale: 1.5, clamp: 0.01)  // chosen in Lepine
            var index = UInt32(light)
            encoder.setVertexBytes(&uniforms, length: MemoryLayout<ShadowUniforms>.stride, index: 1)
            encoder.setVertexBytes(&index, length: MemoryLayout<UInt32>.stride, index: 3)
            encoder.setFragmentBytes(&frame, length: MemoryLayout<FrameUniforms>.stride, index: 1)
            for item in scene.items {
                let mesh = meshes[item.mesh.index]
                var draw = DrawUniforms(model: item.matrix, material: item.material, cutPattern: (0, 0))
                encoder.setVertexBuffer(mesh.vertices, offset: 0, index: 0)
                encoder.setVertexBytes(&draw, length: MemoryLayout<DrawUniforms>.stride, index: 2)
                encoder.drawIndexedPrimitives(type: .triangle, indexCount: mesh.indexCount, indexType: .uint32,
                                              indexBuffer: mesh.indices, indexBufferOffset: 0)
            }
            encoder.endEncoding()
        }
        drawnFor = (key, scene.cut)
        drawnUniforms = uniforms
        drawnBy = commandBuffer
        return uniforms
    }

    /// A sphere round every item, its radius rounded up to a whole millimeter so the maps' scale
    /// doesn't change as parts turn (which would make the shadows' edges shimmer).
    static func bounds(of spheres: [(center: SIMD3<Float>, radius: Float)]) -> (center: SIMD3<Float>, radius: Float) {
        guard let first = spheres.first else { return (.zero, 1) }
        var low = first.center - first.radius, high = first.center + first.radius
        for (c, r) in spheres {
            low = simd_min(low, c - r)
            high = simd_max(high, c + r)
        }
        let center = ((low + high) / 2).rounded(.toNearestOrAwayFromZero)
        let radius = spheres.reduce(Float(0)) { max($0, distance($1.center, center) + $1.radius) }
        return (center, max(radius.rounded(.up), 1))
    }
}

/// One light's map. Twin of `ShadowLight` in CastShadows.h.
struct ShadowLight {
    var toMap: simd_float4x4
    var direction: SIMD3<Float>
    var spread: SIMD2<Float>
    var texelsPerMM: Float
    var depthPerMM: Float

    /// The map of `light` covering a sphere: looking along the light, its long axis across the
    /// map, the sphere's center moved to the nearest texel so the maps don't shift by part of a
    /// texel from frame to frame.
    init(_ light: ShadowLights.Light, center: SIMD3<Float>, radius: Float, environmentTurn: Float) {
        // From the studio's frame to the world: the inverse of `inStudio` in MeshShading.h.
        let c = cos(environmentTurn), s = sin(environmentTurn)
        func world(_ d: SIMD3<Float>) -> SIMD3<Float> { SIMD3(c * d.x + s * d.z, d.y, -s * d.x + c * d.z) }
        let toLight = world(light.direction), u = world(light.axes.long), v = world(light.axes.short)
        let w = -toLight  // depth grows away from the light
        let span = 2 * radius
        let texel = span / Float(ShadowMaps.size)
        let cu = (dot(center, u) / texel).rounded() * texel, cv = (dot(center, v) / texel).rounded() * texel
        let cw = dot(center, w)
        // Rows: u, v and depth, each from −radius … radius about the center to 0 … 1.
        toMap = simd_float4x4(rows: [
            SIMD4(u / span, 0.5 - cu / span),
            SIMD4(v / span, 0.5 - cv / span),
            SIMD4(w / span, 0.5 - cw / span),
            SIMD4(0, 0, 0, 1),
        ])
        direction = toLight
        spread = light.halfWidths
        texelsPerMM = Float(ShadowMaps.size) / span
        depthPerMM = 1 / span
    }
}

/// Twin of `ShadowUniforms` in CastShadows.h.
struct ShadowUniforms {
    var lights: (ShadowLight, ShadowLight, ShadowLight)
    /// Which pass of a supersampled picture: turns the sample spiral differently in each.
    var seed: UInt32 = 0
    /// 1 turns the spiral in each pixel (stills and movies, whose passes average the noise away),
    /// 0 keeps it the same everywhere (the window, one pass and no history).
    var turned: UInt32 = 0
    var bias = ShadowMaps.bias

    init(bounds: (center: SIMD3<Float>, radius: Float), lights: [ShadowLights.Light], environmentTurn: Float) {
        let maps = lights.map { ShadowLight($0, center: bounds.center, radius: bounds.radius, environmentTurn: environmentTurn) }
        self.lights = (maps[0], maps[1], maps[2])
    }
}
