import Foundation
@testable import Mechanism
import Testing
@testable import Geometry

/// The front dial's shapes: the spheres and the drilled sink floor are closed solids of the
/// right size, the names read clockwise from the front, unmirrored, tops out, and stay inside
/// their scales.
@Suite struct FrontDialShapeTests {
    @Test func spheresAreClosedAndTheRightSize() {
        let r = 3.0
        let sphere = SphereShape.mesh(radius: r), half = SphereShape.hemisphere(radius: r)
        #expect(MeshChecks.edgeProblems(sphere).isEmpty)
        #expect(MeshChecks.edgeProblems(half).isEmpty)
        // Within 2% of a true sphere's volume: the facets cut a little off.
        #expect(abs(MeshChecks.volume(sphere) / (4 / 3 * .pi * r * r * r) - 1) < 0.02)
        #expect(abs(MeshChecks.volume(half) / (2 / 3 * .pi * r * r * r) - 1) < 0.02)
        #expect(half.positions.allSatisfy { $0.z >= 0 })
    }

    /// The sink's floor: as much bronze as the ring less 365 holes, and every hole where
    /// `FrontDialLayout` puts it: no material within a hole's radius of its center.
    @Test func sinkFloorIsDrilledWhereTheHolesAre() {
        let inner = FrontLayout.calendarInner, outer = FrontLayout.dialRadius, t = 0.6
        let holes = FrontDialLayout.holeDegrees(), d = FrontDialLayout.holeDiameter
        let floor = RingShape.drilled(inner: inner, outer: outer, thickness: t, holeCircle: FrontLayout.holeCircleRadius,
                                      holeDegrees: holes, holeDiameter: d)
        // Each hole is cut as a 12-sided polygon: 6 r² sin 30° of area.
        let hole = 6 * (d / 2) * (d / 2) * sin(Double.pi / 6)
        let expected = (Double.pi * (outer * outer - inner * inner) - Double(holes.count) * hole) * t
        #expect(abs(MeshChecks.volume(floor) / expected - 1) < 0.0005)
        let points = floor.positions.map { PlanePoint(x: Double($0.x), y: Double($0.y)) }
        for center in FrontDialLayout.holeCenters() {
            // Only points near the circle of holes can be inside one.
            let near = points.lazy.filter { abs($0.y - center.y) < d && abs($0.x - center.x) < d }
                .map { $0.distance(to: center) }.min() ?? .infinity
            #expect(near > d / 2 * 0.98)
        }
    }

    /// Γ at the top of the dial: its bar runs right of its stem seen from the front (not
    /// mirrored) at its top, which faces out; a word's first letter stands anticlockwise of its
    /// last, so it reads clockwise.
    @Test func frontNamesReadClockwiseUnmirroredTopsOut() {
        let gamma = Lettering(text: "Γ", around: PlanePoint(x: 0, y: 0), radius: 70, clockwiseFromTwelve: 0, height: 1.8)
        let points = LetteringShape.outlines(of: gamma).flatMap { $0.outer }
        let top = points.filter { $0.y > 70.5 }, bottom = points.filter { $0.y < 69.5 }
        #expect(!top.isEmpty && !bottom.isEmpty)
        #expect(top.map(\.x).reduce(0, +) / Double(top.count) > bottom.map(\.x).reduce(0, +) / Double(bottom.count) + 0.2)

        let word = Lettering(text: "ΛΙ", around: PlanePoint(x: 0, y: 0), radius: 70, clockwiseFromTwelve: 90, height: 1.8)
        let letters = LetteringShape.outlines(of: word)
        // At 3 o'clock, clockwise is downward: the Λ (first) stands above the Ι.
        let ys = letters.map { $0.outer.map(\.y).reduce(0, +) / Double($0.outer.count) }
        #expect(letters.count == 2 && ys[0] > ys[1])
    }

    /// Every letter of every name lies inside its scale's strip, clear of the strokes.
    @Test func namesStayInsideTheirScales() {
        let zodiacStrip = FrontLayout.zodiacInner...(FrontLayout.calendarInner - FrontDialLayout.strokeLength)
        for line in FrontDialLayout.signLettering() {
            for outline in LetteringShape.outlines(of: line) {
                #expect(outline.outer.allSatisfy { zodiacStrip.contains(($0 * $0).sum().squareRoot()) }, "\(line.text)")
            }
        }
        let calendarStrip = (FrontLayout.calendarInner + FrontDialLayout.strokeLength)...(FrontLayout.dialRadius - FrontDialLayout.ringClearance)
        for line in FrontDialLayout.monthLettering() {
            for outline in LetteringShape.outlines(of: line) {
                #expect(outline.outer.allSatisfy { calendarStrip.contains(($0 * $0).sum().squareRoot()) }, "\(line.text)")
            }
        }
    }

    /// The longest names fit their sectors: each sign's within its 30°, each month's within its 30
    /// days, with room to spare.
    @Test func namesFitTheirSectors() {
        func span(_ line: Lettering) -> Double {
            let angles = LetteringShape.outlines(of: line).flatMap { $0.outer }.map { atan2($0.x, $0.y) * 180 / .pi }
            let relative = angles.map { a -> Double in
                var d = a - line.upDegrees
                while d > 180 { d -= 360 }
                while d < -180 { d += 360 }
                return d
            }
            return relative.max()! - relative.min()!
        }
        for line in FrontDialLayout.signLettering() { #expect(span(line) < 26, "\(line.text)") }
        for line in FrontDialLayout.monthLettering() { #expect(span(line) < 26, "\(line.text)") }
    }
}
