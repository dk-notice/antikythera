import Testing
@testable import Mechanism

/// The Metonic spiral's calendar, and the other back dials read by name.
@Suite struct MetonicCalendarTests {
    let month = MainDrive.daysPerTurn / Epoch.monthsPerYear
    /// The moment Metonic year 1 begins (docs/features/back-gearing.md, "The epoch check").
    var yearOne: Moment { Epoch.moment.adding(days: Epoch.monthsToMetonicStart * month) }

    /// 235 months: twelve years of 12 and seven of 13, month IV repeated in years 1, 3, 6, 9, 11,
    /// 14 and 17 and nowhere else [J2020 §5].
    @Test func nineteenYearsHold235MonthsWithIVRepeated() {
        let months = MetonicCalendar.months
        #expect(months.count == 235)
        let repeats = months.filter(\.isRepeat)
        #expect(repeats.map(\.year) == [1, 3, 6, 9, 11, 14, 17])
        #expect(repeats.allSatisfy { $0.number == 4 })
        for year in 1...19 {
            let count = months.filter { $0.year == year }.count
            #expect(count == ([1, 3, 6, 9, 11, 14, 17].contains(year) ? 13 : 12))
        }
    }

    /// Every run of months that survives on the dial falls in the cells where it was read
    /// [J2020 Table 3]: cells, year, and the months in them in order (4.2 is the repeated IV).
    @Test func everySurvivingMonthIsInItsCell() {
        let survivors: [(cells: ClosedRange<Int>, year: Int, months: [Double])] = [
            (1...3, 1, [1, 2, 3]),
            (31...38, 3, [5, 6, 7, 8, 9, 10, 11, 12]),
            (39...49, 4, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]),
            (79...87, 7, [4, 5, 6, 7, 8, 9, 10, 11, 12]),
            (88...97, 8, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]),
            (127...137, 11, [3, 4, 4.2, 5, 6, 7, 8, 9, 10, 11, 12]),
            (138...143, 12, [1, 2, 3, 4, 5, 6]),
            (175...186, 15, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]),
            (187...189, 16, [1, 2, 3]),
            (226...227, 19, [3, 4]),
            (235...235, 19, [12]),
        ]  // [J2020 Table 3]
        for run in survivors {
            let read = run.cells.map { MetonicCalendar.month(inCell: $0) }
            #expect(read.allSatisfy { $0.year == run.year }, "cells \(run.cells)")
            #expect(read.map { Double($0.number) + ($0.isRepeat ? 0.2 : 0) } == run.months, "cells \(run.cells)")
        }
        #expect(MetonicCalendar.month(inCell: 128).name == "Machaneus")
    }

    /// When Metonic year 1 begins the dial reads year 1, Phoinikaios; 235 months later it does
    /// again, and one month in, Kraneios.
    @Test func calendarClosesAfter235Months() {
        let start = BackDials(at: yearOne.adding(days: month / Fraction(3)))
        #expect(start.metonicMonth == MetonicCalendar.Month(year: 1, number: 1, isRepeat: false))
        #expect(start.metonicMonth.description == "I Phoinikaios")
        let later = BackDials(at: yearOne.adding(days: month * Fraction(235) + month / Fraction(3)))
        #expect(later.metonicMonth == start.metonicMonth)
        let next = BackDials(at: yearOne.adding(days: month * Fraction(4, 3)))
        #expect(next.metonicMonth.description == "II Kraneios")
        let repeated = BackDials(at: yearOne.adding(days: month * Fraction(9, 2)))
        #expect(repeated.metonicMonth.description == "IV Machaneus (repeated)")
    }

    /// A day is skipped in 22 of each turn's 47 months, the same day on every turn: 110 months of
    /// 29 days and 125 of 30, 6940 days in the cycle [IAM2016 §4.5; J2020 §2].
    @Test func skippedDaysMakeTheCycle6940Days() {
        let cells = 1...235
        #expect(MetonicCalendar.skippedDayByRadius.count == 22)
        #expect(cells.filter { MetonicCalendar.skippedDay(inCell: $0) != nil }.count == 110)
        #expect(cells.reduce(0) { $0 + MetonicCalendar.dayNumbers(inCell: $1).count } == 6940)
        for radius in 1...47 {
            let skipped = (0..<5).map { MetonicCalendar.skippedDay(inCell: radius + 47 * $0) }
            #expect(Set(skipped).count == 1, "radius \(radius)")
        }
    }

    /// The numerals that survive inside the innermost turn [IAM2016 §4.4 ii]: e1 1, e33 2, e35 6,
    /// e37 11, e39 15, e41 19, e43 23, e45 27.
    @Test func everySurvivingSkippedDayIsOnItsRadius() {
        let survivors = [1: 1, 33: 2, 35: 6, 37: 11, 39: 15, 41: 19, 43: 23, 45: 27]  // [IAM2016 §4.4 ii]
        for (radius, day) in survivors { #expect(MetonicCalendar.skippedDay(inCell: radius) == day, "e\(radius)") }
    }

    /// The skipped days fall every 64 or 65 days of the 30-day count, across the cycle's end too
    /// [IAM2016 §4.5; F2008]: Geminos's 64-day scheme, evened out.
    @Test func skippedDaysAreSixtyFourOrSixtyFiveDaysApart() {
        // Where each skip falls in the count of nominal 30-day months, over two cycles.
        let skips = (1...470).compactMap { cell -> Int? in
            MetonicCalendar.skippedDay(inCell: (cell - 1) % 235 + 1).map { 30 * (cell - 1) + $0 }
        }
        let gaps = Set(zip(skips, skips.dropFirst()).map { $1 - $0 })
        #expect(gaps == [64, 65])
    }

    /// The day read from the pointer's place in its cell: the month's days in equal shares, its
    /// skipped day never read. Cell 1 skips day 1, so Phoinikaios of year 1 begins on day 2.
    @Test func dayWithinTheMonthSkipsItsDay() {
        #expect(MetonicCalendar.day(inCell: 1, through: Fraction(0)) == 2)
        #expect(MetonicCalendar.day(inCell: 1, through: Fraction(1)) == 30)
        #expect(MetonicCalendar.day(inCell: 2, through: Fraction(0)) == 1)
        #expect(MetonicCalendar.day(inCell: 2, through: Fraction(29, 30)) == 30)
        #expect(MetonicCalendar.day(inCell: 2, through: Fraction(1, 2)) == 16)
        for cell in 1...235 {
            let read = Set((0..<300).map { MetonicCalendar.day(inCell: cell, through: Fraction(Int128($0), 300)) })
            #expect(read == Set(MetonicCalendar.dayNumbers(inCell: cell)), "cell \(cell)")
        }
        let start = BackDials(at: yearOne.adding(days: Fraction(1, 10)))
        #expect(start.metonicCellNumber == 1 && start.metonicDay == 2)
        let middle = BackDials(at: yearOne.adding(days: month * Fraction(3, 2)))
        #expect(middle.metonicCellNumber == 2 && middle.metonicDay == 16)
    }

    /// The Games dial's year 1 (Isthmia and Olympia) begins about a month after Metonic year 1, at
    /// its tilted divider, and it moves on a year every 365¼ days, through the festivals of
    /// [J2020 Table 4].
    @Test func gamesDialNamesItsYearsFestivals() {
        let festivals = (0..<5).map { year in
            BackDials(at: yearOne.adding(days: MainDrive.daysPerTurn * Fraction(Int128(year)) + Fraction(45))).gamesFestivals
        }
        #expect(festivals == [["Isthmia", "Olympia"], ["Nemea", "Naa"], ["Isthmia", "Pythia"],
                              ["Nemea", "Halieia"], ["Isthmia", "Olympia"]])
        #expect(BackDials(at: yearOne.adding(days: Fraction(-1))).gamesYear == 4)
    }

    /// The Games year changes where the dial's dividers are, 7.5° (a 48th of a turn, 30.4 days)
    /// past each quarter turn [J2020 §2], not at the quarter: just after Metonic year 1 begins the
    /// pointer, straight down, still stands in year 4.
    @Test func gamesYearChangesAtTheTiltedDividers() {
        func year(afterYears years: Int, plusDays days: Fraction) -> Int {
            BackDials(at: yearOne.adding(days: MainDrive.daysPerTurn * Fraction(Int128(years)) + days)).gamesYear
        }
        #expect(year(afterYears: 0, plusDays: Fraction(1)) == 4)
        #expect(year(afterYears: 0, plusDays: Fraction(30)) == 4)
        #expect(year(afterYears: 0, plusDays: Fraction(31)) == 1)
        #expect(year(afterYears: 2, plusDays: Fraction(30)) == 2)
        #expect(year(afterYears: 2, plusDays: Fraction(31)) == 3)
    }

    /// The Callippic dial's period 1 starts with Metonic year 1 and each period is one 19-year
    /// cycle: period 2 begins 19 years on, period 1 again after 76.
    @Test func callippicCountsNineteenYearPeriods() {
        func period(afterYears years: Int, plusDays days: Int) -> Int {
            BackDials(at: yearOne.adding(days: MainDrive.daysPerTurn * Fraction(Int128(years)) + Fraction(days))).callippicPeriod
        }
        #expect(period(afterYears: 0, plusDays: 1) == 1)
        #expect(period(afterYears: 19, plusDays: -1) == 1)
        #expect(period(afterYears: 19, plusDays: 1) == 2)
        #expect(period(afterYears: 57, plusDays: 1) == 4)
        #expect(period(afterYears: 76, plusDays: 1) == 1)
    }

    /// The Exeligmos dial reads 0 hours for the Saros cycle starting at FM1's month, then 8, then
    /// 16, then 0 again [F2008; CE2014].
    @Test func exeligmosAddsEightHoursEachSaros() {
        let sarosStart = Epoch.moment.adding(days: -Epoch.sarosCell * month)
        let hours = (0..<4).map { saros in
            BackDials(at: sarosStart.adding(days: month * Fraction(Int128(223 * saros)) + Fraction(1))).exeligmosHours
        }
        #expect(hours == [0, 8, 16, 0])
    }
}
