import Foundation
import Testing
@testable import Mechanism

/// b1 turns once per 365¼ days, clockwise from the front, computed exactly from the moment.
@Suite struct MainDriveTests {
    /// How far b1 has turned since the epoch, radians in 0 ..< 2π: its angle less its angle at the
    /// epoch, where the Date pointer meets the mean Sun (`FrontLayoutTests`).
    func turnedSinceEpoch(_ moment: Moment) -> Double {
        let turned = MainDrive.angle(at: moment) - MainDrive.angle(at: Epoch.moment)
        return turned < 0 ? turned + 2 * .pi : turned
    }

    @Test func turnsOncePerJulianYear() {
        // Four Julian years are exactly 1461 days, so exactly four turns.
        let later = Epoch.moment.adding(days: Fraction(1461))
        #expect(MainDrive.turns(at: later) == Fraction(4))
        #expect(MainDrive.angle(at: later) == MainDrive.angle(at: Epoch.moment))
    }

    @Test func turnsAQuarterInAQuarterYear() {
        let quarter = Epoch.moment.adding(days: Fraction(1461, 16))
        #expect(abs(turnedSinceEpoch(quarter) - .pi / 2) < 1e-12)
    }

    /// Before the epoch the turns are negative but the angle stays in 0 ..< 2π: a quarter year
    /// earlier, b1 stands three quarters of a turn round.
    @Test func runsBackwardsBeforeTheEpoch() {
        let earlier = Epoch.moment.adding(days: -Fraction(1461, 16))
        #expect(MainDrive.turns(at: earlier) == Fraction(-1, 4))
        #expect(abs(turnedSinceEpoch(earlier) - 3 * .pi / 2) < 1e-12)
    }

    /// Exact arithmetic: 2,600 years from the epoch, the angle is as precise as one day after it.
    /// A double-precision Julian day would lose about 1e-10 of a day here; the fraction loses
    /// nothing, so one second after a whole number of turns b1 stands exactly where it stood one
    /// second after the epoch, to the last bit.
    @Test func farFromTheEpochTheAngleIsStillExact() throws {
        let oneSecond = Fraction(1, 86_400)
        let wholeTurns = Epoch.moment.adding(days: Fraction(1461 * 650))  // 2,600 Julian years
        #expect(MainDrive.angle(at: wholeTurns.adding(days: oneSecond)) == MainDrive.angle(at: Epoch.moment.adding(days: oneSecond)))
        #expect(abs(turnedSinceEpoch(Epoch.moment.adding(days: oneSecond)) - 2 * .pi / (365.25 * 86_400)) < 1e-15)
    }

    /// The epoch is 205 BC May 12 [F2014], on the Julian calendar.
    @Test func epochIsMay12Of205BC() {
        #expect(Epoch.date.historicalYear == "205 BC")
        #expect(CalendarDate(Epoch.moment) == Epoch.date)
        #expect(Epoch.date.isJulian)
    }
}
