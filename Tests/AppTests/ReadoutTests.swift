import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
import ModernSky

/// What `--readout` and the control channel's `readout` print.
@Suite struct ReadoutTests {
    func line(_ name: String, in text: String) -> String? {
        text.split(separator: "\n").first { $0.hasPrefix(name + ":") }.map(String.init)
    }

    @Test func epochReadsAsTheFirstFullMoonWithTheDatePointerOnTheMeanSun() throws {
        let text = Readout.text(at: try #require(CalendarDate("-204-05-12T13:21")).moment)
        #expect(line("date", in: text) == "date: -0204-05-12 13:21:00 UT (Julian calendar, 205 BC)")
        #expect(line("julian day", in: text) == "julian day: 1646679.05625")
        #expect(line("b1 angle", in: text) == "b1 angle: 16.5300° clockwise from the front")
        #expect(line("mean sun longitude", in: text) == "mean sun longitude: 46.5300°")
        #expect(line("saros", in: text) == "saros: cell 1 of 223, 0.4473 through")
        #expect(line("moon longitude", in: text) == "moon longitude: 226.5300° (mean 226.5300°, pin-and-slot +0.0000°)")
        #expect(line("moon phase", in: text) == "moon phase: 180.0000° (full)")
        #expect(line("moon phase gearing", in: text) == "moon phase gearing: 2021 differential")
        #expect(line("true sun longitude", in: text)?.hasPrefix("true sun longitude: 47.2765° (mean 46.5300°, eccentre +0.7465°") == true)
        // Thoth 1 fell on 14 October 206 BC, 211 days before, counted from Nabonassar [Almagest III.7].
        #expect(line("egyptian date", in: text)?.hasPrefix("egyptian date: Pharmouthi 2 (the Date pointer ") == true)
        #expect(line("calendar ring", in: text)?.hasSuffix("; leap step automatic") == true)
        // e1 is fixed to its arbor at 0 at the epoch (`LunarTable`).
        let train = try #require(line("moon train", in: text))
        #expect(train.hasPrefix("moon train: k1 ") && train.contains(", e1 0.0000°, b3 ") && train.hasSuffix("° clockwise from the front"))
    }

    /// Three quarters of an hour into Metonic year 1, every back dial reads its first division by
    /// name, except the Games dial: its year 1 begins a month later, at its tilted divider.
    /// Just before b1 completes a turn its angle reads 359.9999°, never 360.0000°: angles are cut
    /// like the dials, not rounded (an outside review found "b1 angle: 360.0000°" here).
    @Test func anglesJustBelowAWholeTurnNeverRead360() throws {
        let text = Readout.text(at: try #require(CalendarDate("-204-04-25T18:50:40")).moment)
        #expect(line("b1 angle", in: text)?.contains("359.9999°") == true, "\(line("b1 angle", in: text) ?? "")")
        #expect(!text.contains("360.0000"))
    }

    /// Under Carman & Di Cocco's gearing the phase line always gives the elongation beside the
    /// phase, at an exact full moon too, where the two agree.
    @Test func carmanDiCoccosPhaseAlwaysGivesTheElongation() throws {
        let options = ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19)))
        let text = Readout.text(at: try #require(CalendarDate("-204-05-12T13:21")).moment, options: options)
        #expect(line("moon phase", in: text)?.contains("; elongation") == true)
        #expect(line("moon phase", in: Readout.text(at: Epoch.moment))?.contains("elongation") == false)
    }

    @Test func metonicYearOneReadsByName() throws {
        let text = Readout.text(at: try #require(CalendarDate("-204-08-25T12:00")).moment)
        #expect(line("metonic", in: text) == "metonic: year 1, month I Phoinikaios; cell 1 of 235, 0.0010 through")
        #expect(line("metonic day", in: text) == "metonic day: 2 of Phoinikaios (a 29-day month, day 1 skipped)")
        let kraneios = Readout.text(at: try #require(CalendarDate("-204-10-08T12:00")).moment)
        #expect(line("metonic day", in: kraneios)?.hasSuffix(" of Kraneios (a 30-day month)") == true)
        #expect(line("games", in: text)?.hasPrefix("games: year 4, Nemea and Halieia; ") == true)
        #expect(line("callippic", in: text)?.hasPrefix("callippic: period 1 of 4 (19 years each); ") == true)
        #expect(line("exeligmos", in: text)?.hasPrefix("exeligmos: sector 1 of 3, add 0 hours; ") == true)
    }

    /// Under the manual reset, last done as Metonic year 1 began, the Saros pointer is stopped at
    /// the outer end once its cycle (from the epoch) has ended, while the Metonic one runs on to
    /// the end of its 19 years; then both are stopped. Automatic says so and reads as before.
    @Test func theReadoutSaysWhichPointersNeedAReset() throws {
        let reset = try #require(CalendarDate("-204-08-25T12:00")).moment
        let options = ReconstructionOptions(pointerReset: .manual(lastReset: reset))
        let saros = Readout.text(at: try #require(CalendarDate("-186-07-01")).moment, options: options)
        #expect(line("pointer reset", in: saros) == "pointer reset: manual, last reset -0204-08-25 12:00:00 UT")
        #expect(line("saros", in: saros) == "saros: cell 223 of 223, 1.0000 through; reset needed, stopped at the outer end of the slot")
        #expect(line("metonic", in: saros)?.contains("reset needed") == false)
        #expect(line("saros glyph", in: saros) == "saros glyph: none until the pointer is reset")
        #expect(line("next saros glyph", in: saros) == "next saros glyph: none until the pointer is reset")
        let both = Readout.text(at: try #require(CalendarDate("-185-09-01")).moment, options: options)
        #expect(line("metonic", in: both) == "metonic: year 19, month XII Apellaios; cell 235 of 235, 1.0000 through; reset needed, stopped at the outer end of the slot")
        #expect(line("metonic day", in: both) == "metonic day: none until the pointer is reset")
        let before = Readout.text(at: try #require(CalendarDate("-210-01-01")).moment, options: options)
        #expect(line("metonic", in: before)?.hasSuffix("cell 1 of 235, 0.0000 through; reset needed, stopped at the inner end of the slot") == true)
        let automatic = Readout.text(at: try #require(CalendarDate("-185-09-01")).moment)
        #expect(line("pointer reset", in: automatic) == "pointer reset: automatic")
        #expect(!automatic.contains("reset needed"))
    }

    /// At the epoch the pointer is in cell 1, which has no glyph; the next is cell 2's lunar Α1,
    /// a month later. At the synchronizing lunar eclipse, 208 BC February 16, the pointer is in
    /// cell 184 of the cycle before, whose glyph predicts both kinds [F2014].
    @Test func theReadoutNamesThisCellsGlyphAndTheNext() throws {
        let epoch = Readout.text(at: try #require(CalendarDate("-204-05-12T13:21")).moment)
        #expect(line("saros glyph", in: epoch) == "saros glyph: none")
        let next = try #require(line("next saros glyph", in: epoch))
        #expect(next.hasPrefix("next saros glyph: Σ Α1 in cell 2: full moon -0204-06-1"), "\(next)")
        let eclipse = Readout.text(at: try #require(CalendarDate("-207-02-16T19:14")).moment)
        let glyph = try #require(line("saros glyph", in: eclipse))
        #expect(glyph.hasPrefix("saros glyph: Σ Η Σ2 in cell 184: full moon -0207-02-16 "), "\(glyph)")
        #expect(glyph.contains(", new moon -0207-03-0"), "\(glyph)")
    }

    /// Past cell 223 the next glyph is cell 2's, in the next Saros cycle: 223 months later.
    @Test func theNextGlyphAfterTheLastCellIsInTheNextCycle() {
        let lastCell = EclipseGlyphs.fullMoon(inCell: 223, cycle: 0)
        #expect(Readout.nextGlyph(after: 223, at: lastCell) == Readout.glyphLine(EclipseGlyphs.all[0], cycle: 1))
    }

    /// `--glyphs` lists all 51, each with its dates in the cycle running at the date.
    @Test func glyphsListsEveryGlyphWithItsDates() throws {
        let lines = Readout.glyphs(at: try #require(CalendarDate("-194-05-21")).moment).split(separator: "\n")
        #expect(lines.count == 52)
        #expect(lines[0].hasPrefix("saros cycle 0 (0 holds the epoch); cell 1's full moon -0204-05-12 13:21:00 UT, 205 BC; 51 glyphs"))
        #expect(lines.contains { $0.hasPrefix("Σ Η Ζ2 in cell 125: full moon -0194-05-2") })
    }

    /// A small negative correction keeps its sign, and a vanishing one reads +0.0000.
    @Test func correctionsKeepTheirSign() {
        #expect(Readout.signed(-6.54321) == "-6.5432")
        #expect(Readout.signed(-0.00001) == "+0.0000")
        #expect(Readout.angle(359.999_999) == "359.9999")
    }

    /// At the epoch every planet reads where it was in the sky [JPL] (`Planet.Calibration`), the
    /// Dragon Hand only when fitted.
    @Test func epochReadsThePlanetsWhereTheyWere() throws {
        let epoch = try #require(CalendarDate("-204-05-12T13:21")).moment
        let text = Readout.text(at: epoch)
        #expect(line("venus", in: text)?.hasPrefix("venus: 91.73") == true)
        #expect(line("saturn", in: text)?.hasPrefix("saturn: 88.86") == true)
        #expect(line("planet calibration", in: text) == "planet calibration: at the epoch, pin gears to the nearest whole tooth")
        #expect(line("dragon hand", in: text) == "dragon hand: ascending node 266.0815°, descending 86.0815° (hypothetical)")
        #expect(line("time", in: text) == "time: faithful")
        let off = Readout.text(at: epoch, options: ReconstructionOptions(dragonHand: false))
        #expect(line("dragon hand", in: off) == "dragon hand: off")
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

    /// A quarter of 365¼ days is 91 days 7½ hours after the epoch.
    @Test func aQuarterYearLaterB1HasTurnedAnother90Degrees() throws {
        let text = Readout.text(at: try #require(CalendarDate("-204-08-11T20:51")).moment)
        #expect(line("b1 turns since epoch", in: text) == "b1 turns since epoch: 0.250000")
        #expect(line("b1 angle", in: text) == "b1 angle: 106.5300° clockwise from the front")
    }

    /// A pointer a moment before the end of its cell reads 0.9999 through it, not 1.0000: the
    /// readout cuts decimals rather than rounding them, so it never names the wrong cell's end.
    @Test func cellsReadUpToButNotPastTheirEnd() {
        #expect(Readout.cell(Fraction(234) + Fraction(99_999, 100_000), of: 235) == "cell 235 of 235, 0.9999 through")
        #expect(Readout.decimal(Fraction(-1, 3), places: 2) == "-0.34")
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
