import Foundation
import Testing
@testable import Mechanism

/// The Moon pointer: its mean motion from e2, the pin-and-slot's anomaly on top, and the phase.
@Suite struct MoonTests {
    let month = MainDrive.daysPerTurn / Epoch.monthsPerYear
    let degree = Double.pi / 180

    /// The pin-and-slot adds nothing at apogee or perigee, where the pin lies on the line of the
    /// two axes, and runs the Moon slow just after apogee and fast just after perigee.
    @Test func pinAndSlotIsZeroOnTheLineOfAxes() {
        #expect(abs(PinAndSlot.correction(anomalyTurns: Fraction(0))) < 1e-12)
        #expect(abs(PinAndSlot.correction(anomalyTurns: Fraction(1, 2))) < 1e-12)
        #expect(PinAndSlot.correction(anomalyTurns: Fraction(1, 100)) < 0)   // behind: slow
        #expect(PinAndSlot.correction(anomalyTurns: Fraction(51, 100)) > 0)  // ahead: fast
    }

    /// Its largest swing is arcsin(1.1/9.6), about 6.58°, which F2006 gives as 6.5° [F2006 Fig. 6],
    /// reached on both sides; a quarter turn past apogee it is −arctan(1.1/9.6).
    @Test func pinAndSlotSwingsAbout6Point5Degrees() {
        let samples = (0..<3600).map { PinAndSlot.correction(anomalyTurns: Fraction(Int128($0), 3600)) }
        #expect(abs(samples.max()! - PinAndSlot.largestCorrection) < 1e-5)
        #expect(abs(samples.min()! + PinAndSlot.largestCorrection) < 1e-5)
        #expect(abs(PinAndSlot.largestCorrection / degree - 6.5) < 0.1)
        #expect(abs(PinAndSlot.correction(anomalyTurns: Fraction(1, 4)) + atan(11.0 / 96)) < 1e-12)
    }

    /// Over a whole anomalistic month the correction averages out: it moves the Moon about its mean
    /// place, never adds to its mean rate.
    @Test func pinAndSlotAveragesOut() {
        let samples = (0..<1000).map { PinAndSlot.correction(anomalyTurns: Fraction(Int128($0), 1000)) }
        #expect(abs(samples.reduce(0, +) / 1000) < 1e-12)
    }

    /// At FM1 the Moon is full and at apogee, so it stands exactly opposite the mean Sun.
    @Test func atFM1TheMoonIsFullOppositeTheMeanSun() {
        let moon = Moon(at: Epoch.moment)
        #expect(moon.meanLongitude == Fraction(22653, 100))
        #expect(moon.anomalyCorrection == 0)
        #expect(abs(moon.phase - 180) < 1e-9)
        #expect(moon.phaseName == "full")
    }

    /// Half a mean month after FM1 the mean Moon has caught up with the mean Sun: new moon. The
    /// true phase differs by no more than the pin-and-slot's swing.
    @Test func halfAMonthLaterTheMoonIsNew() {
        let later = Epoch.moment.adding(days: month / Fraction(2))
        let moon = Moon(at: later)
        let meanPhase = (moon.meanLongitude - BackDials(at: later).meanSunLongitude).modulo(Fraction(360))
        #expect(meanPhase == Fraction(0))
        #expect(moon.phaseName == "new")
        let fromNew = min(moon.phase, 360 - moon.phase)
        #expect(fromNew <= PinAndSlot.largestCorrection / degree + 1e-9)
    }

    /// The mean Moon goes round 254 times in 19 years of 365¼ days, and its phase 235 times
    /// [F2006]: after 19 years both are back where they were.
    @Test func meanMoonCloses254TimesIn19Years() {
        let now = Epoch.moment.adding(days: Fraction(4321, 3))
        let then = now.adding(days: MainDrive.daysPerTurn * Fraction(19))
        #expect(Moon(at: then).meanLongitude == Moon(at: now).meanLongitude)
        let total = -BackGearing.e2.turns(at: then) + BackGearing.e2.turns(at: now)
        #expect(total == Fraction(254))
    }

    /// The phase names cover the circle in eight 45° parts centered on their angles.
    @Test func phaseNamesSplitTheCircleEvenly() {
        let name = Moon.phaseName
        #expect(name(359) == "new")
        #expect(name(22.4) == "new")
        #expect(name(22.5) == "waxing crescent")
        #expect(name(90) == "first quarter")
        #expect(name(270) == "last quarter")
        #expect(name(-30) == "waning crescent")
    }
}
