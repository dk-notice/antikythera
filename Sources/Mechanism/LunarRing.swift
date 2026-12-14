/// The calendar ring as Budiselic et al. read it: a lunar calendar of 354 days, read by a
/// hypothetical lunar-day pointer [BTDR2020]. A switch beside the 2021 ring (`CalendarRing`),
/// chosen with `ReconstructionOptions.calendarRing`.
///
/// The ring carries twelve months alternating 30 and 29 days, 354 day marks, with the Egyptian
/// month names; a peg under it sits in one of 354 holes. The pointer is geared from b1 to turn
/// once in twelve of the mechanism's months, so it passes a month on the ring in each lunation.
/// Every month begins at the mechanism's mean new moon, as the Egyptian lunar month began at the
/// Moon's morning invisibility, mostly the new-moon day [G2024]. Each month takes the name of the
/// Egyptian civil month it begins in, so when two begin in the same civil month the name repeats:
/// the ring is lifted and turned forward a month, as BTDR2020 propose for intercalation, the
/// scheme of Papyrus Carlsberg 9 with 309 months in 25 civil years [G2024].
///
/// There is no one-hole step every 76 years, though BTDR2020 add one: b1 turns once in 365¼
/// days, so the mechanism's month already is Callippus's, 27,759 days in 940 months, and the step
/// would put the months a day off the Moon every 76 years (owner, 2026-12-06).
///
/// Holes and day marks are counted clockwise from 12 seen from the front, 354 to the turn.
public struct LunarRing: Sendable, Equatable {
    /// Where the start of the first month (Thoth) sits on the plate, in holes clockwise from 12:
    /// the hole the peg is in; 0 ..< 354.
    public let start: Int
    /// Where the lunar-day pointer stands on the ring: day marks from Thoth's start; 0 ..< 354.
    public let reading: Fraction
    /// Where the pointer points on the plate, in day marks clockwise from 12; 0 ..< 354.
    public let pointer: Fraction
    /// The month the pointer is in on the ring, 1 ... 12.
    public let month: Int
    /// The day of that month the pointer reads, 1 ... 30.
    public let day: Int
    /// The lunation running now (counted from the reference new moon) repeats the previous one's
    /// name, the ring has been turned for it, and the pointer reads that name: an intercalary
    /// month. Under the manual setting
    /// an intercalation not yet made is no repeat: the ring, still behind, shows the next name. A
    /// ring set after the date shown (`intercalationsDue` below 0) already holds the turn.
    public let isRepeatedMonth: Bool
    /// Under the manual setting, the intercalations that have fallen due since the ring was last
    /// set and not been made: positive when the ring is behind, negative when the date is before
    /// the last setting. Always 0 under the automatic setting.
    public let intercalationsDue: Int

    public init(at moment: Moment, options: ReconstructionOptions = .standard) {
        // Re-anchored, the pointer keeps the back dials' months: it reads as the faithful gearing
        // would a little later (`Reanchor.monthShift`). Each month is still named by the civil
        // month its real new moon falls in, so the ring agrees with the Egyptian date beside it
        // (owner, 2026-12-08).
        let shift = options.reanchor?.monthShift ?? Fraction(0)
        let moment = moment.adding(days: shift)
        let lunation = Self.lunation(at: moment)
        let due = Self.intercalations(beforeLunation: lunation, shift: shift)
        let made = switch options.leapStep {
        case .automatic: due
        case .manual(let lastSet): Self.intercalations(beforeLunation: Self.lunation(at: lastSet.adding(days: shift)), shift: shift)
        }
        intercalationsDue = Int(due - made)
        start = Int(Self.ringStart(afterIntercalations: made))
        let marks = Self.pointerMarks(at: moment)
        let onRing = (marks - Fraction(Int128(start))).modulo(Fraction(Self.holeCount))
        let index = Self.monthStarts.lastIndex { Fraction($0) <= onRing }!
        pointer = marks
        reading = onRing
        month = index + 1
        day = Int((onRing - Fraction(Self.monthStarts[index])).floor) + 1
        // The pointer meets a month's start up to half a mark from its new moon, so near either
        // end of an intercalary lunation the ring may still read the month before, or already
        // the next: only the repeated month itself is called so.
        let civil = Self.civilMonth(lunation, shift: shift)
        isRepeatedMonth = civil == Self.civilMonth(lunation - 1, shift: shift)
            && intercalationsDue <= 0 && index == Int(((civil % 12) + 12) % 12)
    }

    /// The month's name on the ring.
    public var monthName: String { EgyptianCalendar.monthNames[month - 1] }

    /// "Pachon 14", or "Pachon 14 (repeated)" in an intercalary month.
    public var description: String { "\(monthName) \(day)" + (isRepeatedMonth ? " (repeated)" : "") }

    // MARK: The ring

    /// Holes, and day marks: twelve lunar months [BTDR2020 part 1].
    public static let holeCount = 354  // [BTDR2020 part 1]

    /// Days in each month, Thoth first: alternating 30 and 29, the "simple alternating pattern"
    /// BTDR2020 (part 2) suggest; which months were full isn't known (chosen).
    public static let monthLengths = (0..<12).map { $0.isMultiple(of: 2) ? 30 : 29 }  // [BTDR2020 part 2] suggestion

    /// Day marks from Thoth's start at which each month begins, and 354 at the end.
    public static let monthStarts = monthLengths.reduce(into: [0]) { $0.append($0.last! + $1) }

    // MARK: The lunar-day pointer (hypothetical)

    /// The pointer's train on b1, in mesh order: a fixed 20 meshing a 95 on a platform riding on b1,
    /// a 14 on the same arbor meshing a 96, and two 52s that carry the 96's motion back to the
    /// pointer's shaft, reversing it [BTDR2020 part 2, Fig. 1]. Only the ratio is used: the train
    /// has no GearSpecs and isn't drawn (owner, 2026-12-07; its gap in `Connections`).
    public static let trainTeeth = (fixed: 20, b: 95, c: 14, d: 96, e: 52, f: 52)  // [BTDR2020 part 2]

    /// The pointer's turns for one turn of b1. Relative to b1, the 95 turns 20/95 of b1's turn
    /// backwards against the fixed 20, the 96 then 14/96 of that, and the two 52s reverse it, so
    /// the pointer gains 20·14 / (95·96) on b1: 9400/9120 = 235/228, twelve of the mechanism's
    /// months for each turn [BTDR2020 part 2].
    public static let pointerTurnsPerB1Turn: Fraction = {
        let t = trainTeeth
        return Fraction(1) + Fraction(Int128(t.fixed * t.c), Int128(t.b * t.d)) * Fraction(Int128(t.e), Int128(t.f))
    }()

    /// The mechanism's mean synodic month in days: 19 years of 365¼ days in 235 months.
    public static let monthDays = MainDrive.daysPerTurn / Epoch.monthsPerYear

    /// The mean new moon the lunations are counted from: half a month before FM1, the Saros dial's
    /// full moon, when the Moon is at apogee and so at its mean place opposite the mean Sun.
    public static let referenceNewMoon = Epoch.moment.adding(days: -monthDays / Fraction(2))

    /// The pointer's turns since the reference new moon: b1's turns through the train.
    static func pointerTurns(at moment: Moment) -> Fraction {
        (MainDrive.turns(at: moment) - MainDrive.turns(at: referenceNewMoon)) * pointerTurnsPerB1Turn
    }

    /// Where the pointer points, in day marks clockwise from 12. It points straight up at the
    /// reference new moon (chosen: its setting on b1 isn't known, and only the ring's place against
    /// it matters).
    static func pointerMarks(at moment: Moment) -> Fraction {
        (pointerTurns(at: moment) * Fraction(holeCount)).modulo(Fraction(holeCount))
    }

    /// The lunation running at `moment`: 0 from the reference new moon to the next, negative before.
    /// Twelve to each turn of the pointer.
    static func lunation(at moment: Moment) -> Int128 {
        (pointerTurns(at: moment) * Fraction(12)).floor
    }

    /// The moment lunation `n` begins: a mean new moon.
    public static func monthStart(_ n: Int128) -> Moment {
        referenceNewMoon.adding(days: monthDays * Fraction(n))
    }

    // MARK: Naming and intercalation

    /// The Egyptian civil months from the start of Nabonassar's era to the one lunation `n` begins
    /// in, the five added days counted with the next Thoth (chosen: Carlsberg 9's scheme leaves
    /// them out [G2024]). Its remainder by 12 is the lunation's month, 0 for Thoth. Re-anchored,
    /// the lunation's real new moon is `shift` days before the faithful gearing's.
    static func civilMonth(_ n: Int128, shift: Fraction = Fraction(0)) -> Int128 {
        let days = (monthStart(n).adding(days: -shift).julianDay - EgyptianCalendar.eraStart.julianDay).floor
        let year = Fraction(days, 365).floor, dayOfYear = days - year * 365
        return min(year * 12 + dayOfYear / 30, year * 12 + 12)
    }

    /// The intercalary (repeated) months up to lunation `n`, counted from a fixed origin: the
    /// lunations less the civil months they are named by. Each month's name advances by one or
    /// stays, since no civil month (30 days, or 35 for Thoth with the added days) is shorter than a
    /// lunation.
    static func intercalations(beforeLunation n: Int128, shift: Fraction = Fraction(0)) -> Int128 {
        n - civilMonth(n, shift: shift)
    }

    /// Where Thoth's start sits after `k` intercalations, in holes clockwise from 12. A lunation's
    /// start on the ring falls 29½ marks after the last; the ring's months are 30 and 29, so with
    /// the ring turned forward 29 and 30 holes in turn at each intercalation, every month on the
    /// ring begins within half a mark of the pointer at its new moon.
    static func ringStart(afterIntercalations k: Int128) -> Int128 {
        (Fraction(59, 2) * Fraction(k)).floor.modulo(Int128(holeCount))
    }
}

private extension Int128 {
    func modulo(_ divisor: Int128) -> Int128 {
        let r = self % divisor
        return r < 0 ? r + divisor : r
    }
}
