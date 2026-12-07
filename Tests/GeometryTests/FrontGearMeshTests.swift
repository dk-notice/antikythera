import Foundation
import Mechanism
import Testing
@testable import Geometry

/// The front gears' teeth, drawn at their angles for a date, never cross: each meshing pair's teeth
/// sit in each other's gaps at every moment, as `FrontGearAngles` sets them at the epoch.
@Suite struct FrontGearMeshTests {
    /// A gear's teeth outline turned to its angle and moved to its axis, which b1 carries round.
    static func teeth(_ label: String, at moment: Moment) -> [SIMD2<Double>] {
        let spec = FrontGearing.gear(label).spec
        let angle = -FrontGearAngles.angle(of: label, at: moment)  // the outline's turns are anticlockwise
        let center = FrontGearAngles.center(of: label, at: moment)
        return GearShape.teeth(spec).map { p in
            SIMD2(center.x + p.x * cos(angle) - p.y * sin(angle), center.y + p.x * sin(angle) + p.y * cos(angle))
        }
    }

    @Test func meshingTeethNeverCross() {
        for (driver, driven) in FrontGearing.meshes {
            let crossesAt = BackGearMeshTests.moments.filter { moment in
                let a = Self.teeth(driver, at: moment), b = Self.teeth(driven, at: moment)
                // Each outline is tip, root, tip, root…: the tips are the even points.
                return a.enumerated().contains { $0.offset.isMultiple(of: 2) && BackGearMeshTests.inside($0.element, b) }
                    || b.enumerated().contains { $0.offset.isMultiple(of: 2) && BackGearMeshTests.inside($0.element, a) }
            }
            #expect(crossesAt.isEmpty, "\(driver) and \(driven) cross at \(crossesAt.count) of \(BackGearMeshTests.moments.count) moments")
        }
    }
}
