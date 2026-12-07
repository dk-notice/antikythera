import Foundation

/// The real sky's motion between two moments and the planets' places at the second: what
/// re-anchoring the mechanism needs (Mechanism's `Reanchor.Sky`). Motions in degrees, unwrapped.
public struct SkyMotion: Sendable {
    public let meanSun: Double
    public let meanMoon: Double
    public let moonAnomaly: Double
    public let ascendingNode: Double
    /// Each planet's synodic angle and geocentric longitude of date at the second moment.
    public let planets: [PlanetOrbits.Body: (synodicAngle: Double, longitude: Double)]

    /// From one moment to another, each a Julian day in UT.
    public init(fromJulianDayUT start: Double, toJulianDayUT end: Double) {
        let a = SunAndMoon(julianDayUT: start), b = SunAndMoon(julianDayUT: end)
        meanSun = b.meanSunLongitude - a.meanSunLongitude
        meanMoon = b.meanMoonLongitude - a.meanMoonLongitude
        moonAnomaly = b.moonAnomaly - a.moonAnomaly
        ascendingNode = b.ascendingNode - a.ascendingNode
        planets = Dictionary(uniqueKeysWithValues: PlanetOrbits.Body.allCases.filter { $0 != .earth }.map {
            ($0, (PlanetOrbits.synodicAngle($0, julianDayUT: end), PlanetOrbits.geocentricLongitude($0, julianDayUT: end)))
        })
    }
}
