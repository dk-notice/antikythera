import Foundation
import Testing
import Scene

/// The cutaway (step 19b) as Scene decides it, with no GPU: where the wedge falls. Its cut faces
/// and commands are tested in the App's `CutawayTests`.
@Suite struct CutawayWedgeTests {
    /// The wedge: nothing cut when closed; open, a half-section removes the side its angle faces
    /// (90°, 3 o'clock, is +x) and keeps the other, and a quarter-section only the 90° about its
    /// middle; half open, half the wedge. Clockwise from 12 o'clock seen from the front, as the
    /// dials' angles run.
    @Test func theWedgeIsWhereItsAngleSays() throws {
        #expect(Cutaway.closed.cut == nil)
        func removes(_ cutaway: Cutaway, atDegrees degrees: Double) throws -> Bool {
            let a = degrees * .pi / 180
            return try #require(cutaway.cut).removes(SIMD3(Float(10 * sin(a)), Float(10 * cos(a)), 5))
        }
        let half = Cutaway(kind: .half, angle: 90, open: 1)
        #expect(try removes(half, atDegrees: 90) && removes(half, atDegrees: 10) && removes(half, atDegrees: 170))
        #expect(try !removes(half, atDegrees: 270) && !removes(half, atDegrees: 190) && !removes(half, atDegrees: 350))
        let quarter = Cutaway(kind: .quarter, angle: 45, open: 1)
        #expect(try removes(quarter, atDegrees: 5) && removes(quarter, atDegrees: 85))
        #expect(try !removes(quarter, atDegrees: 95) && !removes(quarter, atDegrees: 355) && !removes(quarter, atDegrees: 225))
        let halfOpen = Cutaway(kind: .half, angle: 0, open: 0.5)  // a 90° wedge about 12 o'clock
        #expect(try removes(halfOpen, atDegrees: 40) && removes(halfOpen, atDegrees: 320))
        #expect(try !removes(halfOpen, atDegrees: 50) && !removes(halfOpen, atDegrees: 310))
    }
}
