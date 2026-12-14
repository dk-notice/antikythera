import simd

/// Where in the pixel each pass of a supersampled picture is drawn (step 59): the camera is
/// shifted by a fraction of a pixel per pass, and the passes averaged after tone mapping
/// (`supersampledFragment` in Shaders.metal). On top of the 4× multisampling every pass has, it
/// smooths what multisampling can't: highlights on thin edges and lettering finer than a pixel.
/// Not the ambient occlusion's pattern: every pass shares it (a pass's shift is under a pixel),
/// and the occlusion's own blur removes it before the passes are averaged. Adapted from Lepine's `Supersampling` (its step 7d-1): the
/// points are the Halton sequence in bases 2 and 3, which spreads any number of them evenly over
/// the pixel.
public enum Supersampling {
    /// Passes in a still (`--render`) and in each movie frame. The window draws one.
    /// Against 16 passes, a 1920 × 1080 still of the back differs
    /// by more than 3 levels a channel in 1.2% of its pixels, and takes 0.53 s against 0.70 s.
    public static let stillPasses = 8  // chosen (step 59)

    /// The shift of pass `index` of `count`, in pixels, each axis within ±0.5. A single pass is
    /// drawn at the pixel's center, as without supersampling.
    static func offset(_ index: Int, of count: Int) -> SIMD2<Float> {
        guard count > 1 else { return .zero }
        return SIMD2(halton(index + 1, base: 2), halton(index + 1, base: 3)) - 0.5
    }

    /// The `index`th number of the Halton sequence in `base`, in 0..<1.
    static func halton(_ index: Int, base: Int) -> Float {
        var result: Float = 0, fraction: Float = 1, i = index
        while i > 0 {
            fraction /= Float(base)
            result += fraction * Float(i % base)
            i /= base
        }
        return result
    }

    /// The view-projection shifted by `offset` pixels on a target of `width` × `height`: clip
    /// space spans 2 across the target, and image y runs down while clip y runs up.
    static func shifted(_ viewProjection: simd_float4x4, by offset: SIMD2<Float>, width: Int, height: Int) -> simd_float4x4 {
        guard offset != .zero else { return viewProjection }
        var shift = matrix_identity_float4x4
        shift.columns.3 = SIMD4(2 * offset.x / Float(width), -2 * offset.y / Float(height), 0, 1)
        return shift * viewProjection
    }
}
