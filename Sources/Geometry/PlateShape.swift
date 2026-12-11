import Foundation
import simd

/// A flat rectangular plate, optionally with a round hole at the origin, as a solid centered on
/// z = 0 in its own frame. The plates' sizes and places are Mechanism's (`BackLayout.plate`,
/// `FrontLayout.dialPlate`).
public enum PlateShape {
    public static func mesh(minX: Double, maxX: Double, minY: Double, maxY: Double, thickness: Double,
                            holeRadius: Double? = nil) -> Mesh {
        let holes = holeRadius.map { [Outline.hole(radius: $0, maxStep: GearShape.maxArcStep)] } ?? []
        return Extrusion.mesh(of: Outline(outer: Outline.rectangle(minX: minX, maxX: maxX, minY: minY, maxY: maxY), holes: holes),
                              thickness: thickness)
    }

    /// The same plate with round holes anywhere in it: the Strap's, for the tubes and for the end
    /// of r1's arbor, and the D-plate's bearing (step 36).
    public static func mesh(minX: Double, maxX: Double, minY: Double, maxY: Double, thickness: Double,
                            holes: [(center: SIMD2<Double>, radius: Double)]) -> Mesh {
        let loops = holes.map { hole in Outline.hole(radius: hole.radius, maxStep: GearShape.maxArcStep).map { hole.center + $0 } }
        return Extrusion.mesh(of: Outline(outer: Outline.rectangle(minX: minX, maxX: maxX, minY: minY, maxY: maxY), holes: loops),
                              thickness: thickness)
    }
}
