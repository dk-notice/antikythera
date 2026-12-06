/// A moment in time, as a Julian day (UT): days since noon UT on 1 January 4713 BC (Julian
/// calendar), held exactly. The single input to everything Mechanism computes; it never reads the
/// clock itself (CLAUDE.md, "Time").
///
/// Midnight falls on a half day: 2000 January 1, 0h UT is Julian day 2451544.5.
public struct Moment: Sendable, Hashable, Comparable {
    public let julianDay: Fraction

    public init(julianDay: Fraction) {
        self.julianDay = julianDay
    }

    /// This moment moved by a number of days (negative: earlier).
    public func adding(days: Fraction) -> Moment {
        Moment(julianDay: julianDay + days)
    }

    public static func < (a: Moment, b: Moment) -> Bool {
        a.julianDay < b.julianDay
    }
}
