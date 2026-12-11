import Foundation
import Testing
@testable import AntikytheraApp
import Geometry
import Mechanism
import simd

/// The Strap's hole for the end of r1's arbor, and the D-plate's bearing under it, are cut where
/// the arbor stands once each plate is turned into place along the Strap (step 36): for r1's own
/// place, over Spoke D, and for another place off the Strap's axis; a mirrored frame fails both.
@MainActor @Suite struct StrapHoleTests {
    @Test func theStrapsHoleAndTheDPlatesBearingAreCutOverTheArbor() {
        let turned = MechanismScene.placed(SIMD3(0, 0, 0), turnedBy: FrontLayout.strapDirection * .pi / 180)
        for point in [FrontGearLayout.center(of: "r1"), FrontLayout.strapPoint(along: -20, across: 5)] {
            let plates = [("Strap", FrontGearTrains.strapMesh(holeOver: point), FragmentD.strapHoleRadius),
                          ("D-plate", FrontGearTrains.dPlateMesh(bearingAt: point), FrontGearLayout.dPlateBearing)]
            for (name, mesh, radius) in plates {
                // The plate's nearest metal to the arbor's axis is the hole's wall, all round it.
                let nearest = mesh.positions.map { p -> Double in
                    let world = turned * SIMD4(p, 1)
                    return point.distance(to: PlanePoint(x: Double(world.x), y: Double(world.y)))
                }.min()!
                #expect(abs(nearest - radius) < 1e-3, "\(name): nearest metal \(nearest) mm from the axis, the hole's radius \(radius)")
            }
        }
    }
}
