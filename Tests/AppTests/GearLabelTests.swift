import Testing
@testable import AntikytheraApp
import Mechanism
@testable import Scene
import Renderer

/// Gear labels in the Mac's frame (step 20b): a label goes where its gear goes in what the
/// renderer is handed. The rest of the gear labels' tests read only the scene: SceneTests'
/// `GearLabelTests`.
@MainActor @Suite struct GearLabelTests {
    static let later = ExplodedViewTests.later

    /// A label goes where its gear goes: drawn right after it in the same place, pulled apart and
    /// cut with it; left out with it by one train or by hiding the hypothetical parts; in a darker
    /// shade of the gear's color, tinted or not.
    @Test func labelsGoWithTheirGears() throws {
        let scene = try SharedScene.get().scene
        let camera = OrbitCamera(.back).camera
        func labeled(_ items: [DrawItem], _ parts: [ScenePart]) -> [(gear: DrawItem, label: DrawItem)] {
            let labels = Set(parts.compactMap(\.label))
            return zip(items, items.dropFirst()).filter { labels.contains($1.mesh) }.map { ($0, $1) }
        }
        let cases: [(EvidenceView, Trains.Output?)] = [(.standard, nil), (EvidenceView(colors: .evidence, hidesHypothetical: true), nil), (.standard, .saros)]
        for (evidence, train) in cases {
            let parts = scene.shownParts(at: Self.later, plates: Set(Plate.allCases), evidence: evidence, train: train,
                                         exploded: ExplodedView(amount: 1), labels: true)
            let drawn = scene.scene(at: Self.later, camera: camera, plates: Set(Plate.allCases), evidence: evidence, train: train,
                                    exploded: ExplodedView(amount: 1), cutaway: Cutaway(kind: .half, angle: 90, open: 1), labels: true)
            let pairs = labeled(drawn.items, parts)
            let gears = parts.filter { $0.label != nil }
            #expect(pairs.count == gears.count && !pairs.isEmpty)
            for (gear, label) in pairs {
                #expect(gear.transform == label.transform)
                #expect(label.material == ScenePart.labelMaterial(on: gear.material) && label.material != gear.material)
            }
            #expect(drawn.cut != nil)
            if evidence.hidesHypothetical { #expect(gears.allSatisfy { $0.evidence != .hypothetical }) }
            if let train {
                let names = Trains.drawn(train, options: .standard)
                #expect(gears.allSatisfy { names.contains($0.name) } && gears.contains { $0.name == "e3" })
            }
        }
        // Off, nothing labeled.
        #expect(scene.shownParts(at: Self.later, exploded: .assembled).allSatisfy { $0.label == nil })
    }
}
