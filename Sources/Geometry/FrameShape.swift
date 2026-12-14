#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif
import Mechanism

/// The frame's parts as solids (`Frame`, step 22): the Main Plate with a hole for each arbor, b1's
/// brackets, and the curved strips of the spacers.
public enum FrameShape {
    /// The Main Plate, centered on z = 0, with a round hole as wide as its shaft at each axis
    /// that passes through it (`Frame.mainPlateHoles`).
    public static func mainPlate() -> Mesh {
        let plate = Frame.mainPlate
        let outer = Outline.rectangle(minX: plate.minX, maxX: plate.maxX, minY: plate.minY, maxY: plate.maxY)
        return Extrusion.mesh(of: Outline(outer: outer, holes: holes(at: Frame.mainPlateHoles)),
                              thickness: BackLayout.mainPlateThickness)
    }

    /// Round holes, each clockwise (a hole), as wide as its axis's shaft.
    static func holes(at axes: [BackLayout.Axis]) -> [[SIMD2<Double>]] {
        axes.map { axis in
            Outline.hole(radius: BackLayout.shaftRadius(of: axis.name), maxStep: 2 * Double.pi / 24)
                .map { SIMD2(axis.position.x, axis.position.y) + $0 }
        }
    }

    /// A bracket standing at 12 o'clock (+y), to be turned to its direction: its foot on the Main
    /// Plate's front face, the upright at the foot's inner end up past b1, the lip on top
    /// reaching in over b1's teeth, and the rivets through the foot. In the frame's own depths
    /// (z as in the scene), so it is placed with no offset front to back. Touching and
    /// overlapping closed solids.
    public static func bracket(_ bracket: Frame.Bracket) -> Mesh {
        let w = Frame.bracketWidth / 2, upright = Frame.upright
        var mesh = slab(minX: -w, maxX: w, minY: upright.lowerBound, maxY: bracket.footOuter, span: Frame.footSpan)
        mesh.append(slab(minX: -w, maxX: w, minY: upright.lowerBound, maxY: upright.upperBound, span: Frame.uprightSpan))
        mesh.append(slab(minX: -w, maxX: w, minY: Frame.lipInner, maxY: upright.upperBound, span: Frame.lipSpan))
        let span = Frame.rivetSpan
        for r in bracket.rivets {
            mesh.append(Extrusion.mesh(of: Outline(outer: Outline.circle(radius: Frame.rivetDiameter / 2, maxStep: 2 * Double.pi / 16)),
                                       thickness: span.upperBound - span.lowerBound)
                .moved(by: SIMD3(0, Float(r), Float((span.lowerBound + span.upperBound) / 2))))
        }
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
        let middle = Float((span.lowerBound + span.upperBound) / 2)
        return PlateShape.mesh(minX: minX, maxX: maxX, minY: minY, maxY: maxY, thickness: span.upperBound - span.lowerBound)
            .moved(byZ: middle)
    }
}
