/// Whether two renders of the same frame agree up to the GPU's own rounding noise.
///
/// The same supersampled frame, drawn again with nothing changed, is not always the same to the
/// byte: about one render in 200 to 700 had 1 to 5 pixels one level out of 255 (2,000 renders a
/// variant, 2026-12-14, with shadows and occlusion on or off, the frames back to back or another
/// frame between; none seen in 2,000 single-pass renders). The eight passes are summed in 16-bit
/// floats, and a last-bit difference sometimes tips a pixel's rounding to 8 bits. So a test that
/// two renders show the same picture allows that much and no more: a wrong frame, camera or
/// setting changes thousands of pixels, by far more than a level.
enum GPUNoise {
    /// The most pixels allowed to differ: 5 seen, with room to spare.
    static let pixels = 16

    static func sameUpToNoise(_ a: [UInt8], _ b: [UInt8]) -> Bool {
        guard a.count == b.count else { return false }
        var differing = 0
        for pixel in stride(from: 0, to: a.count, by: 4) {
            var differs = false
            for channel in pixel..<pixel + 4 where a[channel] != b[channel] {
                if abs(Int(a[channel]) - Int(b[channel])) > 1 { return false }
                differs = true
            }
            if differs { differing += 1 }
        }
        return differing <= pixels
    }

    static func sameUpToNoise(_ a: [UInt8]?, _ b: [UInt8]) -> Bool {
        a.map { sameUpToNoise($0, b) } ?? false
    }
}
