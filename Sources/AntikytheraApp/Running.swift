import Mechanism

/// The window running on by itself at a steady speed, forwards or backwards. The moment shown is
/// worked out afresh each time from where the run started and how long it has been going, never
/// by adding a step each frame, so a long run can't drift from the gearing (CLAUDE.md, "Exact
/// arithmetic").
struct Running: Equatable {
    /// Where the run started.
    let from: Moment
    /// When it started, on the app's monotonic clock.
    let startedAt: ContinuousClock.Instant
    /// Days of the mechanism's time per second of ours; negative runs backwards.
    let daysPerSecond: Fraction

    /// The fastest speed allowed either way: ten years a second, so a frame at 120 frames a second
    /// still moves b1 by less than a third of a turn and the gears can be followed.
    static let fastest = Fraction(36_525, 10)  // chosen: not published (step 8a)

    /// The speeds the window's control bar offers, slowest first, with their names.
    static let presets: [(name: String, daysPerSecond: Fraction)] = [
        ("1 hour a second", Fraction(1, 24)),
        ("1 day a second", Fraction(1)),
        ("1 week a second", Fraction(7)),
        ("30 days a second", Fraction(30)),
        ("1 year a second (b1 turns once a second)", Fraction(1461, 4)),
    ]

    /// The moment the run has reached at `instant`, timed to the millisecond of our time and
    /// rounded to the nearest millisecond of the mechanism's. Rounding once here, from the start,
    /// adds nothing up; it keeps every moment a run shows on one grid, so its denominator can't
    /// grow from run to run (a speed such as 1/9999999967 would otherwise carry into the next
    /// run's start) until Mechanism's 128-bit fractions overflow.
    func moment(at instant: ContinuousClock.Instant) -> Moment {
        let elapsed = startedAt.duration(to: instant).components
        let milliseconds = Int128(elapsed.seconds) * 1000 + Int128(elapsed.attoseconds / 1_000_000_000_000_000)
        let reached = from.julianDay + daysPerSecond * Fraction(milliseconds, 1000)
        let perDay: Int128 = 86_400_000
        return Moment(julianDay: Fraction((reached * Fraction(perDay) + Fraction(1, 2)).floor, perDay))
    }

    /// A speed as typed: a whole number, a decimal (`0.5`) or a fraction (`1/24`), in days a
    /// second, not zero and at most `fastest` either way. Nil otherwise. Decimals are read exactly,
    /// not through floating point.
    static func speed(_ text: String) -> Fraction? {
        var value: Fraction?
        let negative = text.hasPrefix("-")
        let digits = negative ? String(text.dropFirst()) : text
        let isDigits = { (s: Substring) in !s.isEmpty && s.count <= 12 && s.allSatisfy { $0.isASCII && $0.isNumber } }
        let fraction = digits.split(separator: "/", omittingEmptySubsequences: false)
        let decimal = digits.split(separator: ".", omittingEmptySubsequences: false)
        if fraction.count == 2, isDigits(fraction[0]), isDigits(fraction[1]), let n = Int128(fraction[0]),
           let d = Int128(fraction[1]), d != 0 {
            value = Fraction(n, d)
        } else if decimal.count == 2, isDigits(decimal[0]), isDigits(decimal[1]), let whole = Int128(decimal[0]),
                  let part = Int128(decimal[1]) {
            var scale: Int128 = 1
            for _ in decimal[1] { scale *= 10 }
            value = Fraction(whole * scale + part, scale)
        } else if decimal.count == 1, isDigits(decimal[0]), let whole = Int128(decimal[0]) {
            value = Fraction(whole)
        }
        guard let value, value != Fraction(0), !(Running.fastest < value) else { return nil }
        return negative ? -value : value
    }

}
