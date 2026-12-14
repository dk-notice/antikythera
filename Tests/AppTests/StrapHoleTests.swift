import Foundation
import Testing
@testable import AntikytheraApp
@testable import Scene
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

    /// The fixed 51 and 49 are planted on the fixed tube's square (step 46): each gear's square
    /// hole, as the gear is drawn, has its corners on the tube's corners, square to the plate,
    /// whatever angle the gear's teeth ask for, and it stays so as b1 turns. A hole turned the
    /// wrong way round by the gear's angle fails.
    @Test func theFixedGearsSquareHolesSitOnTheTubesSquare() throws {
        let scene = try SharedScene.get().scene, renderer = try SharedScene.get().renderer
        let half = Float(FrontGearLayout.fixedPipeSquare / 2)
        for moment in [Epoch.moment, CalendarDate("-100-03-01")!.moment] {
            for part in scene.parts(at: moment) where FrontGearLayout.onThePipesSquare.contains(part.name) {
                let mesh = scene.meshes[part.item.mesh]
                let near = mesh.positions.map { part.item.matrix * SIMD4($0, 1) }.filter { simd_length(SIMD2($0.x, $0.y)) < 5 }
                #expect(!near.isEmpty, "\(part.name) has no hole")
                for p in near {
                    #expect(abs(abs(p.x) - half) < 1e-3 && abs(abs(p.y) - half) < 1e-3, "\(part.name): a hole corner at \(p.x), \(p.y)")
                }
            }
        }
    }
}
