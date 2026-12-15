import Testing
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
