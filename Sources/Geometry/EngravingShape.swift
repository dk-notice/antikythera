import Foundation
import Mechanism

/// Engraved lines on a plate, drawn as thin strips lying on its surface: each straight piece of a
/// line is a slab `width` wide and `depth` thick, centered on z = 0. The renderer has no textures,
/// so an engraving is a separate dark mesh laid just proud of the plate rather than a groove cut
/// into it (step 5b).
public enum EngravingShape {
    /// Lines given as runs of points; each run is drawn piece by piece, the pieces overlapping at
    /// the joints.
    public static func mesh(lines: [[PlanePoint]], width: Double, depth: Double) -> Mesh {
        var mesh = Mesh()
        for line in lines {
            for (a, b) in zip(line, line.dropFirst()) where a.distance(to: b) > 0 {
                mesh.append(strip(from: SIMD2(a.x, a.y), to: SIMD2(b.x, b.y), width: width, depth: depth))
            }
        }
        return mesh
    }

    /// A circle `radius` round `center`, as one closed run of points.
    public static func circle(center: PlanePoint, radius: Double) -> [PlanePoint] {
        let points = Outline.circle(radius: radius, maxStep: GearShape.maxArcStep)
            .map { PlanePoint(x: center.x + $0.x, y: center.y + $0.y) }
        return points + [points[0]]
    }

    static func strip(from a: SIMD2<Double>, to b: SIMD2<Double>, width: Double, depth: Double) -> Mesh {
        let along = (b - a) / ((b - a) * (b - a)).sum().squareRoot()
        let across = SIMD2(-along.y, along.x) * (width / 2)
        // Each end runs on half a width, so neighboring pieces of a line close their joint.
        let start = a - along * (width / 2), end = b + along * (width / 2)
        return Extrusion.mesh(of: Outline(outer: [start - across, end - across, end + across, start + across]),
                              thickness: depth)
    }
}
