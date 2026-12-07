import AppKit
import Mechanism
import SwiftUI

/// The bar along the window's bottom: the face to look at, the date (typed, stepped, or now), and
/// running on by itself. Every control sends a `ControlCommand` through `Viewer.perform`, as the
/// control channel does, so what is checked through the channel is what these buttons do.
struct ControlBar: View {
    let viewer: Viewer
    /// What is being typed into the date field; nil while it isn't being edited, when the field
    /// shows the moment.
    @State private var draft: String?
    @State private var refused = false
    @FocusState private var editing: Bool

    var body: some View {
        HStack(spacing: 10) {
            Button("Front") { run(.view(.front)) }
            Button("Back") { run(.view(.back)) }
            Divider().frame(height: 18)
            stepButtons(back: true)
            dateField
            stepButtons(back: false)
            Button("Now") { run(.now) }
            Divider().frame(height: 18)
            playButtons
            speedMenu
        }
        .controlSize(.small)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
        .padding(10)
    }

    private func stepButtons(back: Bool) -> some View {
        let units: [ControlCommand.StepUnit] = back ? [.year, .month, .day] : [.day, .month, .year]
        return HStack(spacing: 4) {
            ForEach(units, id: \.self) { unit in
                Button(back ? "− \(unit.rawValue.capitalized)" : "\(unit.rawValue.capitalized) +") {
                    run(.step(count: back ? -1 : 1, unit: unit))
                }
                .help(back ? "Back a \(unit.rawValue)" : "Forward a \(unit.rawValue)")
            }
        }
    }

    private var dateField: some View {
        TextField("Date", text: Binding(
            get: { draft ?? DateEntry.text(CalendarDate(viewer.moment)) },
            set: { draft = $0; refused = false }))
            .focused($editing)
            .frame(width: 190)
            .multilineTextAlignment(.center)
            .monospacedDigit()
            .help("Type a date in UT and press Return: \(DateEntry.example)")
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(.red, lineWidth: refused ? 1.5 : 0))
            .onSubmit {
                guard let text = draft else { return }
                if let date = DateEntry.parse(text), (try? viewer.perform(.date(date))) != nil {
                    draft = nil
                    editing = false
                } else {
                    refused = true
                }
            }
            .onChange(of: editing) { _, now in
                // Leaving the field without Return drops what was typed.
                if !now { draft = nil; refused = false }
            }
            .onExitCommand { editing = false }
    }

    private var playButtons: some View {
        let running = viewer.running
        let magnitude = viewer.speed < Fraction(0) ? -viewer.speed : viewer.speed
        return HStack(spacing: 4) {
            Button { run(.run(daysPerSecond: -magnitude)) } label: { Image(systemName: "backward.fill") }
                .help("Run backwards")
                .disabled(running.map { $0.daysPerSecond < Fraction(0) } ?? false)
            Button { run(.stop) } label: { Image(systemName: "pause.fill") }
                .help("Stop (space plays and stops)")
                .disabled(running == nil)
            Button { run(.run(daysPerSecond: magnitude)) } label: { Image(systemName: "play.fill") }
                .help("Run forwards")
                .disabled(running.map { Fraction(0) < $0.daysPerSecond } ?? false)
        }
    }

    /// The speed, picked from `Running.presets`: picking one runs at it, keeping the direction of
    /// the last run.
    private var speedMenu: some View {
        let magnitude = viewer.speed < Fraction(0) ? -viewer.speed : viewer.speed
        let name = Running.presets.first { $0.daysPerSecond == magnitude }?.name ?? "\(magnitude) days a second"
        return Menu(name) {
            ForEach(Running.presets, id: \.name) { preset in
                Button(preset.name) {
                    let backwards = viewer.speed < Fraction(0)
                    run(.run(daysPerSecond: backwards ? -preset.daysPerSecond : preset.daysPerSecond))
                }
            }
        }
        .fixedSize()
    }

    private func run(_ command: ControlCommand) {
        _ = try? viewer.perform(command)  // a refused step (before 4713 BC) leaves the date as it was
    }
}
