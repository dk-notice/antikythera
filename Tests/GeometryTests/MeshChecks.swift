import simd
@testable import Geometry

/// Checks any mesh test can make: closed, well formed, and how much it holds.
enum MeshChecks {
    /// Every edge not used exactly once each way (`Mesh.edgeProblems`).
    static func edgeProblems(_ mesh: Mesh) -> [String] { mesh.edgeProblems() }

    static func triangleArea(_ mesh: Mesh, _ t: Int) -> Float {
        let (a, b, c) = corners(mesh, t)
        return simd_length(simd_cross(b - a, c - a)) / 2
    }

    /// Volume enclosed, by the divergence theorem: positive when the triangles face outwards.
    static func volume(_ mesh: Mesh) -> Double {
        (0..<mesh.triangleCount).reduce(0.0) { sum, t in
            let (a, b, c) = corners(mesh, t)
            return sum + Double(simd_dot(a, simd_cross(b, c))) / 6
        }
    }

    static func corners(_ mesh: Mesh, _ t: Int) -> (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) {
        (mesh.positions[Int(mesh.indices[3 * t])], mesh.positions[Int(mesh.indices[3 * t + 1])],
         mesh.positions[Int(mesh.indices[3 * t + 2])])
    }
}
