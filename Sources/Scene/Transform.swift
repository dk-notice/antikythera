import Geometry
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// Where a part's own frame sits in the world: a 4×4 matrix of Floats, by columns, as Apple's
/// `simd_float4x4` holds it, so the Renderer hands it to Metal as it is (`Transform+simd.swift`
/// there). Scene keeps its own type because Apple's `simd` exists only on Apple's systems, and
/// Scene builds for Linux and WebAssembly too, as Geometry does (`VectorMath`, step 70).
///
/// Its turns and products (step 72) are Apple's own formulas, copied from the SDK's
/// `simd/quaternion.h` and `simd/matrix.h`, fused multiply-adds where Apple fuses, so every part
/// stands where it stood when the App placed it with `simd`, to the last bit
/// (`TransformTests`, which compares the two on the Mac).
public struct Transform: Sendable {
    public var columns: (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>)

    public init(columns: (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>)) {
        self.columns = columns
    }

    public static let identity = Transform(columns: (SIMD4(1, 0, 0, 0), SIMD4(0, 1, 0, 0),
                                                     SIMD4(0, 0, 1, 0), SIMD4(0, 0, 0, 1)))

    /// A turn of `angle` radians about `axis` (a unit vector), right-handed, as
    /// `simd_float4x4(simd_quatf(angle:axis:))`: the turn's quaternion
    /// (`simd_quaternion(float, simd_float3)`), then its matrix (`simd_matrix4x4(simd_quatf)`).
    public init(turn angle: Float, about axis: SIMD3<Float>) {
        let s = sin(angle / 2), w = cos(angle / 2)
        let x = s * axis.x, y = s * axis.y, z = s * axis.z
        // Apple's header writes `x*y + z*w` and `x*x - y*y - z*z + w*w`; its compiler fuses each
        // into multiply-adds: the first product into the second's rounded result, then each
        // later product into the sum. Written out here, as Swift never fuses on its own (found
        // by comparing 20,000 random quaternions entry by entry, step 72).
        func pair(_ a: Float, _ b: Float, _ rest: Float) -> Float { 2 * rest.addingProduct(a, b) }
        func diagonal(_ a: Float, _ b: Float, _ c: Float, _ d: Float, signs: (Float, Float, Float)) -> Float {
            let first = (signs.0 * b * b).addingProduct(a, a)
            return first.addingProduct(signs.1 * c, c).addingProduct(signs.2 * d, d)
        }
        self.init(columns: (
            SIMD4(diagonal(x, y, z, w, signs: (-1, -1, 1)), pair(x, y, z * w), pair(x, z, -(y * w)), 0),
            SIMD4(pair(x, y, -(z * w)), diagonal(y, z, w, x, signs: (-1, 1, -1)), pair(y, z, x * w), 0),
            SIMD4(pair(z, x, y * w), pair(y, z, -(x * w)), diagonal(z, w, x, y, signs: (1, -1, -1)), 0),
            SIMD4(0, 0, 0, 1)))
    }

    /// A shift by `offset`, turning nothing.
    public init(shift offset: SIMD3<Float>) {
        self = .identity
        columns.3 = SIMD4(offset, 1)
    }

    /// Where the shift puts the part's origin: the fourth column, as a point.
    public var translation: SIMD3<Float> {
        get { SIMD3(columns.3.x, columns.3.y, columns.3.z) }
        set { columns.3 = SIMD4(newValue, 1) }
    }

    /// A point or direction carried into the world, as `simd_mul(simd_float4x4, simd_float4)`:
    /// the first column scaled, then each later one added with a fused multiply-add.
    public static func * (t: Transform, v: SIMD4<Float>) -> SIMD4<Float> {
        var r = t.columns.0 * v.x
        r.addProduct(t.columns.1, SIMD4(repeating: v.y))
        r.addProduct(t.columns.2, SIMD4(repeating: v.z))
        r.addProduct(t.columns.3, SIMD4(repeating: v.w))
        return r
    }

    /// `b` first, then `a`, as `simd_mul(simd_float4x4, simd_float4x4)`: each of `b`'s columns
    /// carried by `a`.
    public static func * (a: Transform, b: Transform) -> Transform {
        Transform(columns: (a * b.columns.0, a * b.columns.1, a * b.columns.2, a * b.columns.3))
    }

    public static func *= (a: inout Transform, b: Transform) {
        a = a * b
    }

    /// The transform that undoes this one: its turn and stretch (the upper 3×3) inverted by the
    /// adjugate, then the shift undone. Every part's place is such an affine map, its last row
    /// (0, 0, 0, 1). Not Apple's own (`simd_inverse` is compiled, not in a header), so it may
    /// differ from it in the last bit: used only to compare parts' places (`PartLabels`), never
    /// to place one.
    public var inverse: Transform {
        let a = SIMD3(columns.0.x, columns.0.y, columns.0.z)
        let b = SIMD3(columns.1.x, columns.1.y, columns.1.z)
        let c = SIMD3(columns.2.x, columns.2.y, columns.2.z)
        // The inverse's rows are the cross products of the columns, over the determinant.
        let bc = cross(b, c), ca = cross(c, a), ab = cross(a, b)
        let inv = 1 / dot(a, bc)
        let r0 = bc * inv, r1 = ca * inv, r2 = ab * inv
        let t = translation
        let shift = -SIMD3(dot(r0, t), dot(r1, t), dot(r2, t))
        return Transform(columns: (SIMD4(r0.x, r1.x, r2.x, 0), SIMD4(r0.y, r1.y, r2.y, 0),
                                   SIMD4(r0.z, r1.z, r2.z, 0), SIMD4(shift, 1)))
    }
}

extension Transform: Equatable {
    public static func == (a: Transform, b: Transform) -> Bool {
        a.columns.0 == b.columns.0 && a.columns.1 == b.columns.1
            && a.columns.2 == b.columns.2 && a.columns.3 == b.columns.3
    }
}
