import Testing
@testable import Mechanism

/// The readings card's words (`Readings`, step 76e): the same numbers as the readout, in a
/// visitor's words.
@Suite struct ReadingsTests {
    /// 2026 Dec 15, faithful. The readout there: true sun 246.6026°, moon phase 346.2240° (new),
    /// metonic year 8, III Lanotropios; games year 3, Isthmia and Pythia; saros cell 160; next
    /// glyph Σ Ν2 in cell 161, full moon 2026-12-31; b1 216.5566°.
    @Test func readsAsTheReadoutDoes() throws {
        let moment = try #require(CalendarDate("2026-12-15")).moment
        let readings = Readings(at: moment)
        let readout = Readout.text(at: moment)
        #expect(readout.contains("true sun longitude: 246.6026°") && readout.contains("(new)"))
        #expect(readings.sun == "Sagittarius, 6.6°")
        #expect(readings.moon == "New moon")
        #expect(readings.metonic == "Year 8, III Lanotropios")
        #expect(readings.games == "Year 3, Isthmia and Pythia")
        #expect(readings.saros == "Cell 160 of 223")
        #expect(readings.nextEclipse == "Lunar, AD 2026 Dec 31")
        #expect(readings.b1 == "216.55°")
        #expect(readings.setting.hasPrefix("As the 2021 model sets them"))
    }

    /// 2026 Dec 20, faithful: the pointer stands in cell 161 already, whose lunar glyph's full
    /// moon, Dec 31, is still ahead, so the card names it, as Moments' next lunar eclipse does;
    /// on 2027 Jan 5, still in cell 161 but past that day, it names the glyph after.
    @Test func namesTheGlyphThePointerStandsInUntilItsDay() throws {
        let before = try #require(CalendarDate("2026-12-20")).moment
        #expect(Readings(at: before).saros == "Cell 161 of 223")
        #expect(Readings(at: before).nextEclipse == "Lunar, AD 2026 Dec 31")
        #expect(NotableMoment.lunarEclipse.next(after: before).map { Readings.day($0) } == "AD 2026 Dec 31")
        let after = try #require(CalendarDate("2027-01-05")).moment
        #expect(Readings(at: after).saros == "Cell 161 of 223")
        let (glyph, cycle) = EclipseGlyphs.next(after: 161, at: after)
        #expect(glyph.cell != 161)
        let expected = [
            glyph.isLunar ? "Lunar, \(Readings.day(EclipseGlyphs.fullMoon(inCell: glyph.cell, cycle: cycle)))" : nil,
            glyph.isSolar ? "Solar, \(Readings.day(EclipseGlyphs.newMoon(inCell: glyph.cell, cycle: cycle)))" : nil,
        ].compactMap { $0 }.joined(separator: "; ")
        #expect(Readings(at: after).nextEclipse == expected)
    }

    /// Under the manual reset, long after it, both spiral pointers stand stopped at their slots'
    /// outer ends: the card says so and gives no eclipse, as the readout gives no glyph.
    @Test func aStoppedPointerSaysResetNeeded() {
        let options = ReconstructionOptions(pointerReset: .manual(lastReset: Epoch.moment))
        let readings = Readings(at: Epoch.moment.adding(days: Fraction(20_000)), options: options)
        #expect(readings.saros == "Cell 223 of 223; reset needed")
        #expect(readings.metonic.hasSuffix("; reset needed"))
        #expect(readings.nextEclipse == "None until the pointer is reset")
    }

    /// Re-anchored, the setting line names the day of the sky the dials were set to.
    @Test func reanchoredNamesItsDay() throws {
        let anchor = Reanchor(at: try #require(CalendarDate("2026-12-07T12:00")).moment, sky: Reanchor.Sky(
            meanSun: 803_009.513, meanMoon: 10_734_847.840, moonAnomaly: 10_644_082.213, ascendingNode: -43_142.562,
            planets: [:]))
        #expect(Readings.setting(.reanchored(anchor)) == "Set to the sky of AD 2026 Dec 7")
    }
}
