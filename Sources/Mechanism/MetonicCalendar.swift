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
}
