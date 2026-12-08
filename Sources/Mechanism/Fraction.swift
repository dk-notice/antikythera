/// An exact rational number, numerator over a positive denominator, always in lowest terms.
///
/// Every gear train's ratio and every moment is held this way, with 128-bit integers, so no dial
/// can drift from the gearing through rounding (CLAUDE.md, "Exact arithmetic"). Turned into a
/// `Double` only at the very end, after the whole turns have been taken off. Arithmetic that
/// overflows 128 bits traps rather than giving a wrong answer.
public struct Fraction: Sendable, Hashable, Comparable, CustomStringConvertible {
    public let numerator: Int128
    public let denominator: Int128

    public init(_ numerator: Int128, _ denominator: Int128 = 1) {
        precondition(denominator != 0, "Fraction: zero denominator")
        let sign: Int128 = denominator < 0 ? -1 : 1
        let divisor = Self.gcd(numerator, denominator)
        self.numerator = sign * numerator / divisor
        self.denominator = sign * denominator / divisor
    }

    public init(_ value: Int) {
        self.init(Int128(value))
    }

    static func gcd(_ a: Int128, _ b: Int128) -> Int128 {
        var (x, y) = (a.magnitude, b.magnitude)
        while y != 0 { (x, y) = (y, x % y) }
        return x == 0 ? 1 : Int128(x)
    }

    /// The largest whole number not above this one (rounds towards minus infinity, so −1/4 → −1).
    public var floor: Int128 {
        let q = numerator / denominator
        return numerator % denominator < 0 ? q - 1 : q
    }

    /// What is left after `floor`: always in 0 ..< 1, also for negative numbers.
    public var fractionalPart: Fraction {
        self - Fraction(floor)
    }

    /// What is left after taking off whole multiples of `divisor` (positive): always in
    /// 0 ..< divisor, also for negative numbers. A dial's reading, given its count of cells.
    public func modulo(_ divisor: Fraction) -> Fraction {
        precondition(divisor > Fraction(0), "Fraction.modulo: divisor must be positive")
        return self - divisor * Fraction((self / divisor).floor)
    }

    public var doubleValue: Double {
        // Whole part and remainder apart, so a large numerator doesn't lose the remainder's digits.
        Double(floor) + Double(numerator - floor * denominator) / Double(denominator)
    }

    public var description: String {
        denominator == 1 ? "\(numerator)" : "\(numerator)/\(denominator)"
    }

    // Each operation divides out common factors before multiplying (Knuth, TAOCP vol. 2,
    // §4.5.1), so the intermediate products stay near the size of the result. Multiplying the
    // full denominators first overflowed 128 bits for moments only ~500 times finer than the
    // crank's grid (fresh-eyes review, step 14).

    public static func + (a: Fraction, b: Fraction) -> Fraction {
        let g = gcd(a.denominator, b.denominator)
        return Fraction(a.numerator * (b.denominator / g) + b.numerator * (a.denominator / g), a.denominator / g * b.denominator)
    }

    public static func - (a: Fraction, b: Fraction) -> Fraction {
        a + -b
    }

    public static func * (a: Fraction, b: Fraction) -> Fraction {
        let g1 = gcd(a.numerator, b.denominator), g2 = gcd(b.numerator, a.denominator)
        return Fraction((a.numerator / g1) * (b.numerator / g2), (a.denominator / g2) * (b.denominator / g1))
    }

    public static func / (a: Fraction, b: Fraction) -> Fraction {
        precondition(b.numerator != 0, "Fraction: division by zero")
        return a * Fraction(b.denominator, b.numerator)
    }

    public static prefix func - (a: Fraction) -> Fraction {
        Fraction(-a.numerator, a.denominator)
    }

    public static func < (a: Fraction, b: Fraction) -> Bool {
        let g = gcd(a.denominator, b.denominator)
        return a.numerator * (b.denominator / g) < b.numerator * (a.denominator / g)
    }
}
