/// The movable calendar ring on the front dial and what the Date pointer reads on it.
///
/// The ring is engraved with the 365 days of the Egyptian year (`EgyptianCalendar`), running
/// clockwise. A peg on its back sits in one of 365 holes in the plate below, so it can be set in
/// any of 365 places [IAM2016 §3]. The Date pointer turns once in 365¼ days, the ring's year is 365
/// days, so the pointer falls behind the Egyptian date by a quarter day a year. Every fourth year
/// the ring is lifted and turned back one hole, which adds the day [F2021-SI §6.4.2]: one hole
/// every 1461 days exactly, so 19 in the 76-year Callippic cycle.
///
/// Day marks are counted clockwise from 12 o'clock seen from the front, 365 to the turn.
public struct CalendarRing: Sendable, Equatable {
    /// Where Thoth 1 begins on the plate, in day marks clockwise from 12; 0 ..< 365.
    public let start: Fraction
    /// Where the Date pointer stands on the ring: days into the Egyptian year; 0 ..< 365.
    public let reading: Fraction
    /// Under the manual leap step, the steps that have fallen due since the ring was last set and
    /// not been made: positive when the ring is behind, negative when the date is before the last
    /// setting and the ring is ahead. Always 0 under the automatic step.
    public let stepsDue: Int

    public init(at moment: Moment, options: ReconstructionOptions = .standard) {
        let made: Int128
        switch options.leapStep {
        case .automatic: made = Self.steps(at: moment)
        case .manual(let lastStep): made = Self.steps(at: lastStep)
        }
        stepsDue = Int(Self.steps(at: moment) - made)
        let year = Fraction(365)
        // Re-anchored, the Date pointer and the ring are both turned on by whole holes
        // (`Reanchor.dateHoles`), so the pointer reads the same Egyptian date.
        let holes = Fraction(Int128(options.reanchor?.dateHoles ?? 0))
        start = (Self.startBeforeSteps - Fraction(made) + holes).modulo(year)
        reading = (Self.datePointerMarks(at: moment) + holes - start).modulo(year)
    }

    /// The Egyptian date the Date pointer reads.
    public var date: EgyptianCalendar.Date { EgyptianCalendar.Date(daysIntoYear: reading) }

    /// The Date pointer's direction in day marks: degrees clockwise from 12 times 365/360.
    static func datePointerMarks(at moment: Moment) -> Fraction {
        MainDrive.datePointerDirection(at: moment) * Fraction(365, 360)
    }

    // MARK: When the ring steps

    /// Days from one step to the next: four of the mechanism's years [F2021-SI §6.4.2].
    public static let daysBetweenSteps = MainDrive.daysPerTurn * Fraction(4)

    /// The first step after the epoch: the start of year 4 of the Callippic cycle, counted from the
    /// start of Metonic year 1. Which year was the first leap year isn't known: F2021 gives year 4
    /// as its example [F2021-SI §6.4.4] (chosen).
    public static let firstStep = Epoch.metonicStart.adding(days: MainDrive.daysPerTurn * Fraction(3))  // chosen from [F2021-SI §6.4.4]'s example (step 6a)

    /// Steps made by `moment` since the epoch under the automatic step: 1 from the first step until
    /// the next, 0 in the four years before it, negative earlier.
    static func steps(at moment: Moment) -> Int128 {
        ((moment.julianDay - firstStep.julianDay) / daysBetweenSteps).floor + 1
    }

    /// Where Thoth 1 would begin with no steps made: set so that just after each step the pointer
    /// reads half a day ahead of the Egyptian date, and just before the next half a day behind,
    /// so it is never more than half a day off (chosen: the ring's setting isn't known; any other
    /// would read a whole day out for part of each four years).
    static let startBeforeSteps: Fraction = {
        let ahead = EgyptianCalendar.dayOfYear(at: firstStep) + Fraction(1, 2)
        return (datePointerMarks(at: firstStep) - ahead + Fraction(1)).modulo(Fraction(365))
    }()
}
