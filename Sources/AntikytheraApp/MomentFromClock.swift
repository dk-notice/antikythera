import Foundation
import Mechanism

extension Moment {
    /// The moment `date` (the system clock's kind of date) stands for. Only the App reads the
    /// clock; Mechanism is handed the result (CLAUDE.md, "Time"). Whole seconds.
    init(_ date: Date) {
        // 1970-01-01 0h UT, where Date's reference for `timeIntervalSince1970` falls, is JD 2440587.5.
        let seconds = Int128(date.timeIntervalSince1970.rounded(.down))
        self.init(julianDay: Fraction(4_881_175, 2) + Fraction(seconds, 86_400))
    }
}
