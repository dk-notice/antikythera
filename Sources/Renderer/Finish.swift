import Geometry
import simd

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

    /// For wood: the part's separate boards, as boxes in its own frame, at most `maxBoards`. Each
    /// board's grain runs along its longest side (`grain(of:)`) on all its faces, so the stripes
    /// carry round its edges as on sawn wood. A point takes the board it lies in; with no boards,
    /// or outside them all, the grain runs along x, or up on faces looking along x.
    public private(set) var boards: [Box]

    /// As many boards as the shader takes (`DrawUniforms` in MeshShading.h): the case's walls are
    /// four, its ledge's strips four.
    public static let maxBoards = 4

    public init(_ kind: Kind, seed: UInt32, boards: [Box] = []) {
        precondition(boards.count <= Self.maxBoards, "at most \(Self.maxBoards) boards")
        self.kind = kind
        self.seed = seed
        self.boards = boards
    }

    /// Seeded from the part's name, so every drawing of a part carries the same marks, run to run
    /// and Mac to Mac (Swift's own `hashValue` changes with every launch).
    public init(_ kind: Kind, seededBy name: String, boards: [Box] = []) {
        self.init(kind, seed: Self.seed(for: name), boards: boards)
    }

    /// A board's grain: along its longest side, as boards are sawn along the trunk.
    public static func grain(of board: Box) -> SIMD3<Float> {
        let size = board.max - board.min
        if size.x >= size.y && size.x >= size.z { return SIMD3(1, 0, 0) }
        return size.y >= size.z ? SIMD3(0, 1, 0) : SIMD3(0, 0, 1)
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
