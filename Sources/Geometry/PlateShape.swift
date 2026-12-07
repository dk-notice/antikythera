import Foundation

/// A flat rectangular plate, optionally with a round hole at the origin, as a solid centered on
/// z = 0 in its own frame. The plates' sizes and places are Mechanism's (`BackLayout.plate`,
/// `FrontLayout.dialPlate`).
public enum PlateShape {
    public static func mesh(minX: Double, maxX: Double, minY: Double, maxY: Double, thickness: Double,
                            holeRadius: Double? = nil) -> Mesh {
        let outer: [SIMD2<Double>] = [[minX, minY], [maxX, minY], [maxX, maxY], [minX, maxY]]
        let holes = holeRadius.map { [Array(Outline.circle(radius: $0, maxStep: GearShape.maxArcStep).reversed())] } ?? []
        return Extrusion.mesh(of: Outline(outer: outer, holes: holes), thickness: thickness)
    }
}
