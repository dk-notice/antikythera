import Mechanism
import ModernSky

/// Re-anchoring for a chosen date: the real sky's motion since the epoch and the planets' places
/// that day, from ModernSky, handed to Mechanism's `Reanchor`. No astronomy of its own (CLAUDE.md,
/// "Architecture"): it only carries numbers across, so Mechanism never sees a modern formula.
enum Anchoring {
    static func reanchor(at moment: Moment) -> Reanchor {
        let motion = SkyMotion(fromJulianDayUT: Epoch.moment.julianDay.doubleValue, toJulianDayUT: moment.julianDay.doubleValue)
        let planets = Dictionary(uniqueKeysWithValues: Planet.Name.allCases.map { name in
            let place = motion.planets[PlanetOrbits.Body(rawValue: name.rawValue)!]!
            return (name, Planet.Calibration.Place(synodicAngle: place.synodicAngle, longitude: place.longitude))
        })
        return Reanchor(at: moment, sky: Reanchor.Sky(meanSun: motion.meanSun, meanMoon: motion.meanMoon,
                                                      moonAnomaly: motion.moonAnomaly, ascendingNode: motion.ascendingNode,
                                                      planets: planets))
    }
}
