import Foundation
import Mechanism

/// The frame's parts as solids (`Frame`, step 22): the Main Plate with a hole for each arbor, b1's
/// brackets, and the curved strips of the spacers.
public enum FrameShape {
    /// The Main Plate, centered on z = 0, with a round hole as wide as a shaft at each back axis.
    public static func mainPlate() -> Mesh {
        let plate = Frame.mainPlate
        let outer: [SIMD2<Double>] = [[plate.minX, plate.minY], [plate.maxX, plate.minY],
                                      [plate.maxX, plate.maxY], [plate.minX, plate.maxY]]
        return Extrusion.mesh(of: Outline(outer: outer, holes: holes(at: Frame.mainPlateHoles)),
                              thickness: BackLayout.mainPlateThickness)
    }

    /// Round holes, each clockwise (a hole), as wide as a back shaft.
    static func holes(at centers: [PlanePoint]) -> [[SIMD2<Double>]] {
        centers.map { c in
            Outline.circle(radius: BackLayout.shaftRadius, maxStep: 2 * Double.pi / 24).reversed().map { SIMD2(c.x, c.y) + $0 }
        }
    }

    /// A bracket standing at 12 o'clock (+y), to be turned to its direction: its foot from the
    /// Main Plate's front face up past b1, and the lip on top reaching in over b1's teeth. In the
    /// frame's own depths (z as in the scene), so it is placed with no offset front to back.
    /// Two touching solids.
    public static func bracket() -> Mesh {
        let w = Frame.bracketWidth / 2
        var mesh = slab(minX: -w, maxX: w, minY: Frame.bracketFoot.lowerBound, maxY: Frame.bracketFoot.upperBound,
                        span: Frame.footSpan)
        mesh.append(slab(minX: -w, maxX: w, minY: Frame.lipInner, maxY: Frame.bracketFoot.lowerBound, span: Frame.lipSpan))
        return mesh
    }

    /// A spacer's strip: an arc round the origin between two radii, from `from` to `to` degrees
    /// clockwise from 12 seen from the front, centered on z = 0.
    public static func strip(from: Double, to: Double, radii: ClosedRange<Double>, thickness: Double) -> Mesh {
        let steps = max(2, Int(((to - from) / 2).rounded(.up)))  // 2° steps
        func point(_ r: Double, _ degrees: Double) -> SIMD2<Double> {
            let a = degrees * .pi / 180
            return SIMD2(r * sin(a), r * cos(a))
        }
        // Clockwise in degrees runs clockwise in the outline's frame: walk the outer arc from the
        // far end back, then the inner arc forward, for a counterclockwise loop.
        let outer = (0...steps).map { point(radii.upperBound, to - (to - from) * Double($0) / Double(steps)) }
        let inner = (0...steps).map { point(radii.lowerBound, from + (to - from) * Double($0) / Double(steps)) }
        return Extrusion.mesh(of: Outline(outer: outer + inner), thickness: thickness)
    }

    /// A box between two depths.
    static func slab(minX: Double, maxX: Double, minY: Double, maxY: Double, span: ClosedRange<Double>) -> Mesh {
        var mesh = PlateShape.mesh(minX: minX, maxX: maxX, minY: minY, maxY: maxY, thickness: span.upperBound - span.lowerBound)
        let middle = Float((span.lowerBound + span.upperBound) / 2)
        mesh.positions = mesh.positions.map { $0 + SIMD3(0, 0, middle) }
        return mesh
    }
}
