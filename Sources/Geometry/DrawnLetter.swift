#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif
import Mechanism

/// The letters drawn here rather than taken from the font, because the Mechanism's engraver cut
/// them in forms the Aegean font doesn't have [IAM2016 §2.4]. Each is laid out as a stand-in letter
/// of the font, so it takes that letter's room in its line, and its outline replaces the
/// stand-in's. Strokes are as wide as the font's Ι, so a drawn letter matches the letters beside
/// it; where a stroke runs is chosen to the editors' description (step 27c), not measured on the
/// plates. Used by `LetteringShape` for the Aegean font only.
enum DrawnLetter {
    /// The papers' "2" (`Lettering.thousandSign`), a hooked alpha: "an ascending and a descending
    /// stroke meeting at about half height, like a broad, low lambda, with the left ascending
    /// stroke continuing upwards and curving in an arc leftwards so that the top half of the symbol
    /// resembles that of a 2" [IAM2016 §4.4 vi, comment to line 29]. Laid out as Λ.
    case thousandSign
    /// The numeral 6 (typed Ϛ), which "comprises three straight strokes like an E without its
    /// middle stroke" [IAM2016 §2.4], not the later stigma with its tail. Laid out as Ε.
    case six
    /// Θ as in every inscription but the Back Cover's: "a near-circular loop with a central dot"
    /// [IAM2016 §2.4]. The font's Ο with a dot in its middle; laid out as Ο.
    case dottedTheta
    /// The Back Cover Inscription's theta (`Lettering.ovalTheta`), "always a narrow oval with a
    /// cross stroke" [IAM2016 §2.4]. Laid out as Ο.
    case ovalTheta

    init?(_ character: Character) {
        switch character {
        case Lettering.thousandSign: self = .thousandSign
        case "Ϛ": self = .six
        case "Θ": self = .dottedTheta
        case Lettering.ovalTheta: self = .ovalTheta
        default: return nil
        }
    }

    /// The font's letter whose room this one takes.
    var standIn: Character {
        switch self {
        case .thousandSign: "Λ"
        case .six: "Ε"
        case .dottedTheta, .ovalTheta: "Ο"
        }
    }

    /// The letter's outline as closed loops, in millimeters (`scale` converts the font's units),
    /// placed in the box of `glyph` (the stand-in as laid out), on the baseline. Each is worked
    /// out as closed outlines here, where Core Graphics stroked a path and cut it to the capitals'
    /// band before step 69: the same strokes, as wide as the font's Ι, with square ends and
    /// mitered corners, flat on the baseline and at the capitals' top.
    func loops(in font: BakedFont, scale: Double, replacing glyph: UInt16) -> [[SIMD2<Double>]] {
        guard let box = font.bounds(of: glyph) else { return [] }
        let cap = font.capHeight * scale
        let stroke = Self.strokeWidth(of: font) * scale
        let s = stroke / cap  // a stroke, as a fraction of the capitals' height
        // Points are worked out in a box 1 high (x from the box's left, y up from the baseline).
        let left = box.minX * scale
        func p(_ q: SIMD2<Double>) -> SIMD2<Double> { SIMD2(left + q.x * cap, q.y * cap) }
        let w = (box.maxX - box.minX) * scale / cap
        let step = LetteringShape.maxCurveStep / cap  // the curves' pieces, in the box's units
        switch self {
        case .thousandSign:
            return [Self.hookedAlpha(width: w, stroke: s, step: step).map(p)]
        case .six:
            let outline: [SIMD2<Double>] = [[w, 1], [0, 1], [0, 0], [w, 0], [w, s], [s, s], [s, 1 - s], [w, 1 - s]]
            return [outline.map(p)]
        case .dottedTheta:
            // The font's own loop, filled as it is, and the dot filled inside its counter.
            let loop = CurvePath.loops(of: font.contours(of: glyph), scale: scale, maxStep: LetteringShape.maxCurveStep)
            let center = SIMD2((box.minX + box.maxX) / 2, (box.minY + box.maxY) / 2) * scale
            return loop + [Self.circle(center: center, radius: stroke)]  // chosen: the dot two strokes across (step 27c)
        case .ovalTheta:
            return Self.crossedOval(width: w, stroke: s, step: step).map { $0.map(p) }
        }
    }

    /// The font's stroke: the width of its Ι, a single upright stroke, in font units.
    static func strokeWidth(of font: BakedFont) -> Double {
        guard let iota = font.glyph(for: "Ι"), let box = font.bounds(of: iota) else {
            preconditionFailure("\(font.name) has no Ι to measure its stroke by")
        }
        return box.maxX - box.minX
    }

    /// The thousand sign in a box 1 high and `width` wide, strokes `stroke` wide: a Λ's
    /// descending stroke, and its ascending stroke running on past their meeting, over the top
    /// and down to the left like the head of a 2. One outline: the descending stroke starts where
    /// it leaves the ascending one's edge, so the two are joined without overlapping.
    static func hookedAlpha(width w: Double, stroke s: Double, step: Double) -> [SIMD2<Double>] {
        let foot = SIMD2(s / 2, 0.0), meet = SIMD2(w / 2, 0.5)  // the Λ's halves meet at half height
        let along = normalized(meet - foot)
        let top = 1 - s / 2
        // chosen to IAM2016's description, not measured (step 27c): how far the stroke runs on
        // straight, and the curve's points over the top and down to the hook's end.
        let runOn = meet + along * 0.12
        var path = CurvePath(maxStep: step)
        path.move(to: foot)
        path.line(to: runOn)
        path.curve(to: SIMD2(w * 0.44, top), controls: [meet + along * 0.32, SIMD2(w * 0.68, top)])
        path.curve(to: SIMD2(w * 0.12, 0.78), controls: [SIMD2(w * 0.26, top), SIMD2(w * 0.12, 0.92)])
        let centerline = path.openRun()
        let (outer, inner) = sides(of: centerline, halfWidth: s / 2)

        // The descending stroke, from the meeting point down to the right foot: where its two
        // edges cross the ascending stroke's inner edge (straight from the foot to `runOn`).
        let rightFoot = SIMD2(w - s / 2, 0.0)
        let down = normalized(rightFoot - meet), across = SIMD2(-down.y, down.x) * (s / 2)
        let edgeStart = inner[0], edgeDirection = inner[1] - inner[0]
        func crossing(_ side: SIMD2<Double>) -> (u: Double, point: SIMD2<Double>) {
            let u = intersection(edgeStart, edgeDirection, meet + side, down)
            precondition(u > 0 && u < 1, "the thousand sign's strokes don't meet on the straight run")
            return (u, edgeStart + edgeDirection * u)
        }
        let edges = [across, -across].map { (side: $0, crossing: crossing($0)) }.sorted { $0.crossing.u > $1.crossing.u }
        let descending = [edges[0].crossing.point, rightFoot + edges[0].side, rightFoot + edges[1].side, edges[1].crossing.point]

        // Round the letter: up the outer edge, back down the inner edge, out along the
        // descending stroke on the way, cut flat at the baseline and the capitals' top.
        let outline = outer + inner.dropFirst().reversed() + descending + [inner[0]]
        return clipped(clipped(outline, keepingAbove: 0), keepingBelow: 1)
    }

    /// The Back Cover's theta in a box 1 high: an oval half as wide as it is tall, its stroke's
    /// outside on the baseline and at the capitals' top, crossed at half height by a bar between
    /// its stroke's middles. The ring's two edges are the centerline oval moved out and in by
    /// half a stroke along its normals, as a stroked path's are; the bar splits the counter in two.
    static func crossedOval(width w: Double, stroke s: Double, step: Double) -> [[SIMD2<Double>]] {
        let a = 0.25, b = (1 - s) / 2, middle = SIMD2(w / 2, 0.5)  // chosen: the oval half as wide as tall (step 27c)
        func point(_ t: Double, _ offset: Double) -> SIMD2<Double> {
            let normal = normalized(SIMD2(b * cos(t), a * sin(t)))
            return middle + SIMD2(a * cos(t), b * sin(t)) + normal * offset
        }
        // Pieces no longer than `step` on the outer edge, the longest.
        let perimeter = 2 * Double.pi * (((a + s / 2) * (a + s / 2) + (b + s / 2) * (b + s / 2)) / 2).squareRoot()
        let count = max(16, Int((perimeter / step).rounded(.up)))  // chosen: at least 16 points round a tiny oval (step 69)
        let outer = (0..<count).map { point(2 * .pi * Double($0) / Double(count), s / 2) }
        // Where the inner edge meets the bar's top, by halving: from 0 (at half height) to π/2 (top).
        var low = 0.0, high = Double.pi / 2
        for _ in 0..<60 {
            let t = (low + high) / 2
            if point(t, -s / 2).y < 0.5 + s / 2 { low = t } else { high = t }
        }
        let start = (low + high) / 2, span = Double.pi - 2 * start
        let pieces = max(8, count / 2)  // chosen: each half of the counter, half the ring's points (step 69)
        let upper = (0...pieces).map { point(start + span * Double($0) / Double(pieces), -s / 2) }
        let lower = upper.map { SIMD2($0.x, 1 - $0.y) }  // the oval is symmetric about half height
        return [outer, upper, lower]
    }

    /// A circle as Core Graphics drew an ellipse in a square: four cubic quarter arcs, from the
    /// rightmost point counterclockwise, cut into `LetteringShape.maxCurveStep` pieces.
    static func circle(center: SIMD2<Double>, radius r: Double) -> [SIMD2<Double>] {
        let k = 0.5522847498307936 * r  // a cubic's control distance for a quarter circle
        var path = CurvePath(maxStep: LetteringShape.maxCurveStep)
        let east = center + SIMD2(r, 0), north = center + SIMD2(0, r), west = center - SIMD2(r, 0), south = center - SIMD2(0, r)
        path.move(to: east)
        path.curve(to: north, controls: [east + SIMD2(0, k), north + SIMD2(k, 0)])
        path.curve(to: west, controls: [north - SIMD2(k, 0), west + SIMD2(0, k)])
        path.curve(to: south, controls: [west - SIMD2(0, k), south - SIMD2(k, 0)])
        path.curve(to: east, controls: [south + SIMD2(k, 0), east - SIMD2(0, k)])
        return path.finished().first ?? []
    }

    /// A run of points' two edges at `halfWidth` either side: left of the direction of travel
    /// first. A corner is mitered: its edge point lies on both neighboring pieces' offset lines.
    static func sides(of run: [SIMD2<Double>], halfWidth h: Double) -> (left: [SIMD2<Double>], right: [SIMD2<Double>]) {
        func normal(_ a: SIMD2<Double>, _ b: SIMD2<Double>) -> SIMD2<Double> {
            let d = normalized(b - a)
            return SIMD2(-d.y, d.x)
        }
        let normals = zip(run, run.dropFirst()).map(normal)
        var left: [SIMD2<Double>] = [], right: [SIMD2<Double>] = []
        for (i, p) in run.enumerated() {
            let before = normals[max(0, i - 1)], after = normals[min(normals.count - 1, i)]
            let mean = normalized(before + after)
            let offset = mean * (h / (mean * after).sum())
            left.append(p + offset)
            right.append(p - offset)
        }
        return (left, right)
    }

    /// How far along `direction` from `start` the line through `other` along `otherDirection`
    /// crosses, in lengths of `direction`.
    static func intersection(_ start: SIMD2<Double>, _ direction: SIMD2<Double>,
                             _ other: SIMD2<Double>, _ otherDirection: SIMD2<Double>) -> Double {
        let cross = direction.x * otherDirection.y - direction.y * otherDirection.x
        let d = other - start
        return (d.x * otherDirection.y - d.y * otherDirection.x) / cross
    }

    /// A closed outline cut by a level line, the part at or above it kept (Sutherland and
    /// Hodgman's polygon clipping, for one edge).
    static func clipped(_ loop: [SIMD2<Double>], keepingAbove level: Double) -> [SIMD2<Double>] {
        clip(loop) { $0.y - level }
    }

    /// The same, the part at or below the line kept.
    static func clipped(_ loop: [SIMD2<Double>], keepingBelow level: Double) -> [SIMD2<Double>] {
        clip(loop) { level - $0.y }
    }

    private static func clip(_ loop: [SIMD2<Double>], inside: (SIMD2<Double>) -> Double) -> [SIMD2<Double>] {
        var kept: [SIMD2<Double>] = []
        for (a, b) in zip(loop, loop.dropFirst() + loop.prefix(1)) {
            let da = inside(a), db = inside(b)
            if da >= 0 { kept.append(a) }
            if (da >= 0) != (db >= 0) { kept.append(a + (b - a) * (da / (da - db))) }
        }
        return kept
    }

    static func normalized(_ v: SIMD2<Double>) -> SIMD2<Double> {
        v / (v * v).sum().squareRoot()
    }
}
