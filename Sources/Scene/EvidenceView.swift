import Mechanism

/// How the scene shows the evidence (step 11; three looks since step 55): a view setting, like
/// the plates shown, not a reconstruction option, since it moves nothing (owner, 2026-12-07). By
/// default every part is bronze (owner, 2026-12-14); the plain look, Mark Hypothetical, draws pale
/// what is hypothetical, and the three lost gears m3, n1 and n3 and the plates the pillars
/// carried, inferred but drawn pale since Part 1; bronze for the rest.
public struct EvidenceView: Equatable, Sendable {
    /// How parts are colored (owner, 2026-12-10: one choice replacing the tint's switch).
    public enum Colors: String, CaseIterable, Sendable {
        /// Every part in bronze, the machine as it might have looked new, the inscriptions' restored
        /// letters drawn, as a complete machine had them. The default (owner, 2026-12-14).
        case bronze
        /// The plain look: what is hypothetical or inferred pale, the rest bronze; the default until
        /// 2026-12-14.
        case marked
        /// Every part by its class: what survives bronze, what is reconstructed blue steel, what is
        /// hypothetical pale; the restored letters drawn, blue.
        case evidence

        /// The name in the View menu and the Settings panel.
        public var label: String {
            switch self {
            case .bronze: "Bronze"
            case .marked: "Mark Hypothetical"
            case .evidence: "By Evidence"
            }
        }
    }

    public var colors: Colors
    /// The evidence-only preset: every hypothetical part left out, as the Thessaloniki team's
    /// models include only what is proven [AUTH2019].
    public var hidesHypothetical: Bool

    public init(colors: Colors = .bronze, hidesHypothetical: Bool = false) {
        self.colors = colors
        self.hidesHypothetical = hidesHypothetical
    }

    /// What the window, `--render`, `--video` and the web viewer draw unless asked otherwise.
    public static let standard = EvidenceView()

    /// Whether the inscriptions' restored letters are drawn: in every look but the plain one, which
    /// shows the bronze as it survives (step 27e; Bronze too since step 55).
    public var restoresLetters: Bool { colors != .marked }

    /// The draw items for these parts, each followed by its label if it has one: the
    /// hypothetical ones dropped if hidden, each recolored by the look chosen.
    public func items(_ parts: [ScenePart]) -> [DrawItem] {
        self.parts(parts).flatMap { part in [part.item] + (part.labelItem.map { [$0] } ?? []) }
    }

    /// The parts as this look draws them: the hypothetical ones dropped if hidden, each recolored.
    /// The web core draws these (`PartWords`), the window their items.
    public func parts(_ parts: [ScenePart]) -> [ScenePart] {
        parts.compactMap { part -> ScenePart? in
            guard shows(part) else { return nil }
            var part = part
            switch colors {
            case .marked: part.item.material = Self.marked(part.item.material, part.evidence)
            case .bronze: part.item.material = Self.bronzed(part.item.material)
            case .evidence: part.item.material = Self.tinted(part.item.material, part.evidence)
            }
            // Wood or stone recolored to a class's metal (the reconstructed rails, the knob, the
            // planets' stones) loses its grain or flecks: grain on blue steel reads as neither
            // (step 62).
            if part.item.material.metallic > 0.5, [.wood, .turnedWood, .lapis, .turquoise].contains(part.item.finish.kind) {
                part.item.finish.kind = .plain
            }
            return part
        }
    }

    /// Whether the part is drawn: not if it is hypothetical and those are hidden.
    public func shows(_ part: ScenePart) -> Bool {
        !(hidesHypothetical && part.evidence == .hypothetical)
    }

    /// The metal parts take their class's color, dark pointers its dark shade, so a pointer still
    /// reads against its plate. Engraving takes its class's dark shade, so it reads on any plate,
    /// but keeps its own where it survives (step 27e): the restored letters show blue, the
    /// hypothetical markings gray, the Callippic Scale's pale lines among them. The case's wood keeps
    /// its color where it survives and takes the others' where not, so the reconstructed rails show
    /// apart from the surviving walls (step 23a); the knob's turned wood, hypothetical, takes the
    /// others' too (step 48). No part keeps a color of its own against its class (owner, 2026-12-15):
    /// the stones and the golden sphere with its rays, hypothetical, are pale, and the phase sphere,
    /// reconstructed, blue steel, its dark half the dark shade so the phase still reads.
    public static func tinted(_ material: Material, _ evidence: Evidence) -> Material {
        let dark: Bool
        switch material {
        case .wood where evidence == .survives: return .wood
        case .engraving where evidence == .survives: return .engraving
        case .engraving, .paleEngraving: dark = true
        case .bronze, .paleBronze, .iron, .paleIron, .wood, .turnedWood: dark = false
        case .darkBronze, .darkPaleBronze, .phaseDark: dark = true
        case _ where decorative.contains(material): dark = false
        default: return material
        }
        switch evidence {
        case .survives: return dark ? .darkBronze : .bronze
        case .reconstructed: return dark ? .darkBlueSteel : .blueSteel
        case .hypothetical: return dark ? .darkPaleBronze : .paleBronze
        }
    }

    /// The materials whose color says what a part is rather than what it is made of, kept in the
    /// Bronze look: the golden sphere and its rays, the phase sphere's halves, the planets' stones.
    static let decorative: [Material] = [.gold, .silver, .phaseDark, .turquoise, .lapisLazuli, .redOnyx, .whiteCrystal, .obsidian]

    /// Mark Hypothetical draws the plain look, where every hypothetical metal part is already pale;
    /// a hypothetical part in a color of its own (the stones, the golden sphere and its rays, the
    /// crank's cedar knob) is drawn pale too, so pale marks every hypothetical part (owner,
    /// 2026-12-15). Engraving keeps its own: it is lines cut in a part, not the part.
    public static func marked(_ material: Material, _ evidence: Evidence) -> Material {
        guard evidence == .hypothetical, material == .turnedWood || decorative.contains(material) else { return material }
        return material == .phaseDark ? .darkPaleBronze : .paleBronze
    }

    /// In the Bronze look the pale metals take their metal's shades (pale iron, iron), and the
    /// Callippic Scale's pale lines are engraved as every other marking; everything else
    /// (engraving, wood, stones, the spheres) keeps its own, as the plain look draws it.
    public static func bronzed(_ material: Material) -> Material {
        switch material {
        case .paleEngraving: .engraving
        case .paleBronze: .bronze
        case .darkPaleBronze: .darkBronze
        case .paleIron: .iron
        default: material
        }
    }

    /// The window's key to the colors. Bronze says so while they are shown, as nothing in it
    /// marks what is hypothetical.
    public var legend: String {
        switch (colors, hidesHypothetical) {
        case (.marked, false): "Pale and gray parts: hypothetical or inferred (View → Colors → By Evidence tells them apart)"
        // Hidden, Mark Hypothetical still draws the inferred parts (m3, n1, n3, the Strap, the
        // Circular Plate, the Date tube) pale; every gray part is hypothetical, so none is left.
        case (.marked, true): "Pale parts: inferred, not hypothetical (By Evidence shows them blue) · Hypothetical parts hidden"
        case (.bronze, true): "Hypothetical parts hidden"
        case (.bronze, false): "Hypothetical parts shown in bronze"
        case (.evidence, false): "Bronze: survives · Blue: reconstructed · Pale: hypothetical"
        case (.evidence, true): "Bronze: survives · Blue: reconstructed · Hypothetical parts hidden"
        }
    }
}
