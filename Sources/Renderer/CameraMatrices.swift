import Foundation
import Scene
import simd

/// The camera's matrices as Metal takes them. Kept here, not with `Camera` in Scene: they use
/// Apple's `simd`, and the projection's depth range (0 to 1) is Metal's own; the web version
/// writes its own for WebGPU, whose range is the same.
extension Camera {
    /// World to view space: right-handed, the camera looking down its own -Z.
    var viewMatrix: simd_float4x4 {
        let f = simd_normalize(target - position)
        let s = simd_normalize(simd_cross(f, up))
        let u = simd_cross(s, f)
        return simd_float4x4(columns: (
            SIMD4(s.x, u.x, -f.x, 0),
            SIMD4(s.y, u.y, -f.y, 0),
            SIMD4(s.z, u.z, -f.z, 0),
            SIMD4(-simd_dot(s, position), -simd_dot(u, position), simd_dot(f, position), 1)))
    }

    /// View to clip space, with Metal's depth range of 0 (near) to 1 (far).
    func projectionMatrix(aspectRatio: Float) -> simd_float4x4 {
        let ys = 1 / tan(fieldOfView / 2)
        let xs = ys / aspectRatio
        let zs = far / (near - far)
        return simd_float4x4(columns: (
            SIMD4(xs, 0, 0, 0),
            SIMD4(0, ys, 0, 0),
            SIMD4(0, 0, zs, -1),
            SIMD4(0, 0, zs * near, 0)))
    }
}
