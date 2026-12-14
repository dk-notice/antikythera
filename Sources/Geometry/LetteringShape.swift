import Foundation
import Mechanism

/// Engraved letters on a plate (`Lettering`), as one mesh in plate millimeters: each letter's
/// outline from the Aegean font (`TrueTypeFont`), flattened into straight pieces and filled, a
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
    /// The bundled font file, read once.
    static let aegean = TrueTypeFont(resource: "Aegean")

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

    /// The line's letters as filled outlines on the plate: all of them, or only the surviving or
    /// lost ones, laid out and squeezed as the whole line.
    public static func outlines(of line: Lettering, drawing letters: Letters = .all) -> [Outline] {
        let glyphs = letterGlyphs(line.text, height: line.height, engraversForms: line.language == .greek)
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
    static func letterLoops(_ text: String, height: Double, font: TrueTypeFont = aegean,
                            engraversForms: Bool = true) -> [[SIMD2<Double>]] {
        letterGlyphs(text, height: height, font: font, engraversForms: engraversForms).flatMap(\.loops)
    }

    /// The same loops glyph by glyph, each with its letter's place in the text (0-based, in
    /// characters), in the order laid out. Without `engraversForms` (an English line, whose 2 is
    /// a digit, not the papers' thousand sign) every letter comes from the font. Each letter is
    /// set after the last by its advance and the font's kerning between the two, as Core Text set
    /// them before step 69, with no ligatures: each letter is cut on its own, and each glyph must
    /// map back to one letter's place for the evidence view's tint.
    static func letterGlyphs(_ text: String, height: Double, font: TrueTypeFont = aegean,
                             engraversForms: Bool = true) -> [(place: Int, loops: [[SIMD2<Double>]])] {
        let scale = height / font.capHeight  // font units to millimeters
        // A drawn letter is laid out as its stand-in, then drawn in the stand-in's place.
        let drawsForms = engraversForms && font.name == fontName
        var laidOut: [(place: Int, glyph: UInt16, drawn: DrawnLetter?)] = []
        for (place, character) in text.enumerated() {
            let drawn = drawsForms ? DrawnLetter(character) : nil
            for scalar in String(drawn?.standIn ?? character).unicodeScalars {
                guard let glyph = font.glyph(for: scalar) else {
                    preconditionFailure("\(font.name) has no letter \(character) (in \(text))")
                }
                laidOut.append((place, glyph, drawn))
            }
        }
        var pens: [Double] = [], pen = 0.0
        for (i, letter) in laidOut.enumerated() {
            if i > 0 { pen += font.kerning(between: laidOut[i - 1].glyph, and: letter.glyph) }
            pens.append(pen)
            pen += font.advance(of: letter.glyph)
        }
        let offset = SIMD2(-pen * scale / 2, -height / 2)
        // A glyph with no outline (a space) moves the pen and draws nothing.
        return zip(laidOut, pens).compactMap { letter, pen in
            let shift = SIMD2(pen * scale, 0) + offset
            let loops = letter.drawn?.loops(in: font, scale: scale, replacing: letter.glyph)
                ?? CurvePath.loops(of: font.contours(of: letter.glyph), scale: scale, maxStep: maxCurveStep)
            return loops.isEmpty ? nil : (letter.place, loops.map { $0.map { $0 + shift } })
        }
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
