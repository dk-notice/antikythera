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

/// The Moon phase setting (`ReconstructionOptions.MoonPhase`): the 2021 differential by default,
/// or Carman & Di Cocco's pin-and-slot [CDC2016 §3].
@Suite struct MoonPhaseTests {
    let somewhen = Epoch.moment.adding(days: Fraction(9_876, 7))

    func carmanDiCocco(_ ratio: Int) -> ReconstructionOptions {
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(ratio)))
    }

    /// The differential is the default: the sphere shows the elongation, and the Moon's place
    /// doesn't depend on the setting.
    @Test func differentialShowsTheElongation() {
        #expect(ReconstructionOptions.standard.moonPhase == .differential)
        let moon = Moon(at: somewhen), other = Moon(at: somewhen, options: carmanDiCocco(19))
        #expect(moon.phase == moon.elongation)
        #expect(other.longitude == moon.longitude && other.elongation == moon.elongation)
    }

    /// With 19:1 the sphere shows the half moon at elongation arccos(1/19), 3.0° before first
    /// quarter, and again 3.0° after last quarter, as Aristarchus has it [CDC2016 §3]; new and full
    /// stay where they are.
    @Test func aristarchusPutsTheHalfMoonThreeDegreesFromQuadrature() {
        let half = acos(1.0 / 19) * 180 / .pi
        #expect(abs(90 - half - 3.0) < 0.05)
        let shift = { (eta: Double) in Moon.phaseShift(elongation: eta, sunDistanceInMoonDistances: Fraction(19)) }
        #expect(abs(half + shift(half) - 90) < 1e-9)
        #expect(abs((360 - half) + shift(360 - half) - 270) < 1e-9)
        #expect(abs(shift(0)) < 1e-12 && abs(shift(180)) < 1e-12)
    }

    /// A nearer Sun shifts the half moon more: Eudoxus's 9:1 by more than 6° [CDC2016 §3].
    @Test func aNearerSunShiftsTheHalfMoonMore() {
        let shift = { (ratio: Int) in Moon.phaseShift(elongation: 90, sunDistanceInMoonDistances: Fraction(ratio)) }
        #expect(shift(9) > 6 && shift(9) > shift(19))
    }

    /// The setting reaches the Moon's own readings: while waxing the sphere runs ahead of the
    /// elongation, while waning behind it.
    @Test func settingReachesTheMoon() {
        var waxing = 0, waning = 0
        for days in stride(from: 0, to: 60, by: 3) {
            let moment = somewhen.adding(days: Fraction(days))
            let moon = Moon(at: moment, options: carmanDiCocco(19))
            let shift = Self.signedDifference(moon.phase, moon.elongation)
            if moon.elongation > 10 && moon.elongation < 170 { #expect(shift > 0); waxing += 1 }
            if moon.elongation > 190 && moon.elongation < 350 { #expect(shift < 0); waning += 1 }
        }
        #expect(waxing > 3 && waning > 3)
    }

    /// a − b in degrees, in −180 ..< 180.
    static func signedDifference(_ a: Double, _ b: Double) -> Double {
        let d = (a - b).truncatingRemainder(dividingBy: 360)
        return d >= 180 ? d - 360 : d < -180 ? d + 360 : d
    }
}
