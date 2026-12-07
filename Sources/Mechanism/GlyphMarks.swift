/// One line of letters engraved on a plate: what it says, where its middle is, and which way is
/// up. The letters' outlines are Geometry's (`LetteringShape`); this is only where they go.
public struct Lettering: Sendable, Equatable {
    public let text: String
    /// A bar engraved over the line, as on the second alphabet of index letters [F2014-SI p.5].
    public let barred: Bool
    /// The middle of the line: halfway along it, halfway up its capital letters.
    public let center: PlanePoint
    /// Which way the letters' tops face: degrees clockwise from 12 seen from the back, where the
    /// back dials are read.
    public let upDegrees: Double
    /// The capital letters' height, millimeters.
    public let height: Double
}

extension BackDialLayout {
    /// The capital letters' height in a glyph. The inscriptions beside the dials average 1.6 mm,
    /// 2.5 mm apart [F2014 p.2], but three lines that size (Σ, Η and the index letter) would fill
    /// the Saros scale's 6.7 mm strip between turns, so the glyphs are drawn a little smaller. The
    /// original glyphs also carry the hour, left out here (the ZigZag Model is parked).
    public static let glyphLetterHeight = 1.4  // chosen: under [F2014 p.2]'s 1.6 mm (step 5c)
    /// From one line's middle to the next.
    public static let glyphLineSpacing = 1.9  // chosen: under [F2014 p.2]'s 2.5 mm (step 5c)

    /// The lines of a glyph mark in its Saros cell, top to bottom: Σ if lunar, Η if solar, then the
    /// index letter at the bottom [F2014 p.5]. The index letter's first alphabet
    /// is plain and its second barred [F2014-SI p.5]; the papers write the two alphabets "Α1" and
    /// "Α2" instead. The glyph is centered in the cell's strip of scale, between the slot and the
    /// next turn, on the line through the middle of the cell. The letters' tops face outward:
    /// the Saros pointer turns clockwise, and the dials' inscriptions are written so their reading
    /// direction is forward in time [IAM2016 p.174].
    public static func glyphMark(_ glyph: EclipseGlyphs.Glyph) -> [Lettering] {
        let spiral = saros
        let degrees = (Double(glyph.cell) - 0.5) * 360 / spiral.cellsPerTurn
        let inner = spiral.slotPoint(degreesPastStart: degrees).distance(to: spiral.center) + slotWidth / 2
        let middle = (inner + spiral.scaleOuterRadius(degreesPastStart: degrees)) / 2
        let up = (spiral.start + degrees).truncatingRemainder(dividingBy: 360)
        // "Α2" → Α with a bar; "Α1" → Α; "2", "3", "4" (after Ω2) as they are.
        let index = glyph.index
        let letter = index.count == 2 ? String(index.prefix(1)) : index
        let lines = [glyph.isLunar ? ("Σ", false) : nil, glyph.isSolar ? ("Η", false) : nil,
                     (letter, index.hasSuffix("2") && index.count == 2)].compactMap { $0 }
        let top = middle + Double(lines.count - 1) / 2 * glyphLineSpacing
        return lines.enumerated().map { k, line in
            Lettering(text: line.0, barred: line.1,
                      center: spiral.point(radius: top - Double(k) * glyphLineSpacing, degreesPastStart: degrees),
                      upDegrees: up, height: glyphLetterHeight)
        }
    }
}
