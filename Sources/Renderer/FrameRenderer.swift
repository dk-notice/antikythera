import Foundation
import Geometry
import Metal
import simd

/// Draws frames with Metal (the Metal 3 API: `MTLCommandQueue` and `MTLCommandBuffer`; see
/// CLAUDE.md, "Architecture"). Owns the device, the command queue, the shader pipelines and the
/// uploaded meshes, and draws a `RenderScene` into any texture: a window's drawable or an
/// offscreen image.
///
/// Adapted from Lepine's `FrameRenderer`, keeping only its plain studio-lit picture; its ray
/// tracing, ambient occlusion, temporal antialiasing and depth of field are left for Part 2.
/// Edges are smoothed by 4× multisampling instead, which needs no history between frames, so a
/// window frame and an offscreen still are drawn exactly alike.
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
    private let meshPipeline: MTLRenderPipelineState
    /// The same with a cut (`Cut`): its fragment function leaves out the removed wedge, which
    /// costs the GPU its early depth test, so it is used only when something is cut.
    private let cutPipeline: MTLRenderPipelineState
    private let toneMapPipeline: MTLRenderPipelineState
    private let depthState: MTLDepthStencilState
    private let environment: StudioEnvironment
    private var meshes: [GPUMesh] = []
    /// Each uploaded mesh's box in its own frame, by handle (`bounds(of:)`).
    private var meshBounds: [(min: SIMD3<Float>, max: SIMD3<Float>)] = []
    private var meshReaches: [Float] = []
    /// The resolved high-range image for each target size in use, reused frame to frame.
    private var resolvedTargets: [SIMD2<Int>: MTLTexture] = [:]

    public init() throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw RendererError.noMetalDevice }
        guard device.supportsFamily(.metal3) else { throw RendererError.noMetal3 }
        guard let queue = device.makeCommandQueue() else {
            throw RendererError.setupFailed("command queue")
        }
        // The .metal files are compiled at build time into this module's resource bundle.
        let library = try device.makeDefaultLibrary(bundle: Bundle.module)
        let mesh = MTLRenderPipelineDescriptor()
        mesh.vertexFunction = library.makeFunction(name: "meshVertex")
        mesh.fragmentFunction = library.makeFunction(name: "meshFragment")
        mesh.colorAttachments[0].pixelFormat = Self.scenePixelFormat
        mesh.depthAttachmentPixelFormat = Self.depthPixelFormat
        mesh.rasterSampleCount = Self.sampleCount
        let cut = mesh.copy() as! MTLRenderPipelineDescriptor
        cut.fragmentFunction = library.makeFunction(name: "meshCutFragment")
        let toneMap = MTLRenderPipelineDescriptor()
        toneMap.vertexFunction = library.makeFunction(name: "screenVertex")
        toneMap.fragmentFunction = library.makeFunction(name: "toneMapFragment")
        toneMap.colorAttachments[0].pixelFormat = Self.colorPixelFormat
        let depth = MTLDepthStencilDescriptor()
        depth.depthCompareFunction = .less
        depth.isDepthWriteEnabled = true
        guard let depthState = device.makeDepthStencilState(descriptor: depth) else {
            throw RendererError.setupFailed("depth state")
        }
        self.device = device
        self.commandQueue = queue
        self.meshPipeline = try device.makeRenderPipelineState(descriptor: mesh)
        self.cutPipeline = try device.makeRenderPipelineState(descriptor: cut)
        self.toneMapPipeline = try device.makeRenderPipelineState(descriptor: toneMap)
        self.depthState = depthState
        self.environment = try StudioEnvironment(device: device, queue: queue, library: library)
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
    /// Two passes: the meshes are lit by the studio into a multisampled high-range image, kept
    /// only in tile memory and resolved (averaged) as the pass ends; then one screen-covering
    /// triangle tone-maps the resolved light into `target`, blended over the background by how
    /// much of each pixel the parts cover.
    @discardableResult
    public func renderFrame(_ scene: RenderScene, into target: MTLTexture,
                            drawable: MTLDrawable? = nil) throws -> MTLCommandBuffer {
        for item in scene.items {
            let problems = item.material.problems
            guard problems.isEmpty else { throw RendererError.badMaterial(problems.joined(separator: "; ")) }
        }
        let width = target.width, height = target.height
        let resolved = try resolvedTarget(width: width, height: height)
        let (samples, depths) = try multisampleTargets(width: width, height: height)
        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            throw RendererError.setupFailed("command buffer")
        }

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
        let aspectRatio = Float(width) / Float(max(height, 1))
        var frame = FrameUniforms(
            viewProjection: scene.camera.projectionMatrix(aspectRatio: aspectRatio) * scene.camera.viewMatrix,
            cameraPosition: scene.camera.position, environmentTurn: Self.environmentTurn,
            prefilteredLevels: Float(StudioEnvironment.prefilteredLevels), cut: scene.cut)
        var irradiance = environment.irradiance
        encoder.setRenderPipelineState(scene.cut == nil ? meshPipeline : cutPipeline)
        encoder.setDepthStencilState(depthState)
        encoder.setFrontFacing(.counterClockwise)
        // Meshes are closed, so back faces are never seen, except through a cut, where they are
        // the cut faces.
        encoder.setCullMode(scene.cut == nil ? .back : .none)
        encoder.setVertexBytes(&frame, length: MemoryLayout<FrameUniforms>.stride, index: 1)
        encoder.setFragmentBytes(&frame, length: MemoryLayout<FrameUniforms>.stride, index: 1)
        encoder.setFragmentBytes(&irradiance, length: MemoryLayout<SIMD4<Float>>.stride * irradiance.count, index: 3)
        encoder.setFragmentTexture(environment.prefiltered, index: 0)
        encoder.setFragmentTexture(environment.dfg, index: 1)
        for (index, item) in scene.items.enumerated() {
            let mesh = meshes[item.mesh.index]
            var draw = DrawUniforms(model: item.transform, material: item.material, cutPattern: Cut.pattern(ofItem: index))
            encoder.setVertexBuffer(mesh.vertices, offset: 0, index: 0)
            encoder.setVertexBytes(&draw, length: MemoryLayout<DrawUniforms>.stride, index: 2)
            encoder.setFragmentBytes(&draw, length: MemoryLayout<DrawUniforms>.stride, index: 2)
            encoder.drawIndexedPrimitives(type: .triangle, indexCount: mesh.indexCount, indexType: .uint32,
                                          indexBuffer: mesh.indices, indexBufferOffset: 0)
        }
        encoder.endEncoding()

        let screenPass = MTLRenderPassDescriptor()
        screenPass.colorAttachments[0].texture = target
        screenPass.colorAttachments[0].loadAction = .dontCare  // every pixel is written
        screenPass.colorAttachments[0].storeAction = .store
        guard let toneEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: screenPass) else {
            throw RendererError.setupFailed("tone-mapping encoder")
        }
        var tone = ToneUniforms(exposure: Self.exposure, background: Self.backgroundLinear)
        toneEncoder.setRenderPipelineState(toneMapPipeline)
        toneEncoder.setFragmentTexture(resolved, index: 0)
        toneEncoder.setFragmentBytes(&tone, length: MemoryLayout<ToneUniforms>.stride, index: 0)
        toneEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        toneEncoder.endEncoding()

        if let drawable { commandBuffer.present(drawable) }
        commandBuffer.commit()
        return commandBuffer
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

    init(model: simd_float4x4, material: Material, cutPattern: (hatch: Float, fill: Float)) {
        self.model = model
        baseColor = material.baseColor
        metallic = material.metallic
        roughness = material.roughness
        reflectance = material.reflectance
        (cutHatch, cutFill) = cutPattern
    }
}

struct ToneUniforms {
    var exposure: Float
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
