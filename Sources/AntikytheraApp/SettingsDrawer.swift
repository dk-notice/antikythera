import Mechanism
import Scene
import Renderer
import SwiftUI

/// The Settings drawer, as the web viewer's (step 79d, replacing the two-tab inspector of steps
/// 8b and 55): what the machine is first (`machine`), then Display, then folded how it was set
/// (`calibration`, with the switch for b1's angle on the readings card), About and credits, and
/// Restore Defaults at the foot (the web's order, recommended, owner OK'd, 2026-12-15; the
/// options' words are Mechanism's `Setting`, shared with the web). The Mac's Finishes and Age are
/// in the Views drawer. Every control sends a `ControlCommand` through `Viewer.perform`, as the
/// control channel does, so a setting checked through the channel is the one a click makes.
struct SettingsDrawer: View {
    let viewer: Viewer
    /// The Sun distance being typed; read on Return, as the date field is.
    @State private var distanceText = ""
    @State private var distanceRefused = false
    @FocusState private var editingDistance: Bool
    /// Whether "Calibration and resets" and "About and credits" are open: closed at each launch, as
    /// on the web, and kept by `FloatingPanels` so they stay as left when the drawer closes.
    @Binding var showsCalibration: Bool
    @Binding var showsAbout: Bool

    /// The web's two groups (`Web/index.html`'s `MACHINE` and `CALIBRATION`): what the machine is,
    /// and how it was set. Every `Setting` is in one (`SettingsDrawerTests`).
    static let machine: [Setting] = [.calendarRing, .moonPhase, .moonCylinder, .dragonHand, .knob]
    static let calibration: [Setting] = [.time, .planetCalibration, .pointerReset, .leapStep]

    var body: some View {
        DrawerPanel(drawer: .settings, viewer: viewer) {
            ForEach(Self.machine, id: \.self) { section($0) }
            DrawerSection(title: "Display", note: "Soft shadows from the studio's lights, and the darkening where parts close a point in. Turn them off if the mechanism turns slowly on this Mac.") {
                Toggle("Shadows", isOn: Binding(get: { viewer.shadows }, set: { run(.shadows($0)) }))
                Toggle("Ambient occlusion", isOn: Binding(get: { viewer.occlusion }, set: { run(.occlusion($0)) }))
            }
            DisclosureGroup(isExpanded: $showsCalibration) {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(Self.calibration, id: \.self) { section($0) }
                    DrawerSection(title: "Readings", note: "The main drive wheel's angle, clockwise from the front.") {
                        Toggle("Show b1's angle", isOn: Binding(get: { viewer.showsB1 }, set: { run(.b1($0)) }))
                    }
                }
                .padding(.top, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
            } label: {
                HStack(spacing: 4) {
                    Text("Calibration and resets").fontWeight(.semibold)
                    if let away = Self.calibrationAway(viewer.options) {
                        Text("· \(away)").foregroundStyle(Color.accentColor)
                    }
                }
            }
            DisclosureGroup(isExpanded: $showsAbout) {
                VStack(alignment: .leading, spacing: 8) {
                    // Mechanism's credits, as the web's About shows them, links clickable.
                    // Read as Markdown, not as a localization key: the credits' links hold `%20`.
                    Text((try? AttributedString(markdown: AboutPanel.creditsMarkdown)) ?? AttributedString(AboutPanel.creditsMarkdown))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(AboutPanel.copyright).foregroundStyle(.secondary)
                    Button("About Antikythera") { run(.about) }
                }
                .padding(.top, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
            } label: {
                Text("About and credits").fontWeight(.semibold)
            }
            VStack(alignment: .leading, spacing: 6) {
                Button("Restore Defaults") { run(.defaults) }
                note("These settings are kept for the next launch. Options given on the command line count for that launch only; --defaults starts from the defaults and keeps nothing.")
            }
        }
    }

    /// What the folded section has away from its default, named on its closed row so nothing is
    /// changed unseen: the web's words.
    static func calibrationAway(_ options: ReconstructionOptions) -> String? {
        var away: [String] = []
        if options.reanchor != nil { away.append("re-anchored") }
        if options.planetCalibration == .exact { away.append("exact calibration") }
        if case .manual = options.pointerReset { away.append("pointers by hand") }
        if case .manual = options.leapStep { away.append("ring by hand") }
        return away.isEmpty ? nil : away.joined(separator: ", ")
    }

    private func section(_ setting: Setting) -> some View {
        // The words are Mechanism's (`Setting`), shared with the web's Settings drawer.
        DrawerSection(title: setting.title, note: setting.note) { controls(setting) }
    }

    @ViewBuilder private func controls(_ setting: Setting) -> some View {
        let labels = setting.choices
        switch setting {
        case .calendarRing:
            Picker("Ring", selection: Binding(
                get: { viewer.options.calendarRing },
                set: { run(.calendarRing($0)) })) {
                Text(labels[0]).tag(ReconstructionOptions.CalendarRingKind.egyptian365)
                Text(labels[1]).tag(ReconstructionOptions.CalendarRingKind.lunar354)
            }
            .pickerStyle(.radioGroup)
            .labelsHidden()
        case .leapStep:
            manualPicker(setting, command: { .leapStep(manual: $0) })
            if case .manual = viewer.options.leapStep, let action = setting.action {
                Button(action) { run(.stepRing) }
            }
        case .pointerReset:
            manualPicker(setting, command: { .pointerReset(manual: $0) })
            if case .manual = viewer.options.pointerReset, let action = setting.action {
                Button(action) { run(.reset) }
            }
        case .moonPhase:
            moonPhaseControls
        case .moonCylinder:
            Picker("Cylinder", selection: Binding(
                get: { viewer.options.moonCylinder },
                set: { run(.moonCylinder($0)) })) {
                Text(labels[0]).tag(ReconstructionOptions.MoonCylinder.rodOnFront)
                Text(labels[1]).tag(ReconstructionOptions.MoonCylinder.arborBehind)
            }
            .pickerStyle(.radioGroup)
            .labelsHidden()
        case .planetCalibration:
            Picker("Calibration", selection: Binding(
                get: { viewer.options.planetCalibration },
                set: { run(.planetCalibration($0)) })) {
                Text(labels[0]).tag(ReconstructionOptions.PlanetCalibration.wholeTooth)
                Text(labels[1]).tag(ReconstructionOptions.PlanetCalibration.exact)
            }
            .pickerStyle(.radioGroup)
            .labelsHidden()
        case .dragonHand:
            Toggle(labels[0], isOn: Binding(
                get: { viewer.options.dragonHand },
                set: { run(.dragonHand($0)) }))
        case .knob:
            Picker("Knob", selection: Binding(
                get: { viewer.options.knob },
                set: { run(.knob($0)) })) {
                Text(labels[0]).tag(ReconstructionOptions.KnobMaterial.wood)
                Text(labels[1]).tag(ReconstructionOptions.KnobMaterial.bronze)
            }
            .pickerStyle(.radioGroup)
            .labelsHidden()
        case .time:
            // Only a date shown from 3000 BC to AD 3000 can be an anchor (`Anchoring.years`): outside
            // it, Re-anchored and Re-anchor to Date Shown are grayed out and a note says why.
            let refusal = Anchoring.refusal(for: CalendarDate(viewer.moment))
            // Picking Re-anchored anchors to the date shown; picking it again keeps the anchor.
            Picker("Time", selection: Binding(
                get: { viewer.options.reanchor != nil },
                set: { reanchored in
                    guard reanchored != (viewer.options.reanchor != nil) else { return }
                    run(.anchor(reanchored ? CalendarDate(viewer.moment) : nil))
                })) {
                Text(labels[0]).tag(false)
                Text(labels[1]).tag(true)
            }
            .pickerStyle(.radioGroup)
            .labelsHidden()
            .disabled(refusal != nil && viewer.options.reanchor == nil)
            if let anchor = viewer.options.reanchor {
                Text("Set to the sky on \(DateEntry.text(CalendarDate(anchor.moment)))")
                    .monospacedDigit()
                if let action = setting.action {
                    Button(action) { run(.anchor(CalendarDate(viewer.moment))) }
                        .disabled(refusal != nil)
                }
            }
            if refusal != nil {
                note(Setting.anchorRangeNote)
            }
        }
    }

    private var moonPhaseControls: some View {
        let carman: Fraction? = if case .carmanDiCocco(let distance) = viewer.options.moonPhase { distance } else { nil }
        let labels = Setting.moonPhase.choices
        return Group {
            Picker("Gearing", selection: Binding(
                get: { carman != nil },
                set: { pinAndSlot in
                    // Picking the gearing already in use keeps its Sun distance.
                    guard pinAndSlot != (carman != nil) else { return }
                    run(.moonPhase(pinAndSlot
                        ? .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio)
                        : .differential))
                })) {
                Text(labels[0]).tag(false)
                Text(labels[1]).tag(true)
            }
            .pickerStyle(.radioGroup)
            .labelsHidden()
            if let carman {
                TextField("Sun distance", text: $distanceText, prompt: Text(ReconstructionOptions.sunDistanceRangeText))
                    .focused($editingDistance)
                    .monospacedDigit()
                    .help("How many times farther the Sun is than the Moon, \(ReconstructionOptions.sunDistanceRangeText); press Return")
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(.red, lineWidth: distanceRefused ? 1.5 : 0))
                    .onSubmit {
                        if let distance = LaunchOptions.sunDistance(distanceText) {
                            run(.moonPhase(.carmanDiCocco(sunDistanceInMoonDistances: distance)))
                            editingDistance = false
                        } else {
                            distanceRefused = true
                        }
                    }
                    .onChange(of: distanceText) { distanceRefused = false }
                    .onChange(of: carman, initial: true) { showDistance(carman) }
                    .onChange(of: editingDistance) { _, now in
                        // Leaving the field without Return drops what was typed, as the date field does.
                        if !now { showDistance(carman) }
                    }
                    .onExitCommand { editingDistance = false }
            }
        }
    }

    /// Puts the distance in use into the field, unless someone is typing there.
    private func showDistance(_ distance: Fraction) {
        guard !editingDistance else { return }
        distanceText = "\(distance)"
        distanceRefused = false
    }

    /// Automatic or by hand, for the two settings that are one or the other.
    private func manualPicker(_ setting: Setting, command: @escaping (Bool) -> ControlCommand) -> some View {
        Picker("Mode", selection: Binding(get: { setting.choice(in: viewer.options) == 1 }, set: { run(command($0)) })) {
            Text(setting.choices[0]).tag(false)
            Text(setting.choices[1]).tag(true)
        }
        .pickerStyle(.radioGroup)
        .labelsHidden()
    }

    private func note(_ text: String) -> some View {
        Text(text).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }

    private func run(_ command: ControlCommand) {
        // These commands can't fail: the one that can, an anchor out of range, is grayed out first.
        _ = try? viewer.perform(command)
    }
}

/// Which train alone is drawn: All, or one output (`Trains`, step 17). The same picker is the
/// Views drawer's "One train" and View → Show Train; each choice runs the `train` command. The
/// nodes' train is offered only while the Dragon Hand is fitted; a train with a hypothetical gear
/// says so.
struct TrainPicker: View {
    let viewer: Viewer

    var body: some View {
        Picker("Show train", selection: Binding(get: { viewer.train }, set: { _ = try? viewer.perform(.train($0)) })) {
            Text("All parts").tag(Trains.Output?.none)
            Divider()
            ForEach(Trains.Output.allCases.filter { $0.isFitted(viewer.options) }, id: \.self) { output in
                Text(output.label(options: viewer.options)).tag(Trains.Output?.some(output))
            }
        }
    }
}
