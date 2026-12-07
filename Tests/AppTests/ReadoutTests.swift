import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism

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
        // e1 is fixed to its arbor at 0 at the epoch (`LunarTable`).
        let train = try #require(line("moon train", in: text))
        #expect(train.hasPrefix("moon train: k1 ") && train.contains(", e1 0.0000°, b3 ") && train.hasSuffix("° clockwise from the front"))
    }

    /// Three quarters of an hour into Metonic year 1, every back dial reads its first division by
    /// name, except the Games dial: its year 1 begins a month later, at its tilted divider.
    @Test func metonicYearOneReadsByName() throws {
        let text = Readout.text(at: try #require(CalendarDate("-204-08-25T12:00")).moment)
        #expect(line("metonic", in: text) == "metonic: year 1, month I Phoinikaios; cell 1 of 235, 0.0010 through")
        #expect(line("games", in: text)?.hasPrefix("games: year 4, Nemea and Halieia; ") == true)
        #expect(line("callippic", in: text)?.hasPrefix("callippic: period 1 of 4 (19 years each); ") == true)
        #expect(line("exeligmos", in: text)?.hasPrefix("exeligmos: sector 1 of 3, add 0 hours; ") == true)
    }

    /// A small negative correction keeps its sign, and a vanishing one reads +0.0000.
    @Test func correctionsKeepTheirSign() {
        #expect(Readout.signed(-6.54321) == "-6.5432")
        #expect(Readout.signed(-0.00001) == "+0.0000")
        #expect(Readout.angle(359.999_999) == "359.9999")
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
}
