/// One line of letters engraved on a plate: what it says, where its middle is, and which way is
/// up. The letters' outlines are Geometry's (`LetteringShape`); this is only where they go.
///
/// Three kinds: a straight line read from the back (the eclipse glyphs, the Metonic months), a
/// line read from the front bent round the dial's center (the front scales' names), its letters'
/// tops facing out and reading clockwise, and a line read from the back bent round a small dial,
/// its tops facing in and reading anticlockwise (the Games dial's festivals).
public struct Lettering: Sendable, Equatable {
    /// The papers' "2": the symbol after the second alphabet of index letters, in the Back Plate
    /// Inscription's line 29 and the Saros dial's cell 213, typed as the digit as F2014 and
    /// IAM2016 type it. It is drawn as what the editors read it as, a hooked alpha, the papyri's
    /// numeral 1000 [IAM2016 §4.4 vi, comment to line 29; IJ2019 pp. 487–488] (step 27c).
    public static let thousandSign: Character = "2"
    /// Theta as the Back Cover Inscription's engraver cut it, "always a narrow oval with a cross
    /// stroke", where the other inscriptions have a circle with a central dot [IAM2016 §2.4]
    /// (step 27c). Typed as Unicode's theta symbol ϴ in the Back Cover's lettering only; its
    /// typed lines keep Θ, as the edition prints it.
    public static let ovalTheta: Character = "ϴ"

    public internal(set) var text: String
    /// A bar engraved over the line, as on the second alphabet of index letters [F2014-SI p.5].
    public let barred: Bool
    /// The middle of the line: halfway along it, halfway up its capital letters.
    public let center: PlanePoint
    /// Which way the letters' tops face at the line's middle: degrees clockwise from 12, seen
    /// from the side the line is read from for a straight line, from the front for a curved one.
    public let upDegrees: Double
    /// The capital letters' height, millimeters.
    public let height: Double
    /// For a curved line, the point its middle line is bent round: the letters' middles lie on a
    /// circle about it through `center`. Nil for a straight line.
    public let arcCenter: PlanePoint?
    /// Whether the line is read from the back. A straight line on the back plate is (its
    /// `upDegrees` seen from the back); the Back Cover's inside face is read from the front. A
    /// curved line read from the back has its tops facing the arc's center, and `upDegrees` seen
    /// from the back.
    public let readFromBack: Bool
    /// The widest the line may be, millimeters: a longer line is squeezed along its length to fit
    /// (`LetteringShape`), as a cell's narrow lines are on the inner turns. Nil: no limit.
    public let maxWidth: Double?
    /// Where a barred line's bar runs, its middle above the line's middle as a fraction of the
    /// capitals' height; nil for `LetteringShape`'s usual height. Lower where lines are close, so
    /// the bar keeps between them (the Back Plate Inscription's and the eclipse glyphs').
    public let barHeight: Double?
    /// The places (0-based, in characters) of the letters lost on the fragments, drawn from an
    /// edition's restoration or the model; the evidence view draws them apart from the rest
    /// (`MarkingEvidence`, step 27f). Empty: every letter survives, or the line is classed whole
    /// with its part.
    public var lost: Set<Int> = []
    /// The language the line is written in: Greek, cut in the engraver's own letter forms
    /// (`Lettering.thousandSign`, the 6, the thetas), or English, whose 2 is a digit (step 27h).
    public var language = LetteringLanguage.greek

    /// The same line with the letters at `places` lost.
    public func losing(_ places: Set<Int>) -> Lettering {
        var line = self
        line.lost = places
        return line
    }

    /// The same line with every letter lost, or none.
    public func losingAll(_ isLost: Bool) -> Lettering {
        losing(isLost ? Set(0..<text.count) : [])
    }

    /// A straight line, read from the back unless `readFromBack` is false.
    public init(text: String, barred: Bool, center: PlanePoint, upDegrees: Double, height: Double,
                maxWidth: Double? = nil, readFromBack: Bool = true, barHeight: Double? = nil) {
        self.text = text
        self.barred = barred
        self.barHeight = barHeight
        self.center = center
        self.upDegrees = upDegrees
        self.height = height
        arcCenter = nil
        self.readFromBack = readFromBack
        self.maxWidth = maxWidth
    }

    /// A line read from the back, bent round `arcCenter` at `radius` (to the capitals' middle),
    /// its middle in the direction `clockwiseFromTwelveSeenFromBack`, the tops facing the center
    /// and the text running anticlockwise seen from the back.
    public init(text: String, inwardAround arcCenter: PlanePoint, radius: Double,
                clockwiseFromTwelveSeenFromBack degrees: Double, height: Double) {
        self.text = text
        barred = false
        center = arcCenter.movedSeenFromBack(radius, clockwiseFromTwelve: degrees)
        upDegrees = degrees + 180
        self.height = height
        self.arcCenter = arcCenter
        readFromBack = true
        maxWidth = nil
        barHeight = nil
    }

    /// A line read from the front, bent round `arcCenter` at `radius` (to the capitals' middle),
    /// its middle in the direction `clockwiseFromTwelve` (seen from the front), the tops facing
    /// out and the text running clockwise; squeezed along the arc to `maxWidth` if given.
    public init(text: String, around arcCenter: PlanePoint, radius: Double, clockwiseFromTwelve degrees: Double,
                height: Double, maxWidth: Double? = nil) {
        self.text = text
        barred = false
        center = arcCenter.moved(radius, clockwiseFromTwelve: degrees)
        upDegrees = degrees
        self.height = height
        self.arcCenter = arcCenter
        readFromBack = false
        self.maxWidth = maxWidth
        barHeight = nil
    }

    /// The radius of a curved line's middle; nil for a straight one.
    public var radius: Double? { arcCenter.map { center.distance(to: $0) } }
}

extension BackDialLayout {
    /// The capital letters' height in a glyph. The inscriptions beside the dials average 1.6 mm,
    /// 2.5 mm apart [F2014 p.2], but three lines that size (Σ, Η and the index letter) would fill
    /// the Saros scale's 6.7 mm strip between turns, so the glyphs are drawn a little smaller. The
    /// original glyphs also carry the hour, left out here (the ZigZag Model's hours are a later step).
    public static let glyphLetterHeight = 1.4  // chosen: between [FJ2012 §1]'s 1.2 mm on the spirals and [F2014 p.2]'s 1.6 (step 5c)
    /// From one line's middle to the next.
    public static let glyphLineSpacing = 1.9  // chosen: under [F2014 p.2]'s 2.5 mm (step 5c)
    /// A barred index letter's bar runs just over its capital, as the Back Plate Inscription's
    /// does: at the usual height (`LetteringShape.barHeight`, 0.82) its top stood 1.23 mm over
    /// the letter's middle, where the line above begins at 1.2 mm, so it touched the Σ or Η there.
    static let glyphBarHeight = BackPlateInscription.barHeight  // chosen: as the inscription's

    /// The lines of a glyph mark in its Saros cell, top to bottom: Σ if lunar, Η if solar, then the
    /// index letter at the bottom [F2014 p.5]. The index letter's first alphabet
    /// is plain and its second barred [F2014-SI p.5]; the papers write the two alphabets "Α1" and
    /// "Α2" instead. The last two glyphs, which F2014 numbers "3" and "4" for want of their
    /// symbols, have no index line: their place is left blank (`indexShapeIsUnknown`, step 37).
    /// The glyph is centered in the cell's strip of scale, between the slot and the
    /// next turn (or its half of the strip shared with the Metonic dial), on the line through the
    /// middle of the cell (`cellLettering`). The letters' tops face outward:
    /// the Saros pointer turns clockwise, and the dials' inscriptions are written so their reading
    /// direction is forward in time [IAM2016 p.174]. In English the symbols read MOON and SUN;
    /// the index letter stays Greek, as it names a line of the Back Plate Inscription (step 27h).
    public static func glyphMark(_ glyph: EclipseGlyphs.Glyph, _ language: LetteringLanguage = .greek) -> [Lettering] {
        // "Α2" → Α with a bar; "Α1" → Α; "2" (after Ω2) as it is; "3" and "4" not drawn.
        let index = glyph.index
        let letter = index.count == 2 ? String(index.prefix(1)) : index
        let symbols = [glyph.isLunar ? ("Σ", false) : nil, glyph.isSolar ? ("Η", false) : nil].compactMap { $0 }
        let lines = symbols + (glyph.indexShapeIsUnknown ? [] : [(letter, index.hasSuffix("2") && index.count == 2)])
        // A line the edition doesn't read in this cell is lost [IAM2016 §4.4 iv] (step 27f).
        let reading = MarkingEvidence.glyphReadings[glyph.cell]
        let read = [glyph.isLunar ? reading?.lunar == true : nil, glyph.isSolar ? reading?.solar == true : nil,
                    glyph.indexShapeIsUnknown ? nil : reading?.index == glyph.index].compactMap { $0 }
        let greek = zip(cellLettering(lines, in: saros, cell: glyph.cell, height: glyphLetterHeight, spacing: glyphLineSpacing,
                                      barHeight: glyphBarHeight), read)
            .map { line, isRead in line.losingAll(!isRead) }
        guard language == .english else { return greek }
        // The symbols' lines come first; an index letter after them may itself be a Σ or an Η.
        return greek.enumerated().map { k, line in
            guard k < symbols.count else { return line }
            return line.saying(line.text == "Σ" ? EnglishLettering.moon : EnglishLettering.sun)
        }
    }
}
