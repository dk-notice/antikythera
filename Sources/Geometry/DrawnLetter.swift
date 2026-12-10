import CoreGraphics
import CoreText
import Foundation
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

    /// The letter's outline as closed loops, in the font's units at its size, placed in the box of
    /// `glyph` (the stand-in as laid out), on the baseline.
    func loops(in font: CTFont, replacing glyph: CGGlyph) -> [[SIMD2<Double>]] {
        var standIn = glyph
        let box = CTFontGetBoundingRectsForGlyphs(font, .default, &standIn, nil, 1)
        let cap = CTFontGetCapHeight(font)
        let stroke = Self.strokeWidth(of: font)
        let s = stroke / cap  // a stroke, as a fraction of the capitals' height
        // Points are given in a box 1 high (x from the box's left, y up from the baseline).
        func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: box.minX + x * cap, y: y * cap) }
        let w = box.width / cap
        let path = CGMutablePath()
        switch self {
        case .thousandSign:
            let foot = (x: s / 2, y: 0.0), meet = (x: w / 2, y: 0.5)  // the Λ's halves meet at half height
            let length = ((meet.x - foot.x) * (meet.x - foot.x) + (meet.y - foot.y) * (meet.y - foot.y)).squareRoot()
            let along = (x: (meet.x - foot.x) / length, y: (meet.y - foot.y) / length)
            let top = 1 - s / 2
            // The descending stroke, down to the right foot from half a stroke inside the
            // ascending one, so its square end is buried there rather than poking out beyond it.
            let rightFoot = (x: w - s / 2, y: 0.0)
            let down = (x: rightFoot.x - meet.x, y: rightFoot.y - meet.y)
            let downLength = (down.x * down.x + down.y * down.y).squareRoot()
            path.move(to: p(meet.x - down.x / downLength * s / 2, meet.y - down.y / downLength * s / 2))
            path.addLine(to: p(rightFoot.x, rightFoot.y))
            // The ascending stroke, on past the meeting point, then over the top and down to the
            // left like the head of a 2.
            path.move(to: p(foot.x, foot.y))
            // chosen to IAM2016's description, not measured (step 27c): how far the stroke runs on
            // straight, and the curve's points over the top and down to the hook's end.
            path.addLine(to: p(meet.x + along.x * 0.12, meet.y + along.y * 0.12))
            path.addCurve(to: p(w * 0.44, top),
                          control1: p(meet.x + along.x * 0.32, meet.y + along.y * 0.32),
                          control2: p(w * 0.68, top))
            path.addCurve(to: p(w * 0.12, 0.78), control1: p(w * 0.26, top), control2: p(w * 0.12, 0.92))
        case .six:
            path.move(to: p(w, 1 - s / 2))
            path.addLine(to: p(s / 2, 1 - s / 2))
            path.addLine(to: p(s / 2, s / 2))
            path.addLine(to: p(w, s / 2))
        case .dottedTheta:
            // The font's own loop, filled as it is, and the dot filled inside its counter.
            let loop = CTFontCreatePathForGlyph(font, glyph, nil).map(LetteringShape.flatten) ?? []
            // chosen: the dot two strokes across (step 27c)
            let dot = CGPath(ellipseIn: CGRect(x: box.midX - stroke, y: box.midY - stroke, width: 2 * stroke, height: 2 * stroke),
                             transform: nil)
            return loop + LetteringShape.flatten(dot)
        case .ovalTheta:
            let width = 0.5, middle = w / 2  // chosen: the oval half as wide as it is tall (step 27c)
            path.addEllipse(in: CGRect(origin: p(middle - width / 2, s / 2),
                                       size: CGSize(width: width * cap, height: (1 - s) * cap)))
            path.move(to: p(middle - width / 2, 0.5))
            path.addLine(to: p(middle + width / 2, 0.5))
        }
        let strokes = path.copy(strokingWithWidth: stroke, lineCap: .butt, lineJoin: .miter, miterLimit: 4)
        // Cut flat at the baseline and the capitals' top, as the font's letters are, the overlaps
        // where strokes meet merged, so the outline is one shape without crossings.
        let band = CGPath(rect: CGRect(x: box.minX - cap, y: 0, width: box.width + 2 * cap, height: cap), transform: nil)
        return LetteringShape.flatten(strokes.intersection(band, using: .winding))
    }

    /// The font's stroke: the width of its Ι, a single upright stroke.
    static func strokeWidth(of font: CTFont) -> Double {
        var iota = [CGGlyph](repeating: 0, count: 1)
        CTFontGetGlyphsForCharacters(font, Array("Ι".utf16), &iota, 1)
        return CTFontGetBoundingRectsForGlyphs(font, .default, &iota, nil, 1).width
    }
}
