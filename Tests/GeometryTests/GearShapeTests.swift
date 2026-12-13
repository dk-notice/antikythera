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
    /// outline's area times the thickness, less Spoke A's recess, so no face is missing or doubled.
    @Test func b1IsAClosedSolid() {
        let mesh = GearShape.mesh(for: .b1, spokes: .b1)
        #expect(MeshChecks.edgeProblems(mesh).isEmpty)
        let expected = outline.area * GearSpec.b1.thickness - 10.5 * 10.3 * 1.1  // [F2021-SI Fig. S12a]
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
    /// each, open midway between them, and each as wide as its own measure (B and D wider than A
    /// and C since step 52), at the hub's end and the rim's.
    @Test func spokesPointAt1And4And7And10OClock() {
        for (k, hour) in [1, 4, 7, 10].enumerated() {
            #expect(isMaterial(at: 20, hour: Double(hour)), "spoke at \(hour) o'clock")
            #expect(!isMaterial(at: 35, hour: Double(hour) + 1.5), "opening after \(hour) o'clock")
            let half = GearSpec.b1.spokeWidth(k) / 2
            for r in [12.0, 50.0] {
                for side in [-1.0, 1.0] {
                    #expect(isMaterial(spokePoint(r, hour: Double(hour), across: side * (half - 0.05))), "spoke \(k) at \(r) mm")
                    #expect(!isMaterial(spokePoint(r, hour: Double(hour), across: side * (half + 0.05))), "spoke \(k) at \(r) mm")
                }
            }
        }
    }

    /// Each opening between the spokes is a simple loop: no two of its edges cross, so where two
    /// sides meet outside the hub (B and D wider than A and C, step 52) the opening ends in their
    /// corner, and the metal there is solid.
    @Test func spokeOpeningsDontCrossThemselves() {
        let openings = GearShape.windows(.b1, .b1)
        for (k, loop) in openings.enumerated() {
            let n = loop.count
            for i in 0..<n {
                for j in stride(from: i + 2, to: n, by: 1) where !(i == 0 && j == n - 1) {
                    #expect(!Self.cross(loop[i], loop[(i + 1) % n], loop[j], loop[(j + 1) % n]), "opening \(k): edges \(i) and \(j)")
                }
            }
        }
        // Between Spokes A and B, on the line halfway, 10 mm out: inside where their sides meet.
        #expect(isMaterial(at: 10, hour: 2.5))
    }

    /// Whether segments pq and rs cross at a point inside both.
    static func cross(_ p: SIMD2<Double>, _ q: SIMD2<Double>, _ r: SIMD2<Double>, _ s: SIMD2<Double>) -> Bool {
        func side(_ a: SIMD2<Double>, _ b: SIMD2<Double>, _ c: SIMD2<Double>) -> Double {
            (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
        }
        return side(p, q, r) * side(p, q, s) < -1e-12 && side(r, s, p) * side(r, s, q) < -1e-12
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

    /// Spoke A's depressed flat, where Mercury's arbor stands, is sunk 1.1 mm into b1's front:
    /// a floor of 10.5 × 10.3 mm facing forwards, centered 31.6 mm out at 1 o'clock
    /// [F2021-SI Fig. S12a]. Nothing else on b1's front is lower than its face.
    @Test func spokeAsFlatIsSunkIntoB1sFront() {
        let mesh = GearShape.mesh(for: .b1, spokes: .b1)
        let floorZ = Float(GearSpec.b1.thickness / 2 - 1.1)
        var area = 0.0, weighted = SIMD2<Double>(0, 0)
        for t in 0..<mesh.triangleCount {
            let c = (0..<3).map { mesh.positions[Int(mesh.indices[3 * t + $0])] }
            guard c.allSatisfy({ abs($0.z - floorZ) < 1e-4 }) else { continue }
            let normal = simd_cross(c[1] - c[0], c[2] - c[0])
            #expect(normal.z > 0, "the floor faces forwards")
            let a = Double(MeshChecks.triangleArea(mesh, t))
            area += a
            weighted += a * SIMD2(Double(c[0].x + c[1].x + c[2].x), Double(c[0].y + c[1].y + c[2].y)) / 3
        }
        #expect(abs(area - 10.5 * 10.3) < 1e-3)
        #expect(simd_length(weighted / area - spokePoint(31.6, hour: 1)) < 1e-3)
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

    /// Spoke C's ring is wider than the spoke (step 36): what is drawn of it lies outside the
    /// spoke's sides and inside the ring's circle, both sides alike, and faces outwards.
    @Test func spokeCsRingStandsOutPastTheSpokesSides() throws {
        let ring = GearSpec.spokeCRing, half = GearSpec.b1.spokeWidth(2) / 2
        #expect(ring.diameter / 2 > half && ring.belowFront > 0 && ring.belowFront < GearSpec.b1.thickness)
        let ears = GearShape.ringEars(radius: ring.diameter / 2, spokeWidth: 2 * half, thickness: 1)
        for p in ears.positions {
            #expect(abs(Double(p.x)) >= half - 1e-4 && Double(simd_length(SIMD2(p.x, p.y))) <= ring.diameter / 2 + 1e-4)
        }
        #expect(ears.positions.contains { $0.x > 0 } && ears.positions.contains { $0.x < 0 })
        // Two segments of the circle: r² (θ − sin θ) / 2 each, a little less with flat sides.
        let r = ring.diameter / 2, angle = 2 * acos(half / r), segments = r * r * (angle - sin(angle))
        let volume = MeshChecks.volume(ears)
        #expect(volume < segments && volume > 0.98 * segments)
    }
}
