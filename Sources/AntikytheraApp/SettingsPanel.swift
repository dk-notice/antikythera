import Mechanism
import Renderer
import SwiftUI

/// One group of the Settings panel: one for each field of `ReconstructionOptions`, named as the
/// field is, so `SettingsPanelTests` can check that no option is left without a control. In the
/// panel's order: the 2021 model's own settings first, then the alternatives.
enum Setting: String, CaseIterable {
    case leapStep, pointerReset, dragonHand, knob, calendarRing, moonPhase, moonCylinder, planetCalibration, time

    /// A group whose only 2021 choice is its default, every other choice departing from the 2021
    /// model: these go under "Alternative reconstructions", closed by default (owner, 2026-12-08).
    /// The others are ways of running the 2021 machine (by hand or not), or the Dragon Hand, which
    /// the 2021 model offers as an option [F2021-SI §6.2.5], or the crank's knob, which no
    /// reconstruction describes, so neither material departs from one (step 48).
    var isAlternative: Bool {
        switch self {
        case .calendarRing, .moonPhase, .moonCylinder, .planetCalibration, .time: true
        case .leapStep, .pointerReset, .dragonHand, .knob: false
        }
    }

    /// A few words naming the alternative this group has in use, or nil at its 2021 choice; shown
    /// on the closed section, so an alternative is never in use unseen.
    func alternativeInUse(_ options: ReconstructionOptions) -> String? {
        let standard = ReconstructionOptions.standard
        switch self {
        case .calendarRing: return options.calendarRing == standard.calendarRing ? nil : "354 ring"
        case .moonPhase: return options.moonPhase == standard.moonPhase ? nil : "Carman & Di Cocco"
        case .moonCylinder: return options.moonCylinder == standard.moonCylinder ? nil : "Fragment C's cylinder"
        case .planetCalibration: return options.planetCalibration == standard.planetCalibration ? nil : "exact calibration"
        case .time: return options.reanchor == nil ? nil : "re-anchored"
        case .leapStep, .pointerReset, .dragonHand, .knob: return nil
        }
    }
}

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
                Picker("Colors", selection: Binding(get: { viewer.evidence.colors }, set: { run(.colors($0)) })) {
                    ForEach(EvidenceView.Colors.allCases, id: \.self) { colors in
                        Text(colors.label).tag(colors)
                            .disabled(colors == .marked && viewer.evidence.hidesHypothetical)
                    }
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
                Toggle("Hide hypothetical parts", isOn: Binding(get: { viewer.evidence.hidesHypothetical },
                                                                set: { run(.hypothetical(!$0)) }))
            } header: {
                Text("Colors")
            } footer: {
                note("Bronze: every part in bronze, as the machine might have looked new, with the letters the editors restore in the long inscriptions. Mark Hypothetical: hypothetical parts pale. By Evidence: bronze survives in the fragments, blue is lost but reconstructed from the evidence, pale is hypothetical. Hiding the hypothetical parts leaves only what the evidence supports.")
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
                Toggle("Labels", isOn: Binding(get: { viewer.labels }, set: { run(.labels($0)) }))
            } header: {
                Text("Labels")
            } footer: {
                note("Stamps each gear's name, teeth and source round its rim, a modern mark: its fragment if it survives, recon. if lost but needed by the surviving gears, hyp. if hypothetical; and each plate's and bracket's name and source. Zoom in to read them.")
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
                note("Ambient occlusion darkens the light where nearby parts close a point in: the gaps between gears, the roots of teeth, the plate under a gear, so a gear lying on a larger one shows by its edge. Shadows are cast from the studio's softbox and two lamps, soft as wide lights cast them. Finishes draw the marks of how each part was made: hammer dents and scraper strokes on the plates, file marks on the teeth, turning rings on the arbors, the case's grain and the stones' veins. Turn any off if the window stutters on a slower Mac. Age is how old the bronze looks: new, lightly toned as within weeks of polishing; just polished, the measured color of fresh bronze; or used, toned brown like a handled coin, rubbed bright on its edges and teeth and darker in its recesses.")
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
        switch setting {
        case .calendarRing:
            Section {
                Picker("Ring", selection: Binding(
                    get: { viewer.options.calendarRing },
                    set: { run(.calendarRing($0)) })) {
                    Text("365 days, Egyptian (2021 model)").tag(ReconstructionOptions.CalendarRingKind.egyptian365)
                    Text("354 days, lunar (correction)").tag(ReconstructionOptions.CalendarRingKind.lunar354)
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
            } header: {
                Text("Calendar ring")
            } footer: {
                note("365: the Egyptian civil year of the 2021 model. 354: a lunar year, from the ring's hole count (Budiselic et al. 2020, Woan & Bayley 2024), a correction to the 2021 model, read by a hypothetical lunar-day pointer.")
            }
        case .leapStep:
            Section {
                manualPicker(manual: { if case .manual = $0.leapStep { true } else { false } },
                             command: { .leapStep(manual: $0) })
                if case .manual = viewer.options.leapStep {
                    Button("Set Ring Right Now") { run(.stepRing) }
                }
            } header: {
                Text("Leap step")
            } footer: {
                note("The 365 ring is moved back a hole every fourth year; the 354 ring is turned a month at each intercalation. By hand, as on the original, the ring falls behind until someone moves it.")
            }
        case .pointerReset:
            Section {
                manualPicker(manual: { if case .manual = $0.pointerReset { true } else { false } },
                             command: { .pointerReset(manual: $0) })
                if case .manual = viewer.options.pointerReset {
                    Button("Reset Spiral Pointers Now") { run(.reset) }
                }
            } header: {
                Text("Spiral pointers' reset")
            } footer: {
                note("At the end of the Metonic and Saros spirals the follower must go back to the inner end. By hand, as on the original, the pointer stops there until someone lifts it back.")
            }
        case .moonPhase:
            moonPhaseSection
        case .moonCylinder:
            Section {
                Picker("Cylinder", selection: Binding(
                    get: { viewer.options.moonCylinder },
                    set: { run(.moonCylinder($0)) })) {
                    Text("Rod across the front (2021 model)").tag(ReconstructionOptions.MoonCylinder.rodOnFront)
                    Text("Arbor behind the disc (Fragment C, Wright 2006)").tag(ReconstructionOptions.MoonCylinder.arborBehind)
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
            } header: {
                Text("Moon phase cylinder")
            } footer: {
                note("How the drum at the dial's center carries the Moon's phase sphere. The 2021 model's pictures lay a rod across its front to a sphere on its face; the rod is hypothetical. The piece itself, in Fragment C, has the sphere in a hole at its edge and the arbor in a groove behind the disc, as Wright described it in 2006.")
            }
        case .planetCalibration:
            Section {
                Picker("Calibration", selection: Binding(
                    get: { viewer.options.planetCalibration },
                    set: { run(.planetCalibration($0)) })) {
                    Text("Pin gears to a whole tooth (2021 model)").tag(ReconstructionOptions.PlanetCalibration.wholeTooth)
                    Text("Pin gears exactly (idealized)").tag(ReconstructionOptions.PlanetCalibration.exact)
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
            } header: {
                Text("Planet calibration")
            } footer: {
                note("How the planets' pin gears were set at the epoch, 205 BC: to the nearest whole tooth, as gears that mesh must be, or exactly to each planet, which no gearing allows. The planets' gearing is hypothetical.")
            }
        case .dragonHand:
            Section {
                Toggle("Fitted (hypothetical)", isOn: Binding(
                    get: { viewer.options.dragonHand },
                    set: { run(.dragonHand($0)) }))
            } header: {
                Text("Dragon Hand")
            } footer: {
                note("The 2021 model's pointer for the Moon's nodes, with the eclipse-limit marks on the Sun's ring; its authors offer it as an option. Hypothetical: no physical evidence.")
            }
        case .knob:
            Section {
                Picker("Knob", selection: Binding(
                    get: { viewer.options.knob },
                    set: { run(.knob($0)) })) {
                    Text("Turned wood").tag(ReconstructionOptions.KnobMaterial.wood)
                    Text("Turned bronze").tag(ReconstructionOptions.KnobMaterial.bronze)
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
            } header: {
                Text("Crank knob")
            } footer: {
                note("What the knob on the crank's axle is made of. Only the axle's socket in a1 survives, and no paper describes the knob; this one is designed for the app, the same shape in either material: fixed to the axle, big enough to grasp with the whole hand. Hypothetical.")
            }
        case .time:
            // Only a date shown from 3000 BC to AD 3000 can be an anchor (`Anchoring.years`): outside
            // it, Re-anchored and Re-anchor to Date Shown are grayed out and a note says why.
            let refusal = Anchoring.refusal(for: CalendarDate(viewer.moment))
            Section {
                // Picking Re-anchored anchors to the date shown; picking it again keeps the anchor.
                Picker("Time", selection: Binding(
                    get: { viewer.options.reanchor != nil },
                    set: { reanchored in
                        guard reanchored != (viewer.options.reanchor != nil) else { return }
                        run(.anchor(reanchored ? CalendarDate(viewer.moment) : nil))
                    })) {
                    Text("Faithful (2021 model)").tag(false)
                    Text("Re-anchored (modern sky)").tag(true)
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
                .disabled(refusal != nil && viewer.options.reanchor == nil)
                if let anchor = viewer.options.reanchor {
                    Text("Set to the sky on \(DateEntry.text(CalendarDate(anchor.moment)))")
                        .monospacedDigit()
                    Button("Re-anchor to Date Shown") { run(.anchor(CalendarDate(viewer.moment))) }
                        .disabled(refusal != nil)
                }
                if refusal != nil {
                    note("Re-anchoring needs a date shown from 3000 BC to AD 3000, where the modern sky's formulas hold.")
                }
            } header: {
                Text("Time")
            } footer: {
                note("Faithful: the gears run on from 205 BC, drifting from the sky as the real machine would. Re-anchored: every pointer set again to the sky on one date, the way the machine was first set up, so it looks right then; the drift builds up again either side.")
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
            note("The settings above are the 2021 model (Freeth et al. 2021). These are other reconstructions, corrections and idealizations, each departing from it.")
        }
    }

    private var moonPhaseSection: some View {
        let carman: Fraction? = if case .carmanDiCocco(let distance) = viewer.options.moonPhase { distance } else { nil }
        return Section {
            Picker("Gearing", selection: Binding(
                get: { carman != nil },
                set: { pinAndSlot in
                    // Picking the gearing already in use keeps its Sun distance.
                    guard pinAndSlot != (carman != nil) else { return }
                    run(.moonPhase(pinAndSlot
                        ? .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio)
                        : .differential))
                })) {
                Text("2021 differential").tag(false)
                Text("Carman & Di Cocco (hypothetical)").tag(true)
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
        } header: {
            Text("Moon phase gearing")
        } footer: {
            note("2021: a two-gear differential turns the phase sphere with the Moon's angle from the Sun. Carman & Di Cocco 2016: a pin-and-slot shows the half moon where Aristarchus put it, set by the Sun's distance in Moon distances (his was 19).")
        }
    }

    /// Puts the distance in use into the field, unless someone is typing there.
    private func showDistance(_ distance: Fraction) {
        guard !editingDistance else { return }
        distanceText = "\(distance)"
        distanceRefused = false
    }

    /// Automatic or by hand, for the two settings that are one or the other.
    private func manualPicker(manual: @escaping (ReconstructionOptions) -> Bool,
                              command: @escaping (Bool) -> ControlCommand) -> some View {
        Picker("Mode", selection: Binding(get: { manual(viewer.options) }, set: { run(command($0)) })) {
            Text("Automatic").tag(false)
            Text("By hand").tag(true)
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
                Text(TrainListing.label(output, options: viewer.options)).tag(Trains.Output?.some(output))
            }
        }
    }
}
