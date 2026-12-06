import Foundation
import simd
import Testing
@testable import Geometry
import Mechanism

/// b1's shape: a closed solid with its published teeth, and spokes under every feature measured
/// on them.
@Suite struct GearShapeTests {
    let outline = GearShape.outline(for: .b1, spokes: .b1)

    /// Closed and facing outwards, as back-face culling in the renderer needs; its volume is the
    /// outline's area times the thickness, so no face is missing or doubled.
    @Test func b1IsAClosedSolid() {
        let mesh = GearShape.mesh(for: .b1, spokes: .b1)
        #expect(MeshChecks.edgeProblems(mesh).isEmpty)
        let expected = outline.area * GearSpec.b1.thickness
        #expect(abs(MeshChecks.volume(mesh) - expected) < 1e-3 * expected)
        #expect((0..<mesh.triangleCount).allSatisfy { MeshChecks.triangleArea(mesh, $0) > 1e-6 })
    }

    /// 223 tips on the tip circle, 223 roots on the root circle [F2021-SI Table S8].
    @Test func b1HasItsPublishedTeeth() {
        let radii = outline.outer.map { simd_length($0) }
        #expect(radii.filter { abs($0 - GearSpec.b1.tipRadius) < 1e-9 }.count == 223)
        #expect(radii.filter { abs($0 - GearSpec.b1.rootRadius) < 1e-9 }.count == 223)
        #expect(radii.count == 446)
    }

    /// The features measured on b1's spokes [F2021-SI Fig. S12] all sit on metal: Spoke A's
    /// 10.5 × 10.3 mm flat at 31.6 mm and countersink at 41.4 mm, B's hole at 27.0 mm, C's hole at
    /// 25.6 mm and raised flat at 46.2 mm, D's block at 31.8 mm. Spokes A to D are taken in turn
    /// from 12 o'clock; which is which doesn't matter here, as all four are alike.
    @Test func everyMeasuredSpokeFeatureSitsOnASpoke() {
        let features: [(spoke: Int, radius: Double)] = [(0, 31.6), (0, 41.4), (1, 27.0), (2, 25.6), (2, 46.2), (3, 31.8)]
        for (spoke, radius) in features {
            let angle = Double.pi / 2 + Double(spoke) * Double.pi / 2
            let along = SIMD2(cos(angle), sin(angle))
            #expect(isMaterial(radius * along), "spoke \(spoke) at \(radius) mm")
        }
        // The flat's corners: 10.3 mm along the spoke, 10.5 mm across it.
        for (dr, dx) in [(-5.15, -5.25), (-5.15, 5.25), (5.15, -5.25), (5.15, 5.25)] {
            #expect(isMaterial(SIMD2(dx, 31.6 + dr)), "flat corner \(dr), \(dx)")
        }
    }

    /// The openings really are open: a point midway between two spokes, halfway out, is not metal.
    @Test func spokesHaveOpeningsBetweenThem() {
        let r = (SpokeLayout.b1.hubRadius + SpokeLayout.b1.rimInnerRadius) / 2
        for k in 0..<4 {
            let angle = Double.pi / 2 + Double.pi / 4 + Double(k) * Double.pi / 2
            #expect(!isMaterial(SIMD2(r * cos(angle), r * sin(angle))), "opening \(k)")
        }
    }

    func isMaterial(_ p: SIMD2<Double>) -> Bool {
        Self.isInside(p, outline.outer) && !outline.holes.contains { Self.isInside(p, $0) }
    }

    /// Even-odd ray casting.
    static func isInside(_ p: SIMD2<Double>, _ loop: [SIMD2<Double>]) -> Bool {
        var inside = false
        for i in loop.indices {
            let a = loop[i], b = loop[(i + 1) % loop.count]
            if (a.y > p.y) != (b.y > p.y) && p.x < a.x + (p.y - a.y) / (b.y - a.y) * (b.x - a.x) {
                inside.toggle()
            }
        }
        return inside
    }
}
