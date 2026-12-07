import Testing
@testable import Mechanism

/// The Egyptian calendar and the movable calendar ring the Date pointer reads (`CalendarRing`,
/// `ReconstructionOptions.LeapStep`).
@Suite struct CalendarRingTests {
    /// Noon UT on a Julian calendar date.
    func noon(_ year: Int, _ month: Int, _ day: Int) -> Moment {
        CalendarDate(year: year, month: month, day: day, hour: 12)!.moment
    }

    /// Nabonassar's era begins on 26 February 747 BC [Almagest III.7], and Philip's era, which
    /// Ptolemy starts 424 Egyptian years later, on 12 November 324 BC [Almagest III.7]: both Thoth 1.
    @Test func eraDatesAreThoth1() {
        #expect(EgyptianCalendar.eraStart == CalendarDate(year: -746, month: 2, day: 26)!.moment)
        for moment in [noon(-746, 2, 26), noon(-323, 11, 12)] {
            let date = EgyptianCalendar.Date(daysIntoYear: EgyptianCalendar.dayOfYear(at: moment))
            #expect(date.month == 1 && date.day == 1 && date.description == "Thoth 1")
        }
        let day = EgyptianCalendar.Date(daysIntoYear: EgyptianCalendar.dayOfYear(at: noon(-323, 11, 11)))
        #expect(day.description == "added day 5")
    }

    /// With the automatic step the Date pointer never reads more than half a day from the Egyptian
    /// date, at any moment from 500 BC to AD 2100: one hole every four years keeps up exactly.
    @Test func automaticStepKeepsThePointerWithinHalfADay() {
        let from = noon(-499, 1, 1).julianDay, to = noon(2100, 1, 1).julianDay
        var jd = from
        while jd < to {
            let moment = Moment(julianDay: jd)
            let ring = CalendarRing(at: moment)
            var off = (ring.reading - EgyptianCalendar.dayOfYear(at: moment)).modulo(Fraction(365))
            if off > Fraction(365, 2) { off = off - Fraction(365) }
            #expect(off >= Fraction(-1, 2) && off <= Fraction(1, 2))
            #expect(ring.stepsDue == 0)
            jd = jd + Fraction(1093, 3)  // a third of a day off a whole year, so every time of day comes up
        }
    }

    /// Just before a step the pointer is half a day behind; the step turns the ring back one hole,
    /// and the pointer is half a day ahead.
    @Test func eachStepAddsADay() {
        let step = CalendarRing.firstStep.adding(days: CalendarRing.daysBetweenSteps * Fraction(5))
        let before = CalendarRing(at: step.adding(days: Fraction(-1, 1000)))
        let after = CalendarRing(at: step)
        #expect((before.start - after.start).modulo(Fraction(365)) == Fraction(1))
        let jump = (after.reading - before.reading).modulo(Fraction(365))
        #expect(jump > Fraction(1) && jump < Fraction(1001, 1000))
    }

    /// The ring holds the dial's own count: 19 steps in the 76-year Callippic cycle.
    @Test func nineteenStepsInACallippicCycle() {
        let cycle = MainDrive.daysPerTurn * Fraction(76)
        let a = Epoch.moment.adding(days: Fraction(1234)), b = a.adding(days: cycle)
        #expect(CalendarRing.steps(at: b) - CalendarRing.steps(at: a) == 19)
    }

    /// Manual: the ring stays where it was last set, so the pointer falls a day behind for every
    /// step since, and reads a day ahead for every step before; the automatic ring is unchanged.
    @Test func manualRingFallsBehindUntilStepped() {
        #expect(ReconstructionOptions.standard.leapStep == .automatic)
        let set = CalendarRing.firstStep.adding(days: Fraction(100))
        let options = ReconstructionOptions(leapStep: .manual(lastStep: set))
        let sameStep = set.adding(days: Fraction(1000))
        #expect(CalendarRing(at: sameStep, options: options) == CalendarRing(at: sameStep))
        let laterMoment = set.adding(days: CalendarRing.daysBetweenSteps * Fraction(2))
        let later = CalendarRing(at: laterMoment, options: options), free = CalendarRing(at: laterMoment)
        #expect(later.stepsDue == 2)
        #expect((free.reading - later.reading).modulo(Fraction(365)) == Fraction(2))
        let earlier = CalendarRing(at: set.adding(days: -CalendarRing.daysBetweenSteps), options: options)
        #expect(earlier.stepsDue == -1)
    }
}
