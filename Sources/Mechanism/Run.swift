/// Running on by itself at a steady speed, forwards or backwards: the speeds offered and the
/// moment a run has reached. The moment is worked out afresh from where the run started and how
/// long it has been going, never by adding a step each frame, so a long run can't drift from the
/// gearing (CLAUDE.md, "Exact arithmetic"). Whoever runs it reads the clock and passes the time
/// gone by: Mechanism never reads it.
public enum Run {
    /// The fastest speed allowed either way: ten years a second, so a frame at 120 frames a second
    /// still moves b1 by less than a third of a turn and the gears can be followed.
    public static let fastest = Fraction(36_525, 10)  // chosen: not published (step 8a)

    /// The speeds the control bar offers, slowest first, with their names.
    public static let presets: [(name: String, daysPerSecond: Fraction)] = [
        ("1 hour a second", Fraction(1, 24)),
        ("1 day a second", Fraction(1)),
        ("1 week a second", Fraction(7)),
        ("30 days a second", Fraction(30)),
        ("1 year a second (b1 turns once a second)", Fraction(1461, 4)),
    ]

    /// The moment a run from `start` at `daysPerSecond` reaches after `milliseconds` of our time,
    /// rounded to the nearest millisecond of the mechanism's. Rounding once here, from the start,
    /// adds nothing up; it keeps every moment a run shows on one grid, so its denominator can't
    /// grow from run to run (a speed such as 1/9999999967 would otherwise carry into the next
    /// run's start) until Mechanism's 128-bit fractions overflow.
    public static func moment(from start: Moment, daysPerSecond: Fraction, milliseconds: Int128) -> Moment {
        let reached = start.julianDay + daysPerSecond * Fraction(milliseconds, 1000)
        let perDay: Int128 = 86_400_000
        return Moment(julianDay: Fraction((reached * Fraction(perDay) + Fraction(1, 2)).floor, perDay))
    }
}
