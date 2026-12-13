import Testing
@testable import Mechanism

/// Calendar dates to and from Julian days, checked against Meeus's worked examples [M1998 ch.7,
/// Table 7.a and examples 7.a–7.c], which cover both calendars, BC years and the 1582 switch.
@Suite struct CalendarDateTests {
    /// (year, month, day, hour, minute, Julian day). Meeus gives the day as a decimal; these are
    /// his examples whose fraction of a day is a whole number of minutes.
    static let published: [(Int, Int, Int, Int, Int, Fraction)] = [
        (2000, 1, 1, 12, 0, Fraction(2_451_545)),
        (1999, 1, 1, 0, 0, Fraction(4_902_359, 2)),        // 2451179.5
        (1987, 1, 27, 0, 0, Fraction(4_893_645, 2)),       // 2446822.5
        (1987, 6, 19, 12, 0, Fraction(2_446_966)),
        (1988, 1, 27, 0, 0, Fraction(4_894_375, 2)),       // 2447187.5
        (1988, 6, 19, 12, 0, Fraction(2_447_332)),
        (1900, 1, 1, 0, 0, Fraction(4_830_041, 2)),        // 2415020.5
        (1600, 1, 1, 0, 0, Fraction(4_610_895, 2)),        // 2305447.5
        (1600, 12, 31, 0, 0, Fraction(4_611_625, 2)),      // 2305812.5
        (837, 4, 10, 7, 12, Fraction(20_268_718, 10)),     // 2026871.8 (Julian calendar)
        (-123, 12, 31, 0, 0, Fraction(3_352_993, 2)),      // 1676496.5
        (-122, 1, 1, 0, 0, Fraction(3_352_995, 2)),        // 1676497.5
        (-1000, 7, 12, 12, 0, Fraction(1_356_001)),
        (-1000, 2, 29, 0, 0, Fraction(2_711_733, 2)),      // 1355866.5
        (-1001, 8, 17, 21, 36, Fraction(13_556_714, 10)),  // 1355671.4
        (-4712, 1, 1, 12, 0, Fraction(0)),
        (333, 1, 27, 12, 0, Fraction(1_842_713)),
    ]

    @Test func datesGiveMeeussJulianDays() throws {
        for (year, month, day, hour, minute, jd) in Self.published {
            let date = try #require(CalendarDate(year: year, month: month, day: day, hour: hour, minute: minute))
            #expect(date.moment.julianDay == jd, "\(date)")
        }
    }

    @Test func julianDaysGiveMeeussDates() {
        for (year, month, day, hour, minute, jd) in Self.published {
            let date = CalendarDate(Moment(julianDay: jd))
            #expect([date.year, date.month, date.day, date.hour, date.minute, date.second]
                    == [year, month, day, hour, minute, 0], "JD \(jd.doubleValue)")
        }
    }

    /// The Julian calendar's 4 October 1582 was followed directly by the Gregorian 15 October.
    @Test func gregorianReformSkipsTenDays() throws {
        let last = try #require(CalendarDate(year: 1582, month: 10, day: 4))
        let first = try #require(CalendarDate(year: 1582, month: 10, day: 15))
        #expect(first.moment.julianDay - last.moment.julianDay == Fraction(1))
        #expect(last.isJulian && !first.isJulian)
        #expect(CalendarDate(year: 1582, month: 10, day: 10) == nil)
    }

    /// Every day from 600 BC to AD 2200 comes back as the same date, and each is one day after
    /// the one before: no gaps or repeats at month, year, century or calendar boundaries.
    @Test func everyDayRoundTripsAndFollowsTheDayBefore() throws {
        let start = try #require(CalendarDate(year: -599, month: 1, day: 1)).moment.julianDay
        let end = try #require(CalendarDate(year: 2200, month: 1, day: 1)).moment.julianDay
        var jd = start
        var previous: CalendarDate?
        while jd < end {
            let date = CalendarDate(Moment(julianDay: jd))
            #expect(date.moment.julianDay == jd, "\(date)")
            if let previous {
                let reform = previous == CalendarDate(year: 1582, month: 10, day: 4)
                let next = reform ? CalendarDate(year: 1582, month: 10, day: 15)
                    : CalendarDate(year: previous.year, month: previous.month, day: previous.day + 1)
                    ?? CalendarDate(year: previous.year, month: previous.month + 1, day: 1)
                    ?? CalendarDate(year: previous.year + 1, month: 1, day: 1)
                if next != date {
                    Issue.record("\(date) follows \(previous)")
                    return
                }
            }
            previous = date
            jd = jd + Fraction(1)
        }
    }

    /// Leap years: every fourth year in the Julian calendar, 1 BC (year 0) and 205 BC (−204)
    /// included; the Gregorian drops 1900 but keeps 2000.
    @Test func leapDaysFollowEachCalendarsRule() {
        #expect(CalendarDate(year: -204, month: 2, day: 29) != nil)
        #expect(CalendarDate(year: 0, month: 2, day: 29) != nil)
        #expect(CalendarDate(year: -203, month: 2, day: 29) == nil)
        #expect(CalendarDate(year: 1500, month: 2, day: 29) != nil)
        #expect(CalendarDate(year: 1900, month: 2, day: 29) == nil)
        #expect(CalendarDate(year: 2000, month: 2, day: 29) != nil)
    }

    @Test func readsAndWritesTheCommandLineForm() throws {
        let date = try #require(CalendarDate("-204-05-12"))
        #expect([date.year, date.month, date.day, date.hour] == [-204, 5, 12, 0])
        #expect(date.description == "-0204-05-12 00:00:00")
        #expect(date.historicalYear == "205 BC")
        let evening = try #require(CalendarDate("2026-12-06T18:30"))
        #expect([evening.hour, evening.minute, evening.second] == [18, 30, 0])
        #expect(CalendarDate(evening.description) == evening)
        #expect(CalendarDate("-0204-05-12 06:00:15")?.second == 15)
        #expect(CalendarDate(" 2026-12-06 18:30 ") == evening)  // spaces round it, as a shell variable may carry
        for bad in ["", "2026-13-01", "2026-02-30", "2026-1-01", "2026-12-06T25:00", "12/06/2026",
                    "2026-12-06T18", "+2026-12-06", "2026-12-06T18:30:00:00",
                    // Empty pieces around the separator are refused, not dropped (outside review, 2026-12-10).
                    "T2026-12-06", "2026-12-06TTT", "2026-12-06  18:30"] {
            #expect(CalendarDate(bad) == nil, "\(bad)")
        }
    }

    /// A moment between seconds is rounded to the nearest one, and one just before midnight that
    /// rounds up lands on the next day, not on 24:00:00.
    @Test func roundsToTheNearestSecondAcrossMidnight() throws {
        let midnight = try #require(CalendarDate(year: 2026, month: 12, day: 7)).moment
        let date = CalendarDate(midnight.adding(days: -Fraction(1, 200_000)))  // 0.43 s before
        #expect([date.year, date.month, date.day, date.hour, date.minute, date.second] == [2026, 12, 7, 0, 0, 0])
    }

    /// Stepping by calendar months, as the window's month and year buttons do: the day and time
    /// kept, a day the month lacks becoming its last, across the BC/AD boundary (1 BC is year 0),
    /// the Julian leap rule before 1582 and the ten days dropped in October 1582.
    @Test func addingMonthsKeepsTheDayAndTime() throws {
        func date(_ text: String) throws -> CalendarDate { try #require(CalendarDate(text)) }
        #expect(try date("-204-05-12T13:21").adding(months: 1) == date("-204-06-12T13:21"))
        #expect(try date("-204-05-12T13:21").adding(months: -12) == date("-205-05-12T13:21"))
        #expect(try date("0-12-15").adding(months: 1) == date("1-01-15"))
        #expect(try date("1-01-15").adding(months: -1) == date("0-12-15"))
        #expect(try date("2026-01-31").adding(months: 1) == date("2026-02-28"))
        #expect(try date("2024-01-31").adding(months: 1) == date("2024-02-29"))   // Gregorian leap year
        #expect(try date("1900-01-31").adding(months: 1) == date("1900-02-28"))   // Gregorian: not leap
        #expect(try date("-204-01-31").adding(months: 1) == date("-204-02-29"))   // Julian leap year
        #expect(try date("1500-02-29").adding(months: 12) == date("1501-02-28"))
        #expect(try date("1582-09-10").adding(months: 1) == date("1582-10-15"))  // the 10th never happened
        #expect(try date("1582-09-04").adding(months: 1) == date("1582-10-04"))
        #expect(try date("2026-12-07").adding(months: -24) == date("2024-12-07"))
        #expect(try date("-4712-03-01").adding(months: -3) == nil)                // before Julian day 0
        #expect(try date("999999-11-30").adding(months: 1) == date("999999-12-30"))
        #expect(try date("999999-12-01").adding(months: 1) == nil)               // after the latest year
        #expect(try date("2026-12-07").adding(months: .max) == nil)              // absurd but no trap
        #expect(try date("2026-12-07").adding(months: .min) == nil)
    }

    /// Dates run from 4713 BC January 1 to the end of AD 999,999: a later year would let the gear
    /// trains' 128-bit fractions overflow and trap (step 9b).
    @Test func refusesYearsOutsideItsRange() {
        #expect(CalendarDate.latestYear == 999_999)
        #expect(CalendarDate(year: 999_999, month: 12, day: 31, hour: 23, minute: 59, second: 59) != nil)
        #expect(CalendarDate(year: 1_000_000, month: 1, day: 1) == nil)
        #expect(CalendarDate(year: -4712, month: 1, day: 1) != nil)
        #expect(CalendarDate(year: -4713, month: 12, day: 31) == nil)
        for bad in ["1000000-01-01", "800000000000000000-01-01", "-4713-12-31"] {
            #expect(CalendarDate(bad) == nil, "\(bad)")
        }
    }
}
