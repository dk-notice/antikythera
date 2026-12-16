import Mechanism

/// Guide mode's spotlight (step 80a): one card's parts drawn in their own colors, every other part
/// dimmed, so the dial stands out while the machine round it still shows where it sits. A view
/// setting, like the evidence view, applied after it: it moves nothing and hides nothing.
/// Dimmed parts are dark but solid, so they still cover what is behind them; drawing them
/// see-through is step 82's. Which parts a card lights is `GuideCard.spotlit`, kept by
/// `MechanismScene.spotlit` while the card and options stay the same.
///
/// A dial is engraved lines on a plate, so the plate stays lit with it, and the plate's other
/// engraving fades into the plate rather than darkening: dark lines on a darkened plate would
/// hide the card's own dial, and darker lines on the lit plate would stand out more, not less.
public enum Spotlight {
    /// The parts as the spotlight draws them. A part's stamp follows its part (`labelItem`).
    public static func parts(_ parts: [ScenePart], _ spotlit: GuideCard.Spotlit) -> [ScenePart] {
        let ground = parts.first { $0.name == spotlit.ground }?.item.material
        return parts.map { part in
            guard !spotlit.lit.contains(part.name) else { return part }
            var part = part
            if let ground, spotlit.onGround.contains(part.name), engraving.contains(part.item.material) {
                part.item.material = ground
            } else {
                part.item.material = dimmed(part.item.material)
            }
            return part
        }
    }

    /// The materials of lines cut into a plate (`Material.engraving`, the pale and blue ones the
    /// evidence looks give).
    static let engraving: [Material] = [.engraving, .paleEngraving, .darkBlueSteel, .darkPaleBronze]

    /// A material dimmed: its own color at a twentieth, rougher, so a dimmed part still reads as
    /// bronze, wood or steel but drops back into shadow. Chosen by eye (step 80a).
    public static func dimmed(_ material: Material) -> Material {
        Material(baseColor: material.baseColor * dimming, metallic: material.metallic,
                 roughness: max(material.roughness, 0.6), reflectance: material.reflectance * dimming)
    }

    /// How much of its color a dimmed part keeps. Chosen by eye (step 80a).
    public static let dimming: Float = 0.05
}
