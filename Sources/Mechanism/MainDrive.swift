/// The main drive wheel b1's motion: one turn per 365¼ days [F2021-SI p.53], clockwise seen from
/// the front (the positive direction [F2021-SI §4.1.2]). Every other arbor will be driven from
/// it through exact ratios (`BackGearing`).
public enum MainDrive {
    /// Days for one turn of b1: the mean year of the mechanism's leap-day scheme.
    public static let daysPerTurn = Fraction(1461, 4)  // 365¼ days [F2021-SI p.53]

    /// Turns of b1 since the epoch, exactly; negative before it.
    public static func turns(at moment: Moment) -> Fraction {
        (moment.julianDay - Epoch.moment.julianDay) / daysPerTurn
    }

    /// b1's angle at `moment`, in radians clockwise seen from the front, in 0 ..< 2π. Zero at the
    /// epoch (chosen: not published, step 1; step 3b sets b1's angle against the zodiac). The
    /// whole turns are taken off exactly first, so the angle is as precise in 500 BC as at the
    /// epoch.
    public static func angle(at moment: Moment) -> Double {
        let angle = turns(at: moment).fractionalPart.doubleValue * 2 * .pi
        // A part of a turn within about 1e-16 of a whole one rounds up to it as a double.
        return angle < 2 * .pi ? angle : 0
    }
}
