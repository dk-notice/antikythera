/// Where a part's own frame sits in the world: a 4×4 matrix of Floats, by columns, as Apple's
/// `simd_float4x4` holds it, so the Renderer hands it to Metal as it is (`Transform+simd.swift`
/// there). Scene keeps its own type because Apple's `simd` exists only on Apple's systems, and
/// Scene builds for Linux and WebAssembly too, as Geometry does (`VectorMath`, step 70).
///
/// Step 71 only stores and passes transforms: every one is still built with Apple's `simd` in
/// the App and copied in unchanged, so nothing drawn moves by a bit. Building them here (turns,
/// products) comes with the placement code at step 72.
public struct Transform: Sendable {
    public var columns: (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>)

    public init(columns: (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>)) {
        self.columns = columns
    }

    public static let identity = Transform(columns: (SIMD4(1, 0, 0, 0), SIMD4(0, 1, 0, 0),
                                                     SIMD4(0, 0, 1, 0), SIMD4(0, 0, 0, 1)))
}

extension Transform: Equatable {
    public static func == (a: Transform, b: Transform) -> Bool {
        a.columns.0 == b.columns.0 && a.columns.1 == b.columns.1
            && a.columns.2 == b.columns.2 && a.columns.3 == b.columns.3
    }
}
