import Testing
@testable import Mechanism

/// The exact arithmetic every train and moment rests on.
@Suite struct FractionTests {
    @Test func keepsLowestTermsWithAPositiveDenominator() {
        let f = Fraction(6, -8)
        #expect(f.numerator == -3 && f.denominator == 4)
        #expect(Fraction(0, 5) == Fraction(0))
    }

    /// Floor rounds towards minus infinity, so the part left over is never negative: an angle
    /// before the epoch still lands in 0 ..< 1 turn.
    @Test func floorAndFractionalPartHandleNegatives() {
        #expect(Fraction(-1, 4).floor == -1)
        #expect(Fraction(-1, 4).fractionalPart == Fraction(3, 4))
        #expect(Fraction(-8, 4).fractionalPart == Fraction(0))
        #expect(Fraction(7, 2).floor == 3)
    }

    @Test func arithmeticIsExact() {
        #expect(Fraction(1, 3) + Fraction(1, 6) == Fraction(1, 2))
        #expect(Fraction(1, 3) - Fraction(1, 2) == Fraction(-1, 6))
        #expect(Fraction(2, 3) * Fraction(9, 4) == Fraction(3, 2))
        #expect(Fraction(2, 3) / Fraction(4, 9) == Fraction(3, 2))
        #expect(Fraction(1, 3) < Fraction(1, 2))
    }

    /// A Julian day near 2.4 million with a fraction of a second keeps every digit in the double.
    /// Common factors come out before multiplying: each of these multiplied the full
    /// denominators or numerators first, past 2^127 (fresh-eyes review, step 14).
    @Test func sharedFactorsComeOutBeforeMultiplying() {
        let fine = Fraction(1, Int128(1) << 100)
        #expect(fine + fine == Fraction(1, Int128(1) << 99))
        #expect(fine - fine == Fraction(0))
        #expect(fine < fine + fine)
        #expect(Fraction(Int128(1) << 100, 3) * Fraction(3, Int128(1) << 100) == Fraction(1))
        #expect(Fraction(Int128(1) << 100, 3) / Fraction(Int128(1) << 100, 7) == Fraction(7, 3))
    }

    /// A moment far finer than any grid the App uses, at the end of the date range: every reading
    /// and the Moon's uneven train still work it out. It overflowed with the arithmetic before
    /// step 14 (a crank-grid moment ~500 times finer trapped in `BackDials`).
    @Test func fineMomentsAtTheEndOfTheRangeDontOverflow() {
        let end = CalendarDate(year: CalendarDate.latestYear, month: 12, day: 31)!.moment.julianDay
        let moment = Moment(julianDay: end + Fraction(1, Int128(86_400_000) * 223 * 107_999))
        let options = ReconstructionOptions(dragonHand: true)
        _ = BackDials(at: moment, options: options)
        _ = FrontDials(at: moment, options: options)
        _ = LunarTable.pinDirection(at: moment, options: options)
    }

    @Test func doubleValueKeepsTheRemaindersDigits() {
        let f = Fraction(2_451_545) + Fraction(1, 86_400)
        #expect(f.doubleValue == 2_451_545 + 1.0 / 86_400)
    }
}
