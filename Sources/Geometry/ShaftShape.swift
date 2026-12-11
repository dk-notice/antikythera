import Foundation
import simd

/// A round shaft along z, centered on z = 0 in its own frame: an arbor's axle, or tubes nested on
/// one axis drawn as one.
public enum ShaftShape {
    public static func mesh(radius: Double, length: Double) -> Mesh {
        Extrusion.mesh(of: Outline(outer: Outline.circle(radius: radius, maxStep: 2 * Double.pi / 24)),
                       thickness: length)
    }

    /// The same shaft lying along x: a pin through a hole from side to side (step 36).
    public static func crosswise(radius: Double, length: Double) -> Mesh {
        let shaft = mesh(radius: radius, length: length)
        // (x, y, z) becomes (z, x, y): a turn, so the faces keep facing outwards.
        return Mesh(positions: shaft.positions.map { SIMD3($0.z, $0.x, $0.y) }, normals: shaft.normals.map { SIMD3($0.z, $0.x, $0.y) },
                    indices: shaft.indices)
    }
}
