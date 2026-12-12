import Foundation
import Testing
@testable import Mechanism

/// The parts step 51 read on Fragment A's CT [PAK2018] or on a published slice and found as they
/// are drawn, each checked against its reading, so a later change that moves one away from the
/// fragment fails here. Every reading is this project's own (step 51, 2026-12-12), taken on the
/// slices with the tools in `reference/tools/` (docs/research.md, "The CT checks"), and each
/// tolerance is the reading's own uncertainty. The parts that differ are redrawn in step 52 or
/// kept by a higher-ranked source (their feature pages), so they are not here.
@Suite struct FragmentACTReadingsTests {
    /// Spokes A and C as wide as drawn: across the spoke in b1's own plane, A 15.9, 15.2 and
    /// 14.6 mm (± 0.4) at 25, 35 and 45 mm from b, tapering outwards; C 14.7 ± 0.6 where it is
    /// clean (22–26 and 36–38 mm). A's tolerance is its taper's half plus the reading's. B is
    /// too corroded to read and D wider, both for step 52.
    @Test func spokesAAndCAreAsWideAsOnTheCT() throws {
        let width = try #require(GearSpec.b1.spokeWidth)
        let onTheCT: [(spoke: String, width: Double, tolerance: Double)] = [
            ("A", 15.2, 1.05), ("C", 14.7, 0.6),
        ]  // [PAK2018], step 51
        for found in onTheCT {
            #expect(abs(width - found.width) <= found.tolerance, "Spoke \(found.spoke): drawn \(width), \(found.width) on the CT")
        }
    }

    /// The Strap's 11° [F2021-SI p.37] against the short pillars that survive: the two at
    /// Spoke B have their middle 9.7° ± 2° anticlockwise of the spoke on the CT, so the drawn
    /// pair's middle stands within 2° of that. While the pillars stand under the Strap's corners
    /// this moves with `FrontLayoutTests`' 11°; once step 52 puts them at their places on the CT,
    /// it is what holds their direction.
    @Test func shortPillarsAtSpokeBMeetInTheCTsDirection() throws {
        let pair = FrontLayout.shortPillars.filter { $0.name.hasPrefix("short B") }
        try #require(pair.count == 2)
        let middle = PlanePoint(x: pair.map(\.position.x).reduce(0, +) / 2, y: pair.map(\.position.y).reduce(0, +) / 2)
        let direction = atan2(middle.x, middle.y) * 180 / .pi
        let anticlockwiseOfB = FrontGearLayout.spokeDirection(1) - direction
        #expect(abs(anticlockwiseOfB - 9.7) <= 2.0, "the pair's middle is \(anticlockwiseOfB)° from Spoke B")  // [PAK2018], step 51
    }

    /// The short pillars' section: the cleaner of the two at Spoke B is 4.8 ± 0.4 mm across the
    /// rim and 4.0 ± 0.4 along it, turned as drawn (5.0 × 4.4 [F2021-SI §6.2.2; FJ2012 §4.2.1]).
    /// The drawn 4.4 is at the edge of that reading (the crusted one reads 4.8); the 1e-9 only
    /// absorbs floating-point rounding.
    @Test func shortPillarsAreAsThickAsOnTheCT() {
        for pillar in FrontLayout.shortPillars {
            #expect(abs(pillar.width - 4.8) <= 0.4 + 1e-9 && abs(pillar.depth - 4.0) <= 0.4 + 1e-9, "\(pillar.name)")
        }  // [PAK2018], step 51
    }

    /// The block on Spoke D: 5.0 ± 0.3 mm high above the spoke's face and 3.3 ± 0.3 across the
    /// spoke on the CT, its long side along the spoke and its hole across it, as drawn. Its
    /// length and place, which differ, are kept at [F2021-SI Fig. S12d]'s (front-gearing.md).
    @Test func blockOnSpokeDIsAsHighAndDeepAsOnTheCT() {
        #expect(abs(FrontGearLayout.blockSize.height - 5.0) <= 0.3)  // [PAK2018], step 51
        #expect(abs(FrontGearLayout.blockSize.depth - 3.3) <= 0.3)
    }

    /// b1's brackets as wide as drawn: 6.2, 6.8, 6.2 and 6.0 mm across their metal core at
    /// 66.5°, 116°, 234° and 303.5° (the crust adds 0.1 to 2.4 mm), so 6.3 ± 0.5.
    @Test func bracketsAreAsWideAsOnTheCT() {
        #expect(abs(Frame.bracketWidth - 6.3) <= 0.5)  // [PAK2018], step 51
    }

    /// The spacer under d2 as thick as drawn: 1.7 ± 0.3 mm on the CT, from the Main Plate's back
    /// face to d2's front face.
    @Test func spacerUnderD2IsAsThickAsOnTheCT() {
        let span = Frame.dSpacerSpan
        #expect(abs((span.upperBound - span.lowerBound) - 1.7) <= 0.3)  // [PAK2018], step 51
    }

    /// Fragment D's arbor's square end: 3.5 ± 0.2 mm a side on [F2021-SI Fig. S13c], scaled by
    /// gear 63's tip radius, 16.9 mm [F2021-SI p.36].
    @Test func fragmentDsSquareIsAsOnTheSlice() {
        #expect(abs(FragmentD.squareSide - 3.5) <= 0.2)  // [F2021-SI Fig. S13c], step 51
    }
}
