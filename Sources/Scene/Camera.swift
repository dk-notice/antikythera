/// Where the scene is seen from: a perspective camera looking at a target. Millimeters and
/// radians, in the mechanism's frame (CLAUDE.md, "Units"). Copied from Lepine, without depth of
/// field. Its matrices are the Renderer's (`CameraMatrices.swift`), since their depth range is Metal's.
public struct Camera: Sendable, Equatable {
    public var position: SIMD3<Float>
    public var target: SIMD3<Float>
    public var up: SIMD3<Float>
    /// Vertical field of view.
    public var fieldOfView: Float
    public var near: Float
    public var far: Float

    public init(position: SIMD3<Float>, target: SIMD3<Float>, up: SIMD3<Float> = [0, 1, 0],
                fieldOfView: Float, near: Float, far: Float) {
        self.position = position
        self.target = target
        self.up = up
        self.fieldOfView = fieldOfView
        self.near = near
        self.far = far
    }
}
