/// How a part was made, which the shaders draw as faint marks on its surface (step 62): hammer
/// dents and scraper strokes on sheet, file marks on edges, turning rings round an axis, the grain
/// of wood and the veins of stone. Worked out per pixel from the point's place in the part's own
/// frame (`Finishes.h`), so the marks turn with the part, stay sharp at any zoom and need no
/// image files. A finish changes no part's shape: only how its surface takes the light.
///
/// Kept apart from `Material`, which says what a part is made of and which the evidence view
/// recolors: a hypothetical gear is still filed. `RenderScene.finishes` off draws every part
/// `plain`, exactly as before step 62.
public struct Finish: Sendable, Equatable {
    /// The ways the parts were made, from `docs/research.md`, "Materials and workmanship". The raw
    /// values are the shader's codes (`Finishes.h`, `enum FinishKind`).
    public enum Kind: UInt32, Sendable, CaseIterable {
        /// No marks: the material as it is.
        case plain = 0
        /// Bronze sheet planished, then polished where it rubs: faint, broad hammer dents on its
        /// faces, file marks on its edges. The gears, pointers and most small sheet parts.
        case sheet = 1
        /// Bronze sheet planished, then scraped flat: the hammer dents a little stronger, with
        /// patches of fine scraper strokes on its faces; file marks on its edges. The plates.
        case scrapedSheet = 2
        /// Turned between centers: fine rings round its axis (the part's z) on its sides, circles
        /// round its center on its ends [V2019-MT §3.1]. The arbors, tubes and hubs.
        case turned = 3
        /// Forged and filed: file marks along its length. The iron pins.
        case filed = 4
        /// Sawn boards, oiled: grain along the board. The case.
        case wood = 5
        /// Close-grained wood turned along its grain: fine grain along its axis. The crank's knob.
        case turnedWood = 6
        /// Lapis lazuli: gold-colored flecks of pyrite in the blue.
        case lapis = 7
        /// Turquoise: a dark web of its host rock (its matrix) through the blue-green.
        case turquoise = 8
    }

    public var kind: Kind
    /// Shifts the pattern, so two parts with the same finish don't carry the same marks, and
    /// shades each part's color and roughness very slightly, as no two sheets came out alike.
    public var seed: UInt32

    public init(_ kind: Kind, seed: UInt32) {
        self.kind = kind
        self.seed = seed
    }

    /// Seeded from the part's name, so every drawing of a part carries the same marks, run to run
    /// and Mac to Mac (Swift's own `hashValue` changes with every launch).
    public init(_ kind: Kind, seededBy name: String) {
        self.init(kind, seed: Self.seed(for: name))
    }

    public static let plain = Finish(.plain, seed: 0)

    /// FNV-1a, 32 bits (Fowler, Noll and Vo; www.isthe.com/chongo/tech/comp/fnv), over the name's
    /// UTF-8 bytes: short, stable, and good enough to scatter a pattern.
    public static func seed(for name: String) -> UInt32 {
        var hash: UInt32 = 2_166_136_261
        for byte in name.utf8 {
            hash ^= UInt32(byte)
            hash = hash &* 16_777_619
        }
        return hash
    }
}
