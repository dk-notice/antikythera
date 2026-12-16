import Mechanism

/// Guide mode's spotlight (step 80a): one card's parts drawn in their own colors, every other part
/// dimmed, so the dial stands out while the machine round it still shows where it sits. A view
/// setting, like the evidence view, applied after it: it moves nothing and hides nothing.
/// Dimmed parts are dark but solid, so they still cover what is behind them (see-through parts
/// were turned down, owner, 2026-12-16). Which parts a card lights is `GuideCard.spotlit`, kept by
/// `MechanismScene.spotlit` while the card and options stay the same.
///
/// A dial is engraved lines on a plate, so the plate stays lit with it, and a marking that isn't
/// the card's on a lit plate or ring (`GuideCard.Spotlit.faded`) takes that part's color rather
/// than darkening: dark lines on a darkened plate would hide the card's own dial, and darker lines
/// on the lit plate would stand out more, not less.
public enum Spotlight {
    /// The parts as the spotlight draws them. A part's stamp follows its part (`labelItem`).
    public static func parts(_ parts: [ScenePart], _ spotlit: GuideCard.Spotlit) -> [ScenePart] {
        // Each holder's color as drawn; one that isn't drawn (its plate hidden) has none, and
        // its markings are dimmed with the rest.
        let holders = Set(spotlit.faded.values)
        var colors: [String: Material] = [:]
        for part in parts where holders.contains(part.name) && colors[part.name] == nil { colors[part.name] = part.item.material }
        return parts.map { part in
            guard !spotlit.lit.contains(part.name) else { return part }
            var part = part
            part.item.material = spotlit.faded[part.name].flatMap { colors[$0] } ?? dimmed(part.item.material)
            return part
        }
    }

    /// A material dimmed: its own color at a twentieth, rougher, so a dimmed part still reads as
    /// bronze, wood or steel but drops back into shadow. Chosen by eye (step 80a).
    public static func dimmed(_ material: Material) -> Material {
        Material(baseColor: material.baseColor * dimming, metallic: material.metallic,
                 roughness: max(material.roughness, 0.6), reflectance: material.reflectance * dimming)  // chosen (step 80a)
    }

    /// How much of its color a dimmed part keeps. Chosen by eye (step 80a).
    public static let dimming: Float = 0.05  // chosen (step 80a)
}
