/// The moments the app shows and moves between: from the start of the first day `CalendarDate`
/// can name, 1 January 4713 BC, to the last second of `CalendarDate.latestYear`. A run stops at
/// either end; a date, crank or step past one is refused, as far beyond the end the gear trains'
/// 128-bit fractions would overflow. The Mac's window and the web viewer both hold to it.
public enum ShownDates {
    public static let earliest = CalendarDate(year: -4712, month: 1, day: 1)!.moment
    public static let latest = CalendarDate(year: CalendarDate.latestYear, month: 12, day: 31,
                                            hour: 23, minute: 59, second: 59)!.moment

    /// Why `target` can't be shown, or nil.
    public static func problem(with target: Moment) -> String? {
        if target < earliest { return "before \(CalendarDate(earliest)), the earliest date shown" }
        if latest < target { return "after \(CalendarDate(latest)), the latest date shown" }
        return nil
    }
}
