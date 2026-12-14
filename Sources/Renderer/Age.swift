import simd

/// How old the bronze looks (step 63): a look, like the finishes, not a reconstruction choice, so
/// it changes no part's shape and nothing Mechanism computes. Only `Material.bronze` ages: the
/// dark bronze keeps the pointers readable against their plates, pale still means hypothetical,
/// and iron, wood, gold, silver and the stones keep their own colors.
///
/// In order of age, youngest first: freshly polished is the newest the metal can be, and lighter
/// than the toned bronze it becomes within weeks (owner, 2026-12-13: "new" for the toned look
/// read as if polished bronze were lighter than new).
public enum Age: String, Sendable, CaseIterable {
    /// Freshly polished: the measured color [MKBB2017 Table 1], a pale salmon like a new cent.
    case polished
    /// Lightly toned, as within weeks of polishing: step 61's bronze.
    case toned
    /// A working instrument's bronze: toned towards brown, like a handled cent, its flat faces a
    /// little blotchy, its edges and teeth rubbed bright, its recesses darker.
    case used

    /// The name shown in the menu and the Settings panel.
    public var title: String {
        switch self {
        case .polished: "Freshly Polished"
        case .toned: "Lightly Toned"
        case .used: "Used"
        }
    }

    /// The material a part is drawn in at this age, and whether it shows wear (`Finishes.h`,
    /// `wearSurface`). Only plain bronze changes.
    public func aged(_ material: Material) -> (material: Material, worn: Bool) {
        guard material == .bronze else { return (material, false) }
        switch self {
        case .toned: return (material, false)
        case .polished: return (Material.polishedBronze, false)
        case .used: return (Material.usedBronze, true)
        }
    }
}

extension Material {
    /// Freshly polished copper with 4 and 6 % tin measures about CIELAB (88, 11, 19)
    /// [MKBB2017 Table 1], sRGB (1.00, 0.84, 0.73) taken as a metal's reflectance. As rough as
    /// the toned bronze: a smoother 0.22 mirrored more of the dark studio and drew the plates
    /// darker overall, not freshly bright (step 63).
    public static let polishedBronze = metal(linear(fromSRGB: [1.00, 0.84, 0.73]), roughness: 0.3)  // roughness chosen (step 63)

    /// Bronze handled for years: the brown of a circulated cent of the same alloy. Step 1's color
    /// by eye, sRGB (0.74, 0.52, 0.30), drew like a cent toned towards brown (step 61,
    /// `materials.md`), but here drew orange and took the pointers' contrast against the Back
    /// Plate, so it is made duller; a little rougher than the new bronze. Chosen, not measured.
    public static let usedBronze = metal(linear(fromSRGB: [0.68, 0.50, 0.35]), roughness: 0.38)  // chosen (step 63)
}
