import Testing
@testable import AntikytheraApp
import Mechanism

/// Dates as a person types them into the date field or the `date` command, both forms.
@Suite struct DateEntryTests {
    @Test func readsTheCommandLineAndTheHistoriansForms() throws {
        let epoch = try #require(CalendarDate("-204-05-12T13:21"))
        for text in ["-204-05-12T13:21", "205 BC May 12 13:21", "205 bc may 12 13:21", "May 12, 205 BC 13:21",
                     "BC 205 May 12 13:21", "205 BCE May 12 13:21", "  205 BC May 12 13:21  "] {
            #expect(DateEntry.parse(text) == epoch, "\(text)")
        }
        #expect(DateEntry.parse("AD 2026 Dec 6") == CalendarDate("2026-12-06"))
        #expect(DateEntry.parse("2026 December 6 18:30:15") == CalendarDate("2026-12-06T18:30:15"))
        #expect(DateEntry.parse("1 BC Jan 1") == CalendarDate("0-01-01"))   // 1 BC is year 0
        #expect(DateEntry.parse("AD 1 Jan 1") == CalendarDate("1-01-01"))
        #expect(DateEntry.parse("205 BC Feb 29") == CalendarDate("-204-02-29"))  // a Julian leap year
    }

    /// The date field shows the historians' form, and reads back what it shows.
    @Test func showsTheHistoriansFormAndReadsItBack() throws {
        let epoch = try #require(CalendarDate("-204-05-12T13:21"))
        #expect(DateEntry.text(epoch) == "205 BC May 12 13:21:00")
        let today = try #require(CalendarDate("2026-12-07T09:05:03"))
        #expect(DateEntry.text(today) == "AD 2026 Dec 7 09:05:03")
        for date in [epoch, today, try #require(CalendarDate("0-01-01")), try #require(CalendarDate("1582-10-15"))] {
            #expect(DateEntry.parse(DateEntry.text(date)) == date)
        }
    }

    /// Mistakes are refused rather than guessed at.
    @Test func refusesWhatIsNotADate() {
        for bad in ["", "205 BC", "205 BC Ma 12", "0 BC May 12", "205 BC AD May 12", "205 BC Mai 12",
                    "205 BC May 32", "206 BC Feb 29", "AD 1582 Oct 10", "205 BC May 12 25:00", "205 BC May 12 1:00",
                    "May 205 BC", "205 BC May 12 13", "5 May 12 BC", "12 March 30 BC", "BC May 12 205",
                    // A sign is not a digit, though `Int` reads "+5" as 5 (outside review, 2026-12-10).
                    "205 BC May 12 +5:+3", "205 BC May +6", "+205 BC May 12"] {
            #expect(DateEntry.parse(bad) == nil, "\(bad)")
        }
    }
}

/// Running on by itself: the speeds it takes, and the exact moment it reaches.
@Suite struct RunningTests {
    @Test func readsSpeedsExactly() {
        #expect(Running.speed("1") == Fraction(1))
        #expect(Running.speed("-0.5") == Fraction(-1, 2))
        #expect(Running.speed("1/24") == Fraction(1, 24))
        #expect(Running.speed("365.25") == Fraction(1461, 4))
        #expect(Running.speed("3652.5") == Running.fastest)
        #expect(Running.speed("-3652.5") == -Running.fastest)
        for bad in ["", "0", "0.0", "0/5", "1/0", "3652.51", "-", "1e3", "abc", "1.", ".5", "+1", "1/-2", "99999999999999"] {
            #expect(Running.speed(bad) == nil, "\(bad)")
        }
    }

    /// Two and a half seconds at a year a second, backwards: exactly 2.5 × 365¼ days earlier,
    /// worked out from the start, not added up.
    @Test func reachesTheMomentItsSpeedGives() {
        let start = ContinuousClock.now
        let run = Running(from: Epoch.moment, startedAt: start, daysPerSecond: -Fraction(1461, 4))
        #expect(run.moment(at: start) == Epoch.moment)
        #expect(run.moment(at: start + .milliseconds(2500)) == Epoch.moment.adding(days: -Fraction(1461 * 5, 8)))
    }

    /// However odd the speed, the moment a run reaches is on the millisecond grid, so its
    /// denominator stays small run after run.
    @Test func keepsMomentsOnTheMillisecondGrid() throws {
        let start = ContinuousClock.now
        var from = Epoch.moment
        for text in ["0.123456789011", "1/9999999967", "1/9999999929", "-3/7"] {
            let run = Running(from: from, startedAt: start, daysPerSecond: try #require(Running.speed(text)))
            from = run.moment(at: start + .milliseconds(1234))
            #expect(86_400_000 % from.julianDay.denominator == 0, "\(text)")
        }
    }
}
