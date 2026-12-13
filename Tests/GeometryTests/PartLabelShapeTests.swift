import Testing
@testable import Geometry

/// Where a plate's or bracket's label is placed on its face (`PartLabelShape`, step 20c). How the
/// labels look in the scene is checked by `PartLabelTests` and `GearLabelTests`.
@Suite struct PartLabelShapeTests {
    /// When the free places nearest the face's middle tie, one row below the middle and one above,
    /// the label goes below, on every run. The two rows once came from a `Set`, whose order changes
    /// from process to process (fixed in a light session, 2026-12-13).
    ///
    /// The face is 125 by 7.8125 mm, so its cells are 0.0625 mm, and its middle is a cell's middle:
    /// every distance is exact in binary, so the two rows tie exactly. A band 1 mm high across the
    /// middle keeps the label out.
    @Test func aTieBetweenRowsGoesBelow() throws {
        let (w, h) = (62.5, 3.90625)
        func rectangle(_ x: Double, _ y0: Double, _ y1: Double) -> [PartLabelShape.Triangle] {
            [(SIMD2(-x, y0), SIMD2(x, y0), SIMD2(x, y1)), (SIMD2(-x, y0), SIMD2(x, y1), SIMD2(-x, y1))]
        }
        let grid = try #require(PartLabelShape.Grid(face: rectangle(w, -h, h), keepOut: rectangle(w, -0.5, 0.5)))
        #expect(grid.cell == 0.0625 && grid.middle == SIMD2(0, 0))
        let center = try #require(grid.nearestFree(box: (SIMD2(-0.1, -0.1), SIMD2(0.1, 0.1))))
        #expect(center.y < 0, "\(center)")
    }
}
