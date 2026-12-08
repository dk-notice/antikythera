import Foundation
import Testing
@testable import Mechanism

/// The Dragon Hand (`DragonHand`): its train, its agreement with the eclipse glyphs, and the sky.
@Suite struct DragonHandTests {
    /// 49 ~ 62 + 64 ~ 48 on b1 gives −5/93 turns a year: the nodes round in 18.6 years
    /// [F2021-SI §4.2.1].
    @Test func trainTurnsTheHandBackOnceIn18Point6Years() {
        #expect(DragonHand.turnsPerYear == Fraction(-5, 93))
    }

    /// The hand agrees with the Saros dial: at every node point of the Eclipse Year Model in the
    /// first Saros cycle, 223 months from FM1, when the model puts the Sun on a node [F2014], the
    /// mean Sun stands at an end of the hand, within one of the model's units (360°/446 ≈ 0.8°
    /// of the Sun's turn from node to node).
    @Test func handsEndsMeetTheSunAtTheGlyphsNodePoints() {
        let unitDays = MainDrive.daysPerTurn / Epoch.monthsPerYear / Fraction(Int128(EclipseGlyphs.unitsPerMonth))
        let year = EclipseGlyphs.unitsPerEclipseYear
        var count = 0
        for node in [EclipseGlyphs.descendingNode, EclipseGlyphs.ascendingNode] {
            for units in stride(from: node, to: 223 * EclipseGlyphs.unitsPerMonth, by: year) {
                let moment = Epoch.moment.adding(days: Fraction(Int128(units - EclipseGlyphs.fullMoonInMonth)) * unitDays)
                let hand = DragonHand(at: moment)
                let end = node == EclipseGlyphs.ascendingNode ? hand.ascendingNode : hand.descendingNode
                let sun = BackDials(at: moment).meanSunLongitude.doubleValue
                #expect(abs(SkyTests.difference(end, sun)) < 360.0 / Double(year), "node point at \(units) units")
                count += 1
            }
        }
        #expect(count == 38)  // 19 eclipse years, two node points each
    }

    /// Against the real mean node [M1998 ch.47], from 500 BC to AD 2100: at the epoch the hand is
    /// 0.65° short of it (the Eclipse Year Model's place for the node), and it runs ahead
    /// backwards by the difference between 18.6 years and the real 18.61: 360° × 5/93 less
    /// 1934.136° a century, about 0.0135° a year, so about 29° by AD 2000. The tolerance is
    /// chosen for the node's slower terms (0.002° T² [M1998 ch.47]).
    @Test func handStartsOnTheRealNodeAndDriftsBy18Point6Years() {
        let drift = -360.0 * 5 / 93 + 1934.1362891 / 100  // [M1998 ch.47]
        for year in stride(from: -499, through: 2100, by: 50) {
            let moment = CalendarDate(year: year, month: 1, day: 1)!.moment
            let jd = moment.julianDay.doubleValue
            let t = (jd - 2451545) / 36525
            let real = 125.0445479 - 1934.1362891 * t + 0.0020754 * t * t  // [M1998 ch.47]
            let years = (jd - Epoch.moment.julianDay.doubleValue) / 365.25
            let expected = -0.65 + drift * years
            #expect(abs(SkyTests.difference(DragonHand(at: moment).ascendingNode, real) - expected) < 1.5, "\(year)")
        }
        let atEpoch = SkyTests.difference(DragonHand(at: Epoch.moment).ascendingNode, 266.7349)  // [M1998 ch.47] at FM1
        #expect(abs(atEpoch - -0.65) < 0.02)
    }

    /// Fitted by default, as in the 2021 model (owner, 2026-12-08); taken off, the front dials have
    /// no Dragon Hand.
    @Test func handIsShownOnlyWhenFitted() {
        #expect(FrontDials(at: Epoch.moment, options: ReconstructionOptions(dragonHand: false)).dragonHand == nil)
        let fitted = FrontDials(at: Epoch.moment).dragonHand
        #expect(fitted.map { abs(SkyTests.difference($0, DragonHand(at: Epoch.moment).ascendingNode)) < 1e-9 } == true)
    }
}
