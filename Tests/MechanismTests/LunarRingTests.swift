import Testing
@testable import Mechanism

/// Budiselic et al.'s 354-day lunar ring and its hypothetical lunar-day pointer (`LunarRing`,
/// `ReconstructionOptions.calendarRing`).
@Suite struct LunarRingTests {
    static let lunar = ReconstructionOptions(calendarRing: .lunar354)

    /// Every lunation from 500 BC to AD 2100.
    static let lunations: ClosedRange<Int128> = {
        let first = LunarRing.lunation(at: CalendarDate(year: -499, month: 1, day: 1)!.moment)
        let last = LunarRing.lunation(at: CalendarDate(year: 2100, month: 1, day: 1)!.moment)
        return first...last
    }()

    /// The 2021 ring stays the default.
    @Test func defaultIsThe365Ring() {
        #expect(ReconstructionOptions.standard.calendarRing == .egyptian365)
    }

    /// BTDR2020's train, R = 95·96 / (95·96 + 20·14) = 9120/9400 of a year for each turn [BTDR2020
    /// part 2]: the pointer turns 235/228 times for each turn of b1, twelve of the mechanism's months.
    @Test func trainTurnsOnceInTwelveMonths() {
        #expect(LunarRing.pointerTurnsPerB1Turn == Fraction(9400, 9120))
        #expect(LunarRing.pointerTurnsPerB1Turn == Epoch.monthsPerYear / Fraction(12))
        #expect(LunarRing.monthDays == Fraction(27759, 940))  // Callippus's month: 27,759 days in 940
    }

    /// The ring: 354 marks in twelve months of 30 and 29 days.
    @Test func ringHasTwelveMonthsOf354Days() {
        #expect(LunarRing.monthLengths.count == 12)
        #expect(LunarRing.monthStarts.last == LunarRing.holeCount)
        #expect(Set(LunarRing.monthLengths) == [29, 30])
    }

    /// A lunation begins at the mechanism's mean new moon: the Moon pointer within the lunar
    /// anomaly's reach of the mean Sun (the pin-and-slot moves the Moon at most asin(1.1/9.6),
    /// 6.6°, from its mean place [F2006]), and the pointer exactly on a twelfth of its turn.
    @Test func lunationsBeginAtNewMoon() {
        for n in stride(from: Self.lunations.lowerBound, through: Self.lunations.upperBound, by: 97) {
            let start = LunarRing.monthStart(n)
            #expect(LunarRing.lunation(at: start) == n)
            #expect(LunarRing.lunation(at: start.adding(days: Fraction(-1, 1000))) == n - 1)
            var elongation = Moon(at: start).elongation
            if elongation > 180 { elongation -= 360 }
            #expect(abs(elongation) < 6.7)
        }
    }

    /// Each lunation is named for the Egyptian civil month it begins in, Thoth for the added days.
    @Test func monthsAreNamedByTheCivilMonth() {
        for n in stride(from: Self.lunations.lowerBound, through: Self.lunations.upperBound, by: 7) {
            let civil = EgyptianCalendar.Date(daysIntoYear: EgyptianCalendar.dayOfYear(at: LunarRing.monthStart(n)))
            #expect(Int(LunarRing.civilMonth(n).modulo12) == (civil.month == 13 ? 0 : civil.month - 1))
        }
    }

    /// At each new moon the lunar-day pointer stands within half a mark of the start of the month
    /// named for that lunation, every lunation from 500 BC to AD 2100, so day 1 begins with it.
    @Test func pointerMeetsEachMonthAtItsStart() {
        for n in Self.lunations {
            let ring = LunarRing(at: LunarRing.monthStart(n), options: Self.lunar)
            let name = Int(LunarRing.civilMonth(n).modulo12)
            var off = (ring.reading - Fraction(LunarRing.monthStarts[name])).modulo(Fraction(354))
            if off > Fraction(177) { off = off - Fraction(354) }
            #expect(off >= Fraction(-1, 2) && off <= Fraction(1, 2))
            #expect(ring.intercalationsDue == 0)
        }
    }

    /// The ring moves only when a month's name repeats, forward by 29 and 30 holes in turn, and the
    /// peg is always in a hole. Each lunation is read a day in, past the half mark by which the
    /// pointer may still be in the month before (`onlyTheRepeatedMonthIsCalledRepeated`).
    @Test func ringTurnsAMonthAtEachIntercalation() {
        func dayIn(_ n: Int128) -> Moment { LunarRing.monthStart(n).adding(days: Fraction(1)) }
        var previous = LunarRing(at: dayIn(Self.lunations.lowerBound), options: Self.lunar)
        var lastMove = 0
        for n in Self.lunations.dropFirst() {
            let ring = LunarRing(at: dayIn(n), options: Self.lunar)
            #expect((0..<354).contains(ring.start))
            let move = (ring.start - previous.start + 354) % 354
            if ring.isRepeatedMonth {
                #expect(move == 29 || move == 30)
                #expect(move != lastMove)
                lastMove = move
            } else {
                #expect(move == 0)
            }
            previous = ring
        }
    }

    /// Papyrus Carlsberg 9's count: 309 lunar months in 25 civil years, so 9 repeated names
    /// [G2024]. Every 25 civil years from a Thoth 1 hold 308 or 309 lunation starts (9125 days at
    /// 29.53 days each), so 8 or 9 repeats; 250 years hold 90 to within one.
    @Test func ninePerTwentyFiveCivilYears() {
        func repeats(from: Moment, years: Int) -> Int {
            let first = LunarRing.lunation(at: from) + 1
            let last = LunarRing.lunation(at: from.adding(days: Fraction(365 * years)))
            return (first...last).filter { LunarRing.civilMonth($0) == LunarRing.civilMonth($0 - 1) }.count
        }
        let thoth1 = EgyptianCalendar.eraStart.adding(days: Fraction(365 * 250))  // 497 BC
        for year in stride(from: 0, to: 2600, by: 25) {
            #expect([8, 9].contains(repeats(from: thoth1.adding(days: Fraction(365 * year)), years: 25)))
        }
        #expect((89...91).contains(repeats(from: thoth1, years: 250)))
    }

    /// Manual: the ring stays where it was last set, so for each intercalation since, the pointer
    /// reads a month behind; the automatic ring is unchanged until one falls due.
    @Test func manualRingStaysUntilSet() {
        let set = LunarRing.monthStart(500).adding(days: Fraction(3))
        let options = ReconstructionOptions(leapStep: .manual(lastStep: set), calendarRing: .lunar354)
        #expect(LunarRing(at: set, options: options) == LunarRing(at: set, options: Self.lunar))
        let later = LunarRing.monthStart(540).adding(days: Fraction(3))
        let held = LunarRing(at: later, options: options), free = LunarRing(at: later, options: Self.lunar)
        let due = Int(LunarRing.intercalations(beforeLunation: 540) - LunarRing.intercalations(beforeLunation: 500))
        #expect(due > 0 && held.intercalationsDue == due)
        #expect(held.start == LunarRing(at: set, options: options).start)
        #expect(held.start != free.start)
    }

    /// Manual, an intercalation not yet made is no repeat: the ring, a month behind, shows the
    /// next name, not "(repeated)"; once made, the repeat shows as under the automatic step.
    @Test func manualRingShowsARepeatOnlyOnceItIsMade() throws {
        let n = try #require((Int128(600)...Int128(700)).first { LunarRing.civilMonth($0) == LunarRing.civilMonth($0 - 1) })
        let now = LunarRing.monthStart(n).adding(days: Fraction(3))
        #expect(LunarRing(at: now, options: Self.lunar).isRepeatedMonth)
        let behind = LunarRing(at: now, options: ReconstructionOptions(
            leapStep: .manual(lastStep: LunarRing.monthStart(n - 5)), calendarRing: .lunar354))
        #expect(behind.intercalationsDue == 1)
        #expect(!behind.isRepeatedMonth)
        let made = LunarRing(at: now, options: ReconstructionOptions(
            leapStep: .manual(lastStep: now), calendarRing: .lunar354))
        #expect(made.isRepeatedMonth)
    }

    /// "(repeated)" names only the month that repeats. The pointer meets a month's start up to
    /// half a mark from its new moon, so for some hours at each end of an intercalary lunation
    /// it still reads the month before or already the next: those hours are no repeat. Checked
    /// hour by hour across both ends of every intercalary month from 500 BC to AD 2100.
    @Test func onlyTheRepeatedMonthIsCalledRepeated() {
        var straddling = 0
        for n in Self.lunations.dropFirst() where LunarRing.civilMonth(n) == LunarRing.civilMonth(n - 1) {
            let repeated = Int(LunarRing.civilMonth(n).modulo12) + 1
            for edge in [LunarRing.monthStart(n), LunarRing.monthStart(n + 1)] {
                for hour in -14...14 {
                    let ring = LunarRing(at: edge.adding(days: Fraction(Int128(hour), 24)), options: Self.lunar)
                    if ring.isRepeatedMonth { #expect(ring.month == repeated) }
                    if LunarRing.lunation(at: edge.adding(days: Fraction(Int128(hour), 24))) == n && ring.month != repeated {
                        straddling += 1
                    }
                }
            }
        }
        // The case the test is for does happen: some hours of an intercalary lunation read
        // another month.
        #expect(straddling > 0)
    }

    /// The pointer reads a day of a month: 1 to 30, and no more than its month's length.
    @Test func readingIsADayOfItsMonth() {
        for n in stride(from: Int128(0), through: 30, by: 1) {
            for day in [0, 7, 14, 29] {
                let ring = LunarRing(at: LunarRing.monthStart(n).adding(days: Fraction(day)), options: Self.lunar)
                #expect((1...LunarRing.monthLengths[ring.month - 1]).contains(ring.day))
            }
        }
    }
}

extension Int128 {
    fileprivate var modulo12: Int128 { ((self % 12) + 12) % 12 }
}
