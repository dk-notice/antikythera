import Mechanism
import Renderer

/// How the scene shows the evidence (step 11): a view setting, like the plates shown, not a
/// reconstruction option, since it moves nothing (owner, 2026-12-07). With both off the scene
/// looks as it always has: pale for what is hypothetical, and for the three lost gears m3, n1 and
/// n3 and the plates the pillars carried, inferred but drawn pale since Part 1; bronze for the rest.
struct EvidenceView: Equatable {
    /// Every part tinted by its class: what survives bronze, what is reconstructed blue steel, what
    /// is hypothetical pale.
    var tint = false
    /// The evidence-only preset: every hypothetical part left out, as the Thessaloniki team's
    /// models include only what is proven [AUTH2019].
    var hidesHypothetical = false

    static let off = EvidenceView()

    /// The draw items for these parts, each followed by its label if it has one: the
    /// hypothetical ones dropped if hidden, each tinted if on, its label in the tint's dark shade.
    func items(_ parts: [ScenePart]) -> [DrawItem] {
        parts.flatMap { part -> [DrawItem] in
            guard shows(part) else { return [] }
            var part = part
            if tint { part.item.material = Self.tinted(part.item.material, part.evidence) }
            return [part.item] + (part.labelItem.map { [$0] } ?? [])
        }
    }

    /// Whether the part is drawn: not if it is hypothetical and those are hidden.
    func shows(_ part: ScenePart) -> Bool {
        !(hidesHypothetical && part.evidence == .hypothetical)
    }

    /// The metal parts take their class's color, dark pointers its dark shade, so a pointer still
    /// reads against its plate. Engraving takes its class's dark shade, so it reads on any plate,
    /// but keeps its own where it survives (step 27e): the restored letters show blue, the
    /// hypothetical markings gray. Stones, the golden sphere with its rays and the phase sphere keep their own colors,
    /// which say what they are. The case's wood keeps its color where it survives and takes the others'
    /// where not, so the reconstructed rails show apart from the surviving walls (step 23a); the knob's
    /// turned wood, hypothetical, takes the others' too (step 48).
    static func tinted(_ material: Material, _ evidence: Evidence) -> Material {
        let dark: Bool
        switch material {
        case .wood where evidence == .survives: return .wood
        case .engraving where evidence == .survives: return .engraving
        case .engraving: dark = true
        case .bronze, .paleBronze, .wood, .turnedWood: dark = false
        case .darkBronze, .darkPaleBronze: dark = true
        default: return material
        }
        switch evidence {
        case .survives: return dark ? .darkBronze : .bronze
        case .reconstructed: return dark ? .darkBlueSteel : .blueSteel
        case .hypothetical: return dark ? .darkPaleBronze : .paleBronze
        }
    }

    /// The window's key to the colors.
    var legend: String {
        switch (tint, hidesHypothetical) {
        case (false, false): "Pale and gray parts: hypothetical or inferred (View → Tint by Evidence tells them apart)"
        case (false, true): "Hypothetical parts hidden"
        case (true, false): "Bronze: survives · Blue: reconstructed · Pale: hypothetical"
        case (true, true): "Bronze: survives · Blue: reconstructed · Hypothetical parts hidden"
        }
    }
}
