import Mechanism
import Scene
import Testing
@testable import WebCore

/// The options as JavaScript passes them (`OptionCodes`): numbers a page, and from step 77 a shared
/// link, hands the core. Each code must reach its own option, and a number out of range must be
/// refused, not read as the nearest setting.
@Suite struct OptionCodesTests {
    static let moment = CalendarDate("2026-12-14")!.moment
    static let standard: [Int32] = [0, 0, 0, 365, 0, 1, 0, 0]

    /// Every case compares all eight options, so the standard codes are checked in each.
    @Test func eachCodeChangesOnlyItsOwnOption() throws {
        #expect(try OptionCodes.options(Self.standard, at: Self.moment).get() == .standard)
        let changed: [(code: Int, value: Int32, expected: ReconstructionOptions)] = [
            (0, 1, ReconstructionOptions(pointerReset: .manual(lastReset: Self.moment))),
            (1, 1, ReconstructionOptions(leapStep: .manual(lastStep: Self.moment))),
            (2, 19, ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19)))),
            (3, 354, ReconstructionOptions(calendarRing: .lunar354)),
            (4, 1, ReconstructionOptions(planetCalibration: .exact)),
            (5, 0, ReconstructionOptions(dragonHand: false)),
            (6, 1, ReconstructionOptions(moonCylinder: .arborBehind)),
            (7, 1, ReconstructionOptions(knob: .bronze)),
        ]
        #expect(changed.map(\.code) == Array(0..<OptionCodes.count))
        for (code, value, expected) in changed {
            var codes = Self.standard
            codes[code] = value
            #expect(try OptionCodes.options(codes, at: Self.moment).get() == expected, "code \(code) = \(value)")
        }
    }

    @Test func numbersOutOfRangeAreRefused() {
        var refused: [[Int32]] = [[], Array(Self.standard.dropLast()), Self.standard + [0]]
        for (code, values) in [(0, [2, -1]), (1, [2]), (2, [1, 1001, -19]), (3, [0, 360, 366]),
                               (4, [2]), (5, [2]), (6, [2]), (7, [-1])] as [(Int, [Int32])] {
            for value in values {
                var codes = Self.standard
                codes[code] = value
                refused.append(codes)
            }
        }
        for codes in refused {
            #expect(throws: Refusal.self, "\(codes)") { try OptionCodes.options(codes, at: Self.moment).get() }
        }
        #expect(OptionCodes.plates(-1) == nil)
        let plates = Int32(Plate.allCases.count)  // 10 since the Moon phase cylinder (2026-12-15)
        #expect(OptionCodes.plates(1 << plates) == nil)
        #expect(OptionCodes.plates((1 << plates) - 1)?.count == Int(plates))
        #expect(OptionCodes.age(-1) == nil)
        #expect(OptionCodes.age(3) == nil)
        #expect((0...2).map { OptionCodes.age(Int32($0)) } == [.polished, .toned, .used])
    }
}
