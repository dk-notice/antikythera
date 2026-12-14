/// A font's outlines as baked by `scripts/bake-fonts.sh` (step 70): only the characters the app
/// may draw, written as plain numbers into a Swift file (`AegeanOutlines.swift`,
/// `AntikytheraLabelsOutlines.swift`), so no font file ships and nothing needs Foundation to
/// find or read one, on the Mac or in WebAssembly. Our own TrueType reader made the numbers from
/// the fonts in `fonts/` (`scripts/fonts/TrueTypeFont.swift`); this reads them back.
///
/// Glyphs keep their numbers from the font file, so kerning pairs read the same, and a composite
/// glyph's components are already moved and scaled into place.
struct BakedFont: Sendable {
    /// A point of a glyph's outline in font units: on the curve, or the control point of a
    /// quadratic curve between its neighbors.
    struct Point: Equatable, Sendable {
        var x: Double
        var y: Double
        var onCurve: Bool
    }

    /// The baked font's name: "Aegean", or "Antikythera Labels" for the labels' (Routed Gothic
    /// Narrow, renamed as its license requires of a modified copy).
    let name: String
    let unitsPerEm: Double
    /// The font's own version (`head` `fontRevision`), as 6.14.
    let revision: Double
    /// The height of the capitals (`OS/2` `sCapHeight`), in font units.
    let capHeight: Double
    private let characterGlyphs: [UInt32: UInt16]
    private let advances: [UInt16: Double]
    private let outlines: [UInt16: [[Point]]]
    private let kerning: [UInt32: Double]  // (left << 16 | right) → adjustment, font units

    /// Reads the baked text: a header line "name|unitsPerEm revision capHeight", then for each
    /// glyph a line "g glyph advance character…" followed by a line per contour,
    /// "c flags x y x y…" (flags a 1 for each point on the curve, a 0 for each control point),
    /// then a line per kerning pair, "k left right adjustment". Numbers are written as Swift
    /// prints a Double, so each reads back as the same value.
    init(data: String) {
        var lines = data.split(separator: "\n")[...]
        let header = lines.removeFirst().split(separator: "|")
        let sizes = header[1].split(separator: " ").map { Self.number($0) }
        name = String(header[0])
        (unitsPerEm, revision, capHeight) = (sizes[0], sizes[1], sizes[2])

        var characterGlyphs: [UInt32: UInt16] = [:], advances: [UInt16: Double] = [:]
        var outlines: [UInt16: [[Point]]] = [:], kerning: [UInt32: Double] = [:]
        var glyph: UInt16 = 0
        for line in lines {
            let fields = line.split(separator: " ")
            switch fields[0] {
            case "g":
                glyph = UInt16(fields[1])!
                advances[glyph] = Self.number(fields[2])
                outlines[glyph] = []
                for scalar in fields.dropFirst(3) { characterGlyphs[UInt32(scalar)!] = glyph }
            case "c":
                let flags = Array(fields[1].utf8)
                precondition(fields.count == 2 + 2 * flags.count, "a baked contour's points don't match its flags")
                outlines[glyph]!.append(flags.indices.map { i in
                    Point(x: Self.number(fields[2 + 2 * i]), y: Self.number(fields[3 + 2 * i]), onCurve: flags[i] == UInt8(ascii: "1"))
                })
            case "k":
                kerning[UInt32(fields[1])! << 16 | UInt32(fields[2])!] = Self.number(fields[3])
            default:
                preconditionFailure("an unknown line in the baked font: \(line)")
            }
        }
        self.characterGlyphs = characterGlyphs
        self.advances = advances
        self.outlines = outlines
        self.kerning = kerning
    }

    private static func number(_ text: Substring) -> Double {
        guard let value = Double(text) else { preconditionFailure("not a number in the baked font: \(text)") }
        return value
    }

    /// The glyph that draws `scalar`, or nil if it wasn't baked.
    func glyph(for scalar: Unicode.Scalar) -> UInt16? {
        characterGlyphs[scalar.value]
    }

    /// How far the glyph moves the pen, in font units.
    func advance(of glyph: UInt16) -> Double {
        advances[glyph]!
    }

    /// The adjustment to the pen between two glyphs set side by side, in font units (negative:
    /// closer).
    func kerning(between left: UInt16, and right: UInt16) -> Double {
        kerning[UInt32(left) << 16 | UInt32(right)] ?? 0
    }

    /// The glyph's outline: its contours, each a closed run of points in font units.
    func contours(of glyph: UInt16) -> [[Point]] {
        outlines[glyph]!
    }

    /// The box round every point of the glyph's outline, control points included, as the font's
    /// `glyf` header's box is: (left, bottom, right, top) in font units. Nil for an empty glyph.
    func bounds(of glyph: UInt16) -> (minX: Double, minY: Double, maxX: Double, maxY: Double)? {
        let points = contours(of: glyph).flatMap { $0 }
        guard let first = points.first else { return nil }
        var box = (minX: first.x, minY: first.y, maxX: first.x, maxY: first.y)
        for p in points {
            box = (min(box.minX, p.x), min(box.minY, p.y), max(box.maxX, p.x), max(box.maxY, p.y))
        }
        return box
    }
}
