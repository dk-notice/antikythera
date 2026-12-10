import Foundation
import Mechanism

/// Flat rings about the origin, centered on z = 0: the front dial's turning rings and its calendar
/// ring, the zodiac's band of the Dial Plate, and the sink's floor drilled with its holes.
public enum RingShape {
    public static func mesh(inner: Double, outer: Double, thickness: Double) -> Mesh {
        let holes = inner > 0 ? [Outline.hole(radius: inner, maxStep: GearShape.maxArcStep)] : []
        return Extrusion.mesh(of: Outline(outer: Outline.circle(radius: outer, maxStep: GearShape.maxArcStep), holes: holes),
                              thickness: thickness)
    }

    /// A ring drilled with round holes all on one circle, evenly spaced (`centers`, degrees
    /// clockwise from 12 seen from the front). Built as one sector per hole, each from halfway to
    /// the hole before to halfway to the next, since one outline with hundreds of holes would be
    /// slow to fill with triangles.
    /// `only`, if given, keeps just the pieces round those holes (indices into `holeDegrees`), so
    /// the floor can be drawn in two parts (step 27f).
    public static func drilled(inner: Double, outer: Double, thickness: Double, holeCircle: Double,
                               holeDegrees: [Double], holeDiameter: Double, only: Set<Int>? = nil) -> Mesh {
        var mesh = Mesh()
        let half = 180.0 / Double(holeDegrees.count)
        let arcSteps = 3
        func point(_ r: Double, _ degrees: Double) -> SIMD2<Double> {
            let a = degrees * .pi / 180
            return SIMD2(r * sin(a), r * cos(a))
        }
        for (k, center) in holeDegrees.enumerated() where only?.contains(k) ?? true {
            // Clockwise in degrees is counterclockwise in the outline's frame reversed: walk the
            // outer arc from the clockwise end back, then the inner arc forward, for a
            // counterclockwise loop.
            let outerArc = (0...arcSteps).map { point(outer, center + half - 2 * half * Double($0) / Double(arcSteps)) }
            let innerArc = (0...arcSteps).map { point(inner, center - half + 2 * half * Double($0) / Double(arcSteps)) }
            let c = point(holeCircle, center)
            let hole = Outline.hole(radius: holeDiameter / 2, maxStep: 2 * .pi / 12).map { c + $0 }
            mesh.append(Extrusion.mesh(of: Outline(outer: outerArc + innerArc, holes: [hole]), thickness: thickness))
        }
        return mesh
    }
}
