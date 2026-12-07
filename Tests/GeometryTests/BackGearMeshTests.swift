import Foundation
import Mechanism
import Testing
@testable import Geometry

/// The back gears' teeth, drawn at their angles for a date, never cross: each meshing pair's teeth
/// sit in each other's gaps at every moment, as `BackGearAngles` sets them at the epoch.
@Suite struct BackGearMeshTests {
    /// Moments spread over 500 BC to AD 2097 at an uneven step, so each pair is caught at many
    /// different places within a tooth, plus the epoch.
    static let moments: [Moment] = [CalendarDate("-204-05-12T13:21")!.moment] + (0..<240).map { k in
        let start = CalendarDate("-499-01-01")!.moment.julianDay
        return Moment(julianDay: start + Fraction(Int128(k) * 3_967_919, 1000))  // about 3,968 days apart
    }

    /// A gear's teeth outline turned to its angle and moved to its axis, in plate millimeters.
    static func teeth(_ label: String, at moment: Moment) -> [SIMD2<Double>] {
        let spec = GearSpec.back(label)!
        let angle = -BackGearAngles.angle(of: label, at: moment)  // the outline's turns are anticlockwise
        let center = BackLayout.center(of: label)
        return GearShape.teeth(spec).map { p in
            SIMD2(center.x + p.x * cos(angle) - p.y * sin(angle), center.y + p.x * sin(angle) + p.y * cos(angle))
        }
    }

    /// Whether `p` is inside the closed polygon (ray casting).
    static func inside(_ p: SIMD2<Double>, _ polygon: [SIMD2<Double>]) -> Bool {
        var result = false
        var j = polygon.count - 1
        for i in polygon.indices {
            let a = polygon[i], b = polygon[j]
            if (a.y > p.y) != (b.y > p.y) && p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x {
                result.toggle()
            }
            j = i
        }
        return result
    }

    @Test func meshingTeethNeverCross() {
        let pairs = BackLayout.meshes.filter { BackGearAngles.gears.contains($0.driver) && BackGearAngles.gears.contains($0.driven) }
        #expect(pairs.count >= 13)
        for (driver, driven) in pairs {
            let crossesAt = Self.moments.filter { moment in
                let a = Self.teeth(driver, at: moment), b = Self.teeth(driven, at: moment)
                // Each outline is tip, root, tip, root…: the tips are the even points.
                return a.enumerated().contains { $0.offset.isMultiple(of: 2) && Self.inside($0.element, b) }
                    || b.enumerated().contains { $0.offset.isMultiple(of: 2) && Self.inside($0.element, a) }
            }
            #expect(crossesAt.isEmpty, "\(driver) and \(driven) cross at \(crossesAt.count) of \(Self.moments.count) moments, first JD \(crossesAt.first.map { $0.julianDay.doubleValue } ?? 0)")
        }
    }
}
