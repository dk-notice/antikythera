import Foundation
import Mechanism
import simd

/// A crown (contrate) gear: a disc with its teeth standing up from one face along its edge, not
/// round its rim, so it meshes a spur gear whose axis is square to its own: q1, the Moon phase
/// device's 20-tooth gear [F2021-SI Table S8]. In its own frame: the disc's axis along z, centered
/// on z = 0, the teeth rising from the +z face; tooth 0's tip at +y, unturned.
///
/// Each tooth is an even triangle seen from the edge, as on the spur gears (`GearShape`), from the
/// face up one tooth depth (twice the module), across a band `faceWidth` wide inside the rim.
public enum CrownGearShape {
    public static func mesh(for gear: GearSpec, faceWidth: Double) -> Mesh {
        var mesh = Extrusion.mesh(of: Outline(outer: Outline.circle(radius: gear.tipRadius, maxStep: GearShape.maxArcStep)),
                                  thickness: gear.thickness)
        let outer = gear.tipRadius, inner = gear.tipRadius - faceWidth
        let face = gear.thickness / 2, depth = 2 * gear.module
        // Tip, root, tip, …: 2 × teeth points round the band, tips first.
        let count = 2 * gear.teeth
        func point(_ i: Int, _ r: Double) -> SIMD3<Float> {
            let angle = Double.pi / 2 + 2 * Double.pi * Double(i) / Double(count)
            let z = i.isMultiple(of: 2) ? face + depth : face
            return SIMD3(Float(r * cos(angle)), Float(r * sin(angle)), Float(z))
        }
        // The band is a closed solid of its own: its walls and floor reach down to the disc's
        // middle, inside the disc, so the cutaway (step 19b) finds no opening in it.
        let base: Float = 0
        func down(_ p: SIMD3<Float>) -> SIMD3<Float> { SIMD3(p.x, p.y, base) }
        for i in 0..<count {
            let j = (i + 1) % count
            // The sloping flank between this point and the next, the band's outer and inner
            // walls, and its floor.
            addQuad(point(i, inner), point(i, outer), point(j, outer), point(j, inner), outward: [0, 0, 1], to: &mesh)
            let a = down(point(i, outer)), b = down(point(j, outer))
            addQuad(a, b, point(j, outer), point(i, outer), outward: simd_normalize(SIMD3(a.x + b.x, a.y + b.y, 0)), to: &mesh)
            let c = down(point(i, inner)), d = down(point(j, inner))
            addQuad(c, d, point(j, inner), point(i, inner), outward: -simd_normalize(SIMD3(c.x + d.x, c.y + d.y, 0)), to: &mesh)
            addQuad(c, a, b, d, outward: [0, 0, -1], to: &mesh)
        }
        return mesh
    }

    /// A flat four-sided facet, wound counterclockwise seen from the `outward` side.
    static func addQuad(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ c: SIMD3<Float>, _ d: SIMD3<Float>,
                        outward: SIMD3<Float>, to mesh: inout Mesh) {
        var normal = simd_cross(b - a, c - a)
        let corners = simd_dot(normal, outward) >= 0 ? [a, b, c, d] : [a, d, c, b]
        if simd_dot(normal, outward) < 0 { normal = -normal }
        normal = simd_length(normal) > 0 ? simd_normalize(normal) : outward
        let v = corners.map { mesh.addVertex($0, normal: normal) }
        mesh.addTriangle(v[0], v[1], v[2])
        mesh.addTriangle(v[0], v[2], v[3])
    }
}
