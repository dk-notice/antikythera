import CoreGraphics
import CoreText
import Foundation
import Mechanism

/// Engraved letters on a plate (`Lettering`), as one mesh in plate millimeters: each letter's
/// outline from a system font through Core Text, flattened into straight pieces and filled, a
/// slab `depth` thick centered on z = 0, laid on the plate like the engraved lines
/// (`EngravingShape`). A barred line gets a bar over it, as an engraved strip.
public enum LetteringShape {
    /// Helvetica has the Greek capitals, and a plain, even stroke like an inscription's.
    public static let fontName = "Helvetica"
    /// The bar over a barred line: its stroke and the height of its middle, as fractions of the
    /// capitals' height, so it sits just clear of their tops (at 0.5).
    static let barWidth = 0.12   // chosen: not published (step 5c)
    static let barHeight = 0.82  // chosen: not published (step 5c)
    /// Curves are cut into straight pieces at most this long.
    static let maxCurveStep = 0.05  // millimeters; chosen (step 5c)

    public static func mesh(_ lines: [Lettering], depth: Double) -> Mesh {
        var mesh = Mesh()
        for line in lines {
            for outline in outlines(of: line) {
                mesh.append(Extrusion.mesh(of: outline, thickness: depth))
            }
            if line.barred, let bar = bar(over: line) {
                mesh.append(EngravingShape.mesh(lines: [bar], width: line.height * barWidth, depth: depth))
            }
        }
        return mesh
    }

    /// The line's letters as filled outlines on the plate, in `font` (a PostScript name).
    public static func outlines(of line: Lettering, font: String = fontName) -> [Outline] {
        let loops = fitted(letterLoops(line.text, height: line.height, font: font), to: line.maxWidth)
            .map { $0.map { place($0, on: line) } }
        return outlines(from: loops)
    }

    /// Loops squeezed along the line about its middle so their ink is at most `maxWidth` wide;
    /// unchanged when they fit or there is no limit.
    static func fitted(_ loops: [[SIMD2<Double>]], to maxWidth: Double?) -> [[SIMD2<Double>]] {
        let xs = loops.flatMap { $0 }.map(\.x)
        guard let maxWidth, let left = xs.min(), let right = xs.max(), right - left > maxWidth else { return loops }
        let scale = maxWidth / (right - left), middle = (left + right) / 2
        return loops.map { $0.map { SIMD2(middle + ($0.x - middle) * scale, $0.y) } }
    }

    /// The bar over a line: just above its capitals, as wide as its letters.
    static func bar(over line: Lettering) -> [PlanePoint]? {
        let points = fitted(letterLoops(line.text, height: line.height), to: line.maxWidth).flatMap { $0 }
        guard let left = points.map(\.x).min(), let right = points.map(\.x).max() else { return nil }
        let y = line.height * (line.barHeight ?? barHeight)
        return [place(SIMD2(left, y), on: line), place(SIMD2(right, y), on: line)]
    }

    /// The letters' outlines in the text's own frame, millimeters: x along the line, y up, the
    /// origin halfway along and halfway up the capitals. Each loop is a closed run of points.
    static func letterLoops(_ text: String, height: Double, font fontName: String = fontName) -> [[SIMD2<Double>]] {
        let unit = CTFontCreateWithName(fontName as CFString, 1, nil)
        let font = CTFontCreateWithName(fontName as CFString, height / CTFontGetCapHeight(unit), nil)
        let attributed = NSAttributedString(string: text, attributes: [.init(kCTFontAttributeName as String): font])
        let ctLine = CTLineCreateWithAttributedString(attributed)
        let width = CTLineGetTypographicBounds(ctLine, nil, nil, nil)
        let offset = SIMD2(-width / 2, -CTFontGetCapHeight(font) / 2)
        var loops: [[SIMD2<Double>]] = []
        for run in CTLineGetGlyphRuns(ctLine) as! [CTRun] {
            let count = CTRunGetGlyphCount(run)
            var glyphs = [CGGlyph](repeating: 0, count: count)
            var positions = [CGPoint](repeating: .zero, count: count)
            CTRunGetGlyphs(run, CFRange(location: 0, length: count), &glyphs)
            CTRunGetPositions(run, CFRange(location: 0, length: count), &positions)
            let runFont = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName as String] as! CTFont
            let isFallback = CTFontCopyPostScriptName(runFont) != CTFontCopyPostScriptName(font)
            for (glyph, position) in zip(glyphs, positions) {
                guard let path = CTFontCreatePathForGlyph(runFont, glyph, nil) else { continue }
                let shift = SIMD2(Double(position.x), Double(position.y)) + offset
                var glyphLoops = flatten(path)
                // A letter from another font (Ϛ, which Helvetica lacks) whose top stands above the
                // capitals is scaled down about its foot to their height, as the plate's numerals
                // stand no taller than its letters (J2020 writes 16 as ΙC).
                let top = glyphLoops.flatMap { $0 }.map(\.y).max() ?? 0
                let cap = CTFontGetCapHeight(font)
                if isFallback, top > cap * 1.02 {  // chosen: Helvetica's own Greek stands 1.6% above its cap height (step 25a)
                    glyphLoops = glyphLoops.map { $0.map { $0 * (cap / top) } }
                }
                loops += glyphLoops.map { $0.map { $0 + shift } }
            }
        }
        return loops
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
