import Mechanism
import Renderer

/// A part as the scene draws it, with how well it is attested (`Evidence`).
struct ScenePart {
    var item: DrawItem
    let evidence: Evidence

    init(_ item: DrawItem, _ evidence: Evidence) {
        self.item = item
        self.evidence = evidence
    }
}

/// How the scene shows the evidence (step 11): a view setting, like the plates shown, not a
/// reconstruction option, since it moves nothing (owner, 2026-12-07). With both off the scene
/// looks as it always has: hypothetical parts pale, the rest bronze.
struct EvidenceView: Equatable {
    /// Every part tinted by its class: what survives bronze, what is reconstructed blue steel, what
    /// is hypothetical pale.
    var tint = false
    /// The evidence-only preset: every hypothetical part left out, as the Thessaloniki team's
    /// models include only what is proven [AUTH2019].
    var hidesHypothetical = false

    static let off = EvidenceView()

    /// The draw items for these parts: the hypothetical ones dropped if hidden, each tinted if on.
    func items(_ parts: [ScenePart]) -> [DrawItem] {
        parts.compactMap { part in
            if hidesHypothetical && part.evidence == .hypothetical { return nil }
            guard tint else { return part.item }
            var item = part.item
            item.material = Self.tinted(item.material, part.evidence)
            return item
        }
    }

    /// The metal parts take their class's color, dark pointers its dark shade, so a pointer still
    /// reads against its plate. Engraving, stones, the golden and phase spheres keep their own:
    /// the markings join the evidence view in batch 3 (docs/plan.md), and the others' colors say
    /// what they are.
    static func tinted(_ material: Material, _ evidence: Evidence) -> Material {
        let dark: Bool
        switch material {
        case .bronze, .paleBronze: dark = false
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
        case (false, false): "Pale and gray parts: hypothetical, no physical evidence"
        case (false, true): "Hypothetical parts hidden"
        case (true, false): "Bronze: survives · Blue: reconstructed · Pale: hypothetical"
        case (true, true): "Bronze: survives · Blue: reconstructed · Hypothetical parts hidden"
        }
    }
}
