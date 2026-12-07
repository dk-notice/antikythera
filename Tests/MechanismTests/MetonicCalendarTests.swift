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
