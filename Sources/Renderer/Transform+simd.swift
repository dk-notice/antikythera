import Scene
import simd

/// Scene's `Transform` and Apple's `simd_float4x4` hold the same sixteen Floats by columns, so
/// each turns into the other exactly, with no arithmetic. The Renderer draws with Apple's type;
/// Scene places every part with its own (step 72), and the App's camera and tests still use
/// Apple's.
extension Transform {
    public init(_ matrix: simd_float4x4) {
        self.init(columns: matrix.columns)
    }

    public var matrix: simd_float4x4 { simd_float4x4(columns: columns) }
}

extension DrawItem {
    public init(mesh: MeshHandle, transform: simd_float4x4, material: Material, finish: Finish = .plain) {
        self.init(mesh: mesh, transform: Transform(transform), material: material, finish: finish)
    }

    /// The transform as Apple's type, for the arithmetic the App and the shaders do with it.
    public var matrix: simd_float4x4 {
        get { transform.matrix }
        set { transform = Transform(newValue) }
    }
}
