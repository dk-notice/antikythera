#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// Pushes a flat outline out into a solid slab, from z = -thickness/2 to +thickness/2: a top
/// and bottom face, and a side wall along every loop. Copied from Lepine.
public enum Extrusion {
    /// Side-wall corners sharper than this get a crisp edge (each face keeps its own normal);
    /// gentler ones, like the many short segments of a circle or a tooth's rounded tip, are shaded
    /// smoothly.
    static let creaseAngle = 30.0 * Double.pi / 180

    public static func mesh(of outline: Outline, thickness: Double) -> Mesh {
        mesh(of: outline, thickness: thickness, pockets: [])
    }

    /// A pocket: a recess sunk `depth` into the top face, not through, its outline a clockwise
    /// loop (as a hole runs) inside the material. b1's depressed flat on Spoke A (step 16b).
    public struct Pocket: Sendable {
        public let loop: [SIMD2<Double>]
        public let depth: Double

        public init(loop: [SIMD2<Double>], depth: Double) {
            self.loop = loop
            self.depth = depth
        }
    }

    /// As above, with pockets cut into the top face: the top face has each pocket as a hole, a wall
    /// runs down round it to its floor, and the floor faces forwards. The bottom face is whole. So
    /// the solid stays closed.
    public static func mesh(of outline: Outline, thickness: Double, pockets: [Pocket]) -> Mesh {
        var mesh = Mesh()
        let halfThickness = Float(thickness / 2)
        func face(_ outline: Outline, z: Float, up: Bool) {
            let (points, triangles) = Triangulation.triangulate(outline)
            let v = points.map { mesh.addVertex(SIMD3(Float($0.x), Float($0.y), z), normal: [0, 0, up ? 1 : -1]) }
            for t in triangles {
                if up { mesh.addTriangle(v[t.x], v[t.y], v[t.z]) } else { mesh.addTriangle(v[t.x], v[t.z], v[t.y]) }
            }
        }
        // Top and bottom: one vertex per outline point on each face, flat normals.
        face(Outline(outer: outline.outer, holes: outline.holes + pockets.map(\.loop)), z: halfThickness, up: true)
        face(outline, z: -halfThickness, up: false)

        for loop in [outline.outer] + outline.holes {
            addSideWall(of: loop, from: -halfThickness, to: halfThickness, to: &mesh)
        }
        for pocket in pockets {
            let floor = halfThickness - Float(pocket.depth)
            addSideWall(of: pocket.loop, from: floor, to: halfThickness, to: &mesh)
            face(Outline(outer: pocket.loop.reversed()), z: floor, up: true)
        }
        return mesh
    }

    /// Material is on the left of every loop (`Outline`), so each edge's outward normal points to
    /// its right.
    private static func addSideWall(of loop: [SIMD2<Double>], from zBottom: Float, to zTop: Float, to mesh: inout Mesh) {
        let n = loop.count
        let edgeNormals = (0..<n).map { i -> SIMD2<Double> in
            let d = normalize(loop[(i + 1) % n] - loop[i])
            return SIMD2(d.y, -d.x)
        }
        // The normal each edge uses at its start and its end: shared with the neighboring edge
        // where the corner is gentle, the edge's own where it is sharp.
        func cornerNormal(at i: Int, for edge: Int) -> SIMD2<Double> {
            let before = edgeNormals[(i + n - 1) % n], after = edgeNormals[i]
            let turn = acos(max(-1, min(1, dot(before, after))))
            return turn < creaseAngle ? normalize(before + after) : edgeNormals[edge]
        }
        for i in 0..<n {
            let j = (i + 1) % n
            let (a, b) = (loop[i], loop[j])
            let (na, nb) = (cornerNormal(at: i, for: i), cornerNormal(at: j, for: i))
            let normalA = SIMD3(Float(na.x), Float(na.y), 0), normalB = SIMD3(Float(nb.x), Float(nb.y), 0)
            let aBottom = mesh.addVertex(SIMD3(Float(a.x), Float(a.y), zBottom), normal: normalA)
            let bBottom = mesh.addVertex(SIMD3(Float(b.x), Float(b.y), zBottom), normal: normalB)
            let bTop = mesh.addVertex(SIMD3(Float(b.x), Float(b.y), zTop), normal: normalB)
            let aTop = mesh.addVertex(SIMD3(Float(a.x), Float(a.y), zTop), normal: normalA)
            mesh.addTriangle(aBottom, bBottom, bTop)
            mesh.addTriangle(aBottom, bTop, aTop)
        }
    }
}
