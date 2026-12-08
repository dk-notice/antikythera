import Foundation
import Mechanism

/// `--train <output>` on its own: one output's train as text, crank first, each part with its
/// teeth, what drives it, what holds it and how fast it turns (step 17,
/// docs/features/one-train.md). Every number is Mechanism's (`Trains`): this only lays it out.
enum TrainListing {
    static func text(_ output: Trains.Output, options: ReconstructionOptions) -> String? {
        guard let chain = Trains.chain(output, options: options) else { return nil }
        let rows = [("Part", "Teeth", "Driven by", "Held by", "Turns a year", "Days a turn", "")] + chain.map { link in
            (link.part, link.teeth.map(String.init) ?? "", link.drive?.text ?? "nothing drawn", link.heldBy ?? "nothing drawn",
             link.turnsPerYear.map(turns) ?? "?", link.turnsPerYear.map(days) ?? "?", note(link))
        }
        func width(_ column: (Row) -> String) -> Int { rows.map { column($0).count }.max()! }
        let widths = [width(\.0), width(\.1), width(\.2), width(\.3), width(\.4), width(\.5)]
        func pad(_ text: String, _ width: Int) -> String { text.padding(toLength: width, withPad: " ", startingAt: 0) }
        var lines = ["\(label(output, options: options)): its train from the crank (docs/features/one-train.md)",
                     "Turns a year: for one turn of b1 (365¼ days), positive clockwise seen from the front.", ""]
        lines += rows.map { row in
            [pad(row.0, widths[0]), pad(row.1, widths[1]), pad(row.2, widths[2]), pad(row.3, widths[3]),
             pad(row.4, widths[4]), pad(row.5, widths[5]), row.6].joined(separator: "  ").trimmingCharacters(in: .whitespaces)
        }
        return lines.joined(separator: "\n")
    }

    /// The output's name, marked when a gear in its train is hypothetical: "Mars (hypothetical)".
    static func label(_ output: Trains.Output, options: ReconstructionOptions) -> String {
        output.title + (Trains.isHypothetical(output, options: options) ? " (hypothetical)" : "")
    }

    typealias Row = (String, String, String, String, String, String, String)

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
