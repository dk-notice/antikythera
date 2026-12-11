import Foundation
import Mechanism
import Testing
@testable import Geometry

/// The pierced lugs as solids (step 36): Spoke D's block tapers as published and its hole is
/// open from side to side at the published height. That each is closed is
/// `CutawayTests/everyDrawnMeshIsClosed`'s to check, as for every drawn mesh.
@Suite struct PiercedLugShapeTests {
    static let size = FrontGearLayout.blockSize, hole = FrontGearLayout.blockHole
    static let block = PiercedLugShape.mesh(baseLength: size.length, topLength: size.topLength, depth: size.depth, height: size.height,
                                            holeDiameter: hole.diameter, holeHeight: hole.height)

    /// 5.5 mm long at the base and 5.0 mm at the top, 5.0 mm high and 3.4 mm deep
    /// [F2021-SI Fig. S12d], less the hole: a plain box or a block with no hole holds more.
    @Test func spokeDsBlockTapersAndIsPierced() {
        let size = Self.size, hole = Self.hole
        func length(atZ z: Double) -> Double {
            let ys = Self.block.positions.filter { abs(Double($0.z) - z) < 1e-4 }.map { Double($0.y) }
            return ys.max()! - ys.min()!
        }
        #expect(abs(length(atZ: -size.height / 2) - size.length) < 1e-4)
        #expect(abs(length(atZ: size.height / 2) - size.topLength) < 1e-4)
        let solid = (size.length + size.topLength) / 2 * size.height * size.depth
        let drilled = Double.pi * hole.diameter * hole.diameter / 4 * size.depth
        let volume = MeshChecks.volume(Self.block)
        // A 24-sided hole takes a little less than a round one.
        #expect(volume < solid - 0.95 * drilled && volume > solid - drilled, "the block holds \(volume) mm³ of a solid \(solid)")
    }

    /// The hole runs through the block's depth, 1.4 mm across, its middle 2.3 mm above the
    /// bottom [F2021-SI Fig. S12d]: its wall's points are all that far from its axis, on both faces.
    @Test func theHoleIsWhereTheCTHasIt() {
        let size = Self.size, hole = Self.hole
        let axisZ = hole.height - size.height / 2
        // Points inside the block's outline (not on its top, bottom or ends) are the hole's wall.
        let wall = Self.block.positions.filter { abs(Double($0.z)) < size.height / 2 - 1e-4 && abs(Double($0.y)) < size.topLength / 2 - 1e-4 }
        #expect(!wall.isEmpty)
        for p in wall {
            let fromAxis = (Double(p.y) * Double(p.y) + (Double(p.z) - axisZ) * (Double(p.z) - axisZ)).squareRoot()
            #expect(abs(fromAxis - hole.diameter / 2) < 1e-4)
        }
        #expect(Set(wall.map { ($0.x * 1000).rounded() }) == [Float(-size.depth * 500), Float(size.depth * 500)])
    }
}
