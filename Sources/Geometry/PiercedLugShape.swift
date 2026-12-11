import Foundation
import simd

/// A lug standing on a flat surface with a round hole through it from side to side, for a pin:
/// Spoke D's block on b1, tapered [F2021-SI Fig. S12d], and the pierced end of each pillar
/// [F2021-SI §5.2] (step 36). In its own frame the lug is centered on the origin: its height
/// along z, its length along y (the base's and the top's may differ, for a taper), and its depth
/// along x, which is the way the hole runs.
public enum PiercedLugShape {
    /// `holeHeight` is the hole's center above the lug's bottom.
    public static func mesh(baseLength: Double, topLength: Double, depth: Double, height: Double,
                            holeDiameter: Double, holeHeight: Double) -> Mesh {
        // The side seen along the hole: a trapezoid, u along the length and v up from the bottom.
        let hole = Outline.hole(radius: holeDiameter / 2, maxStep: 2 * Double.pi / 24).map { $0 + SIMD2(0, holeHeight) }
        let side = Outline(outer: [SIMD2(-baseLength / 2, 0), SIMD2(baseLength / 2, 0), SIMD2(topLength / 2, height), SIMD2(-topLength / 2, height)],
                           holes: [hole])
        // Pushed out along the hole, then stood up: (u, v, along the hole) becomes (y, z, x).
        let slab = Extrusion.mesh(of: side, thickness: depth)
        return Mesh(positions: slab.positions.map { SIMD3($0.z, $0.x, $0.y - Float(height / 2)) },
                    normals: slab.normals.map { SIMD3($0.z, $0.x, $0.y) }, indices: slab.indices)
    }
}
