import Foundation
import Mechanism
import Testing
@testable import Geometry

/// The back plate with its slot: a closed solid, and exactly the plate less the slot.
@Suite struct BackPlateShapeTests {
    /// The plate's area is the rectangle's less the slot's: the slot's center line (every half
    /// circle of both spirals) times its width, plus the two round ends. A slot left filled in, or
    /// a triangulation that spills across it, changes the area.
    @Test func plateIsTheRectangleLessTheSlot() {
        let plate = BackLayout.plate
        let rectangle = (plate.maxX - plate.minX) * (plate.maxY - plate.minY)
        let w = BackDialLayout.slotWidth
        let length = [BackDialLayout.metonic, BackDialLayout.saros]
            .flatMap(\.halfCircles).reduce(0) { $0 + Double.pi * $1.radius }
        let slot = length * w + Double.pi * w * w / 4
        let area = BackPlateShape.outline().area
        #expect(abs(area - (rectangle - slot)) < 0.002 * slot, "area \(area), expected \(rectangle - slot)")
    }

    @Test func plateIsAClosedSolid() {
        let mesh = BackPlateShape.mesh()
        #expect(MeshChecks.edgeProblems(mesh).isEmpty)
        let plate = BackLayout.plate
        let outline = BackPlateShape.outline()
        let volume = MeshChecks.volume(mesh)
        #expect(abs(volume - outline.area * BackLayout.plateThickness) < 1e-3 * volume,
                "volume \(volume); \((plate.maxX - plate.minX) * (plate.maxY - plate.minY)) mm² of plate")
    }
}
