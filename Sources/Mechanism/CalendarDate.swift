/// A date and time of day (UT) on the civil calendar: the Julian calendar before 15 October 1582,
/// the Gregorian from then on, as astronomers count them (CLAUDE.md, "Time"). Years are
/// astronomical: 1 BC is year 0, 205 BC is year −204.
///
/// Conversion to and from Julian days follows Meeus's method [M1998 ch.7], worked in whole numbers
/// so it is exact: his constants 365.25 and 30.6001 become 1461/4 and 306001/10000. Valid from
/// 1 January 4713 BC, 0h (Julian day −0.5), to the end of AD 999,999 (`latestYear`).
public struct CalendarDate: Sendable, Hashable, CustomStringConvertible {
    public let year: Int
    public let month: Int
    public let day: Int
    public let hour: Int
    public let minute: Int
    public let second: Int

    /// Nil unless it is a real date and time: a month 1...12, a day that month has (29 February
    /// only in leap years), a time from 00:00:00 to 23:59:59, not in the ten days dropped in
    /// October 1582, not before 1 January 4713 BC and not after `latestYear`.
    public init?(year: Int, month: Int, day: Int, hour: Int = 0, minute: Int = 0, second: Int = 0) {
        guard (1...12).contains(month), (0..<24).contains(hour), (0..<60).contains(minute),
              (0..<60).contains(second), (-4712...Self.latestYear).contains(year) else { return nil }
        let julian = Self.isJulian(year: year, month: month, day: day)
        guard (1...Self.daysIn(month: month, year: year, julian: julian)).contains(day) else { return nil }
        // 5 to 14 October 1582 never happened: the 4th (Julian) was followed by the 15th (Gregorian).
        if year == 1582 && month == 10 && (5...14).contains(day) { return nil }
        (self.year, self.month, self.day) = (year, month, day)
        (self.hour, self.minute, self.second) = (hour, minute, second)
    }

    /// The date and time at `moment`, to the nearest second.
    public init(_ moment: Moment) {
        // Whole seconds since the midnight that starts Julian day 0's civil date.
        let seconds = ((moment.julianDay + Fraction(1, 2)) * Fraction(86_400) + Fraction(1, 2)).floor
        let z = Self.floorDivide(seconds, 86_400)
        let secondOfDay = Int(seconds - z * 86_400)
        // Meeus, ch.7, "Calculation of the calendar date from the JD".
        var a = z
        if z >= Self.firstGregorianDay {
            let alpha = Self.floorDivide(4 * z - 7_468_865, 146_097)  // ⌊(Z − 1867216.25) / 36524.25⌋
            a = z + 1 + alpha - Self.floorDivide(alpha, 4)
        }
        let b = a + 1524
        let c = Self.floorDivide(20 * b - 2442, 7305)                  // ⌊(B − 122.1) / 365.25⌋
        let d = Self.floorDivide(1461 * c, 4)                          // ⌊365.25 C⌋
        let e = Self.floorDivide(10_000 * (b - d), 306_001)            // ⌊(B − D) / 30.6001⌋
        let day = b - d - Self.floorDivide(306_001 * e, 10_000)
        let month = e < 14 ? e - 1 : e - 13
        let year = month > 2 ? c - 4716 : c - 4715
        (self.year, self.month, self.day) = (Int(year), Int(month), Int(day))
        (hour, minute, second) = (secondOfDay / 3600, secondOfDay / 60 % 60, secondOfDay % 60)
    }

    /// Parses `-204-05-12`, `2026-12-06T18:30` or `2026-12-06 18:30:15` (UT). Nil if it isn't a
    /// real date.
    public init?(_ text: String) {
        // Spaces round the date dropped; empty pieces inside kept, so "T2026-12-06" or a doubled
        // separator is refused, not read as midnight.
        let trimmed = text.drop(while: { $0 == " " }).reversed().drop(while: { $0 == " " }).reversed()
        let parts = String(trimmed).split(omittingEmptySubsequences: false, whereSeparator: { $0 == "T" || $0 == " " })
        guard (1...2).contains(parts.count) else { return nil }
        var datePart = parts[0]
        var sign = 1
        if datePart.first == "-" { sign = -1; datePart = datePart.dropFirst() }
        let fields = datePart.split(separator: "-", omittingEmptySubsequences: false)
        let time = parts.count == 2 ? parts[1].split(separator: ":", omittingEmptySubsequences: false) : []
        let isDigits = { (s: Substring) in !s.isEmpty && s.allSatisfy { $0.isASCII && $0.isNumber } }
        guard fields.count == 3, fields.allSatisfy(isDigits), parts.count == 1 || (2...3).contains(time.count),
              time.allSatisfy({ isDigits($0) && $0.count == 2 }), fields[1].count == 2, fields[2].count == 2,
              let year = Int(fields[0]), let month = Int(fields[1]), let day = Int(fields[2]) else { return nil }
        let clock = time.compactMap { Int($0) } + [0, 0, 0]
        self.init(year: sign * year, month: month, day: day, hour: clock[0], minute: clock[1], second: clock[2])
    }

    /// The moment this date and time begins.
    public var moment: Moment {
        // Meeus, ch.7, eq. 7.1, for the date's 0h: JD = ⌊365.25(Y + 4716)⌋ + ⌊30.6001(M + 1)⌋ + D + B − 1524.5,
        // with January and February counted as months 13 and 14 of the year before.
        var (y, m) = (Int128(year), Int128(month))
        if m <= 2 { y -= 1; m += 12 }
        var b: Int128 = 0
        if !Self.isJulian(year: year, month: month, day: day) {
            let a = Self.floorDivide(y, 100)
            b = 2 - a + Self.floorDivide(a, 4)
        }
        let dayNumber = Self.floorDivide(1461 * (y + 4716), 4) + Self.floorDivide(306_001 * (m + 1), 10_000)
            + Int128(day) + b - 1524
        let secondOfDay = Int128(hour * 3600 + minute * 60 + second)
        return Moment(julianDay: Fraction(dayNumber) - Fraction(1, 2) + Fraction(secondOfDay, 86_400))
    }

    /// The same day and time a number of calendar months later (negative: earlier); a year is 12.
    /// A day the month lacks becomes its last (31 January + 1 month is 28 or 29 February), and a
    /// day dropped in October 1582 becomes the 15th, the first day that exists after it. Nil
    /// before 1 January 4713 BC or after `latestYear`.
    public func adding(months: Int) -> CalendarDate? {
        // Months counted from January of year 0, so BC years divide the same way as AD ones.
        // In 128 bits, so a huge count can't overflow before the year is refused.
        let total = Int128(year) * 12 + Int128(month - 1) + Int128(months)
        let years = Self.floorDivide(total, 12)
        guard let newYear = Int(exactly: years) else { return nil }
        let newMonth = Int(total - years * 12) + 1
        guard (-4712...Self.latestYear).contains(newYear) else { return nil }
        var newDay = min(day, Self.daysIn(month: newMonth, year: newYear,
                                          julian: Self.isJulian(year: newYear, month: newMonth, day: 1)))
        if newYear == 1582 && newMonth == 10 && (5...14).contains(newDay) { newDay = 15 }
        return CalendarDate(year: newYear, month: newMonth, day: newDay, hour: hour, minute: minute, second: second)
    }

    /// Whether the date is on the Julian calendar (before 15 October 1582).
    public var isJulian: Bool {
        Self.isJulian(year: year, month: month, day: day)
    }

    /// `-204-05-12 00:00:00`, the form `init?(_ text:)` reads.
    public var description: String {
        let y = year < 0 ? "-" + pad(-year, 4) : pad(year, 4)
        return "\(y)-\(pad(month, 2))-\(pad(day, 2)) \(pad(hour, 2)):\(pad(minute, 2)):\(pad(second, 2))"
    }

    /// The year as historians write it: "205 BC", "AD 2026".
    public var historicalYear: String {
        year <= 0 ? "\(1 - year) BC" : "AD \(year)"
    }

    private func pad(_ n: Int, _ width: Int) -> String {
        let s = String(n)
        return String(repeating: "0", count: max(0, width - s.count)) + s
    }

    /// The last year a date may have. Far past any date of interest, yet far short of where the
    /// gear trains' 128-bit fractions overflow and trap: with a setting other than the default,
    /// the readout traps at year 800,000,000,000,000,000 but not at 10^17 (step 9b).
    public static let latestYear = 999_999  // chosen: not published (step 9b)

    /// The most days, months or years one step moves either way. Chosen: not published.
    public static let maximumStep = 100_000

    /// The Julian day number of 15 October 1582, the first Gregorian date.
    static let firstGregorianDay: Int128 = 2_299_161

    static func isJulian(year: Int, month: Int, day: Int) -> Bool {
        (year, month, day) < (1582, 10, 15)
    }

    static func daysIn(month: Int, year: Int, julian: Bool) -> Int {
        switch month {
        case 2:
            let leap = julian ? year % 4 == 0 : (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
            return leap ? 29 : 28
        case 4, 6, 9, 11: return 30
        default: return 31
        }
    }

    /// Division rounding towards minus infinity, as Meeus's "integer part" needs for the
    /// quantities that can be negative.
    static func floorDivide(_ a: Int128, _ b: Int128) -> Int128 {
        Fraction(a, b).floor
    }
}
