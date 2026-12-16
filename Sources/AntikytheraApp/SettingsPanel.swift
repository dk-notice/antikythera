import Mechanism
import Scene
import Renderer
import SwiftUI

/// The panel down the window's right side (an inspector, step 8b), in two tabs since step 55. View:
/// the colors, the plates, the one train shown, the labels, the lettering, the light, the exploded view and
/// the cutaway. Mechanism: every reconstruction option, each labeled hypothetical or a correction
/// where it is one, the 2021 model's first and the alternatives in a section closed by default.
/// Every control
/// sends a `ControlCommand` through `Viewer.perform`, as the control channel does, so a setting
/// checked through the channel is the one a click makes.
struct SettingsPanel: View {
    let viewer: Viewer
    /// The Sun distance being typed; read on Return, as the date field is.
    @State private var distanceText = ""
    @State private var distanceRefused = false
    @FocusState private var editingDistance: Bool
    /// Whether "Alternative reconstructions" is open: closed at each launch, so the panel shows the
    /// 2021 model first.
    @State private var showsAlternatives = false

    var body: some View {
        TabView {
            Tab("View", systemImage: "eye") { viewTab }
            Tab("Mechanism", systemImage: "gearshape.2") { mechanismTab }
        }
        .controlSize(.small)
    }

    /// The reconstruction options, unchanged by the split into tabs (step 55).
    private var mechanismTab: some View {
        Form {
            ForEach(Setting.allCases.filter { !$0.isAlternative }, id: \.self) { setting in
                section(setting)
            }
            alternativesHeader
            if showsAlternatives {
                ForEach(Setting.allCases.filter(\.isAlternative), id: \.self) { setting in
                    section(setting)
                }
            }
            restoreDefaults
        }
        .formStyle(.grouped)
    }

    /// How the machine is shown: the colors, what is drawn, and the ways of looking inside, in the
    /// View menu's order (step 55).
    private var viewTab: some View {
        Form {
            Section {
                Picker("Evidence", selection: Binding(get: { viewer.evidence.colors }, set: { run(.colors($0)) })) {
                    ForEach(EvidenceView.Colors.allCases, id: \.self) { colors in
                        Text(colors.label).tag(colors)
                    }
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
                Toggle("Hide hypothetical parts", isOn: Binding(get: { viewer.evidence.hidesHypothetical },
                                                                set: { run(.hypothetical(!$0)) }))
            } header: {
                Text("Evidence")
            } footer: {
                note("Bronze: every part in bronze, as the machine might have looked new, with the letters the editors restore in the long inscriptions. Mark Hypothetical: hypothetical parts pale, and the inferred parts too, even with the hypothetical ones hidden. By Evidence: bronze survives in the fragments, blue is lost but reconstructed from the evidence, pale is hypothetical. Hiding the hypothetical parts leaves only what the evidence supports.")
            }
            Section {
                ForEach(Plate.allCases, id: \.self) { plate in
                    Toggle(plate.label, isOn: Binding(
                        get: { viewer.plates.contains(plate) },
                        set: { on in
                            var shown = viewer.plates
                            if on { shown.insert(plate) } else { shown.remove(plate) }
                            run(.plates(shown))
                        }))
                }
            } header: {
                Text("Show")
            } footer: {
                note("Hide a plate or the ring display to see the gearing behind it.")
            }
            Section {
                TrainPicker(viewer: viewer)
            } header: {
                Text("One train")
            } footer: {
                note("Only the parts that turn one pointer or ring, from the crank, everything else hidden. On the command line, --train <output> prints the same train with each part's teeth and turns.")
            }
            Section {
                Toggle("Part stamps", isOn: Binding(get: { viewer.labels }, set: { run(.labels($0)) }))
            } header: {
                Text("Part stamps")
            } footer: {
                note("Each gear's name, teeth and source engraved round its rim, a modern maker's mark, not an ancient one: its fragment if it survives, recon. if lost but needed by the surviving gears, hyp. if hypothetical; and each plate's and bracket's name and source. Zoom in to read them.")
            }
            Section {
                Picker("Dials' words", selection: Binding(get: { viewer.lettering }, set: { run(.lettering($0)) })) {
                    Text("Greek").tag(LetteringLanguage.greek)
                    Text("English").tag(LetteringLanguage.english)
                }
                .pickerStyle(.segmented)
            } header: {
                Text("Lettering")
            } footer: {
                note("Greek engraves the dials' words in capitals, as the plates have them. English engraves them as the edition translates them: numbers in digits, months spelled in Latin letters, the zodiac by what its Greek names mean (the Claws were not yet Libra). The four long inscriptions follow it, each in its editors' translation; the index letters, and lines the editors leave untranslated, stay Greek.")
            }
            Section {
                Toggle("Ambient occlusion", isOn: Binding(get: { viewer.occlusion }, set: { run(.occlusion($0)) }))
                Toggle("Shadows", isOn: Binding(get: { viewer.shadows }, set: { run(.shadows($0)) }))
                Toggle("Finishes", isOn: Binding(get: { viewer.finishes }, set: { run(.finishes($0)) }))
                Picker("Age", selection: Binding(get: { viewer.age }, set: { run(.age($0)) })) {
                    ForEach(Age.allCases, id: \.self) { Text($0.title).tag($0) }
                }
            } header: {
                Text("Light")
            } footer: {
                note("Ambient occlusion darkens the light where nearby parts close a point in: the gaps between gears, the roots of teeth, the plate under a gear, so a gear lying on a larger one shows by its edge. Shadows are cast from the studio's softbox and two lamps, soft as wide lights cast them. Finishes draw the marks of how each part was made: hammer dents and scraper strokes on the plates, file marks on the teeth, turning rings on the arbors, the case's grain and the stones' veins. Turn any off if the window stutters on a slower Mac. Age is how old the bronze looks: freshly polished, the measured color of fresh bronze; lightly toned, as within weeks of polishing; or used, toned brown like a handled coin, rubbed bright on its edges and teeth and darker in its recesses.")
            }
            Section {
                Slider(value: Binding(get: { viewer.exploded.amount }, set: { run(.explode(ExplodedView(amount: $0))) }),
                       in: ExplodedView.amounts) {
                    Text("Apart")
                } minimumValueLabel: {
                    Text("Assembled")
                } maximumValueLabel: {
                    Text("Exploded")
                }
            } header: {
                Text("Exploded view")
            } footer: {
                note("Pulls the layers apart along the main axis, shafts and tubes stretching to keep joining them; best with one train. Opens assembled at each launch.")
            }
            Section {
                Picker("Cut", selection: Binding(get: { viewer.cutaway.open == 0 ? nil : viewer.cutaway.kind },
                                                 set: { run(.cutaway(kind: $0, angle: nil, open: nil)) })) {
                    Text("None").tag(Cutaway.Kind?.none)
                    Text("Half").tag(Cutaway.Kind?.some(.half))
                    Text("Quarter").tag(Cutaway.Kind?.some(.quarter))
                }
                .pickerStyle(.segmented)
                Slider(value: Binding(get: { viewer.cutaway.angle },
                                      set: { run(.cutaway(kind: viewer.cutaway.kind, angle: $0, open: viewer.cutaway.open)) }),
                       in: Cutaway.angles, step: 15) {
                    Text("Facing")
                } minimumValueLabel: {
                    Text("0°")
                } maximumValueLabel: {
                    Text("360°")
                }
            } header: {
                Text("Cutaway")
            } footer: {
                note("Cuts away half or a quarter along the main axis, to see the nested tubes from their gears to their rings; cut faces are hatched red, a modern mark. Facing turns the cut, clockwise from 12 o'clock seen from the front: 90° faces the side view. Opens with nothing cut at each launch.")
            }
            restoreDefaults
        }
        .formStyle(.grouped)
    }

    /// Both tabs end with it: it restores every setting in the panel, view and mechanism alike.
    private var restoreDefaults: some View {
        Section {
            Button("Restore Defaults") { run(.defaults) }
        } footer: {
            note("These settings are kept for the next launch. Options given on the command line count for that launch only; --defaults starts from the defaults and keeps nothing.")
        }
    }

    @ViewBuilder private func section(_ setting: Setting) -> some View {
        // The words are Mechanism's (`Setting`), shared with the web's Settings drawer.
        Section {
            controls(setting)
        } header: {
            Text(setting.title)
        } footer: {
            note(setting.note)
        }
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

    /// The disclosure row for the alternatives, naming those in use while it is closed.
    private var alternativesHeader: some View {
        let inUse = Setting.allCases.compactMap { $0.alternativeInUse(viewer.options) }
        return Section {
            // A button, not a DisclosureGroup: an empty DisclosureGroup in a grouped Form didn't
            // open when clicked.
            Button {
                showsAlternatives.toggle()
            } label: {
                Label("Alternative reconstructions", systemImage: showsAlternatives ? "chevron.down" : "chevron.right")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if !showsAlternatives && !inUse.isEmpty {
                Text("In use: \(inUse.joined(separator: ", "))")
                    .foregroundStyle(.orange)
            }
        } footer: {
            note(Setting.alternativesNote)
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
/// Settings panel's "One train" and View → Show Train; each choice runs the `train` command. The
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
