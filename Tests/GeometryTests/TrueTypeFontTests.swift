@testable import Mechanism
import Testing
@testable import Geometry

/// The letters' outlines as our own TrueType reader (`scripts/fonts/TrueTypeFont.swift`, step 69)
/// read them and `scripts/bake-fonts.sh` baked them (`BakedFont`, step 70): the numbers the app
/// draws from, checked against Core Text's. Those were read from Core Text when the reader was
/// written (2026-12-14) and are kept here as they were, so these tests need no Apple framework:
/// when the reader took over, all 15,629 letter loops the scene engraves came out point for point
/// as Core Text's, the four drawn letters apart.
@Suite struct TrueTypeFontTests {
    /// Aegean's size, capitals' height and version, and three letters' advances and boxes as Core
    /// Text gave them. Α and Ο are composite glyphs (each a Latin capital placed again), Ι a
    /// simple one, so both kinds are read.
    @Test func aegeanReadsAsCoreTextDid() throws {
        let font = LetteringShape.aegean
        #expect(font.unitsPerEm == 2048 && font.capHeight == 1374)
        #expect(abs(font.revision - 6.14) < 0.001)
        let expected: [(Unicode.Scalar, advance: Double, box: [Double])] = [
            ("Α", 1436, [112, -17, 1324, 1340]),
            ("Ι", 496, [192, 0, 304, 1374]),
            ("Ο", 1542, [112, 28, 1430, 1346]),
        ]
        for (scalar, advance, box) in expected {
            let glyph = try #require(font.glyph(for: scalar), "\(scalar)")
            let bounds = try #require(font.bounds(of: glyph))
            #expect(font.advance(of: glyph) == advance, "\(scalar)")
            #expect([bounds.minX, bounds.minY, bounds.maxX, bounds.maxY] == box, "\(scalar)")
        }
    }

    /// The labels' font's kerning, as Core Text set the pairs: "AV" 76 units closer than the two
    /// letters' advances, "To" 102, and a pair it doesn't list, "AA", none. Laid out, V starts that
    /// much nearer A.
    @Test func labelsFontKernsAsCoreTextDid() throws {
        let font = GearLabelShape.font
        #expect(font.unitsPerEm == 1024 && font.capHeight == 736)
        func glyph(_ scalar: Unicode.Scalar) throws -> UInt16 { try #require(font.glyph(for: scalar)) }
        #expect(font.kerning(between: try glyph("A"), and: try glyph("V")) == -76)
        #expect(font.kerning(between: try glyph("T"), and: try glyph("o")) == -102)
        #expect(font.kerning(between: try glyph("A"), and: try glyph("A")) == 0)

        // A and V each span 29 to 522 units in a 550-unit advance; laid out at 1 mm capitals.
        let height = 1.0, scale = height / font.capHeight
        let glyphs = LetteringShape.letterGlyphs("AV", height: height, font: font)
        let a = glyphs[0].loops.flatMap { $0 }.map(\.x).min()!, v = glyphs[1].loops.flatMap { $0 }.map(\.x).min()!
        #expect(abs((v - a) - (550 - 76) * scale) < 1e-9, "V starts \((v - a) / scale) units after A")
    }

    /// A contour can be all control points, with no point on the curve (the labels' font's o): it
    /// is read as the round loop it is. The bug this guards drew the first control point twice, a
    /// spike out and back along the o's right side, which the triangulation then filled with a
    /// triangle outside the letter.
    @Test func aContourOfOnlyControlPointsIsARoundLoop() throws {
        let font = GearLabelShape.font
        let o = try #require(font.glyph(for: "o"))
        #expect(font.contours(of: o).allSatisfy { $0.allSatisfy { !$0.onCurve } })
        let loops = LetteringShape.letterLoops("o", height: 1.0, font: font)
        #expect(loops.count == 2)
        for loop in loops {
            // No piece turns straight back on the one before it.
            for i in loop.indices {
                let a = loop[i], b = loop[(i + 1) % loop.count], c = loop[(i + 2) % loop.count]
                let u = b - a, v = c - b
                #expect((u * v).sum() > -0.99 * ((u * u).sum() * (v * v).sum()).squareRoot(), "a spike at \(b)")
            }
        }
        let outlines = LetteringShape.outlines(from: loops.map { $0.map { PlanePoint(x: $0.x, y: $0.y) } })
        #expect(outlines.count == 1 && outlines[0].holes.count == 1)
        let (points, triangles) = Triangulation.triangulate(outlines[0])
        for t in triangles {
            let a = points[t.x], b = points[t.y], c = points[t.z]
            #expect(Triangulation.cross(b - a, c - a) > 0, "a triangle turned over")
        }
    }

    /// Every character the labels draw is in the labels' baked font: the gears', plates' and
    /// parts' texts, letters, digits, "·" and the rest.
    @Test func everyLabelCharacterIsInTheLabelsFont() {
        let texts = GearLabel.gears.flatMap { GearLabel.texts(for: $0) } + PartLabel.parts.flatMap { PartLabel.texts(for: $0.name) }
        let characters = Set(texts.joined())
        #expect(characters.contains("·"))
        for character in characters {
            #expect(character.unicodeScalars.allSatisfy { GearLabelShape.font.glyph(for: $0) != nil }, "\(character)")
        }
    }
}
