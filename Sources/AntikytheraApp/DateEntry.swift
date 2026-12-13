import Mechanism

/// A date as a person types it into the window's date field or the `date` command: the
/// command-line form (`-204-05-12`, `2026-12-06T18:30`), or as historians write it, with the era
/// and the month's name: `205 BC May 12`, `205 BC May 12 13:21`, `May 12 205 BC`, `AD 2026 Dec 6`.
/// A year without an era is AD in the historians' form. Years before 1582 October 15 are Julian
/// calendar years, as everywhere in the app; 1 BC is year 0 (`CalendarDate`).
enum DateEntry {
    static let example = "-204-05-12, 205 BC May 12 13:21 or 2026-12-06T18:30 (UT)"

    /// The date typed, or nil if it isn't one.
    static func parse(_ text: String) -> CalendarDate? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        if let date = CalendarDate(trimmed) { return date }
        return historical(trimmed)
    }

    /// `205 BC May 12 13:21:00`, `AD 2026 Dec 6 18:30:00`: the historians' form, which `parse`
    /// reads back. The date field shows it.
    static func text(_ date: CalendarDate) -> String {
        let month = months[date.month - 1].prefix(3).capitalized
        let year = date.year <= 0 ? "\(1 - date.year) BC" : "AD \(date.year)"
        return "\(year) \(month) \(date.day) " + String(format: "%02d:%02d:%02d", date.hour, date.minute, date.second)
    }

    /// Digits only: `Int` alone would read "+5" as 5.
    private static func isDigits(_ text: some StringProtocol) -> Bool {
        !text.isEmpty && text.allSatisfy { $0.isASCII && $0.isNumber }
    }

    private static let months = ["january", "february", "march", "april", "may", "june", "july",
                                 "august", "september", "october", "november", "december"]

    /// `<year> [BC|AD] <month> <day> [<time>]` or `<month> <day> <year> [BC|AD] [<time>]`, with the
    /// era also allowed before the year; commas ignored.
    private static func historical(_ text: String) -> CalendarDate? {
        var words = text.lowercased().split(whereSeparator: { $0 == " " || $0 == "," }).map(String.init)
        // The time, if any, is last.
        var clock = [0, 0, 0]
        if let last = words.last, last.contains(":") {
            let parts = last.split(separator: ":", omittingEmptySubsequences: false)
            guard (2...3).contains(parts.count), parts.allSatisfy({ $0.count == 2 && isDigits($0) }),
                  case let numbers = parts.compactMap({ Int($0) }), numbers.count == parts.count else { return nil }
            clock = numbers + [0]
            words.removeLast()
        }
        let eras = words.filter { ["bc", "bce", "ad", "ce"].contains($0) }
        let eraIndex = words.firstIndex { eras.contains($0) }
        words.removeAll { eras.contains($0) }
        guard words.count == 3, eras.count <= 1 else { return nil }
        let era = eras.first
        // The month is the word that names one (three letters at least); the year comes first or last.
        guard let monthIndex = words.firstIndex(where: { Int($0) == nil }), words[monthIndex].count >= 3,
              let month = months.firstIndex(where: { $0.hasPrefix(words[monthIndex]) }) else { return nil }
        let numbers = words.enumerated().filter { $0.offset != monthIndex }.map(\.element)
        let (yearText, dayText) = monthIndex == 0 ? (numbers[1], numbers[0]) : monthIndex == 1 ? (numbers[0], numbers[1]) : ("", "")
        // The era stands next to the year: in the first two places when the year comes first, the
        // last two when it comes last. So `5 May 12 BC` (day first) is refused, not read as 5 BC
        // May 12 (fresh-eyes review, step 14).
        if let eraIndex, monthIndex == 1 ? eraIndex > 1 : eraIndex < 2 { return nil }
        guard isDigits(yearText), isDigits(dayText), let written = Int(yearText), written >= 1,
              let day = Int(dayText) else { return nil }
        let year = era == "bc" || era == "bce" ? 1 - written : written
        return CalendarDate(year: year, month: month + 1, day: day, hour: clock[0], minute: clock[1], second: clock[2])
    }
}
