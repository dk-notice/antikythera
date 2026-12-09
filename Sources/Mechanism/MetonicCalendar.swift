/// The lunisolar calendar on the Metonic spiral: 19 years of 235 month cells, twelve ordinary
/// years of 12 months and seven intercalary years of 13, each with month IV repeated. The months
/// are a version of the Corinthian calendar [F2008; J2020 §5].
public enum MetonicCalendar {
    /// The months in calendar order, I to XII, as inscribed on the dial [F2008-SI; J2020 Table 2].
    public static let monthNames = [
        "Phoinikaios", "Kraneios", "Lanotropios", "Machaneus", "Dodekateus", "Eukleios",
        "Artemisios", "Psydreus", "Gameilios", "Agrianios", "Panamos", "Apellaios",
    ]  // [J2020 Table 2]

    /// The intercalary years: the "well-distributed" cycle in its standard norm, which fits every
    /// surviving month on the dial [J2020 §5, Table 3; F2008-SI].
    public static let intercalaryYears: Set<Int> = [1, 3, 6, 9, 11, 14, 17]  // [J2020 §5]

    /// The month repeated in an intercalary year: IV, the only one attested on the dial (in year
    /// 11); the surviving months of years 1 and 3 allow only III or IV there [J2020 §5].
    public static let repeatedMonth = 4  // [J2020 §5]

    /// One month cell of the spiral.
    public struct Month: Sendable, Equatable, CustomStringConvertible {
        /// Year of the 19-year cycle, 1 ... 19.
        public let year: Int
        /// Month number in the calendar year, 1 ... 12.
        public let number: Int
        /// The second month IV of an intercalary year.
        public let isRepeat: Bool

        public var name: String { MetonicCalendar.monthNames[number - 1] }

        /// "IV Machaneus", or "IV Machaneus (repeated)" for the intercalary month.
        public var description: String {
            "\(Self.roman[number - 1]) \(name)" + (isRepeat ? " (repeated)" : "")
        }

        static let roman = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"]
    }

    /// Every cell's month, cell 1 first: 235 of them.
    public static let months: [Month] = (1...19).flatMap { year -> [Month] in
        (1...12).flatMap { number -> [Month] in
            let month = Month(year: year, number: number, isRepeat: false)
            guard intercalaryYears.contains(year), number == repeatedMonth else { return [month] }
            return [month, Month(year: year, number: number, isRepeat: true)]
        }
    }

    /// The month of cell `cell` (numbered from 1, as on the dial).
    public static func month(inCell cell: Int) -> Month {
        precondition((1...235).contains(cell), "MetonicCalendar: no cell \(cell)")
        return months[cell - 1]
    }

    // MARK: Skipped days

    /// Every month is counted as 30 days, numbered 1 to 30, but in 110 of the 235 one day number
    /// is skipped, so the cycle holds 125 × 30 + 110 × 29 = 6940 days. Each turn of the spiral
    /// is 47 months with 22 skipped days, so the months on one radius are all 30 days or all 29.
    /// The skipped day is inscribed just inside the innermost turn, on its radius (cells e1 ...
    /// e47): this table gives it by the innermost cell of the radius, 1 ... 47. It is the scheme
    /// IAM2016 reconstructs, a day skipped every 64 or 65 days in the 30-day count; its numbers in
    /// cells e1, e33, e35, e37, e39, e41, e43 and e45 survive [IAM2016 §4.4 ii, §4.5 Table 4.2;
    /// F2008].
    public static let skippedDayByRadius: [Int: Int] = [
        1: 1, 3: 5, 5: 9, 7: 13, 9: 17, 11: 21, 13: 26, 15: 30, 18: 4, 20: 8, 22: 12,
        24: 16, 26: 20, 28: 24, 30: 28, 33: 2, 35: 6, 37: 11, 39: 15, 41: 19, 43: 23, 45: 27,
    ]  // [IAM2016 Table 4.2]

    /// The radius cell `cell` lies on, numbered as its innermost cell, 1 ... 47.
    public static func radius(ofCell cell: Int) -> Int { (cell - 1) % 47 + 1 }

    /// The day number skipped in the month of cell `cell`, or nil in a 30-day month.
    public static func skippedDay(inCell cell: Int) -> Int? { skippedDayByRadius[radius(ofCell: cell)] }

    /// The day numbers the month of cell `cell` counts, in order: 1 ... 30 less its skipped day.
    public static func dayNumbers(inCell cell: Int) -> [Int] {
        let skipped = skippedDay(inCell: cell)
        return (1...30).filter { $0 != skipped }
    }

    /// The calendar day the Metonic pointer shows, read from how far it is through its cell: the
    /// month's days take equal shares of the cell, as the gearing turns the pointer evenly. The
    /// dial itself marks only months; reading a day from the pointer's place in a cell is this
    /// project's (chosen, step 25a). `through` is 0 ..< 1; exactly 1 (a pointer stopped at the
    /// end of its slot) reads the last day.
    public static func day(inCell cell: Int, through: Fraction) -> Int {
        let days = dayNumbers(inCell: cell)
        let index = (through * Fraction(Int128(days.count))).floor
        return days[min(Int(index), days.count - 1)]
    }
}
