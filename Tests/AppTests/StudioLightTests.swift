import CoreGraphics
import Foundation
import ImageIO
import Testing

/// The studio light is loaded as half floats, which every Apple GPU filters, so the app runs on
/// M1 and M2 as well as M3 and later (step 57; `StudioImage` in the Renderer). That loses nothing
/// only while the image's values fit half floats exactly: a brighter or finer studio (a lamp
/// above 65,504, a file with more precision than 8 bits per channel) would be rounded or clipped
/// without anything else failing. The file is read by path, as the Renderer bundles it.
@Suite struct StudioLightTests {
    static let studioFile = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("Sources/Renderer/Resources/studio_small_09_2k.hdr")

    /// The image decoded by Core Graphics at `bits` per channel (16 or 32), floats, RGBA, with
    /// `StudioImage.load`'s settings (internal to the Renderer, which has no test target): a change
    /// to those settings changes these too.
    static func decoded<Value: BinaryFloatingPoint>(as _: Value.Type, bits: Int) throws -> [Value] {
        let source = try #require(CGImageSourceCreateWithURL(studioFile as CFURL, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        let space = try #require(CGColorSpace(name: CGColorSpace.extendedLinearSRGB))
        var pixels = [Value](repeating: 0, count: image.width * image.height * 4)
        let order = bits == 16 ? CGBitmapInfo.byteOrder16Little : CGBitmapInfo.byteOrder32Little
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: bits,
                bytesPerRow: image.width * bits / 2, space: space,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.floatComponents.rawValue
                    | order.rawValue) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return true
        }
        try #require(drawn)
        return pixels
    }

    @Test func halfFloatsHoldTheStudioImageExactly() throws {
        let full = try Self.decoded(as: Float.self, bits: 32)
        let half = try Self.decoded(as: Float16.self, bits: 16)
        #expect(full.count == half.count)
        // The lamps are hundreds of times brighter than the walls: the image really is high range,
        // so the comparison below is not trivially true of an ordinary picture.
        #expect((full.max() ?? 0) > 100)
        let differing = zip(full, half).filter { $0.0 != Float($0.1) }.count
        #expect(differing == 0)
    }
}
