import Foundation
import Testing
@testable import Geometry
import Mechanism

/// The spiral pointers' fixing as solids (step 35): each piece closed and facing outwards, the
/// pin the size its numbers say, the cap's holes and cavities cut out of it.
@Suite struct SpiralPointerFixingShapeTests {
    typealias Fixing = SpiralPointerFixing

    @Test func everyPieceIsAClosedSolidFacingOutwards() {
        let pointer = PointerShape.spiralMesh(size: BackDialLayout.spiralPointer, pinWidth: 1, pinDepth: 1)
        let pieces = [("shaft end", SpiralPointerFixingShape.shaftEnd()), ("head cap", SpiralPointerFixingShape.headCap()),
                      ("bracket", SpiralPointerFixingShape.bracket()), ("pin", SpiralPointerFixingShape.pin()), ("pointer", pointer),
                      ("arrow pin", PointerShape.arrowPin(from: 0))]
        for (name, mesh) in pieces {
            #expect(mesh.edgeProblems(touchingShells: true).isEmpty, "\(name) isn't closed")
            #expect(MeshChecks.volume(mesh) > 0, "\(name) faces inwards")
        }
        let pin = MeshChecks.volume(SpiralPointerFixingShape.pin())
        #expect(abs(pin - Fixing.pinSide * Fixing.pinSide * Fixing.pinLength) < 0.01)
        // The arrow pin: a cylinder and a cone, less what sixteen flat sides cut off a circle.
        let r = Fixing.arrowPinRadius, round = Double.pi * r * r * (Fixing.arrowPinReach - Fixing.arrowPinCone * 2 / 3)
        let arrow = MeshChecks.volume(PointerShape.arrowPin(from: 0))
        #expect(arrow < round && arrow > 0.95 * round, "the arrow pin holds \(arrow) mm³ of \(round)")
    }

    /// The cap is its three cylinders less the square hole for the shaft's tip, the pin's
    /// channel, the flats and the four cavities: well under the solid, and over half of it.
    @Test func theCapHasItsHolesAndCavities() {
        func cylinder(_ radius: Double, _ height: ClosedRange<Double>) -> Double {
            Double.pi * radius * radius * (height.upperBound - height.lowerBound)
        }
        let solid = cylinder(Fixing.narrowEnd.radius, Fixing.narrowEnd.height)
            + cylinder(Fixing.middleSegment.radius, Fixing.middleSegment.height) + cylinder(Fixing.discRadius, Fixing.disc)
        let cap = MeshChecks.volume(SpiralPointerFixingShape.headCap())
        #expect(cap < 0.9 * solid && cap > 0.5 * solid, "the cap holds \(cap) mm³ of a solid \(solid)")
    }
}
