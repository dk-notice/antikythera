import Scene
import SwiftUI

/// The Views drawer, as the web viewer's (step 79d): how the machine is seen, in the web's order
/// and words (Explode, Dial text, Layers, Evidence, Cutaway, One train, Part stamps), then the
/// Mac's own Finishes and Age, which the web doesn't offer. Every control sends a
/// `ControlCommand` through `Viewer.perform`, as the control channel does.
struct ViewsDrawer: View {
    let viewer: Viewer
    /// Whether "Plates one by one" is open: closed at each launch, as on the web, and kept by
    /// `FloatingPanels` so it stays as left when the drawer closes.
    @Binding var showsPlates: Bool

    var body: some View {
        DrawerPanel(drawer: .views, viewer: viewer) {
            DrawerSection(title: "Explode", note: "Pulls the layers apart along the main wheel's axis, turning to see them from an angle.") {
                PanelButton(title: "Explode", isOn: viewer.exploded.amount > 0) {
                    run(.explode(ExplodedView(amount: viewer.exploded.amount > 0 ? 0 : 1)))
                }
                if viewer.exploded.amount > 0 {
                    // From 0.1, as the web's: at 0 the slider would put the layers back together
                    // and take itself away.
                    Slider(value: Binding(get: { viewer.exploded.amount }, set: { run(.explode(ExplodedView(amount: $0))) }),
                           in: 0.1...ExplodedView.amounts.upperBound) { Text("Apart") }
                }
            }
            DrawerSection(title: "Dial text", note: "The dials' words and the four long inscriptions, as engraved or in their editions' English.") {
                HStack(spacing: 2) {
                    PanelButton(title: "Greek", isOn: viewer.lettering == .greek) { run(.lettering(.greek)) }
                    PanelButton(title: "English", isOn: viewer.lettering == .english) { run(.lettering(.english)) }
                }
            }
            layers
            DrawerSection(title: "Evidence", note: "By Evidence colors each part by what is known of it: it survives in the fragments, is lost but required by the evidence, or is a guess with no physical evidence.") {
                Picker("Evidence", selection: Binding(get: { viewer.evidence.colors }, set: { run(.colors($0)) })) {
                    ForEach(EvidenceView.Colors.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
                Toggle("Hide hypothetical parts", isOn: Binding(get: { viewer.evidence.hidesHypothetical },
                                                                set: { run(.hypothetical(!$0)) }))
                EvidenceKey(hidesHypothetical: false)
            }
            cutaway
            DrawerSection(title: "One train", note: "Only the parts that turn one pointer or ring, from the crank; everything else hidden.") {
                TrainPicker(viewer: viewer).labelsHidden()
            }
            DrawerSection(title: "Part stamps", note: "Each gear's name, teeth and source, and each plate's, engraved on the metal as a modern maker's mark, not an ancient one. Zoom in to read them.") {
                Toggle("Part stamps", isOn: Binding(get: { viewer.labels }, set: { run(.labels($0)) }))
            }
            DrawerSection(title: "Finish and age", note: "Finishes draw the marks of how each part was made: hammer dents and scraper strokes on the plates, file marks on the teeth, turning rings on the arbors. Age is how old the bronze looks: freshly polished, lightly toned, or used, toned brown like a handled coin. The web always shows Used, with finishes.") {
                Toggle("Finishes", isOn: Binding(get: { viewer.finishes }, set: { run(.finishes($0)) }))
                Picker("Age", selection: Binding(get: { viewer.age }, set: { run(.age($0)) })) {
                    ForEach(Age.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
            }
        }
    }

    /// The presets (Whole, No case, Gears) seen from the face in view, Scene's `Plate.Layers`
    /// as on the web; a preset shows pressed while the plates are exactly its own. Under them,
    /// folded, each plate from the outside in (`Plate.fromFront`), reversed from the back.
    private var layers: some View {
        let fromBack = abs(remainder(viewer.camera.yaw, 2 * .pi)) > .pi / 2
        let order = fromBack ? Plate.fromFront.reversed() : Plate.fromFront
        return DrawerSection(title: "Layers", note: "Peel the machine back from the face in view: the case, then the plates over the gearing.") {
            HStack(spacing: 2) {
                preset("Whole", .whole, fromBack: fromBack)
                preset("No case", .noCase, fromBack: fromBack)
                preset("Gears", .gears, fromBack: fromBack)
            }
            DisclosureGroup("Plates one by one", isExpanded: $showsPlates) {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(order, id: \.self) { plate in
                        Toggle(plate.label, isOn: Binding(
                            get: { viewer.plates.contains(plate) },
                            set: { on in
                                var shown = viewer.plates
                                if on { shown.insert(plate) } else { shown.remove(plate) }
                                run(.plates(shown))
                            }))
                    }
                }
                .padding(.top, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func preset(_ title: String, _ layers: Plate.Layers, fromBack: Bool) -> some View {
        let plates = layers.plates(seenFromBack: fromBack)
        return PanelButton(title: title, isOn: viewer.plates == plates) { run(.plates(plates)) }
    }

    /// None, Half or Quarter, and while cut, the slider that turns the cut round the axis.
    private var cutaway: some View {
        let cut = viewer.cutaway.open > 0
        return DrawerSection(title: "Cutaway", note: "Cuts a wedge out along the main wheel's axis, to show the nested tubes there; cut faces in hatched red, a modern mark. Facing turns the cut round the axis.") {
            HStack(spacing: 2) {
                PanelButton(title: "None", isOn: !cut) { run(.cutaway(kind: nil, angle: nil, open: nil)) }
                PanelButton(title: "Half", isOn: cut && viewer.cutaway.kind == .half) { run(.cutaway(kind: .half, angle: nil, open: nil)) }
                PanelButton(title: "Quarter", isOn: cut && viewer.cutaway.kind == .quarter) { run(.cutaway(kind: .quarter, angle: nil, open: nil)) }
            }
            if cut {
                Slider(value: Binding(get: { viewer.cutaway.angle },
                                      set: { run(.cutaway(kind: viewer.cutaway.kind, angle: $0, open: viewer.cutaway.open)) }),
                       in: Cutaway.angles, step: 15) { Text("Facing") }
                    .help("Facing, degrees clockwise from 12 o'clock seen from the front")
            }
        }
    }

    private func run(_ command: ControlCommand) { _ = try? viewer.perform(command) }
}
