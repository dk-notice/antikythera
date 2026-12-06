import Foundation
import Mechanism

/// What `--readout` and the control channel's `readout` print: the moment and every dial's
/// reading, as plain text, one `name: value` per line, so a script or a test can pick out a line.
/// Step 1 has only b1; later steps add each dial.
enum Readout {
    static func text(at moment: Moment) -> String {
        let date = CalendarDate(moment)
        let calendar = date.isJulian ? "Julian" : "Gregorian"
        let degrees = MainDrive.angle(at: moment) * 180 / .pi
        return """
            date: \(date) UT (\(calendar) calendar, \(date.historicalYear))
            julian day: \(String(format: "%.5f", moment.julianDay.doubleValue))
            b1 turns since epoch: \(String(format: "%.6f", MainDrive.turns(at: moment).doubleValue))
            b1 angle: \(String(format: "%.4f", degrees))° clockwise from the front
            """
    }
}

extension Moment {
    /// The moment `date` (the system clock's kind of date) stands for. Only the App reads the
    /// clock; Mechanism is handed the result (CLAUDE.md, "Time"). Whole seconds.
    init(_ date: Date) {
        // 1970-01-01 0h UT, where Date's reference for `timeIntervalSince1970` falls, is JD 2440587.5.
        let seconds = Int128(date.timeIntervalSince1970.rounded(.down))
        self.init(julianDay: Fraction(4_881_175, 2) + Fraction(seconds, 86_400))
    }
}
