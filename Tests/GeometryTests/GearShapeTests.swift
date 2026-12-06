import Foundation
import simd
import Testing
@testable import Geometry
import Mechanism

/// b1's shape: a closed solid with its published teeth, spokes where Fragment A has them, and
/// metal or a hole under every feature measured on them [F2021-SI Fig. S12].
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

    /// Spokes A to D at 1, 4, 7 and 10 o'clock seen from the front [F2021-SI §5.1]: metal along
    /// each, open midway between them.
    @Test func spokesPointAt1And4And7And10OClock() {
        for hour in [1, 4, 7, 10] {
            #expect(isMaterial(at: 20, hour: Double(hour)), "spoke at \(hour) o'clock")
            #expect(!isMaterial(at: 35, hour: Double(hour) + 1.5), "opening after \(hour) o'clock")
        }
    }

    /// Each measured feature sits on metal (its corners, for the flats), and the round holes in
    /// Spokes B and C are open [F2021-SI Fig. S12].
    @Test func everyMeasuredSpokeFeatureHasASpokeUnderIt() {
        // (spoke's hour, distance from the axis, width across, length along)
        let flats: [(Double, Double, Double, Double)] = [
            (1, 31.6, 10.5, 10.3),   // A: depressed flat
            (7, 46.2, 14.2, 12.0),   // C: raised flat
        ]
        for (hour, r, width, length) in flats {
            for (along, across) in [(-1.0, -1.0), (-1, 1), (1, -1), (1, 1)] {
                let p = spokePoint(r + along * length / 2, hour: hour, across: across * width / 2)
                #expect(isMaterial(p), "flat on the \(Int(hour)) o'clock spoke, corner \(along), \(across)")
            }
        }
        #expect(isMaterial(at: 41.4, hour: 1), "A: circular indentation")
        #expect(isMaterial(at: 31.8, hour: 10), "D: block")
        #expect(!isMaterial(at: 27.0, hour: 4), "B: hole")
        #expect(!isMaterial(at: 25.6, hour: 7), "C: hole")
        // Only those two holes: the same places on the other spokes are metal.
        #expect(isMaterial(at: 27.0, hour: 1) && isMaterial(at: 27.0, hour: 10))
    }

    /// A point `r` from the axis towards `hour` o'clock seen from the front, moved `across`
    /// clockwise at right angles to that line.
    func spokePoint(_ r: Double, hour: Double, across: Double = 0) -> SIMD2<Double> {
        let a = Double.pi / 2 - hour / 12 * 2 * Double.pi
        return r * SIMD2(cos(a), sin(a)) + across * SIMD2(sin(a), -cos(a))
    }

    func isMaterial(at r: Double, hour: Double) -> Bool {
        isMaterial(spokePoint(r, hour: hour))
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
