import Foundation

/// The Back Plate Inscription: the eclipse descriptions engraved on the back plate to the right
/// of the Saros dial (seen from the back), each paragraph saying from which direction "they"
/// start, veer about and end up, how large and of what color, and followed by a row of index
/// letters naming the Saros dial's glyphs it describes [IAM2016 §4.4 vi, §4.9]. What survives is
/// lines 1 to 18 in the space beside the place where the two spirals meet, and 19 to 36 in the
/// lower right corner [IAM2016 §4.4 vi]. The surviving letters are drawn, in Greek capitals
/// without accents, each in its place along its line, and with the evidence view's tint the
/// restored ones in theirs (step 27e). Built in step 25b.
public enum BackPlateInscription {
    /// The lines as IJ2019 reads them [IJ2019 pp.476–483], numbered from 0 as IAM2016 does
    /// (IJ2019's numbers run one higher, two from its new line 20), one character for each
    /// letter's place along the line, typed as `InscriptionLetter` reads them. The index rows
    /// (`indexRows`) stay IAM2016's [IAM2016 §4.4 vi], as they name the dial's glyphs, which follow
    /// F2014's eclipse scheme, not IJ2019's; IJ2019's new index row (its line 20) isn't added
    /// (owner, 2026-12-09, step 27d). Where IJ2019 corrects the engraver's wording (lines 10 and
    /// 15), the plate's own letters are typed. A bar is over an index letter of the dial's second
    /// alphabet. "2" is the index row's special symbol, drawn as the dial's own glyph for cell 213
    /// (`EclipseGlyphs`).
    ///
    /// Line 0 is wholly lost; IJ2019 restores it as ἀπ' Ἀπηλιώτου περιίσταν- (its line 1), so
    /// only the evidence view draws it (step 27e). Line 4's beginning is lost too, about ten
    /// letters [IJ2019 p.478, apparatus to its line 5, citing Freeth and Crowther].
    public static let lines: [String] = [
        "απαπηλιωτουπεριισταν",   // 0  IJ 1  [ἀπ' Ἀπηλιώτου περιίσταν]-
        "ταιδεκαικαταλΗΓΟΥσιν",   // 1  IJ 2  [ται δὲ καὶ καταλ]ή̣γου̣[σιν]
        "προς·····μΙΚΡΑΙΤοδε",    // 2  IJ 3  [πρὸς ..5..· μ]ικρ̣αί· τ[ὸ δὲ]
        "χρωμακελΑΙΝΟΝ_",         // 3  IJ 4  [χρῶμα κελ]α̣ινόν· vacat
        "··········Ω_",           // 4  IAM   [ ]Ω̣ v (index row)
        "ΑΠΟΒΟρειουΠΕΡΙΙΣΤΑΝΤΑι", // 5  IJ 6  ἀπὸ Βο[ρείου] π̣ερ̣ιίσταντα̣[ι]
        "ΔΕΚΑΙκατΑΛΗΓΟΥΣΙΠΡος",   // 6  IJ 7  δὲ καὶ̣ [κατ]αλήγουσι πρ[ὸς]
        "ΛΙΒΑ_ΜΕΣΑΙΤΟΔΕΧΡΩ",      // 7  IJ 8  Λίβα· v μ̣έσαι· τὸ δὲ χρῶ-
        "··ΜΑΜΕΛΑΝ_",             // 8  IJ 9  ⟦μα⟧μα μ̣έλαν· vacat
        "Α_Ν_·_Β_Φ",              // 9  IAM   Α̣ v Ν v ̣ v Β̣ v Φ̣ (index row)
        "ΑΠΟΘΡΑΙΚΙΑΣΠΕρι",        // 10 IJ 11 ἀπὸ Θραικί⟨ου⟩ πε[ρι]-, the plate's ΑΣ for ⟨ου⟩
        "ΙΣΤΑΝΤΑΙΔΕΚαι",          // 11 IJ 12 ἵστανται δὲ̣ κ̣[αὶ]
        "ΚΑΤΑΛΗΓΟυσι",            // 12 IJ 13 καταλήγ̣ο̣[υσι]
        "ΠΡΟΣΑΠΗΛι",              // 13 IJ 14 πρὸς Ἀπηλ̣[ι]-
        "ΩΤΗΝΜΕγα",               // 14 IJ 15 ώτην· με[γά]-
        "ΛΗΝΤΟΔΕ",                // 15 IJ 16 λ⟨αι⟩· τὸ δὲ̣, the plate's ΗΝ for ⟨αι⟩ [IJ2019 p.480]
        "ΧΡΩΜΑ",                  // 16 IJ 17 χρῶμα
        "ΠΥΡΡΟΝ",                 // 17 IJ 18 πυρ̣ρ̣όν·
        "ΖΘ\u{304}Σ·Χ",           // 18 IAM   ΖΘ̣̅Σ ̣ Χ̣ (index row)
        "Αποζε",                  // 19 IJ 21 ἀ̣[πὸ Ζε]-
        "ΦΥρουπε",                // 20 IJ 22 φύ̣[ρου πε]-
        "ΡΙΙΣΤαν",                // 21 IJ 23 ριίστ̣[αν]-
        "ΤΑΙΔΕπρος",              // 22 IJ 24 ται δὲ [πρὸς]
        "ΝΟΤΟΝΚΑι",               // 23 IJ 25 Νότον κα[ὶ]
        "ΚΑΤΑΛΗΓΟΥ",              // 24 IJ 26 καταλήγου̣-
        "ΣΙΝΠΡΟΣΑΠη",             // 25 IJ 27 σιν πρὸς Ἀπ̣[η]-
        "ΛΙΩΤΗΝΜΕ",               // 26 IJ 28 λιώτην· μέ̣-
        "ΣΑΙΤΟΔΕΧΡΩ",             // 27 IJ 29 σαι· τὸ δὲ χρῶ-
        "ΜΑΜΕΛΑΝ_",               // 28 IJ 30 μα μέλαν· vacat
        "2Π\u{304}ΚΖΦ",           // 29 IAM   (symbol)Π̅ΚΖΦ (index row); IAM2016's ̣Λ̣Ξ̣ before it left out: the traces fit no three letters [IJ2019 p.494], and F2014-SI Fig. S6 reads none (owner, 2026-12-10, step 27g)
        "ΑΠΟΝΟΤΟΥΠΕΡΙ_",          // 30 IJ 32 ἀπὸ Νότου περι- vac.
        "ΙΣΤΑΝΤΑΙΔΕΚΑΙ",          // 31 IJ 33 ἵστανται δὲ καὶ
        "ΚΑΤΑΛΗΓΟΥΣΙΝ_",          // 32 IJ 34 καταλήγουσιν v
        "ΠΡΟΣΑΠΗΛΙΩΤΗΝ",          // 33 IJ 35 πρὸς Ἀπηλιώτην·
        "ΜΙΚΡΑΙΤΟΔΕΧΡΩΜΑ",        // 34 IJ 36 μικραί· τὸ δὲ χρῶμα
        "ΜΕΛΑΝ_",                 // 35 IJ 37 μέλαν· vacat
        "_Τ_Η\u{304}_Θ_Ρ\u{304}_Ψ",  // 36 IAM   v Τ v Η̅ v Θ v Ρ̅ v Ψ̣ (index row)
    ]  // [IJ2019 pp.476–483]; index rows [IAM2016 §4.4 vi]

    /// The rows of index letters, after each paragraph [IAM2016 §4.4 vi, §4.9].
    public static let indexRows = [4, 9, 18, 29, 36]
    /// The lines that start a paragraph stand out to the left of the others ("in ecthesis"
    /// [IAM2016 §4.4 vi, apparatus to lines 5, 10, 19]; line 30 as it begins the last paragraph,
    /// line 0 as the first).
    public static let ecthesis: Set<Int> = [0, 5, 10, 19, 30]
    /// No lines are lost between 18 and 19: the space between them, where the Saros dial comes
    /// nearest the plate's edge, is blank [IAM2016 §4.4 vi]. So the inscription is two blocks:
    /// lines 0–18 beside the place where the spirals meet (Fragment A) and 19–36 in the lower
    /// right corner (Fragment F) [IJ2019 p.470, Fig. 1].
    public static let blocks = [0...18, 19...36]

    /// Each line where Iversen's drawing of the inscription beside the Saros dial puts it
    /// [IJ2019 Fig. 1], in millimeters from the Saros dial's center g, read from the back's
    /// coordinates (x < 0 is towards the plate's edge on the inscription's side): `y`, the middle
    /// of the line's letters, and `start`, where its first place begins on the side towards the
    /// dial. Measured in step 27a on the figure as printed (1389 × 1380 pixels): its scale,
    /// 8.36 pixels a millimeter, from g to the Exeligmos dial's center i (220.8 pixels for
    /// 26.4 mm), checked by the spiral's turns (68.5 pixels, 8.19 mm against 8.2). A line's start
    /// is its first drawn letter's edge plus 0.45 mm (chosen: half a place less half a drawn letter);
    /// lines 1–4, whose beginnings are lost, and the index rows 18, 29 and 36, which IJ2019 reads
    /// differently from IAM2016, are placed by the letter named in the comment, as drawn in the
    /// figure, counted back by its place in `lines` (line 1's Λ is drawn there though IJ2019
    /// restores it, at the same place in both texts). Line 0 is wholly lost: its height is
    /// where the drawing leaves room for it (71.3; it isn't fitted, only checked against: step
    /// 27g), and its start line 1's, from which, as a
    /// paragraph's first line, it stands out (chosen, step 27e). Readings to about a pixel,
    /// 0.12 mm; the tracing itself is the larger error.
    static let drawn: [Int: (y: Double, start: Double)] = [  // measured [IJ2019 Fig. 1] (step 27a)
        0: (71.3, -42.1),   // the height measured; the start chosen: line 1's (step 27e)
        1: (69.5, -42.1),   // by Λ, place 12
        2: (67.1, -43.3),   // by Ι, place 10
        3: (64.6, -42.7),   // by Ι, place 9 (10 as typed from IAM2016 before step 27d)
        4: (62.6, -38.4),   // by Ω, place 10
        5: (59.8, -41.1), 6: (57.6, -43.6), 7: (55.4, -43.6), 8: (53.0, -43.6), 9: (50.8, -54.3),
        10: (48.6, -50.7), 11: (45.7, -56.6), 12: (43.1, -59.1), 13: (40.7, -59.4), 14: (37.7, -61.8),
        15: (35.3, -62.9), 16: (32.9, -64.4), 17: (30.3, -65.7),
        18: (26.7, -65.9),  // by Χ, place 4
        19: (-26.3, -74.0), 20: (-29.2, -72.8), 21: (-32.2, -71.6), 22: (-34.8, -70.7), 23: (-37.9, -69.2),
        24: (-40.9, -68.3), 25: (-43.3, -66.5), 26: (-46.3, -65.6), 27: (-49.0, -61.8), 28: (-52.0, -59.4),
        29: (-55.0, -65.0), // by the symbol, place 0 (place 3 with IAM2016's ·ΛΞ before step 27g, start -58.7)
        30: (-58.3, -53.1), 31: (-60.9, -56.4), 32: (-64.8, -55.5), 33: (-67.2, -54.9), 34: (-69.9, -54.3),
        35: (-73.2, -54.3),
        36: (-75.9, -56.7), // by Τ, place 1
    ]
    /// The lines with no letters on the drawing, only room left for them: not fitted
    /// (`lineSpacing(of:)`), only checked against (step 27g).
    static let notDrawn: Set<Int> = [0]

    /// The letters' size and spacing as measured: 1.6 mm tall on Fragment A (2.0 on F, measured on
    /// CT), a letter every 2.1 mm along the line [IAM2016 §4.4 vi]. The lines' spacing is each
    /// block's own, fitted to the drawing (`lineSpacing(of:)`).
    public static let letterHeight = 1.6  // [IAM2016 §4.4 vi]
    public static let letterPitch = 2.1   // [IAM2016 §4.4 vi]
    /// How far the paragraphs' first lines stand out: one letter.
    static let ecthesisDepth = letterPitch  // chosen: not measured (step 25b)
    /// Room kept between a letter and the dials' outer scales or the plate's edge; the plate's
    /// edge is the case wall's face (`Case`).
    public static let margin = BackDialLayout.engravingClearance  // chosen: as the dials' engraving (step 25b)
    /// An index letter's bar runs just over its capital, its middle 0.585 of the letter's height
    /// above the letter's middle, as on the Front Cover (`FrontCoverInscription.barHeight`): at the
    /// usual height (0.82) and the upper block's 2.47 mm spacing it stood 0.26 mm under the line
    /// above and read as underlining it (step 27g).
    static let barHeight = 0.585  // chosen: as the Front Cover's (step 27g)
    /// How far a bar's top stands above its letter's middle, its stroke 0.12 of the height thick
    /// (`LetteringShape.barWidth`).
    static let barTop = letterHeight * (barHeight + 0.06)  // as LetteringShape.barWidth (step 5c)
    /// The least gap between neighboring letters where a line is squeezed to fit its space.
    static let letterGap = 0.2  // chosen (step 25b)

    /// The places along line `number`, in order, with their characters and bars.
    public static func letters(ofLine number: Int) -> [InscriptionLetter] {
        InscriptionLetter.places(in: lines[number])
    }

    /// The surviving text of a line, its gaps left out: what the plate shows.
    public static func survivingText(ofLine number: Int) -> String {
        String(letters(ofLine: number).filter(\.survives).map(\.character))
    }

    // MARK: Where the lines go

    /// One line placed: the middle of its letters' height (`y`), where its first letter's place
    /// starts on the side towards the dial (`start`, the larger x: seen from the back the text runs
    /// right, towards the plate's edge at `BackLayout.plate.minX`), and the spacing of its letters
    /// (`letterPitch`, or less where the line is squeezed to fit).
    public struct PlacedLine: Sendable, Equatable {
        public let number: Int
        public let y: Double
        public let start: Double
        public let pitch: Double
    }

    /// Each block's even spacing between lines and its middle, from b1's center seen from the
    /// back: the straight line fitted (least squares) to the drawn heights of its lines that have
    /// letters on the drawing (line 0 has none, only room left for it) [IJ2019 Fig. 1]. Upper
    /// block 2.47 mm, lower 2.93. The edition's 3.0 mm is a mean over both fragments [IAM2016
    /// §4.4 vi]; kept for both blocks, it set the upper block 9.5 mm taller than drawn and line 0
    /// 5.8 mm above its room (owner, 2026-12-10, step 27g; replaces 2026-12-09's 3.0 mm).
    public static func lineSpacing(of block: ClosedRange<Int>) -> (spacing: Double, middleNumber: Double, middleY: Double) {
        let fitted = block.filter { !notDrawn.contains($0) }
        let n = Double(fitted.count)
        let meanNumber = fitted.map(Double.init).reduce(0, +) / n
        let meanY = fitted.map { drawn[$0]!.y }.reduce(0, +) / n
        let slope = fitted.map { (Double($0) - meanNumber) * (drawn[$0]!.y - meanY) }.reduce(0, +)
            / fitted.map { (Double($0) - meanNumber) * (Double($0) - meanNumber) }.reduce(0, +)
        return (-slope, meanNumber, BackLayout.axis("g").position.y + meanY)
    }

    /// Every line placed. Each block is set at its own even spacing, fitted to where the drawing
    /// puts its lines (`lineSpacing(of:)`), so each line stands within about 1.3 mm of its drawn
    /// height, line 0 of the room left for it (`linesStandWhereTheDrawingPutsThem` allows 1.5). Each line starts where the drawing starts it, but never nearer the
    /// dials than `margin` (`DialEdge`): this model's Saros scale is a little larger than the
    /// drawn one. A paragraph's first line still stands out one letter past the next, or half a
    /// letter where the dial leaves no room. Worked out once.
    public static let placedLines: [PlacedLine] = {
        let edge = DialEdge(), g = BackLayout.axis("g").position
        return blocks.flatMap { block -> [PlacedLine] in
            let fit = lineSpacing(of: block)
            var lines: [PlacedLine] = []
            for number in block {
                let y = fit.middleY - (Double(number) - fit.middleNumber) * fit.spacing
                var start = g.x + drawn[number]!.start
                if let dial = nearestStart(of: number, y: y, edge: edge) { start = min(start, dial) }
                // A paragraph's first line the drawing doesn't show standing out (line 19) moves
                // towards the dial as far as it may. Where the dial leaves it no room for a whole
                // letter, it stands out half a letter, and the next line is pushed out for that.
                if let previous = lines.last, ecthesis.contains(previous.number), previous.start < start + ecthesisDepth {
                    let nearest = nearestStart(of: previous.number, y: previous.y, edge: edge) ?? .infinity
                    let lead = nearest >= start + ecthesisDepth ? ecthesisDepth : ecthesisDepth / 2  // chosen (step 27a)
                    lines[lines.count - 1] = line(previous.number, y: previous.y, start: min(nearest, start + ecthesisDepth))
                    start = min(start, lines[lines.count - 1].start - lead)
                }
                lines.append(line(number, y: y, start: start))
            }
            return lines
        }
    }()

    /// Each letter as a line of one letter, tops up seen from the back, so each stands
    /// in its own place along its line, as measured, whatever the font's own spacing.
    /// `drawing` picks the letters: the surviving ones, or the restored ones for the evidence
    /// view (`InscriptionLetter.isRestored`, step 27e).
    public static func lettering(drawing isDrawn: (InscriptionLetter) -> Bool = \.survives) -> [Lettering] {
        placedLines.flatMap { line in
            letters(ofLine: line.number).filter(isDrawn).map { letter in
                Lettering(text: String(letter.engraved), barred: letter.barred,
                          center: PlanePoint(x: line.start - (Double(letter.place) + 0.5) * line.pitch, y: line.y),
                          upDegrees: 0, height: letterHeight, maxWidth: line.pitch - letterGap, barHeight: barHeight)
            }
        }
    }

    // MARK: In English (step 27i)

    /// The ordinary lines in IJ2019's translation, line for line as it prints it beside its Greek
    /// [IJ2019 §2.2, pp.476–477; CC BY 4.0, credited in `ASSETS.md`], keyed by this code's line
    /// numbers: IJ2019's line 1 is line 0 here, its 21 line 19 (its line 20, a new index row, isn't
    /// drawn: `lines`). Typed as `EnglishLettering.typed` reads them: the edition's square brackets
    /// mark the letters it restores, and its "- - -", a stretch it doesn't restore, is `···`. Words
    /// split where the Greek line breaks are split here too ("co-" / "lor"). The index rows have no
    /// English: they stay Greek, as the translation prints them (owner, 2026-12-10). Where IJ2019
    /// corrects the engraver (lines 10 and 15), the translation follows the correction.
    public static let english: [Int: String] = [
        0: "[From the East, they wheel]",                // IJ 1
        1: "[about and also sub]sid[e]",                 // IJ 2
        2: "[to the ···; s]mall-(sized); [and] t[he]",   // IJ 3
        3: "[color (is) da]rk:",                         // IJ 4
        5: "From the No[rtheast], they wheel abou[t]",   // IJ 6
        6: "and also [sub]side t[o]",                    // IJ 7
        7: "the Southwest; medium-(sized); and the co-", // IJ 8
        8: "lor (is) black:",                            // IJ 9
        10: "From the Northwest, they wh[eel]",          // IJ 11
        11: "about and a[lso]",                          // IJ 12
        12: "subsid[e]",                                 // IJ 13
        13: "to the Ea-",                                // IJ 14
        14: "st; l[arge]-",                              // IJ 15
        15: "(sized); and the",                          // IJ 16
        16: "color (is)",                                // IJ 17
        17: "fiery-red:",                                // IJ 18
        19: "Fr[om the We]-",                            // IJ 21
        20: "st, [they]",                                // IJ 22
        21: "wheel [a]-",                                // IJ 23
        22: "bo[ut to]",                                 // IJ 24
        23: "the South an[d]",                           // IJ 25
        24: "they sub-",                                 // IJ 26
        25: "side to the E[a]-",                         // IJ 27
        26: "st; me-",                                   // IJ 28
        27: "dium-(sized); and the col-",                // IJ 29
        28: "or (is) black:",                            // IJ 30
        30: "From the South, they",                      // IJ 32
        31: "wheel about and",                           // IJ 33
        32: "also subside",                              // IJ 34
        33: "to the East;",                              // IJ 35
        34: "small-(sized); and the color",              // IJ 36
        35: "(is) black:",                               // IJ 37
    ]  // [IJ2019 §2.2, pp.476–477]

    /// How far in from its place's edge a line's first letter stands, as on the drawing
    /// (`drawn`: a line's start is its first drawn letter's edge plus 0.45 mm). An English line's
    /// ink starts there.
    static let firstLetterInset = 0.45  // chosen: as `drawn`'s starts (step 27a), for English (step 27i)
    /// The most an English line is squeezed along its length to fit its room: a line that would
    /// need more is drawn smaller instead, at this squeeze, so no letter loses its shape.
    public static let englishSqueezeFloor = 0.7  // chosen: as the dials' English (`englishCellLinesStayReadable`, step 27h)

    /// The inscription in English (step 27i): each ordinary line one line of English, from where
    /// its Greek line's first letter stands towards the plate's edge, in the same room
    /// (`placedLines`), at the Greek's height where it fits, squeezed (to `englishSqueezeFloor`)
    /// and then made smaller where it doesn't. The index rows stay Greek, letter by letter, as in
    /// `lettering`. Each line's `lost` letters are the ones the editors restore: the surviving
    /// ones are drawn on the plate, the lost ones by the evidence view (step 27e). `inkExtent` is
    /// how far a line of English capitals' ink runs along its length at a height, measured on the
    /// font (`LetteringShape.inkExtent`), which Mechanism doesn't read.
    public static func englishLettering(inkExtent: (String, Double) -> ClosedRange<Double>) -> [Lettering] {
        placedLines.flatMap { line -> [Lettering] in
            guard let typed = english[line.number] else {
                return letters(ofLine: line.number).filter(\.isNamed).map { letter in
                    Lettering(text: String(letter.engraved), barred: letter.barred,
                              center: PlanePoint(x: line.start - (Double(letter.place) + 0.5) * line.pitch, y: line.y),
                              upDegrees: 0, height: letterHeight, maxWidth: line.pitch - letterGap, barHeight: barHeight)
                        .losingAll(letter.isRestored)
                }
            }
            let (text, restored) = EnglishLettering.typed(typed)
            // Seen from the back the line runs towards smaller x: its ink from `inkStart` down to
            // `margin` from the plate's edge.
            let inkStart = line.start - firstLetterInset
            let room = inkStart - (BackLayout.plate.minX + margin)
            let natural = inkExtent(text, letterHeight)
            let width = natural.upperBound - natural.lowerBound
            let squeeze = min(1, room / width)
            let height = letterHeight * min(1, squeeze / englishSqueezeFloor)
            let scale = height / letterHeight  // the extent at the drawn height
            let inkWidth = min(room, width * scale)
            let middle = (natural.lowerBound + natural.upperBound) / 2 * scale
            // The text's frame runs its x towards smaller plate x (read from the back), squeezed
            // about the ink's middle: its least x, the line's start, lands on `inkStart`.
            let center = PlanePoint(x: inkStart + middle - inkWidth / 2, y: line.y)
            return [Lettering(text: text, barred: false, center: center, upDegrees: 0, height: height,
                              maxWidth: inkWidth < width * scale ? inkWidth : nil)
                .losing(restored).written(in: .english)]
        }
    }

    /// The nearest to the dials a line at height `y` may start: `margin` from the dials' edge in
    /// the band its letters fill, up to a bar's top on a line with one (`barTop`). Nil where no
    /// dial reaches that band.
    static func nearestStart(of number: Int, y: Double, edge: DialEdge) -> Double? {
        let top = letters(ofLine: number).contains(where: \.barred) ? barTop : letterHeight / 2
        return edge.leftmost(from: y - letterHeight / 2 - margin, to: y + top + margin).map { $0 - margin }
    }

    /// A line from `start`, its pitch the measured one or less, so its last place ends `margin`
    /// from the plate's edge.
    static func line(_ number: Int, y: Double, start: Double) -> PlacedLine {
        let count = Double(max(1, letters(ofLine: number).count))
        let room = start - (BackLayout.plate.minX + margin)
        return PlacedLine(number: number, y: y, start: start, pitch: min(letterPitch, max(0, room) / count))
    }

    /// The outer edge of the two spirals' scales on the plate's right half seen from the back
    /// (x < 0), as the farthest it reaches towards the plate's edge in each 0.1 mm of height.
    struct DialEdge {
        static let bin = 0.1
        let minY: Double
        var leftmostX: [Double]

        init() {
            let plate = BackLayout.plate
            minY = plate.minY
            leftmostX = Array(repeating: .infinity, count: Int(((plate.maxY - plate.minY) / Self.bin).rounded(.up)) + 1)
            for spiral in [BackDialLayout.metonic, BackDialLayout.saros] {
                let last = 360 * Double(spiral.turns - 1)
                for step in 0...36_000 {
                    let degrees = last + Double(step) / 100
                    let p = spiral.point(radius: spiral.scaleOuterRadius(degreesPastStart: degrees), degreesPastStart: degrees)
                    let k = Int(((p.y - minY) / Self.bin).rounded())
                    if leftmostX.indices.contains(k) { leftmostX[k] = min(leftmostX[k], p.x) }
                }
            }
        }

        /// The least x of the dials' edge between heights `from` and `to`: where a line in that
        /// band of height may start. Nil where neither dial reaches those heights.
        func leftmost(from: Double, to: Double) -> Double? {
            let a = max(0, Int(((from - minY) / Self.bin).rounded(.down))), b = min(leftmostX.count - 1, Int(((to - minY) / Self.bin).rounded(.up)))
            guard a <= b, let x = leftmostX[a...b].min(), x.isFinite else { return nil }
            return x
        }
    }
}
