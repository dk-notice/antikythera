import Testing
@testable import Mechanism

/// The moments found by running the mechanism forward (`NotableMoment`, step 78b): each lands
/// where the dial shows its event, on the minute, and asking again from it finds the next one.
@Suite struct NotableMomentTests {
    static let start = CalendarDate("2026-12-15")!.moment
    static let minute = Fraction(1, 1440)

    /// The Moon phase sphere shows full at the moment found and not a minute before, within one
    /// synodic month of the start; the next full moon is a month on.
    @Test func fullAndNewMoonAreWhereTheSphereTurnsThem() throws {
        for (moment, target) in [(NotableMoment.fullMoon, 180.0), (.newMoon, 0)] {
            let found = try #require(moment.next(after: Self.start))
            let days = (found.julianDay - Self.start.julianDay).doubleValue
            #expect(days > 0 && days < 29.6)
            #expect(NotableMoment.phaseFrom(target, at: found, .standard) >= 0)
            #expect(NotableMoment.phaseFrom(target, at: found.adding(days: -Self.minute), .standard) < 0)
            #expect((found.julianDay * Fraction(1440)).denominator == 1)
            let again = try #require(moment.next(after: found))
            #expect((29.0...30.2).contains((again.julianDay - found.julianDay).doubleValue))
        }
    }

    /// The eclipses are the readings card's next glyph: 2026 Dec 15 gives the lunar glyph of
    /// 2026 Dec 31 (`ReadingsTests`); the solar one found stands in a cell whose glyph is solar.
    @Test func eclipsesAreTheSarosGlyphsDates() throws {
        let lunar = try #require(NotableMoment.lunarEclipse.next(after: Self.start))
        #expect(Readings.day(lunar) == "AD 2026 Dec 31")
        let solar = try #require(NotableMoment.solarEclipse.next(after: Self.start))
        let cell = BackDials(at: solar).sarosCellNumber
        #expect(EclipseGlyphs.glyph(inCell: cell)?.isSolar == true)
        let nextLunar = try #require(NotableMoment.lunarEclipse.next(after: lunar))
        #expect(lunar < nextLunar && nextLunar.julianDay - lunar.julianDay < Fraction(400))
    }

    /// Left to be reset by hand long ago, the Saros pointer stands stopped: no eclipse is found.
    @Test func aStoppedSarosPointerFindsNoEclipse() {
        let options = ReconstructionOptions(pointerReset: .manual(lastReset: Epoch.moment))
        let late = Epoch.moment.adding(days: Fraction(20_000))
        #expect(NotableMoment.lunarEclipse.next(after: late, options: options) == nil)
        #expect(NotableMoment.solarEclipse.next(after: late, options: options) == nil)
    }

    /// The Olympic Games moment is where the Games dial passes into year 1, Olympia's year.
    @Test func olympiaIsWhereTheGamesDialEntersYearOne() throws {
        let found = try #require(NotableMoment.olympia.next(after: Self.start))
        #expect(BackDials(at: found).gamesYear == 1)
        #expect(BackDials(at: found.adding(days: -Self.minute)).gamesYear == 4)
        #expect(found.julianDay - Self.start.julianDay < Fraction(1462))
    }

    /// The 2021 model's Mars pointer does go backwards: 30 days after the moment found, it stops
    /// moving east and turns west.
    @Test func marsTurnsBackAMonthAfterItsMoment() throws {
        let found = try #require(NotableMoment.marsRetrograde.next(after: Self.start))
        let station = found.adding(days: Fraction(30))
        func longitude(_ days: Int) -> Double { Planet(.mars, at: station.adding(days: Fraction(days))).longitude }
        #expect(Moon.degrees(longitude(0) - longitude(-5)) < 180)  // eastward before
        #expect(Moon.degrees(longitude(5) - longitude(0)) > 180)   // westward after
        let again = try #require(NotableMoment.marsRetrograde.next(after: found))
        #expect((700.0...860.0).contains((again.julianDay - found.julianDay).doubleValue))
    }

    /// Near the latest date shown nothing past it is offered.
    @Test func nothingPastTheLatestDate() {
        #expect(NotableMoment.marsRetrograde.next(after: ShownDates.latest.adding(days: Fraction(-5))) == nil)
    }
}
