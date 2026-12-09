import Foundation
import Mechanism

/// The back plate with the two spiral slots cut through it, and a hole for each arbor that carries
/// a dial's pointer out through it (`Frame.backPlateHoles`, step 22), as a solid centered on
/// z = 0, in plate millimeters seen from the front (`BackLayout.plate`, `BackDialLayout`).
///
/// The Metonic and Saros slots end at one point (`BackDialLayout`, step 3a), arriving there head
/// on, so they are cut as one continuous slot: in at the Metonic slot's inner end, out to the
/// meeting point, and back in along the Saros slot to its inner end [IAM2016 p.140: "a single
/// continuous slot for both spirals"]. Each inner end is rounded.
public enum BackPlateShape {
    /// The step along the slot's half circles: 3° keeps the edge within 0.03 mm of a true circle
    /// on the outermost turn, and the plate's triangulation fast.
    static let slotArcStep = 3.0

    public static func outline() -> Outline {
        let plate = BackLayout.plate
        let outer: [SIMD2<Double>] = [[plate.minX, plate.minY], [plate.maxX, plate.minY],
                                      [plate.maxX, plate.maxY], [plate.minX, plate.maxY]]
        return Outline(outer: outer, holes: [slotLoop()] + FrameShape.holes(at: Frame.backPlateHoles))
    }

    public static func mesh() -> Mesh {
        Extrusion.mesh(of: outline(), thickness: BackLayout.plateThickness)
    }

    /// The slot's edge as one closed loop, clockwise seen from the front (a hole): the Metonic
    /// slot's outer edge from its start to the meeting point, which there is the Saros slot's inner
    /// edge, back to the Saros start; round the Saros start; out along the Saros outer edge, which
    /// becomes the Metonic inner edge, back to the Metonic start; round it.
    static func slotLoop() -> [SIMD2<Double>] {
        let metonic = BackDialLayout.metonic, saros = BackDialLayout.saros
        let half = BackDialLayout.slotWidth / 2
        var loop = edge(of: metonic, offset: half)
        loop += edge(of: saros, offset: -half).reversed().dropFirst()
        loop += startCap(of: saros)
        loop += edge(of: saros, offset: half)
        loop += edge(of: metonic, offset: -half).reversed().dropFirst()
        loop += startCap(of: metonic)
        if Outline.signedArea(loop) > 0 { loop.reverse() }
        return loop
    }

    /// One edge of a spiral's slot, from its inner end to its outer end: the center line's half
    /// circles moved `offset` outwards (negative: inwards). Each half circle's offset meets the
    /// next one's, since their centers lie on the line where they meet.
    static func edge(of spiral: BackDialLayout.Spiral, offset: Double) -> [SIMD2<Double>] {
        var points: [SIMD2<Double>] = []
        let steps = Int((180 / slotArcStep).rounded(.up))
        for (k, half) in spiral.halfCircles.enumerated() {
            for i in (k == 0 ? 0 : 1)...steps {
                let p = half.center.movedSeenFromBack(half.radius + offset,
                                                      clockwiseFromTwelve: half.from + 180 * Double(i) / Double(steps))
                points.append(SIMD2(p.x, p.y))
            }
        }
        return points
    }

    /// The rounded inner end of a spiral's slot, from its inner edge round to its outer edge,
    /// leaving out both ends (they are the edges' first points).
    static func startCap(of spiral: BackDialLayout.Spiral) -> [SIMD2<Double>] {
        let end = spiral.slotPoint(degreesPastStart: 0)
        let half = BackDialLayout.slotWidth / 2
        // Outwards from the axis is `start`; the slot runs on clockwise seen from the back, so the
        // cap bulges the other way, through `start - 90`.
        let steps = 12
        return (1..<steps).map { i in
            let p = end.movedSeenFromBack(half, clockwiseFromTwelve: spiral.start + 180 + 180 * Double(i) / Double(steps))
            return SIMD2(p.x, p.y)
        }
    }
}
