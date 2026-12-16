import Mechanism
import ModernSky

/// Re-anchoring for a chosen date, for the web (step 77a): the App's `Anchoring`, copied. The
/// architecture allows no shared copy (Mechanism never imports ModernSky, ModernSky imports no
/// module, and the App can't import WebCore), so the two are held equal by the stored readouts:
/// `Web/core/readouts.txt`'s re-anchored cases come from the App's and are checked against this
/// one in WebAssembly (`Web/core/check.mjs`). A change to either is made to both. The years an
/// anchor may fall in, and the refusal's words, are Mechanism's (`Reanchor.years`), shared.
enum Anchoring {
    /// The years an anchor may fall in (`Reanchor.years`, shared with the App).
    static let years = Reanchor.years

    /// Why a date can't be an anchor, or nil if it can, worded as the App's.
    static func refusal(for date: CalendarDate) -> Refusal? {
        years.contains(date.year) ? nil : Refusal(Reanchor.yearsRefusal)
    }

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
