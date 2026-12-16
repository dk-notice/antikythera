import Mechanism
import Scene
import Testing
@testable import WebCore

/// The web viewer's date and its moves (`ShownMoment`): each must land where the Mac's command
/// of the same name lands (`Viewer.perform`, checked through the control channel in
/// `ControlChannelTests`), and a refused move must leave the date as it was.
@Suite struct ShownMomentTests {
    @Test func readsBothFormsAndRefusesTheRest() throws {
        var shown = ShownMoment()
        try shown.show("2026-12-14T18:30")
        #expect(shown.moment == CalendarDate("2026-12-14T18:30")!.moment)
        try shown.show("205 BC May 12 13:21")
        #expect(shown.moment == CalendarDate("-204-05-12T13:21")!.moment)
        for bad in ["", "yesterday", "-4713-12-31", "1000000-01-01"] {
            #expect(throws: Refusal.self, "\(bad)") { try shown.show(bad) }
            #expect(shown.moment == CalendarDate("-204-05-12T13:21")!.moment, "\(bad)")
        }
    }

    /// Days add exactly; months and years keep the day and time, as `CalendarDate.adding` does
    /// for the Mac's `step`. Past either end is refused with the Mac's words.
    @Test func stepsAsTheMacsStepCommand() throws {
        var shown = ShownMoment(CalendarDate("2026-01-31T06:00")!.moment)
        try shown.step(count: 1, unit: 1)
        #expect(CalendarDate(shown.moment) == CalendarDate("2026-01-31T06:00")!.adding(months: 1))
        try shown.step(count: -2, unit: 2)
        #expect(CalendarDate(shown.moment) == CalendarDate("2026-01-31T06:00")!.adding(months: 1)!.adding(months: -24))
        let before = shown.moment
        try shown.step(count: -3, unit: 0)
        #expect(shown.moment == before.adding(days: Fraction(-3)))

        var atEnd = ShownMoment(ShownDates.latest)
        #expect { try atEnd.step(count: 1, unit: 2) } throws: { ($0 as? Refusal)?.reason.hasPrefix("after 999999-12-31") == true }
        #expect { try atEnd.step(count: 1, unit: 0) } throws: { ($0 as? Refusal)?.reason.hasPrefix("after 999999-12-31") == true }
        #expect(atEnd.moment == ShownDates.latest)
        for (count, unit) in [(Int32(0), Int32(0)), (100_001, 0), (1, 3), (1, -1)] {
            #expect(throws: Refusal.self, "\(count) \(unit)") { try atEnd.step(count: count, unit: unit) }
        }
    }

    /// One turn from the epoch reaches what the Mac's `crank 1` answers there
    /// (docs/features/crank.md), and a quarter turn back is `Crank.moment`'s.
    @Test func cranksAsTheMacsCrankCommand() throws {
        var shown = ShownMoment()
        try shown.crank(numerator: 1, denominator: 1)
        #expect(CalendarDate(shown.moment).description == "-0204-07-30 04:12:07")
        let before = shown.moment
        try shown.crank(numerator: -1, denominator: 4)
        #expect(shown.moment == Crank.moment(before, turnedBy: Fraction(-1, 4)))
        for (numerator, denominator) in [(Int32(0), Int32(1)), (1, 0), (1, -4), (100_001, 1)] {
            #expect(throws: Refusal.self, "\(numerator)/\(denominator)") {
                try shown.crank(numerator: numerator, denominator: denominator)
            }
        }
        #expect(shown.moment == Crank.moment(before, turnedBy: Fraction(-1, 4)))
    }

    /// The page's clock, taken to the whole second as the Mac's `Moment(Date)` takes it.
    @Test func takesThePagesClockToTheSecond() throws {
        var shown = ShownMoment()
        try shown.now(unixMilliseconds: 1999.9)
        #expect(CalendarDate(shown.moment).description == "1970-01-01 00:00:01")
        try shown.now(unixMilliseconds: 1_765_000_000_000)
        #expect(shown.moment == Moment(julianDay: Fraction(4_881_175, 2) + Fraction(1_765_000_000, 86_400)))
        for bad in [Double.nan, .infinity, 1e18] {
            #expect(throws: Refusal.self, "\(bad)") { try shown.now(unixMilliseconds: bad) }
        }
    }

    /// Two and a half seconds at a year a second backwards: exactly 2.5 × 365¼ days earlier,
    /// from where the run started, however often it is asked; and it stops at the earliest date.
    @Test func runsFromItsStartAndStopsAtTheEnds() throws {
        var shown = ShownMoment()
        shown.startRun()
        #expect(try !shown.run(milliseconds: 1000, numerator: -1461, denominator: 4))
        #expect(try !shown.run(milliseconds: 2500, numerator: -1461, denominator: 4))
        #expect(shown.moment == Epoch.moment.adding(days: -Fraction(1461 * 5, 8)))

        var early = ShownMoment(ShownDates.earliest.adding(days: Fraction(1)))
        early.startRun()
        #expect(try early.run(milliseconds: 1000, numerator: -7, denominator: 1))
        #expect(early.moment == ShownDates.earliest)
        for (milliseconds, numerator, denominator) in [(-1.0, Int32(1), Int32(1)), (.nan, 1, 1), (1, 0, 1), (1, 1, 0), (1, 36_526, 10)] {
            #expect(throws: Refusal.self, "\(milliseconds) \(numerator)/\(denominator)") {
                try early.run(milliseconds: milliseconds, numerator: numerator, denominator: denominator)
            }
        }
    }

    /// The lines the page shows: the date field's text, the label above the bar, b1's and a1's
    /// angles, and whether a run stopped.
    @Test func writesWhatThePageShows() {
        let lines = ShownMoment().text(stopped: true).split(separator: "\n").map(String.init)
        #expect(lines.count == 5)
        #expect(lines[0] == "205 BC May 12 13:21:00")
        #expect(lines[1] == "-0204-05-12 13:21:00 UT · 205 BC")
        #expect(Double(lines[2]) == MainDrive.angle(at: Epoch.moment))
        #expect(Double(lines[3]) == Crank.angle(at: Epoch.moment))
        #expect(lines[4] == "1")
    }

    /// A notable moment moves to what `NotableMoment` finds with the settings given, and its list
    /// names each event's day; an unknown name, or none to be found, leaves the date.
    @Test func notableMomentsMoveAsMechanismFindsThem() throws {
        let start = CalendarDate("2026-12-15")!.moment
        var shown = ShownMoment(start)
        try shown.notable("lunar-eclipse", options: .standard)
        #expect(shown.moment == NotableMoment.lunarEclipse.next(after: start))
        #expect(shown.moments(options: .standard).split(separator: "\n").count == MomentLine.all.count)
        let marsLine = ShownMoment(start).moments(options: .standard).split(separator: "\n").first { $0.hasPrefix("mars-retrograde\t") }
        let mars = try #require(NotableMoment.marsRetrograde.event(after: start))
        #expect(marsLine == "mars-retrograde\tMars turns retrograde\t\(Readings.day(mars))\t1\tmoment mars-retrograde|view front|run 7")
        let before = shown.moment
        #expect(throws: Refusal.self) { try shown.notable("sirius", options: .standard) }
        let stopped = ReconstructionOptions(pointerReset: .manual(lastReset: Epoch.moment))
        #expect { try shown.notable("solar-eclipse", options: stopped) } throws: {
            ($0 as? Refusal)?.reason == "None until the pointer is reset"
        }
        #expect(shown.moment == before)
    }
}
