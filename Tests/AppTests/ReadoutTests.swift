import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism

/// What `--readout` and the control channel's `readout` print.
@Suite struct ReadoutTests {
    func line(_ name: String, in text: String) -> String? {
        text.split(separator: "\n").first { $0.hasPrefix(name + ":") }.map(String.init)
    }

    @Test func epochReadsAsMay12Of205BCWithB1AtZero() throws {
        let text = Readout.text(at: try #require(CalendarDate("-204-05-12")).moment)
        #expect(line("date", in: text) == "date: -0204-05-12 00:00:00 UT (Julian calendar, 205 BC)")
        #expect(line("julian day", in: text) == "julian day: 1646678.50000")
        #expect(line("b1 angle", in: text) == "b1 angle: 0.0000° clockwise from the front")
    }

    /// A quarter of 365¼ days is 91 days 7½ hours after the epoch.
    @Test func aQuarterYearLaterB1HasTurned90Degrees() throws {
        let text = Readout.text(at: try #require(CalendarDate("-204-08-11T07:30")).moment)
        #expect(line("b1 turns since epoch", in: text) == "b1 turns since epoch: 0.250000")
        #expect(line("b1 angle", in: text) == "b1 angle: 90.0000° clockwise from the front")
    }

    /// The clock's date comes in as whole seconds of UT: 2000-01-01 12:00 UT is JD 2451545.
    @Test func systemDatesBecomeJulianDays() {
        let noon = Moment(Date(timeIntervalSince1970: 946_728_000))
        #expect(noon.julianDay == Fraction(2_451_545))
    }
}
