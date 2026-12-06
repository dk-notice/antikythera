import Foundation
import Testing
@testable import Mechanism

/// b1 turns once per 365¼ days, clockwise from the front, computed exactly from the moment.
@Suite struct MainDriveTests {
    @Test func turnsOncePerJulianYear() {
        // Four Julian years are exactly 1461 days, so exactly four turns.
        let later = Epoch.moment.adding(days: Fraction(1461))
        #expect(MainDrive.turns(at: later) == Fraction(4))
        #expect(MainDrive.angle(at: later) == 0)
    }

    @Test func turnsAQuarterInAQuarterYear() {
        let quarter = Epoch.moment.adding(days: Fraction(1461, 16))
        #expect(abs(MainDrive.angle(at: quarter) - .pi / 2) < 1e-12)
    }

    /// Before the epoch the turns are negative but the angle stays in 0 ..< 2π: a quarter year
    /// earlier, b1 stands three quarters of a turn round.
    @Test func runsBackwardsBeforeTheEpoch() {
        let earlier = Epoch.moment.adding(days: -Fraction(1461, 16))
        #expect(MainDrive.turns(at: earlier) == Fraction(-1, 4))
        #expect(abs(MainDrive.angle(at: earlier) - 3 * .pi / 2) < 1e-12)
    }

    /// Exact arithmetic: 2,600 years from the epoch, the angle is as precise as one day after it.
    /// A double-precision Julian day would lose about 1e-10 of a day here; the fraction loses
    /// nothing, so the angle one second after a whole number of turns is exactly one second's worth.
    @Test func farFromTheEpochTheAngleIsStillExact() throws {
        let wholeTurns = Epoch.moment.adding(days: Fraction(1461 * 650))  // 2,600 Julian years
        let oneSecondLater = wholeTurns.adding(days: Fraction(1, 86_400))
        let expected = 2 * Double.pi / (365.25 * 86_400)
        #expect(abs(MainDrive.angle(at: oneSecondLater) - expected) < 1e-18)
    }

    /// The epoch is 205 BC May 12 [F2014], on the Julian calendar.
    @Test func epochIsMay12Of205BC() {
        #expect(Epoch.date.historicalYear == "205 BC")
        #expect(CalendarDate(Epoch.moment) == Epoch.date)
        #expect(Epoch.date.isJulian)
    }
}
