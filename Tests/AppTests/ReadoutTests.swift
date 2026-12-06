import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism

/// What `--readout` and the control channel's `readout` print.
@Suite struct ReadoutTests {
    func line(_ name: String, in text: String) -> String? {
        text.split(separator: "\n").first { $0.hasPrefix(name + ":") }.map(String.init)
    }

    @Test func epochReadsAsTheFirstFullMoonWithB1AtZero() throws {
        let text = Readout.text(at: try #require(CalendarDate("-204-05-12T13:21")).moment)
        #expect(line("date", in: text) == "date: -0204-05-12 13:21:00 UT (Julian calendar, 205 BC)")
        #expect(line("julian day", in: text) == "julian day: 1646679.05625")
        #expect(line("b1 angle", in: text) == "b1 angle: 0.0000° clockwise from the front")
        #expect(line("mean sun longitude", in: text) == "mean sun longitude: 46.5300°")
        #expect(line("saros", in: text) == "saros: cell 1 of 223, 0.4473 through")
    }

    /// A quarter of 365¼ days is 91 days 7½ hours after the epoch.
    @Test func aQuarterYearLaterB1HasTurned90Degrees() throws {
        let text = Readout.text(at: try #require(CalendarDate("-204-08-11T20:51")).moment)
        #expect(line("b1 turns since epoch", in: text) == "b1 turns since epoch: 0.250000")
        #expect(line("b1 angle", in: text) == "b1 angle: 90.0000° clockwise from the front")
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
