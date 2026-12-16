import AppKit
import Mechanism
import SwiftUI

/// The window's bottom center, the web viewer's time bar (step 79c): Live; the date, typed, with
/// the Mac's day, month and year steps either side (owner, 2026-12-15: the Mac-only controls on
/// the panels too); Play/Pause; the crank; the speed slider; and Moments. ⌄ folds it to a pill
/// with the date. Every control sends a `ControlCommand` through `Viewer.perform`, as the control
/// channel does, so what is checked through the channel is what these buttons do. Each part
/// keeps its width, so the bar never shifts as the date or the speed changes and the crank stays
/// under a dragging pointer, as on the web.
struct TimeBar: View {
    let viewer: Viewer
    /// The date field's text: the moment shown, or what is being typed. A plain `@State` the
    /// moment is copied into: a text field bound to a computed value kept showing the date it
    /// opened with while the window ran on.
    @State private var text = ""
    @State private var refused = false
    /// Folded to a pill (`FloatingPanels` keeps it).
    @Binding var folded: Bool
    @FocusState private var editing: Bool

    /// The speeds the slider stops at either side of Paused, in days a second: `Run.presets`
    /// without 1 hour, as the web's slider (owner, 2026-12-15), with the web's short names.
    nonisolated static let speeds: [(name: String, daysPerSecond: Fraction)] = [
        ("1 day/s", Fraction(1)), ("1 week/s", Fraction(7)), ("30 days/s", Fraction(30)), ("1 year/s", Fraction(1461, 4)),
    ]

    var body: some View {
        HStack(spacing: 6) {
            if folded {
                Text(DateEntry.text(CalendarDate(viewer.moment)).dropLast(9))
                    .monospacedDigit()
                    .padding(.horizontal, 6)
            } else {
                PanelButton(title: "Live", isOn: viewer.live, dot: true, width: 38, help: "Follow the clock") {
                    run(viewer.live ? .stop : .live)
                }
                stepButtons(back: true)
                dateField
                Text("UT").foregroundStyle(.secondary)
                stepButtons(back: false)
                Button { run(viewer.running == nil ? .run(daysPerSecond: viewer.speed) : .stop) } label: {
                    Image(systemName: viewer.running == nil ? "play.fill" : "pause.fill").frame(width: 22, height: 20)
                }
                .help(viewer.running == nil ? "Play (space)" : "Pause (space)")
                divider
                CrankKnob(viewer: viewer) { editing = false }
                divider
                speedSlider
                Menu("Moments") { MomentsMenu(viewer: viewer) }
                    .fixedSize()
                    .help("Go to a date worth seeing: the next full moon, eclipse, Games…")
            }
            Button { folded.toggle() } label: { Image(systemName: folded ? "chevron.up" : "chevron.down").frame(width: 16, height: 20) }
                .buttonStyle(.plain)
                .help(folded ? "Open the time bar" : "Fold the time bar")
        }
        .font(.system(size: 12))
        .controlSize(.small)
        .glassPanel()
    }

    private var divider: some View { Divider().frame(height: 18) }

    private func stepButtons(back: Bool) -> some View {
        let units: [ControlCommand.StepUnit] = back ? [.year, .month, .day] : [.day, .month, .year]
        return HStack(spacing: 2) {
            ForEach(units, id: \.self) { unit in
                let letter = unit.rawValue.prefix(1).uppercased()
                Button(back ? "−\(letter)" : "+\(letter)") { run(.step(count: back ? -1 : 1, unit: unit)) }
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

    /// The slider: Paused in the middle, the four speeds either way. Moving it runs at that
    /// stop, or stops in the middle.
    private var speedSlider: some View {
        let stop = Self.stop(running: viewer.running, live: viewer.live)
        return HStack(spacing: 6) {
            Slider(value: Binding(get: { Double(stop) }, set: { value in
                let picked = Int(value.rounded())
                guard picked != stop else { return }
                if picked == 0 {
                    run(.stop)
                } else {
                    let speed = Self.speeds[abs(picked) - 1].daysPerSecond
                    run(.run(daysPerSecond: picked < 0 ? -speed : speed))
                }
            }), in: Double(-Self.speeds.count)...Double(Self.speeds.count), step: 1)
            .frame(width: 120)
            .help("How fast the date runs, either way; Paused in the middle")
            Text(Self.speedName(stop: stop, running: viewer.running != nil, live: viewer.live))
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .frame(width: 72, alignment: .leading)
        }
    }

    /// The slider's stop for a run: its speed's place in `speeds`, negative backwards; 0 while
    /// paused, while Live (which isn't a stop) and for a run at another speed (`run 1/24`), as
    /// on the web.
    nonisolated static func stop(running: Running?, live: Bool) -> Int {
        guard let running, !live else { return 0 }
        let backwards = running.daysPerSecond < Fraction(0)
        let magnitude = backwards ? -running.daysPerSecond : running.daysPerSecond
        guard let index = speeds.firstIndex(where: { $0.daysPerSecond == magnitude }) else { return 0 }
        return backwards ? -(index + 1) : index + 1
    }

    /// The slider's words: Live, Paused, Running (at a speed off the stops), or the stop's speed.
    nonisolated static func speedName(stop: Int, running: Bool, live: Bool) -> String {
        if live { return "Live" }
        if stop == 0 { return running ? "Running" : "Paused" }
        return (stop < 0 ? "−" : "") + speeds[abs(stop) - 1].name
    }

    private func run(_ command: ControlCommand) {
        editing = false  // a button clicked while typing in the date field drops what was typed
        _ = try? viewer.perform(command)  // a refused step (outside 4713 BC to AD 999,999) leaves the date as it was
    }
}
