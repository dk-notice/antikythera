import Foundation

/// A TrueType font file, read for what engraving letters needs: which glyph draws a character
/// (`cmap`), its outline (`glyf` through `loca`, composite glyphs included), how far it moves the
/// pen (`hmtx`), the pairs set closer or wider (the old `kern` table), and the capitals' height
/// (`OS/2`). Replaces Core Text (step 69), so the letters can be drawn where Apple's frameworks
/// don't exist (the web version).
///
/// Only fonts bundled with the app are read, never one a user supplies (`CLAUDE.md`, "Exposure"),
/// so a malformed file is a programming error and stops with a message, not a recoverable error.
/// Layout tables (`GSUB`, `GPOS`) aren't read: the two fonts drawn have no positioning that
/// changes the engraved lines (Aegean's `GPOS` holds none; Routed Gothic Narrow has only `kern`),
/// checked against Core Text when the reader was written (`TrueTypeFontTests`).
///
/// The format: Apple's TrueType Reference Manual and Microsoft's OpenType specification, tables
/// `cmap` (formats 4 and 12), `glyf`, `loca`, `hmtx`, `hhea`, `head`, `OS/2` and `kern` (format 0).
struct TrueTypeFont: Sendable {
    /// A point of a glyph's outline in font units: on the curve, or the control point of a
    /// quadratic curve between its neighbors.
    struct Point: Equatable, Sendable {
        var x: Double
        var y: Double
        var onCurve: Bool
    }

    /// The bundled file's name, without its extension: which font this is.
    let name: String
    let unitsPerEm: Double
    /// The font's own version (`head` `fontRevision`), as 6.14.
    let revision: Double
    /// The height of the capitals (`OS/2` `sCapHeight`), in font units.
    let capHeight: Double
    private let bytes: [UInt8]
    private let tables: [String: Range<Int>]
    private let glyphOffsets: [Int]       // `loca`: glyph i's outline is bytes glyphOffsets[i]..<glyphOffsets[i+1] of `glyf`
    private let advances: [Double]        // `hmtx`, one per glyph
    private let characterGlyphs: [UInt32: UInt16]
    private let kerning: [UInt32: Double]  // (left << 16 | right) → adjustment, font units

    /// The font bundled with this module as `<resource>.ttf`. Foundation finds the bundle until
    /// step 70 bakes the outlines and the font files leave the module.
    init(resource: String) {
        guard let url = Bundle.module.url(forResource: resource, withExtension: "ttf"),
              let data = try? Data(contentsOf: url) else {
            preconditionFailure("\(resource).ttf is missing from Geometry's resources or can't be read")
        }
        self.init(name: resource, bytes: [UInt8](data))
    }

    init(name: String, bytes: [UInt8]) {
        self.name = name
        self.bytes = bytes
        let reader = Reader(bytes: bytes, at: 4)
        let tableCount = Int(reader.uint16())
        var tables: [String: Range<Int>] = [:]
        for i in 0..<tableCount {
            let entry = Reader(bytes: bytes, at: 12 + 16 * i)
            let tag = entry.tag()
            _ = entry.uint32()  // checksum
            let offset = Int(entry.uint32()), length = Int(entry.uint32())
            precondition(offset + length <= bytes.count, "the font's \(tag) table runs past its end")
            tables[tag] = offset..<(offset + length)
        }
        self.tables = tables
        func table(_ tag: String) -> Range<Int> {
            guard let range = tables[tag] else { preconditionFailure("the font has no \(tag) table") }
            return range
        }

        let head = table("head")
        unitsPerEm = Double(Reader(bytes: bytes, at: head.lowerBound + 18).uint16())
        revision = Double(Int32(bitPattern: Reader(bytes: bytes, at: head.lowerBound + 4).uint32())) / 65536
        let longOffsets = Reader(bytes: bytes, at: head.lowerBound + 50).int16() == 1
        let glyphCount = Int(Reader(bytes: bytes, at: table("maxp").lowerBound + 4).uint16())

        let os2 = table("OS/2")
        precondition(Reader(bytes: bytes, at: os2.lowerBound).uint16() >= 2, "the font's OS/2 table has no cap height")
        capHeight = Double(Reader(bytes: bytes, at: os2.lowerBound + 88).int16())

        let loca = Reader(bytes: bytes, at: table("loca").lowerBound)
        glyphOffsets = (0...glyphCount).map { _ in longOffsets ? Int(loca.uint32()) : Int(loca.uint16()) * 2 }

        // Glyphs after the last long metric share its advance.
        let metricCount = Int(Reader(bytes: bytes, at: table("hhea").lowerBound + 34).uint16())
        let hmtx = Reader(bytes: bytes, at: table("hmtx").lowerBound)
        var advances: [Double] = []
        for _ in 0..<metricCount {
            advances.append(Double(hmtx.uint16()))
            _ = hmtx.int16()  // left side bearing: the outline's own x already holds it
        }
        advances += Array(repeating: advances.last ?? 0, count: max(0, glyphCount - metricCount))
        self.advances = advances

        characterGlyphs = Self.readCharacterMap(bytes, table("cmap"))
        kerning = tables["kern"].map { Self.readKerning(bytes, $0) } ?? [:]
    }

    /// The glyph that draws `scalar`, or nil if the font has none.
    func glyph(for scalar: Unicode.Scalar) -> UInt16? {
        characterGlyphs[scalar.value]
    }

    /// How far the glyph moves the pen, in font units.
    func advance(of glyph: UInt16) -> Double {
        advances[Int(glyph)]
    }

    /// The adjustment to the pen between two glyphs set side by side, in font units (negative:
    /// closer).
    func kerning(between left: UInt16, and right: UInt16) -> Double {
        kerning[UInt32(left) << 16 | UInt32(right)] ?? 0
    }

    /// The glyph's outline: its contours, each a closed run of points in font units, a composite
    /// glyph's components moved and scaled into place.
    func contours(of glyph: UInt16) -> [[Point]] {
        contours(of: glyph, depth: 0)
    }

    /// The box round every point of the glyph's outline, control points included, as the `glyf`
    /// header's box is: (left, bottom, right, top) in font units. Nil for an empty glyph.
    func bounds(of glyph: UInt16) -> (minX: Double, minY: Double, maxX: Double, maxY: Double)? {
        let points = contours(of: glyph).flatMap { $0 }
        guard let first = points.first else { return nil }
        var box = (minX: first.x, minY: first.y, maxX: first.x, maxY: first.y)
        for p in points {
            box = (min(box.minX, p.x), min(box.minY, p.y), max(box.maxX, p.x), max(box.maxY, p.y))
        }
        return box
    }

    // MARK: - Outlines

    private func contours(of glyph: UInt16, depth: Int) -> [[Point]] {
        precondition(depth < 8, "the font's composite glyphs nest too deep")
        let start = glyphOffsets[Int(glyph)], end = glyphOffsets[Int(glyph) + 1]
        guard end > start else { return [] }  // an empty glyph, as the space
        let glyf = tables["glyf"]!.lowerBound
        let reader = Reader(bytes: bytes, at: glyf + start)
        let contourCount = Int(reader.int16())
        reader.skip(8)  // the box
        return contourCount >= 0 ? simpleContours(reader, count: contourCount) : compositeContours(reader, depth: depth)
    }

    private func simpleContours(_ reader: Reader, count: Int) -> [[Point]] {
        let ends = (0..<count).map { _ in Int(reader.uint16()) }
        let pointCount = (ends.last ?? -1) + 1
        reader.skip(Int(reader.uint16()))  // hinting instructions
        // Flags, with repeats: bit 0 on the curve, bits 1 and 4 for x, 2 and 5 for y, bit 3 repeat.
        var flags: [UInt8] = []
        while flags.count < pointCount {
            let flag = reader.uint8()
            flags.append(flag)
            if flag & 0x08 != 0 { flags += Array(repeating: flag, count: Int(reader.uint8())) }
        }
        // Coordinates are deltas: a byte with its sign in the flag, a repeat of the last, or 16 bits.
        func coordinates(short: UInt8, same: UInt8) -> [Double] {
            var value = 0, values: [Double] = []
            for flag in flags.prefix(pointCount) {
                if flag & short != 0 {
                    let delta = Int(reader.uint8())
                    value += flag & same != 0 ? delta : -delta
                } else if flag & same == 0 {
                    value += Int(reader.int16())
                }
                values.append(Double(value))
            }
            return values
        }
        let xs = coordinates(short: 0x02, same: 0x10), ys = coordinates(short: 0x04, same: 0x20)
        var contours: [[Point]] = [], first = 0
        for end in ends {
            contours.append((first...end).map { Point(x: xs[$0], y: ys[$0], onCurve: flags[$0] & 0x01 != 0) })
            first = end + 1
        }
        return contours
    }

    private func compositeContours(_ reader: Reader, depth: Int) -> [[Point]] {
        var result: [[Point]] = []
        while true {
            let flags = reader.uint16(), component = reader.uint16()
            let wordArguments = flags & 0x0001 != 0, offsets = flags & 0x0002 != 0
            precondition(offsets, "a composite glyph placed by matching points, which the reader doesn't do")
            // Whether a scaled component's offset is scaled too (0x0800) differs between Apple and
            // Microsoft; neither font drawn sets it, so the reader doesn't guess.
            precondition(flags & 0x0800 == 0, "a composite glyph whose offset is scaled, which the reader doesn't do")
            let dx = Double(wordArguments ? Int(reader.int16()) : Int(Int8(bitPattern: reader.uint8())))
            let dy = Double(wordArguments ? Int(reader.int16()) : Int(Int8(bitPattern: reader.uint8())))
            // The component's 2×2 transform, 2.14 fixed point: one scale, two, or the whole matrix.
            var (a, b, c, d) = (1.0, 0.0, 0.0, 1.0)
            if flags & 0x0008 != 0 {
                a = reader.f2dot14(); d = a
            } else if flags & 0x0040 != 0 {
                a = reader.f2dot14(); d = reader.f2dot14()
            } else if flags & 0x0080 != 0 {
                a = reader.f2dot14(); b = reader.f2dot14(); c = reader.f2dot14(); d = reader.f2dot14()
            }
            for contour in contours(of: component, depth: depth + 1) {
                result.append(contour.map { p in
                    Point(x: a * p.x + c * p.y + dx, y: b * p.x + d * p.y + dy, onCurve: p.onCurve)
                })
            }
            guard flags & 0x0020 != 0 else { break }  // more components
        }
        return result
    }

    // MARK: - Tables read once

    /// The character map: Windows Unicode, the full range (format 12) if the font has it, else the
    /// basic plane (format 4).
    private static func readCharacterMap(_ bytes: [UInt8], _ table: Range<Int>) -> [UInt32: UInt16] {
        let header = Reader(bytes: bytes, at: table.lowerBound + 2)
        let subtableCount = Int(header.uint16())
        var best: (rank: Int, offset: Int)?
        for _ in 0..<subtableCount {
            let platform = header.uint16(), encoding = header.uint16(), offset = Int(header.uint32())
            let format = Reader(bytes: bytes, at: table.lowerBound + offset).uint16()
            let rank: Int? = switch (platform, encoding, format) {
            case (3, 10, 12), (0, 4, 12), (0, 6, 12): 2
            case (3, 1, 4), (0, 3, 4), (0, _, 4): 1
            default: nil
            }
            if let rank, rank > (best?.rank ?? 0) { best = (rank, offset) }
        }
        guard let best else { preconditionFailure("the font has no Unicode character map") }
        let reader = Reader(bytes: bytes, at: table.lowerBound + best.offset)
        var map: [UInt32: UInt16] = [:]
        if reader.uint16() == 12 {
            reader.skip(10)  // reserved, length, language
            for _ in 0..<reader.uint32() {
                let first = reader.uint32(), last = reader.uint32(), glyph = reader.uint32()
                for code in first...last { map[code] = UInt16(truncatingIfNeeded: glyph + (code - first)) }
            }
            return map
        }
        // Format 4: segments of codes, each mapped by a delta or through an array of glyphs.
        reader.skip(4)  // length, language
        let segmentCount = Int(reader.uint16()) / 2
        reader.skip(6)
        let base = reader.offset
        // Arrays in order: ends, a 2-byte pad, starts, deltas, range offsets.
        let ends = base, starts = base + 2 * segmentCount + 2
        let deltas = starts + 2 * segmentCount, rangeOffsets = deltas + 2 * segmentCount
        func read(_ array: Int, _ i: Int) -> UInt16 { Reader(bytes: bytes, at: array + 2 * i).uint16() }
        for i in 0..<segmentCount {
            let end = read(ends, i), start = read(starts, i), delta = read(deltas, i), rangeOffset = read(rangeOffsets, i)
            guard start <= end, start != 0xFFFF else { continue }
            for code in start...end {
                var glyph: UInt16
                if rangeOffset == 0 {
                    glyph = code &+ delta
                } else {
                    // An offset from this range-offset entry itself into the glyph array.
                    let at = rangeOffsets + 2 * i + Int(rangeOffset) + 2 * Int(code - start)
                    glyph = Reader(bytes: bytes, at: at).uint16()
                    if glyph != 0 { glyph = glyph &+ delta }
                }
                if glyph != 0 { map[UInt32(code)] = glyph }
            }
        }
        return map
    }

    /// The old `kern` table's horizontal pairs (format 0 subtables), as Core Text applies them.
    private static func readKerning(_ bytes: [UInt8], _ table: Range<Int>) -> [UInt32: Double] {
        var reader = Reader(bytes: bytes, at: table.lowerBound)
        precondition(reader.uint16() == 0, "an Apple-format kern table, which the reader doesn't do")
        var pairs: [UInt32: Double] = [:]
        for _ in 0..<reader.uint16() {
            let start = reader.offset
            reader.skip(2)  // version
            let length = Int(reader.uint16()), coverage = reader.uint16()
            // Format 0, horizontal, kerning values (not minimums), not cross-stream.
            if coverage >> 8 == 0, coverage & 0x0007 == 0x0001 {
                let pairCount = Int(reader.uint16())
                reader.skip(6)
                for _ in 0..<pairCount {
                    let left = UInt32(reader.uint16()), right = UInt32(reader.uint16())
                    pairs[left << 16 | right, default: 0] += Double(reader.int16())
                }
            }
            reader = Reader(bytes: bytes, at: start + length)
        }
        return pairs
    }
}

/// Big-endian numbers read one after another from a font's bytes.
private final class Reader {
    let bytes: [UInt8]
    var offset: Int

    init(bytes: [UInt8], at offset: Int) {
        self.bytes = bytes
        self.offset = offset
    }

    func skip(_ count: Int) { offset += count }

    /// A table's four-letter name.
    func tag() -> String {
        String(decoding: (0..<4).map { _ in uint8() }, as: UTF8.self)
    }

    func uint8() -> UInt8 {
        precondition(offset < bytes.count, "the font ends early")
        defer { offset += 1 }
        return bytes[offset]
    }

    func uint16() -> UInt16 { UInt16(uint8()) << 8 | UInt16(uint8()) }
    func int16() -> Int16 { Int16(bitPattern: uint16()) }
    func uint32() -> UInt32 { UInt32(uint16()) << 16 | UInt32(uint16()) }
    /// A 2.14 fixed-point number, as composite glyphs' scales are written.
    func f2dot14() -> Double { Double(int16()) / 16384 }
}
