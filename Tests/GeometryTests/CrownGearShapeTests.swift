import Foundation
import simd
import Testing
@testable import Geometry
import Mechanism

/// The crown gears' teeth (q1 and a1, `CrownGearShape`).
@Suite struct CrownGearShapeTests {
    /// Every triangle lights as the way it faces: a tooth's flank is a four-sided facet that isn't
    /// flat, and one normal shared by its two triangles lit q1's flanks up to 14° off (Gemini
    /// review, 2026-12-13). Only flat-shaded triangles (one normal at all three corners): the
    /// disc's round rim is smooth-shaded on purpose, its normals bending across each step.
    /// 0.5°: float rounding only.
    @Test func everyFlatTriangleIsLitAsItFaces() {
        let gears = [("q1", CrownGearShape.mesh(for: FrontGearing.q1, faceWidth: FrontDialLayout.q1FaceWidth)),
                     ("a1", CrownGearShape.mesh(for: Crank.a1, faceWidth: Crank.faceWidth,
                                                bandHeight: Crank.bandHeight, socket: Crank.socket))]
        for (name, mesh) in gears {
            var worst: Float = 0
            for t in 0..<mesh.triangleCount where MeshChecks.triangleArea(mesh, t) > 1e-6 {
                let normals = (0..<3).map { mesh.normals[Int(mesh.indices[3 * t + $0])] }
                guard normals[1] == normals[0] && normals[2] == normals[0] else { continue }
                let (a, b, c) = MeshChecks.corners(mesh, t)
                let facing = simd_normalize(simd_cross(b - a, c - a))
                worst = max(worst, acos(min(1, simd_dot(facing, normals[0]))) * 180 / .pi)
            }
            #expect(worst < 0.5, "\(name): a vertex normal \(worst)° off its triangle's facing")
        }
    }
}
