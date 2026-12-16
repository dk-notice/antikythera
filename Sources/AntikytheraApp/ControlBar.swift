import AppKit
import Mechanism
import SwiftUI

/// The bar along the window's bottom: the face or side to look at, the date (typed, stepped, now,
/// the epoch or a moment worth seeing), the crank, and running on by itself. Every control sends a `ControlCommand` through `Viewer.perform`, as the
/// control channel does, so what is checked through the channel is what these buttons do.
struct ControlBar: View {
    let viewer: Viewer
    /// The date field's text: the moment shown, or what is being typed. A plain `@State` the
    /// moment is copied into: a text field bound to a computed value kept showing the date it
    /// opened with while the window ran on.
    @State private var text = ""
    @State private var refused = false
    @FocusState private var editing: Bool

    var body: some View {
        HStack(spacing: 10) {
            Button("Front") { run(.view(.front)) }
            Button("Back") { run(.view(.back)) }
            Button("Side") { run(.view(.side)) }
                .help("Look at the right side, where the crank comes out")
            Divider().frame(height: 18)
            stepButtons(back: true)
            dateField
            stepButtons(back: false)
            Button("Now") { run(.now) }
            Button("Epoch") { run(.epoch) }
                .help("Go to the epoch, \(DateEntry.text(Epoch.date)) UT: the first full moon of the Saros dial, where the dials start")
            Menu("Moments") { MomentsMenu(viewer: viewer) }
                .fixedSize()
                .help("Go to a date worth seeing: the next full moon, eclipse, Games…")
            Divider().frame(height: 18)
            CrankKnob(viewer: viewer) { editing = false }
            Divider().frame(height: 18)
            playButtons
            speedMenu
            Divider().frame(height: 18)
            Button { viewer.settingsShown.toggle() } label: { Label("Settings", systemImage: "sidebar.right") }
                .help("Show or hide the Settings panel (⌃⌘I)")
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
        TextField("Date", text: $text)
            .focused($editing)
            .frame(width: 190)
            .multilineTextAlignment(.center)
            .monospacedDigit()
            .help("Type a date in UT and press Return: \(DateEntry.example)")
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(.red, lineWidth: refused ? 1.5 : 0))
            .onSubmit {
                if let date = DateEntry.parse(text), (try? viewer.perform(.date(date))) != nil {
                    editing = false
                } else {
                    refused = true
                }
            }
            .onChange(of: text) { refused = false }
            .onChange(of: viewer.moment, initial: true) { showMoment() }
            .onChange(of: editing) { _, now in
                // Leaving the field without Return drops what was typed.
                if !now { showMoment() }
            }
            .onExitCommand { editing = false }
    }

    /// Puts the moment into the field, unless someone is typing there.
    private func showMoment() {
        guard !editing else { return }
        text = DateEntry.text(CalendarDate(viewer.moment))
        refused = false
    }

    /// The last run's speed without its direction: what Play and the speed menu start from.
    private var magnitude: Fraction {
        viewer.speed < Fraction(0) ? -viewer.speed : viewer.speed
    }

    private var playButtons: some View {
        let running = viewer.running
        return HStack(spacing: 4) {
            Button { run(.run(daysPerSecond: -magnitude)) } label: { Label("Run backwards", systemImage: "backward.fill").labelStyle(.iconOnly) }
                .help("Run backwards")
                .disabled(running.map { $0.daysPerSecond < Fraction(0) } ?? false)
            Button { run(.stop) } label: { Label("Stop", systemImage: "pause.fill").labelStyle(.iconOnly) }
                .help("Stop (space plays and stops)")
                .disabled(running == nil)
            Button { run(.run(daysPerSecond: magnitude)) } label: { Label("Run forwards", systemImage: "play.fill").labelStyle(.iconOnly) }
                .help("Run forwards")
                .disabled(running.map { Fraction(0) < $0.daysPerSecond } ?? false)
        }
    }

    /// The speed, picked from `Run.presets`: picking one runs at it, keeping the direction of
    /// the last run.
    private var speedMenu: some View {
        let name = Run.presets.first { $0.daysPerSecond == magnitude }?.name ?? "\(magnitude) days a second"
        return Menu(name) {
            ForEach(Run.presets, id: \.name) { preset in
                Button(preset.name) {
                    let backwards = viewer.speed < Fraction(0)
                    run(.run(daysPerSecond: backwards ? -preset.daysPerSecond : preset.daysPerSecond))
                }
            }
        }
        .fixedSize()
    }

    private func run(_ command: ControlCommand) {
        editing = false  // a button clicked while typing in the date field drops what was typed
        _ = try? viewer.perform(command)  // a refused step (outside 4713 BC to AD 999,999) leaves the date as it was
    }
}
