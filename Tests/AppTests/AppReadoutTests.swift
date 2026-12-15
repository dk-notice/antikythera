import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
import ModernSky

/// The readout's parts that need the App: Re-anchor's `Anchoring` and the clock's date. The rest
/// of the readout's tests are Mechanism's (`ReadoutTests`).
@Suite struct AppReadoutTests {
    func line(_ name: String, in text: String) -> String? {
        text.split(separator: "\n").first { $0.hasPrefix(name + ":") }.map(String.init)
    }

    /// Re-anchored, the Saros dial's glyphs give the dates the re-anchored dial means: each full
    /// or new moon in the "saros glyph" and "next saros glyph" lines falls on a real one, the
    /// Moon's mean elongation within 20° (about a day and a half: the equations of center the
    /// mean motions leave out) of 180° or 0° (ModernSky). Faithful, the same lines are a week off.
    @Test func reanchoredGlyphDatesFallOnRealFullAndNewMoons() throws {
        let moment = try #require(CalendarDate("2026-12-07T12:00")).moment
        let anchored = ReconstructionOptions(time: .reanchored(Anchoring.reanchor(at: moment)))
        func misses(_ options: ReconstructionOptions) throws -> [Double] {
            let text = Readout.text(at: moment, options: options)
            let lines = [line("saros glyph", in: text), line("next saros glyph", in: text)].compactMap { $0 }
            var found: [Double] = []
            for l in lines {
                for match in l.matches(of: /(full|new) moon (-?\d+-\d\d-\d\d) (\d\d:\d\d):\d\d UT/) {
                    let date = try #require(CalendarDate("\(match.2)T\(match.3)"))
                    let sky = SunAndMoon(julianDayUT: date.moment.julianDay.doubleValue)
                    let elongation = sky.meanMoonLongitude - sky.meanSunLongitude - (match.1 == "full" ? 180 : 0)
                    let off = (elongation.truncatingRemainder(dividingBy: 360) + 540).truncatingRemainder(dividingBy: 360) - 180
                    found.append(abs(off))
                }
            }
            return found
        }
        let anchoredMisses = try misses(anchored), faithfulMisses = try misses(.standard)
        #expect(!anchoredMisses.isEmpty)
        #expect(anchoredMisses.allSatisfy { $0 < 20 }, "\(anchoredMisses)")
        #expect(faithfulMisses.allSatisfy { $0 > 50 }, "\(faithfulMisses)")
    }

    /// The clock's date comes in as whole seconds of UT: 2000-01-01 12:00 UT is JD 2451545.
    @Test func systemDatesBecomeJulianDays() {
        let noon = Moment(Date(timeIntervalSince1970: 946_728_000))
        #expect(noon.julianDay == Fraction(2_451_545))
    }

    /// The App's `Anchoring` hands each of ModernSky's numbers to its own field of `Reanchor.Sky`:
    /// the re-anchor tests in MechanismTests build their `Reanchor` from a copy of it, so this
    /// checks the code the window runs (step 9b).
    @Test func anchoringCarriesEachOfModernSkysNumbersToItsField() throws {
        let moment = try #require(CalendarDate("1977-05-19")).moment
        let sky = Anchoring.reanchor(at: moment).sky
        let motion = SkyMotion(fromJulianDayUT: Epoch.moment.julianDay.doubleValue, toJulianDayUT: moment.julianDay.doubleValue)
        #expect(sky.meanSun == motion.meanSun)
        #expect(sky.meanMoon == motion.meanMoon)
        #expect(sky.moonAnomaly == motion.moonAnomaly)
        #expect(sky.ascendingNode == motion.ascendingNode)
        for name in Planet.Name.allCases {
            let body = try #require(PlanetOrbits.Body(rawValue: name.rawValue))
            let place = try #require(motion.planets[body])
            #expect(sky.planets[name]?.synodicAngle == place.synodicAngle, "\(name)")
            #expect(sky.planets[name]?.longitude == place.longitude, "\(name)")
        }
    }
}
