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
    /// Spokes A and C as wide as drawn, each reading at its own distance from b: across the spoke
    /// in b1's own plane, A 15.2 and 14.6 mm (± 0.4) at 35 and 45 mm; C 14.7 ± 0.6 where it is
    /// clean (22–26 and 36–38 mm). A's third reading, 15.9 ± 0.4 at 25 mm, is wider than
    /// FJ2012's 15.0, which outranks it (step 52). B is too corroded to read; D reads 15.8 to
    /// 16.8, under Price's 17.3, which is drawn (step 52: docs/features/main-drive-wheel.md).
    @Test func spokesAAndCAreAsWideAsOnTheCT() {
        let onTheCT: [(spoke: Int, radius: Double, width: Double, tolerance: Double)] = [
            (0, 35, 15.2, 0.4), (0, 45, 14.6, 0.4), (2, 24, 14.7, 0.6), (2, 37, 14.7, 0.6),
        ]  // [PAK2018], step 51
        for found in onTheCT {
            // A spoke is drawn as wide all along, so its width at any radius is its one width:
            // this holds that width against each reading; the drawn outline's width is
            // `GearShapeTests/spokesPointAt1And4And7And10OClock`'s.
            let width = GearSpec.b1.spokeWidth(found.spoke)
            // 15.0 against 14.6 ± 0.4 is on the band's edge: 1e-9 absorbs the rounding.
            #expect(abs(width - found.width) <= found.tolerance + 1e-9,
                    "spoke \(found.spoke) at \(found.radius) mm: drawn \(width), \(found.width) on the CT")
        }
    }

    /// The short pillars at Spoke B where the CT has them (step 52): their middle 9.7° ± 2°
    /// anticlockwise of the spoke, as the Strap's 11° [F2021-SI p.37] has it, and 12.6 ± 0.4 mm
    /// apart; the one nearer the spoke within 0.5 mm of its foot. The other is at its foot's
    /// angle, but moved out onto the drawn rim (`FrontLayout.shortPillars`), so only its
    /// direction is held.
    @Test func shortPillarsAtSpokeBMeetInTheCTsDirection() throws {
        let pair = FrontLayout.shortPillars.filter { $0.name.hasPrefix("short B") }
        try #require(pair.count == 2)
        let middle = PlanePoint(x: pair.map(\.position.x).reduce(0, +) / 2, y: pair.map(\.position.y).reduce(0, +) / 2)
        let direction = atan2(middle.x, middle.y) * 180 / .pi
        let anticlockwiseOfB = FrontGearLayout.spokeDirection(1) - direction
        #expect(abs(anticlockwiseOfB - 9.7) <= 2.0, "the pair's middle is \(anticlockwiseOfB)° from Spoke B")  // [PAK2018], step 51
        let apart = pair[0].position.distance(to: pair[1].position)
        #expect(abs(apart - 12.6) <= 0.4, "the pair is \(apart) mm apart")  // [PAK2018], step 51
        let spokeB = FrontGearLayout.spokeDirection(1)
        let foot = PlanePoint.origin.moved(59.5, clockwiseFromTwelve: spokeB - 3.9)  // [PAK2018], step 51
        #expect(pair.contains { $0.position.distance(to: foot) <= 0.5 })
        #expect(pair.contains { abs(spokeB - 15.9 - atan2($0.position.x, $0.position.y) * 180 / .pi) <= 1 })  // [PAK2018], step 51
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
