/// The Egyptian civil calendar, the "wandering" year the front dial's calendar ring is engraved
/// with: twelve months of 30 days and five added (epagomenal) days, 365 days every year with no
/// leap day, so it slips a quarter day a year against the seasons [IAM2016 §3].
///
/// Dates are counted from the era Ptolemy dates by: Thoth 1 of year 1 of Nabonassar, 26 February
/// 747 BC, noon of Julian day 1448638 [Almagest III.7]. Here a day runs from midnight
/// UT to midnight (chosen: the Egyptian day began at dawn, and Alexandria is about 2 hours ahead
/// of UT), so a date is the one in force for most of the UT day.
public enum EgyptianCalendar {
    /// Thoth 1 of Nabonassar year 1, 0h UT: Julian day 1448637.5 [Almagest III.7].
    public static let eraStart = Moment(julianDay: Fraction(2_897_275, 2))  // [Almagest III.7]

    /// The months in order, in their Greek forms; the last "month" is the five added days. Pachon,
    /// Payni and Epeiph survive on the ring, running clockwise [IAM2016 §3]; the others are the
    /// usual Greek forms of the same calendar.
    public static let monthNames = ["Thoth", "Phaophi", "Athyr", "Choiak", "Tybi", "Mecheir",
                                    "Phamenoth", "Pharmouthi", "Pachon", "Payni", "Epeiph", "Mesore",
                                    "Epagomenai"]  // Pachon, Payni, Epeiph: [IAM2016 §3]

    /// Days into the Egyptian year at `moment`, from Thoth 1 at 0h UT; 0 ..< 365, exactly.
    public static func dayOfYear(at moment: Moment) -> Fraction {
        (moment.julianDay - eraStart.julianDay).modulo(Fraction(365))
    }

    /// A date in the Egyptian year.
    public struct Date: Sendable, Equatable, CustomStringConvertible {
        /// 1 ... 13: the twelve months, then the added days.
        public let month: Int
        /// 1 ... 30, or 1 ... 5 among the added days.
        public let day: Int

        /// The date `days` into the year (0 ..< 365; the whole days count).
        public init(daysIntoYear days: Fraction) {
            let index = Int(days.modulo(Fraction(365)).floor)
            month = index / 30 + 1
            day = index % 30 + 1
        }

        public var monthName: String { EgyptianCalendar.monthNames[month - 1] }

        /// "Pachon 12", or "added day 3".
        public var description: String {
            month == 13 ? "added day \(day)" : "\(monthName) \(day)"
        }
    }
}
