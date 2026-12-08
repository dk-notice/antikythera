import Foundation
import Mechanism

/// `--train <output>` on its own: one output's train as text, crank first, each part with its
/// teeth, what drives it, what holds it and how fast it turns (step 17,
/// docs/features/one-train.md). Every number is Mechanism's (`Trains`): this only lays it out.
enum TrainListing {
    static func text(_ output: Trains.Output, options: ReconstructionOptions) -> String? {
        guard let chain = Trains.chain(output, options: options) else { return nil }
        let rows = rows(chain)
        let widths = (0..<6).map { column in rows.map { $0[column].count }.max()! }
        func pad(_ text: String, _ width: Int) -> String { text.padding(toLength: width, withPad: " ", startingAt: 0) }
        var lines = ["\(label(output, options: options)): its train from the crank (docs/features/one-train.md)", turnsExplained, ""]
        lines += rows.map { row in
            (0..<6).map { pad(row[$0], widths[$0]) }.joined(separator: "  ").appending("  " + row[6]).trimmingCharacters(in: .whitespaces)
        }
        return lines.joined(separator: "\n")
    }

    static let turnsExplained = "Turns a year: for one turn of b1 (365¼ days), positive clockwise seen from the front."

    /// The table, a heading row first: part, teeth, what drives it, what holds it, turns a year,
    /// days a turn, and a note. `TrainDrawing` draws the same rows.
    static func rows(_ chain: [Trains.Link]) -> [[String]] {
        [["Part", "Teeth", "Driven by", "Held by", "Turns a year", "Days a turn", ""]] + chain.map { link in
            [link.part, link.teeth.map(String.init) ?? "", link.drive?.text ?? "nothing drawn", link.heldBy ?? "nothing drawn",
             link.turnsPerYear.map(turns) ?? "?", link.turnsPerYear.map(days) ?? "?", note(link)]
        }
    }

    /// The output's name, marked when a gear in its train is hypothetical: "Mars (hypothetical)".
    static func label(_ output: Trains.Output, options: ReconstructionOptions) -> String {
        output.title + (Trains.isHypothetical(output, options: options) ? " (hypothetical)" : "")
    }

    /// "-133/284 (-0.4683)", or "0" for a part that stands still.
    static func turns(_ turns: Fraction) -> String {
        if turns.denominator == 1 { return "\(turns.numerator)" }
        return "\(turns) (\(String(format: "%.4f", turns.doubleValue)))"
    }

    /// Days for one turn, 365¼ over the turns a year; "fixed" for a part that stands still.
    static func days(_ turns: Fraction) -> String {
        guard turns != Fraction(0) else { return "fixed" }
        return String(format: "%.2f", abs((MainDrive.daysPerTurn / turns).doubleValue))
    }

    static func note(_ link: Trains.Link) -> String {
        var notes: [String] = []
        if let relativeTo = link.relativeTo { notes.append(relativeTo == "its own axle" ? "about its own axle" : "relative to \(relativeTo)") }
        if link.isMean { notes.append("on average") }
        if link.turnsPerYear == nil { notes.append("nothing drawn turns it") }
        return notes.joined(separator: ", ")
    }
}
