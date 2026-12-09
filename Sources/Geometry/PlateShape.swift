import Foundation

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
}
