import Foundation

/// The mean Sun and the mean Moon by modern theory: where each would be if it moved evenly, as
/// the mechanism's gearing makes them move. Polynomials in T, Julian centuries of TT from J2000
/// (`DeltaT.centuriesTT`), referred to the mean equinox of date [M1998 ch.25, ch.47].
///
/// Each value is left unwrapped (thousands of turns from J2000), so the difference between two
/// moments is the motion between them, whole turns included.
public struct SunAndMoon: Sendable, Equatable {
    /// The Sun's mean longitude, degrees [M1998 ch.25, eq. 25.2].
    public let meanSunLongitude: Double
    /// The Moon's mean longitude, degrees [M1998 ch.47, eq. 47.1].
    public let meanMoonLongitude: Double
    /// The Moon's mean anomaly, degrees from perigee [M1998 ch.47, eq. 47.4].
    public let moonAnomaly: Double
    /// The longitude of the Moon's mean ascending node, degrees [M1998 ch.47, eq. 47.7].
    public let ascendingNode: Double

    /// The mean Sun and Moon at a moment given as a Julian day in UT.
    public init(julianDayUT: Double) {
        let t = DeltaT.centuriesTT(julianDayUT: julianDayUT)
        let t2 = t * t, t3 = t2 * t, t4 = t3 * t
        meanSunLongitude = 280.46646 + 36000.76983 * t + 0.0003032 * t2  // [M1998 eq. 25.2]
        meanMoonLongitude = 218.3164477 + 481267.88123421 * t - 0.0015786 * t2 + t3 / 538_841 - t4 / 65_194_000  // [M1998 eq. 47.1]
        moonAnomaly = 134.9633964 + 477198.8675055 * t + 0.0087414 * t2 + t3 / 69_699 - t4 / 14_712_000  // [M1998 eq. 47.4]
        ascendingNode = 125.0445479 - 1934.1362891 * t + 0.0020754 * t2 + t3 / 467_441 - t4 / 60_616_000  // [M1998 eq. 47.7]
    }
}
