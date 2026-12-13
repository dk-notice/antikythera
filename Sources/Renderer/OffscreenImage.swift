import CoreGraphics
import Foundation
import ImageIO
import Metal
import UniformTypeIdentifiers

/// One frame rendered without a window: the pixels, readable for tests and writable as a PNG
/// (`--render`, and the control channel's `capture`). Copied from Lepine.
public struct OffscreenImage: Sendable {
    public let width: Int
    public let height: Int
    /// BGRA, 8 bits per channel, sRGB-encoded, rows top to bottom with no padding.
    public let bgraBytes: [UInt8]

    /// Also for images made from pixels directly, such as a test's difference image.
    public init(width: Int, height: Int, bgraBytes: [UInt8]) {
        precondition(bgraBytes.count == width * height * 4, "image: wrong number of bytes")
        self.width = width
        self.height = height
        self.bgraBytes = bgraBytes
    }

    /// The sRGB color of one pixel, (0, 0) at the top left.
    public func pixel(x: Int, y: Int) -> (red: UInt8, green: UInt8, blue: UInt8, alpha: UInt8) {
        let i = (y * width + x) * 4
        return (bgraBytes[i + 2], bgraBytes[i + 1], bgraBytes[i], bgraBytes[i + 3])
    }

    /// Writes the image as a PNG, with `text` as its text chunks, keyed by ImageIO's PNG keys
    /// (`kCGImagePropertyPNGDescription`…): an export's record (step 56).
    public func writePNG(to url: URL, text: [String: String] = [:]) throws {
        guard let provider = CGDataProvider(data: Data(bgraBytes) as CFData),
              let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let image = CGImage(
                  width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                  bytesPerRow: width * 4, space: colorSpace,
                  bitmapInfo: CGBitmapInfo(rawValue: CGBitmapInfo.byteOrder32Little.rawValue
                      | CGImageAlphaInfo.premultipliedFirst.rawValue),
                  provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent),
              let destination = CGImageDestinationCreateWithURL(
                  url as CFURL, UTType.png.identifier as CFString, 1, nil)
        else { throw RendererError.imageWriteFailed(url.path) }
        let properties = text.isEmpty ? nil : [kCGImagePropertyPNGDictionary: text] as CFDictionary
        CGImageDestinationAddImage(destination, image, properties)
        guard CGImageDestinationFinalize(destination) else {
            throw RendererError.imageWriteFailed(url.path)
        }
    }
}

extension FrameRenderer {
    /// Renders `scene` into a texture of the given size and reads it back: with one pass, drawn
    /// exactly as a window draws it; a still or a movie frame averages `Supersampling.stillPasses`.
    public func renderOffscreen(_ scene: RenderScene, width: Int, height: Int, passes: Int = 1) throws -> OffscreenImage {
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: Self.colorPixelFormat, width: width, height: height, mipmapped: false)
        descriptor.usage = .renderTarget
        descriptor.storageMode = .shared  // Apple silicon: the CPU reads it directly
        guard let texture = device.makeTexture(descriptor: descriptor) else {
            throw RendererError.setupFailed("offscreen texture")
        }
        let commandBuffer = try renderFrame(scene, into: texture, passes: passes)
        commandBuffer.waitUntilCompleted()
        if let error = commandBuffer.error {
            throw RendererError.gpuFailed(error.localizedDescription)
        }
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            texture.getBytes(buffer.baseAddress!, bytesPerRow: width * 4,
                             from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0)
        }
        return OffscreenImage(width: width, height: height, bgraBytes: bytes)
    }
}
