import Foundation
import Mechanism
import Scene
import Renderer

/// `--connections`: the connection audit (step 15, docs/features/connections.md) as text. Every
/// part the scene draws with the options given, every plate shown, with its class, what drives it
/// and what holds it, from Mechanism's `Connections`; then the known gaps, grouped by the step
/// that adds what's missing, and last those the owner decided to leave undrawn. Holds no data of
/// its own: it builds the scene to learn which parts are drawn, and reads the rest from Mechanism.
enum ConnectionAudit {
    /// Prints the audit. Returns the exit code.
    @MainActor
    static func print(_ options: ReconstructionOptions) -> Int32 {
        do {
            let scene = try MechanismScene(renderer: try FrameRenderer())
            Swift.print(text(options: options, drawn: drawn(by: scene, options: options)))
            return 0
        } catch {
            AntikytheraMain.report(error)
            return 1
        }
    }

    /// The names of the parts drawn with these options and every plate shown. Which parts are
    /// drawn doesn't change with the date.
    @MainActor
    static func drawn(by scene: MechanismScene, options: ReconstructionOptions) -> Set<String> {
        Set(scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: options).map(\.name))
    }

    /// A part that survives or is reconstructed but held by a hypothetical one: hiding the
    /// hypothetical parts leaves it held by nothing drawn (q1 and the Moon phase
    /// sphere, on the 2021 rod).
    static func isHeldOnlyByHypothetical(_ entry: Connections.Connection) -> Bool {
        guard entry.evidence != .hypothetical, let holder = entry.heldBy else { return false }
        return Connections.evidence(of: holder) == .hypothetical
    }

    static func text(options: ReconstructionOptions, drawn: Set<String>) -> String {
        let entries = Connections.all(options).filter { drawn.contains($0.part) }
        let rows = [("Part", "Class", "Driven by", "Held by")] + entries.map { entry in
            // The case is the one part that holds itself (step 23a); anything else unheld is a gap.
            var held = entry.heldBy ?? (entry.gaps.isEmpty ? "itself" : "nothing drawn (gap)")
            if isHeldOnlyByHypothetical(entry) { held += ", held only by a hypothetical part" }
            let fragment = Evidence.fragment(ofGear: entry.part).map { ", Fragment \($0)" } ?? ""
            return (entry.part, "\(entry.evidence)\(fragment)", entry.drive?.text ?? "nothing drawn (gap)", held)
        }
        let widths = (rows.map(\.0.count).max()!, rows.map(\.1.count).max()!, rows.map(\.2.count).max()!)
        func pad(_ text: String, _ width: Int) -> String { text.padding(toLength: width, withPad: " ", startingAt: 0) }
        var lines = ["What drives and holds each part drawn, every plate shown (docs/features/connections.md)", ""]
        lines += rows.map { "\(pad($0.0, widths.0))  \(pad($0.1, widths.1))  \(pad($0.2, widths.2))  \($0.3)" }

        // Each gap once, with every part it leaves unheld or undriven, by step.
        var gaps: [(gap: Connections.Gap, parts: [String])] = []
        for entry in entries {
            for gap in entry.gaps {
                if let i = gaps.firstIndex(where: { $0.gap == gap }) { gaps[i].parts.append(entry.part) } else { gaps.append((gap, [entry.part])) }
            }
        }
        lines += ["", gaps.isEmpty ? "Known gaps: none" : "Known gaps, by the step that adds what is missing:"]
        // The planned ones by step, then those left undrawn by the owner's decision.
        for (gap, parts) in gaps.sorted(by: { ($0.gap.step ?? .max) < ($1.gap.step ?? .max) }) {
            let when = gap.step.map { "step \($0)" } ?? "not planned"
            lines.append("  \(when): \(gap.missing): \(parts.joined(separator: ", "))")
        }
        let notDrawn = Connections.all(options).map(\.part).filter { !drawn.contains($0) }
        if !notDrawn.isEmpty {
            lines += ["", "Not drawn with these options: \(notDrawn.joined(separator: ", "))"]
        }
        return lines.joined(separator: "\n")
    }
}
