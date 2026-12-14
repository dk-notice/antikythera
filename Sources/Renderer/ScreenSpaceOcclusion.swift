import Scene
import Metal
import simd

/// Screen-space ambient occlusion (step 59): the studio light darkened where the image shows a
/// point enclosed by nearby parts, without ray tracing. The scene's distances from the camera are
/// drawn at half size, two compute passes estimate the occlusion (and the reflections') from them
/// and blur it, and the studio-lit pass reads it. How, and where the technique comes from:
/// AmbientOcclusion.metal. Adapted from Lepine's `ScreenSpaceOcclusion`.
final class ScreenSpaceOcclusion {
    /// How far a surface can occlude a point, in millimeters. Lepine's 3 mm was set there against
    /// a ray-traced still of a watch movement (the floor beside a 1 mm wall 12% darker against 14%
    /// ray-traced). Here the layers of gearing and the plates stand several millimeters apart, and
    /// at the whole machine's view a half-size pixel is about 1 mm, so 3 mm reached only two or
    /// three pixels and left the stacked gears under the Circular Plate flat.
    /// Set by comparing renders of the gearing at 3 and 6 mm.
    static let radius: Float = 6  // chosen (step 59)
    /// The slices' reach in half-size pixels at most: up close the radius covers many pixels,
    /// and samples spread that far miss the GPU's caches; nearer occlusion is still found.
    /// Lepine's value.
    static let largestPixelRadius: Float = 48  // chosen in Lepine (its step 13b-2)

    let distancePipeline: MTLRenderPipelineState
    /// The same with a cut: leaves out the removed wedge and draws back faces, as the cutting
    /// studio-lit pipeline does.
    let cutDistancePipeline: MTLRenderPipelineState
    private let estimatePipeline: MTLComputePipelineState
    private let blurPipeline: MTLComputePipelineState
    private let device: MTLDevice
    /// What the studio-lit pass reads when occlusion is off: one pixel of background (distance
    /// 0), which `occlusionAt` (AmbientOcclusion.h) takes as open everywhere.
    let open: MTLTexture
    /// The half-size images, by the full-size target's size, reused frame to frame. Emptied past
    /// a few sizes, as a window being resized leaves old ones behind.
    private var images: [SIMD2<Int>: Images] = [:]

    struct Images {
        let distance: MTLTexture
        let depth: MTLTexture
        /// (visibility, distance, mirror visibility): estimated into the first, blurred across
        /// into the second and back, so the first holds the result.
        let occlusion: [MTLTexture]
    }

    init(device: MTLDevice, library: MTLLibrary) throws {
        let distance = MTLRenderPipelineDescriptor()
        distance.vertexFunction = library.makeFunction(name: "meshVertex")
        distance.fragmentFunction = library.makeFunction(name: "meshDistanceFragment")
        distance.colorAttachments[0].pixelFormat = .r32Float
        distance.depthAttachmentPixelFormat = FrameRenderer.depthPixelFormat
        let cutDistance = distance.copy() as! MTLRenderPipelineDescriptor
        cutDistance.fragmentFunction = library.makeFunction(name: "meshCutDistanceFragment")
        guard let estimate = library.makeFunction(name: "estimateOcclusion"),
              let blur = library.makeFunction(name: "blurOcclusion") else {
            throw RendererError.setupFailed("ambient occlusion functions")
        }
        distancePipeline = try device.makeRenderPipelineState(descriptor: distance)
        cutDistancePipeline = try device.makeRenderPipelineState(descriptor: cutDistance)
        estimatePipeline = try device.makeComputePipelineState(function: estimate)
        blurPipeline = try device.makeComputePipelineState(function: blur)
        self.device = device

        let openDescriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba16Float, width: 1, height: 1,
                                                                      mipmapped: false)
        openDescriptor.usage = .shaderRead
        openDescriptor.storageMode = .shared
        guard let open = device.makeTexture(descriptor: openDescriptor) else {
            throw RendererError.setupFailed("ambient occlusion texture")
        }
        let background: [Float16] = [1, 0, 1, 0]
        background.withUnsafeBytes { bytes in
            open.replace(region: MTLRegionMake2D(0, 0, 1, 1), mipmapLevel: 0, withBytes: bytes.baseAddress!, bytesPerRow: 8)
        }
        self.open = open
    }

    /// The half-size pass that draws the scene's distances, for a target of this size.
    func distancePass(width: Int, height: Int) throws -> MTLRenderPassDescriptor {
        let images = try self.images(width: width, height: height)
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = images.distance
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].storeAction = .store
        pass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        pass.depthAttachment.texture = images.depth
        pass.depthAttachment.loadAction = .clear
        pass.depthAttachment.storeAction = .dontCare
        pass.depthAttachment.clearDepth = 1
        return pass
    }

    /// Encodes the estimate and the blur from the distances drawn this frame for a target of this
    /// size; returns the occlusion for the studio-lit pass to read.
    func encode(camera: Camera, viewProjection: simd_float4x4, width: Int, height: Int,
                commandBuffer: MTLCommandBuffer) throws -> MTLTexture {
        guard let images = images[SIMD2(width, height)],
              let encoder = commandBuffer.makeComputeCommandEncoder() else {
            throw RendererError.setupFailed("ambient occlusion encoder")
        }
        let forward = simd_normalize(camera.target - camera.position)
        let right = simd_normalize(simd_cross(forward, camera.up))
        var uniforms = OcclusionUniforms(
            inverseViewProjection: viewProjection.inverse, cameraPosition: camera.position, forward: forward,
            right: right, up: simd_cross(right, forward), tanHalfFieldOfView: tan(camera.fieldOfView / 2),
            radius: Self.radius, largestPixelRadius: Self.largestPixelRadius)
        let size = MTLSize(width: images.distance.width, height: images.distance.height, depth: 1)
        func dispatch(_ pipeline: MTLComputePipelineState) {
            encoder.setComputePipelineState(pipeline)
            encoder.dispatchThreadgroups(MTLSize(width: (size.width + 7) / 8, height: (size.height + 7) / 8, depth: 1),
                                         threadsPerThreadgroup: MTLSize(width: 8, height: 8, depth: 1))
        }
        encoder.setTexture(images.distance, index: 0)
        encoder.setTexture(images.occlusion[0], index: 1)
        encoder.setBytes(&uniforms, length: MemoryLayout<OcclusionUniforms>.stride, index: 0)
        dispatch(estimatePipeline)
        for (from, to, step) in [(0, 1, SIMD2<Int32>(1, 0)), (1, 0, SIMD2<Int32>(0, 1))] {
            var step = step
            encoder.setTexture(images.occlusion[from], index: 0)
            encoder.setTexture(images.occlusion[to], index: 1)
            encoder.setBytes(&step, length: MemoryLayout<SIMD2<Int32>>.stride, index: 0)
            dispatch(blurPipeline)
        }
        encoder.endEncoding()
        return images.occlusion[0]
    }

    private func images(width: Int, height: Int) throws -> Images {
        let key = SIMD2(width, height)
        if let images = images[key] { return images }
        if images.count >= 4 { images.removeAll() }
        let halfWidth = max((width + 1) / 2, 1), halfHeight = max((height + 1) / 2, 1)
        func make(_ format: MTLPixelFormat, usage: MTLTextureUsage,
                  storage: MTLStorageMode = .private) throws -> MTLTexture {
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: format, width: halfWidth,
                                                                      height: halfHeight, mipmapped: false)
            descriptor.usage = usage
            descriptor.storageMode = storage
            guard let texture = device.makeTexture(descriptor: descriptor) else {
                throw RendererError.setupFailed("ambient occlusion texture")
            }
            return texture
        }
        let made = Images(
            distance: try make(.r32Float, usage: [.renderTarget, .shaderRead]),
            // Memoryless: used only within the pass; an ordinary texture would give the same picture.
            depth: try make(FrameRenderer.depthPixelFormat, usage: .renderTarget, storage: .memoryless),
            // Half floats: the blur and the upsampling only compare distances within 2%.
            occlusion: try (0..<2).map { _ in try make(.rgba16Float, usage: [.shaderRead, .shaderWrite]) })
        images[key] = made
        return made
    }
}

/// Twin of OcclusionUniforms in AmbientOcclusion.h; field order and types must match.
struct OcclusionUniforms {
    var inverseViewProjection: simd_float4x4
    var cameraPosition: SIMD3<Float>
    var forward: SIMD3<Float>
    var right: SIMD3<Float>
    var up: SIMD3<Float>
    var tanHalfFieldOfView: Float
    var radius: Float
    var largestPixelRadius: Float
}
