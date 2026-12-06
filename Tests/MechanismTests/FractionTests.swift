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
    @Test func doubleValueKeepsTheRemaindersDigits() {
        let f = Fraction(2_451_545) + Fraction(1, 86_400)
        #expect(f.doubleValue == 2_451_545 + 1.0 / 86_400)
    }
}
