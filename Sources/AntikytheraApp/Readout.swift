import Foundation
import Mechanism

/// What `--readout` and the control channel's `readout` print: the moment and every dial's
/// reading, as plain text, one `name: value` per line, so a script or a test can pick out a line.
/// Step 2a prints the back pointers' positions as numbers; step 2b names them (months, years).
enum Readout {
    static func text(at moment: Moment) -> String {
        let date = CalendarDate(moment)
        let calendar = date.isJulian ? "Julian" : "Gregorian"
        let degrees = MainDrive.angle(at: moment) * 180 / .pi
        let dials = BackDials(at: moment)
        return """
            date: \(date) UT (\(calendar) calendar, \(date.historicalYear))
            julian day: \(String(format: "%.5f", moment.julianDay.doubleValue))
            b1 turns since epoch: \(String(format: "%.6f", MainDrive.turns(at: moment).doubleValue))
            b1 angle: \(String(format: "%.4f", degrees))° clockwise from the front
            mean sun longitude: \(decimal(dials.meanSunLongitude, places: 4))°
            metonic: \(cell(dials.metonicCell, of: 235))
            saros: \(cell(dials.sarosCell, of: 223))
            callippic: \(turns(dials.callippicTurns)) of a turn from straight down (76 years a turn; hypothetical)
            olympiad: \(turns(dials.olympiadTurns)) of a turn from straight down (4 years a turn)
            exeligmos: \(turns(dials.exeligmosTurns)) of a turn from zero (3 Saros a turn)
            lunar anomaly: \(turns(dials.lunarAnomalyTurns)) of a turn since apogee (mean rate)
            """
    }

    /// "cell 1 of 223, 0.4474 through": cells are numbered from 1, as on the dial.
    static func cell(_ position: Fraction, of count: Int) -> String {
        "cell \(position.floor + 1) of \(count), \(decimal(position.fractionalPart, places: 4)) through"
    }

    static func turns(_ value: Fraction) -> String {
        decimal(value, places: 6)
    }

    /// Cut, not rounded, to `places` decimals: a pointer a hair before the end of a cell reads
    /// 0.9999 through it, never 1.0000.
    static func decimal(_ value: Fraction, places: Int) -> String {
        var scale: Int128 = 1
        for _ in 0..<places { scale *= 10 }
        let cut = Double((value * Fraction(scale)).floor) / Double(scale)
        return String(format: "%.\(places)f", cut)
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
