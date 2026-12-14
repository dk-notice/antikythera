import Geometry

/// Which finish each drawn part takes (`Finish`, step 62), from how it was made
/// (`docs/research.md`, "Materials and workmanship"): read from its material and its name, so a
/// new part gets one without being listed. Seeded from the name, so its marks are the same in
/// every drawing.
///
/// - Bronze sheet, cut, sawn and filed [P1974 p.63]: the plates, covers, Strap and dial rings
///   scraped flat after planishing (`scrapedSheet`); the gears, pointers and every other sheet
///   part polished where they rub, so only faint dents show (`sheet`) ["highly polished",
///   FJ2012 §2.4.1, a guess there too].
/// - Turned: the arbors, tubes and other round rods, whose center holes show they were turned
///   [V2019-MT §3.1], and the knob in either material. Gears and plates are not, though Voulgaris
///   et al. think so too: Price's metallography says hammered sheet (recommended, owner OK'd,
///   2026-12-13).
/// - The iron pins forged and filed; the case's wood and the knob's boxwood with their grain;
///   lapis and turquoise with their veins.
/// - The rest plain: engraving (cut lines), the polished gold, silver and stones.
public enum PartFinish {
    public static func finish(of name: String, material: Material) -> Finish {
        let kind = kind(of: name, material: material)
        return Finish(kind, seededBy: scrapedWith[name] ?? name, boards: kind == .wood ? boards[name] ?? [] : [])
    }

    /// Plates that lie flush beside another in one face, scraped true with it once assembled: each
    /// takes the other's seed, so the scraper strokes run one way across both and both share one
    /// color and polish. Each its own, the strokes' angles differed and a glancing light jumped
    /// across the joint (owner, 2026-12-13, after a look at the front). Both plates are built in
    /// the same frame, so the hammer dents run on across the joint too.
    public static let scrapedWith = ["Parapegma Plate": "Dial Plate"]

    /// The wooden parts' boards, by name (`CaseShape`), each built in place as the scene draws it,
    /// so their boxes are in the part's own frame: each board's grain along its longest side.
    public static let boards: [String: [Box]] = ["case": CaseShape.boxBoards(), "Back Plate ledge": CaseShape.ledgeBoards(),
                                          "Main Plate batten": CaseShape.battenBoards(),
                                          "Parapegma rail": CaseShape.railBoards()]

    public static func kind(of name: String, material: Material) -> Finish.Kind {
        switch material {
        case .wood: return .wood
        case .turnedWood: return .turnedWood
        case .lapisLazuli: return .lapis
        case .turquoise: return .turquoise
        case .iron, .paleIron: return .filed
        case .bronze, .paleBronze, .darkBronze, .darkPaleBronze: break
        default: return .plain
        }
        if ScenePart.isPin(name) { return .filed }
        let last = name.split(separator: " ").last.map(String.init) ?? name
        if turnedKinds.contains(last) { return .turned }
        if scrapedKinds.contains(last) || name == "Strap" { return .scrapedSheet }
        return .sheet
    }

    /// Round rods turned on a lathe, by the last word of their names.
    public static let turnedKinds: Set = ["arbor", "tube", "pipe", "rod", "stud", "axle", "knob", "peg", "hub"]
    /// The broad sheets, scraped flat, by the last word of their names: "Back Plate", "Sub-Plate",
    /// "Front Cover", "Egyptian calendar ring".
    public static let scrapedKinds: Set = ["Plate", "Sub-Plate", "Cover", "ring"]
}
