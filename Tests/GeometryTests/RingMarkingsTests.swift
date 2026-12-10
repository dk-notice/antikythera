import Foundation
@testable import Mechanism
import Testing
@testable import Geometry

/// The display rings' markings as engraved (step 26c): each planet ring's synodic marks and index
/// letters, and the Age of the Moon scale on the true Sun's ring, checked on the letters' real
/// outlines in the font.
@Suite struct RingMarkingsTests {
    /// The App's engraving width (`BackDialPointers.engravingWidth`), which this module's tests
    /// can't import: change both together.
    static let strokeWidth = 0.25
    /// The least room between a letter and anything engraved or standing beside it.
    static let room = 0.2

    /// A point turned clockwise about the dial's center by `degrees`, seen from the front.
    static func turned(_ p: PlanePoint, _ degrees: Double) -> PlanePoint {
        let a = degrees * .pi / 180
        return PlanePoint(x: p.x * cos(a) + p.y * sin(a), y: -p.x * sin(a) + p.y * cos(a))
    }

    static func distance(_ p: PlanePoint, toSegment a: PlanePoint, _ b: PlanePoint) -> Double {
        let dx = b.x - a.x, dy = b.y - a.y
        let t = max(0, min(1, ((p.x - a.x) * dx + (p.y - a.y) * dy) / (dx * dx + dy * dy)))
        return p.distance(to: PlanePoint(x: a.x + t * dx, y: a.y + t * dy))
    }

    static func points(_ line: Lettering) -> [PlanePoint] {
        LetteringShape.outlines(of: line).flatMap { [$0.outer] + $0.holes }.flatMap { $0 }.map { PlanePoint(x: $0.x, y: $0.y) }
    }

    /// On each planet's ring, in the ring's frame (its stone straight up), with the default
    /// calibration and the exact one: every letter inside its ring, clear of the stone, the
    /// opposition stone, every stroke on the ring and every other letter; every stroke clear of
    /// the stones.
    @Test(arguments: [ReconstructionOptions.standard, ReconstructionOptions(planetCalibration: .exact)])
    func lettersAndStrokesHaveRoomOnTheirRing(options: ReconstructionOptions) {
        for planet in Planet.Name.allCases {
            let ring = FrontLayout.ring(planet.rawValue), out = FrontDialLayout.stoneRadiusOut(planet)
            var stones = [(PlanePoint(x: 0, y: out), FrontDialLayout.stoneDiameter / 2)]
            if FrontDialLayout.hasOppositionStone(planet) {
                stones.append((PlanePoint(x: 0, y: -out), FrontDialLayout.oppositionStoneDiameter / 2))
            }
            let marks = SynodicScale.marks(on: planet)
            let strokes = marks.compactMap { mark in
                SynodicScale.stroke(mark).map { $0.map { Self.turned($0, SynodicScale.degrees(mark, options: options)) } }
            }
            let letters = marks.map { mark in
                (mark.letter, Self.points(SynodicScale.lettering(mark, strokeWidth: Self.strokeWidth))
                    .map { Self.turned($0, SynodicScale.degrees(mark, options: options)) })
            }
            for stroke in strokes {
                for (center, radius) in stones {
                    #expect(Self.distance(center, toSegment: stroke[0], stroke[1]) >= radius + Self.strokeWidth / 2 + Self.room,
                            "\(planet): a stroke at a stone")
                }
            }
            for (k, (letter, points)) in letters.enumerated() {
                let radii = points.map { $0.distance(to: .origin) }
                #expect(radii.min()! >= ring.innerRadius + Self.room && radii.max()! <= ring.outerRadius - Self.room,
                        "\(planet) \(letter) off its ring")
                for (center, radius) in stones {
                    let nearest = points.map { $0.distance(to: center) }.min()!
                    #expect(nearest >= radius + Self.room, "\(planet) \(letter) \(nearest - radius) mm from a stone")
                }
                for stroke in strokes {
                    let nearest = points.map { Self.distance($0, toSegment: stroke[0], stroke[1]) }.min()!
                    #expect(nearest >= Self.strokeWidth / 2 + Self.room, "\(planet) \(letter) on a stroke")
                }
                for (other, otherPoints) in letters[(k + 1)...] {
                    let nearest = points.flatMap { p in otherPoints.map { p.distance(to: $0) } }.min()!
                    #expect(nearest >= Self.room, "\(planet) \(letter) and \(other) \(nearest) mm apart")
                }
            }
        }
    }

    /// Each day's number between its day's two strokes, clear of both; in digits too (step 27h).
    @Test(arguments: LetteringLanguage.allCases)
    func eachAgeOfTheMoonNumberIsInItsDay(_ language: LetteringLanguage) {
        let lines = AgeOfTheMoonScale.lines()
        for (k, number) in AgeOfTheMoonScale.lettering(language).enumerated() {
            for point in Self.points(number) {
                for stroke in [lines[k], lines[k + 1]] {
                    #expect(Self.distance(point, toSegment: stroke[0], stroke[1]) >= Self.strokeWidth / 2 + Self.room, "\(number.text)")
                }
                let direction = Moon.degrees(atan2(point.x, point.y) * 180 / .pi)
                #expect(direction > Double(k) * AgeOfTheMoonScale.dayDegrees && direction < Double(k + 1) * AgeOfTheMoonScale.dayDegrees,
                        "\(number.text) outside its day")
            }
        }
    }
}
