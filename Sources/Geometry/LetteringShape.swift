import CoreGraphics
import CoreText
import Foundation
import Mechanism

/// Engraved letters on a plate (`Lettering`), as one mesh in plate millimeters: each letter's
/// outline from the Aegean font through Core Text, flattened into straight pieces and filled, a
/// slab `depth` thick centered on z = 0, laid on the plate like the engraved lines
/// (`EngravingShape`). A barred line gets a bar over it, as an engraved strip. A few letters the
/// engraver cut in forms the font lacks are drawn instead (`DrawnLetter`).
public enum LetteringShape {
    /// George Douros's Aegean (version 6.14, "free for any use"; `ASSETS.md`): Greek capitals cut
    /// as even strokes, with the four-stroke sigma Σ, Ϛ and the cursive omega ω the plates use.
    /// It has no serifs, while the engraver imitated serifed lettering on stone [IAM2016 §2.4]:
    /// a known limit (`lettering.md`). Bundled with this module (owner, 2026-12-09,
    /// step 27c) and always made from that file (`aegean`), never looked up by name, so a copy of
    /// Aegean installed on the Mac, perhaps another version, can neither clash with it nor stand
    /// in for it.
    public static let fontName = "Aegean"
    /// The bundled font file's description, read once. Core Text's font descriptors are immutable
    /// and safe to share between threads (Apple's Core Text Programming Guide, "Font Descriptors"),
    /// though the type isn't marked `Sendable`.
    nonisolated(unsafe) static let aegean: CTFontDescriptor = {
        guard let url = Bundle.module.url(forResource: "Aegean", withExtension: "ttf"),
              let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
              let descriptor = descriptors.first else {
            preconditionFailure("Aegean.ttf is missing from Geometry's resources or can't be read")
        }
        return descriptor
    }()

    /// A font at `size` points: the bundled Aegean for `fontName`, any other by its name.
    static func font(_ name: String, size: Double) -> CTFont {
        name == fontName ? CTFontCreateWithFontDescriptor(aegean, size, nil) : CTFontCreateWithName(name as CFString, size, nil)
    }
    /// The bar over a barred line: its stroke and the height of its middle, as fractions of the
    /// capitals' height, so it sits just clear of their tops (at 0.5).
    static let barWidth = 0.12   // chosen: not published (step 5c)
    static let barHeight = 0.82  // chosen: not published (step 5c)
    /// The least gap between a bar and the tops of the letters under it, as a fraction of the
    /// capitals' height: a bar over a letter taller than the capitals (Aegean's Φ) rises to keep it.
    static let barClearance = 0.02  // chosen: 0.04 mm at the Front Cover's 2.0 mm letters (step 27c)
    /// Curves are cut into straight pieces at most this long.
    static let maxCurveStep = 0.05  // millimeters; chosen (step 5c)

    /// Which of a line's letters to draw (`Lettering.lost`): all, the surviving ones or the lost
    /// ones, each in its place in the whole line, so the two halves drawn together are the whole
    /// (step 27f).
    public enum Letters: Sendable {
        case all, surviving, lost

        func draws(_ place: Int, of line: Lettering) -> Bool {
            switch self {
            case .all: true
            case .surviving: !line.lost.contains(place)
            case .lost: line.lost.contains(place)
            }
        }
    }

    public static func mesh(_ lines: [Lettering], depth: Double, drawing letters: Letters = .all) -> Mesh {
        var mesh = Mesh()
        for line in lines {
            for outline in outlines(of: line, drawing: letters) {
                mesh.append(Extrusion.mesh(of: outline, thickness: depth))
            }
            // A bar goes with the line's first letter (the dials' barred lines are single index letters).
            if line.barred, letters.draws(0, of: line), let bar = bar(over: line) {
                mesh.append(EngravingShape.mesh(lines: [bar], width: line.height * barWidth, depth: depth))
            }
        }
        return mesh
    }

    /// The line's letters as filled outlines on the plate, in `font` (a PostScript name): all of
    /// them, or only the surviving or lost ones, laid out and squeezed as the whole line.
    public static func outlines(of line: Lettering, font: String = fontName, drawing letters: Letters = .all) -> [Outline] {
        let glyphs = letterGlyphs(line.text, height: line.height, font: font, engraversForms: line.language == .greek)
        let all = fitted(glyphs.map(\.loops).flatMap { $0 }, to: line.maxWidth)
        // Pick the requested letters' loops out of the fitted whole, glyph by glyph.
        var next = all.makeIterator()
        var loops: [[SIMD2<Double>]] = []
        for glyph in glyphs {
            let fittedLoops = glyph.loops.map { _ in next.next()! }
            if letters.draws(glyph.place, of: line) { loops += fittedLoops }
        }
        return outlines(from: loops.map { $0.map { place($0, on: line) } })
    }

    /// Loops squeezed along the line about its middle so their ink is at most `maxWidth` wide;
    /// unchanged when they fit or there is no limit.
    static func fitted(_ loops: [[SIMD2<Double>]], to maxWidth: Double?) -> [[SIMD2<Double>]] {
        let xs = loops.flatMap { $0 }.map(\.x)
        guard let maxWidth, let left = xs.min(), let right = xs.max(), right - left > maxWidth else { return loops }
        let scale = maxWidth / (right - left), middle = (left + right) / 2
        return loops.map { $0.map { SIMD2(middle + ($0.x - middle) * scale, $0.y) } }
    }

    /// The bar over a line: just above its capitals, or higher to clear a taller letter under it
    /// by `barClearance`, as wide as its letters.
    static func bar(over line: Lettering) -> [PlanePoint]? {
        let points = fitted(letterLoops(line.text, height: line.height, engraversForms: line.language == .greek),
                            to: line.maxWidth).flatMap { $0 }
        guard let left = points.map(\.x).min(), let right = points.map(\.x).max(),
              let top = points.map(\.y).max() else { return nil }
        let y = max(line.height * (line.barHeight ?? barHeight), top + line.height * (barClearance + barWidth / 2))
        return [place(SIMD2(left, y), on: line), place(SIMD2(right, y), on: line)]
    }

    /// How far a line of English's ink runs along its length at `height`, in the text's own frame
    /// (x along the line, 0 halfway along its typographic width): what an English line's fitting
    /// needs from the font (`BackPlateInscription.englishLettering`, step 27i). Empty text: 0...0.
    public static func inkExtent(of text: String, height: Double) -> ClosedRange<Double> {
        let xs = letterLoops(text, height: height, engraversForms: false).flatMap { $0 }.map(\.x)
        guard let left = xs.min(), let right = xs.max() else { return 0...0 }
        return left...right
    }

    /// The letters' outlines in the text's own frame, millimeters: x along the line, y up, the
    /// origin halfway along and halfway up the capitals. Each loop is a closed run of points.
    static func letterLoops(_ text: String, height: Double, font fontName: String = fontName,
                            engraversForms: Bool = true) -> [[SIMD2<Double>]] {
        letterGlyphs(text, height: height, font: fontName, engraversForms: engraversForms).flatMap(\.loops)
    }

    /// The same loops glyph by glyph, each with its letter's place in the text (0-based, in
    /// characters), in the order laid out. Without `engraversForms` (an English line, whose 2 is
    /// a digit, not the papers' thousand sign) every letter comes from the font.
    static func letterGlyphs(_ text: String, height: Double, font fontName: String = fontName,
                             engraversForms: Bool = true) -> [(place: Int, loops: [[SIMD2<Double>]])] {
        let unit = Self.font(fontName, size: 1)
        let font = Self.font(fontName, size: height / CTFontGetCapHeight(unit))
        // A drawn letter is laid out as its stand-in, then drawn in the stand-in's place, found by
        // its UTF-16 offset, which is what Core Text's string indices count (a drawn letter and its
        // stand-in are one unit each, so the offsets agree).
        var drawn: [Int: DrawnLetter] = [:]
        var letterAt: [Int: Int] = [:]  // UTF-16 offset → the letter's place in characters
        var place = 0
        for (k, character) in text.enumerated() {
            if fontName == Self.fontName, engraversForms, let letter = DrawnLetter(character) { drawn[place] = letter }
            letterAt[place] = k
            place += character.utf16.count
        }
        let laidOut = drawn.isEmpty ? text : String(text.map { engraversForms ? DrawnLetter($0)?.standIn ?? $0 : $0 })
        // No ligatures: each letter is cut on its own, and each glyph must map back to one letter's
        // place for the evidence view's tint.
        let attributed = NSAttributedString(string: laidOut, attributes: [.init(kCTFontAttributeName as String): font,
                                                                          .init(kCTLigatureAttributeName as String): 0])
        let ctLine = CTLineCreateWithAttributedString(attributed)
        let width = CTLineGetTypographicBounds(ctLine, nil, nil, nil)
        let offset = SIMD2(-width / 2, -CTFontGetCapHeight(font) / 2)
        var glyphsOut: [(place: Int, loops: [[SIMD2<Double>]])] = []
        for run in CTLineGetGlyphRuns(ctLine) as! [CTRun] {
            let count = CTRunGetGlyphCount(run)
            var glyphs = [CGGlyph](repeating: 0, count: count)
            var positions = [CGPoint](repeating: .zero, count: count)
            var indices = [CFIndex](repeating: 0, count: count)
            CTRunGetGlyphs(run, CFRange(location: 0, length: count), &glyphs)
            CTRunGetPositions(run, CFRange(location: 0, length: count), &positions)
            CTRunGetStringIndices(run, CFRange(location: 0, length: count), &indices)
            let runFont = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName as String] as! CTFont
            let isFallback = CTFontCopyPostScriptName(runFont) != CTFontCopyPostScriptName(font)
            for ((glyph, position), index) in zip(zip(glyphs, positions), indices) {
                let shift = SIMD2(Double(position.x), Double(position.y)) + offset
                guard let letterPlace = letterAt[index] else { preconditionFailure("a glyph not at a letter's start in \(text)") }
                if let letter = drawn[index] {
                    glyphsOut.append((letterPlace, letter.loops(in: runFont, replacing: glyph).map { $0.map { $0 + shift } }))
                    continue
                }
                guard let path = CTFontCreatePathForGlyph(runFont, glyph, nil) else { continue }
                var glyphLoops = flatten(path)
                // A letter from another font whose top stands above the capitals is scaled down
                // about its foot to their height, as the plate's numerals stand no taller than its
                // letters (J2020 writes 16 as ΙC). Aegean has every letter the plates use, so
                // this guards only against a letter added later that it lacks.
                let top = glyphLoops.flatMap { $0 }.map(\.y).max() ?? 0
                let cap = CTFontGetCapHeight(font)
                if isFallback, top > cap * 1.02 {  // chosen: a fallback letter 2% over the capitals is scaled (step 25a)
                    glyphLoops = glyphLoops.map { $0.map { $0 * (cap / top) } }
                }
                glyphsOut.append((letterPlace, glyphLoops.map { $0.map { $0 + shift } }))
            }
        }
        return glyphsOut
    }

    /// A path's closed loops as runs of points, its curves cut into short straight pieces.
    static func flatten(_ path: CGPath) -> [[SIMD2<Double>]] {
        var loops: [[SIMD2<Double>]] = []
        var current: [SIMD2<Double>] = []
        func point(_ p: CGPoint) -> SIMD2<Double> { SIMD2(Double(p.x), Double(p.y)) }
        func curve(_ control: [SIMD2<Double>]) {
            guard let start = current.last, let end = control.last else { return }
            let all = [start] + control
            var length = 0.0
            for (a, b) in zip(all, all.dropFirst()) { length += ((b - a) * (b - a)).sum().squareRoot() }
            let steps = max(2, Int((length / maxCurveStep).rounded(.up)))
            for i in 1...steps {
                let t = Double(i) / Double(steps)
                // de Casteljau: repeatedly interpolate between neighboring control points.
                var level = all
                while level.count > 1 { level = zip(level, level.dropFirst()).map { $0 + ($1 - $0) * t } }
                current.append(i == steps ? end : level[0])
            }
        }
        func close() {
            if current.count > 1, current.first == current.last { current.removeLast() }
            if current.count >= 3 { loops.append(current) }
            current = []
        }
        path.applyWithBlock { element in
            let e = element.pointee
            switch e.type {
            case .moveToPoint:
                close()
                current = [point(e.points[0])]
            case .addLineToPoint:
                current.append(point(e.points[0]))
            case .addQuadCurveToPoint:
                curve([point(e.points[0]), point(e.points[1])])
            case .addCurveToPoint:
                curve([point(e.points[0]), point(e.points[1]), point(e.points[2])])
            case .closeSubpath:
                close()
            @unknown default:
                break
            }
        }
        close()
        // Drop repeated points, which would give the triangulation zero-length edges.
        return loops.map { loop in
            loop.enumerated().filter { i, p in
                let next = loop[(i + 1) % loop.count]
                return ((next - p) * (next - p)).sum() > 1e-12
            }.map(\.element)
        }.filter { $0.count >= 3 }
    }

    /// A point of the text's frame on the plate. A straight line read from the back: x runs to
    /// the right with the letters' tops at `upDegrees`, and the plate's own frame is seen from the
    /// front, where left and right swap (`PlanePoint.movedSeenFromBack`); read from the front, it
    /// runs right in the plate's own frame. A curved line read from
    /// the front: x runs clockwise round the arc, as far along it as along the straight line, and
    /// y outward from it. A curved line read from the back: x runs anticlockwise seen from the
    /// back, and y inward.
    static func place(_ p: SIMD2<Double>, on line: Lettering) -> PlanePoint {
        if let arcCenter = line.arcCenter, let radius = line.radius {
            if line.readFromBack {
                let middle = line.upDegrees - 180  // the line's middle, seen from the arc's center
                return arcCenter.movedSeenFromBack(radius - p.y, clockwiseFromTwelve: middle - p.x / radius * 180 / .pi)
            }
            return arcCenter.moved(radius + p.y, clockwiseFromTwelve: line.upDegrees + p.x / radius * 180 / .pi)
        }
        guard line.readFromBack else {
            return line.center.moved(p.y, clockwiseFromTwelve: line.upDegrees).moved(p.x, clockwiseFromTwelve: line.upDegrees + 90)
        }
        return line.center.movedSeenFromBack(p.y, clockwiseFromTwelve: line.upDegrees)
            .movedSeenFromBack(p.x, clockwiseFromTwelve: line.upDegrees + 90)
    }

    /// Loops sorted into outlines: a loop inside an even number of others (most of its points
    /// inside each, so a point lying on another loop's edge can't miscount) is an outer boundary,
    /// inside an odd number a hole in the smallest outer boundary around it (the counter of Α or
    /// Θ). Each outer boundary runs counterclockwise and each hole clockwise, so the material is
    /// on the left (`Outline`), whatever way the font and the mirroring to the plate left them.
    static func outlines(from planeLoops: [[PlanePoint]]) -> [Outline] {
        let loops = planeLoops.map { $0.map { SIMD2($0.x, $0.y) } }
        func inside(_ i: Int, _ j: Int) -> Bool {
            loops[i].filter { contains(loops[j], $0) }.count * 2 > loops[i].count
        }
        func area(_ i: Int) -> Double { Outline.signedArea(loops[i]) }
        let depth = loops.indices.map { i in loops.indices.filter { $0 != i && inside(i, $0) }.count }
        let outers = loops.indices.filter { depth[$0].isMultiple(of: 2) }
        var holes = [Int: [[SIMD2<Double>]]]()
        for i in loops.indices where !depth[i].isMultiple(of: 2) {
            let around = outers.filter { inside(i, $0) }
            guard let owner = around.min(by: { abs(area($0)) < abs(area($1)) }) else { continue }
            holes[owner, default: []].append(area(i) > 0 ? loops[i].reversed() : loops[i])
        }
        return outers.map { i in
            Outline(outer: area(i) < 0 ? loops[i].reversed() : loops[i], holes: holes[i] ?? [])
        }
    }

    /// Whether `p` is inside `loop` (even-odd crossings of a ray to the right).
    static func contains(_ loop: [SIMD2<Double>], _ p: SIMD2<Double>) -> Bool {
        var inside = false
        for (a, b) in zip(loop, loop.dropFirst() + [loop[0]]) where (a.y > p.y) != (b.y > p.y) {
            if p.x < a.x + (p.y - a.y) / (b.y - a.y) * (b.x - a.x) { inside.toggle() }
        }
        return inside
    }
}
