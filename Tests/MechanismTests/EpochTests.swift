import Testing
@testable import Mechanism

/// The starting state the epoch check settled (docs/features/back-gearing.md, "The epoch
/// check"): each published starting condition holds at the moment it names.
@Suite struct EpochTests {
    let month = MainDrive.daysPerTurn / Epoch.monthsPerYear   // 19 years of 365¼ days over 235 months

    /// FM1, the first full moon of the Saros dial: 205 BC May 12, 13:21 UT [F2014-SI Table S6].
    @Test func epochIsTheFirstFullMoonAt1321UT() throws {
        #expect(Epoch.moment == (try #require(CalendarDate("-204-05-12T13:21"))).moment)
    }

    /// At FM1 the Saros pointer is 17/38 of the way through cell 1 [F2014], the Exeligmos dial is
    /// in its zero sector [CE2014], the mean Sun is at 46.53° [F2014] and the Moon at apogee.
    @Test func atFM1TheSarosDialShowsItsFirstFullMoon() {
        let dials = BackDials(at: Epoch.moment)
        #expect(dials.sarosCell == Fraction(17, 38))
        #expect(dials.exeligmosTurns < Fraction(1, 3))
        #expect(dials.meanSunLongitude == Fraction(4653, 100))
        #expect(dials.lunarAnomalyTurns == Fraction(0))
    }

    /// Saros cell 1 starts at a first crescent: after FM1's conjunction, 205 BC April 28 00:01 UT
    /// [F2014-SI Table S6], by about a day and a half (the Eclipse Year Model puts first crescent
    /// 2 of 38 units, 1.55 days, after new moon [F2014]).
    @Test func sarosCellOneStartsAfterTheConjunction() throws {
        let start = Epoch.moment.adding(days: -Epoch.sarosCell * month)
        let conjunction = try #require(CalendarDate("-204-04-28T00:01")).moment
        let after = (start.julianDay - conjunction.julianDay).doubleValue
        #expect(after > 0.5 && after < 2.5)
        #expect(BackDials(at: start).sarosCell == Fraction(0))
        #expect(BackDials(at: start).exeligmosTurns == Fraction(0))
    }

    /// Metonic year 1 begins with the month whose conjunction was 205 BC August 23, on that day or
    /// one or two days later [J2020 §5]; then the Metonic, Olympiad and Callippic pointers all
    /// point to their starts [F2008-SI p.21; J2020 §5], and the Saros pointer to cell 5.
    @Test func metonicYearOneBeginsAtTheAugustConjunction() throws {
        let start = Epoch.moment.adding(days: Epoch.monthsToMetonicStart * month)
        let dials = BackDials(at: start)
        #expect(dials.metonicCell == Fraction(0))
        #expect(dials.olympiadTurns == Fraction(0))
        #expect(dials.callippicTurns == Fraction(0))
        #expect(dials.sarosCell == Fraction(4))
        let conjunctionDay = try #require(CalendarDate("-204-08-23")).moment
        let after = (start.julianDay - conjunctionDay.julianDay).doubleValue
        #expect(after >= 0 && after < 3)
    }
}
