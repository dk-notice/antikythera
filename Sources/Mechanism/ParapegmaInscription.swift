import Foundation

/// The Parapegma Inscription: a star calendar engraved on the two Parapegma Plates above and below
/// the front dial, and the index letters beside the zodiac's degree marks that point to its lines
/// [IAM2016 §3]. It listed 42 events in the Sun's year: the Sun entering each sign, the solstices
/// and equinoxes, and the first and last morning and evening appearances of stars. Each event's
/// line starts with an index letter, and the same letter stands on the zodiac at the event's
/// degree; the line ends with the degree (or day) in the sign as a numeral. So the Date pointer,
/// standing on a lettered degree, sends the reader to the line that says what happens in the sky
/// that day.
///
/// Four columns, one per season, each beside its quarter of the dial (Aries at the top): on the
/// upper plate, col. i (Capricorn to Pisces, Α to Θ, 9 lines) and col. ii (Aries to Gemini, Ι to
/// Σ, 11 lines); on the lower plate, col. iii (Libra to Sagittarius, Α to Λ, 12 lines) and col.
/// iv (Cancer to Virgo, Μ to Ω, 14 lines) [IAM2016 §3.9]. Only the letters read on the bronze are
/// drawn, in Greek capitals without accents, each in its place along its line, as the back
/// plates' inscriptions (`BackPlateInscription`, `BackCoverInscription`). Built in step 26a.
public enum ParapegmaInscription {
    /// One column: which plate and half it is on, its number of lines, and the lines the edition
    /// prints, typed as `InscriptionLetter` reads them, by line number.
    public struct Column: Sendable {
        /// "i" to "iv", as IAM2016 numbers them.
        public let name: String
        /// On the upper plate (PP1) or the lower (PP2).
        public let isUpper: Bool
        /// The left half of its plate, read from the front.
        public let isLeft: Bool
        public let lineCount: Int
        /// Line number (1-based) → the typed line.
        public let lines: [Int: String]
    }

    /// PP1 col. i, Capricorn to Pisces [IAM2016 §3.4, §3.9]: lines 1–4 on Fragment 9, line 8 on
    /// Fragment C, whose only letters, the numeral ΙΑ (11), end just left of col. ii's lines. The
    /// edition can't tell whether that line was the eighth or the ninth; the wide spacing on
    /// Fragment 9 argues for the eighth, taken here. Lines 1, 3 and 4 have their index letters
    /// (Α, Β, Γ) from §3.9's reconstruction, which only sets the places; line 3's lost asterism
    /// is counted as the edition's 7 letters, and its ending as ἑσπέριος. Fragment 28, which the
    /// edition leaves unplaced, isn't drawn.
    public static let columnOne = Column(name: "i", isUpper: true, isLeft: true, lineCount: 9, lines: [
        1: "α_αιγοκερωσαρχΕΤΑΙΑΝΑτελλειν",       // [Α v Αἰγοκέρως ἄρχ]ε̣ται ἀνα[τέλλειν.]
        2: "__τροπαιχειΜΕΡΙΝΑια",                 // [ v τροπαὶ χει]μ̣ερινα[ί. Α]
        3: "β_·······επιτελΛΕΙ_ΕΣπεριοσ··",       // [Β v –7– ἐπιτέλ]λ̣ει v ἑσ̣[πέριος. nn]
        4: "γ_··············Ε·",                  // [Γ v –13– ] ̣Ε ̣[
        8: "ΙΑ",                                  // [Η v lost ] ΙΑ
    ])  // [IAM2016 §3.4, §3.9]

    /// PP1 col. ii, Aries to Gemini, on Fragment C, its lines x+1 to x+9 numbered 3 to 11 as
    /// §3.9 places them (lines 1 and 2, the Sun's entry into Aries and the equinox, are lost).
    /// Letters read only on Karo's 1905 photograph count as read. Blanks (*v*) as the apparatus
    /// measures them: after the index letter one place ("about 2 mm"), a half letter's one place,
    /// "one to two letters" two (chosen: as the Back Cover's half-letter blanks, step 25c). Line
    /// 3's apparatus measures a half-letter blank the transcription doesn't print, after its Ι;
    /// it takes a place. Line 10's measures a one-letter blank (v2) before its faint Ε, where
    /// lines 8 and 11 have theirs, before the time of day; it takes one place (step 29). Its lost asterism is counted as the edition's 12 letters, its ending as
    /// §3.10's ἑσπερίαι.
    public static let columnTwo = Column(name: "ii", isUpper: true, isLeft: false, lineCount: 11, lines: [
        3: "κ_·············Ι_ΕΣπΕΡιΑι··",          // [Κ v –12– ] ̣ι ἑσ̣[π]ερ̣[ί]α̣[ nn]
        4: "Λ_ΥΑΔεσδυονΤΑΙΕΣΠΕΡΙΑΙ_ΚΑ",            // Λ v Ὑάδ̣[ες δύον]ται ἑσ̣περίαι̣. v ΚΑ
        5: "Μ_ΤΑΥΡΟΣΑΡΧΕΤΑΙΑΝΑΤΕΛΛΕΙΝΑ",          // Μ v Ταῦρο̣ς̣ ἄ̣ρχ̣ε̣ται ἀνατέλλειν. Α
        6: "ν_ΛΥΡΑΕπιτΕΛΛΕιΕΣΠΕΡΙΑ__ΙΑ",           // [Ν v] Λύ̣ρα ἐ[πιτ]έ̣λ̣λ̣ε̣[ι] ἑσπερία. v ΙΑ
        7: "Ξ_ΠΛΕΙΑΣΕΠΙτΕΛΛΕΙΕΩΙΑ__ΙΖ",            // Ξ̣ v Πλειὰς ἐπι[τ]έλλει ἑῶι̣α̣. v ΙΖ̣
        8: "Ο_ΥΑΣΕΠΙΤΕΛΛΕΙ_ΕΩΙΑ____ΚΕ",            // Ο v Ὑὰς ἐπιτέλλει v ἑώια. v Κ̣Ε
        9: "Π_ΔΙΔΥΜΟΙΑΡΧΟΝΤΑΙΕΠΙΤΕΛΛΕΙΝα",        // Π v Δίδυμοι ἄρχονται ἐπιτέλλει̣ν̣. [Α]
        10: "Ρ_ΑΕΤΟΣΕΠΙΤΕΛΛΕΙ_ΕΣΠΕΡΙΟσ··",         // Ρ v Ἀετὸς ἐπιτέλλει v ἑσπέριο[ς. nn]
        11: "Σ_ΑΡΚΤΟΥΡΟΣΔΥΝΕΙ_ΕΩΙΟΣ___Ι",          // Σ v Ἀρκτοῦρος δύνει v ἑῶι̣ος. v Ι̣
    ])  // [IAM2016 §3.4, §3.9, §3.10]

    /// PP2 col. iii, Libra to Sagittarius, on Fragments C and 22 [IAM2016 §3.4]. The numeral 16
    /// in line 5, printed ΙC, is drawn with the stigma Ϛ, as the Back Cover's 6 (step 25c). Lines
    /// 3 and 4's lost asterisms are counted as the edition's 5 and 6 letters, line 5's as 14.
    public static let columnThree = Column(name: "iii", isUpper: false, isLeft: true, lineCount: 12, lines: [
        1: "α_χηλΑΙΑΡΧΟΝΤΑΙΕΠΙΤεΛλΕΙΝ",              // [Α v Χηλ]αὶ ἄρχονται ἐπιτ̣[έ]λ[λ]ειν.
        2: "__ισημΕΡΙΑΦΘΙΝΟΠΩΡΙΝΗ_Α",                // [ v ἰσημ]ερ̣ί̣α̣ φθ̣ινοπ̣ω̣ρι̣νή. v Α
        3: "β_·····επιΤΕΛΛΟΥΣΙΝεΣΠΕΡΙΟΙΙΑ",          // [Β v –5– ἐπι]τέλλουσιν [ἑ]σ̣π̣έριοι. ΙΑ
        4: "γ_······επιτΕΛΛΕιεσΠΕΡΙΑΙΔ",             // [Γ v –6– ἐπιτ]ελλε[ι ἑσ]περία. ΙΔ
        5: "δ_··············επιΤΕΛΛΕΙΙϚ",           // [Δ v –14– ἐπι]τ̣έλ̣λει. ΙC
        6: "ε_σκορπιοσαρχεταιεπιτελΛΕΙΝΑ",           // [Ε v Σκορπίος ἄρχεται ἐπιτέλ]λ̣ειν. Α̣
    ])  // [IAM2016 §3.4]

    /// PP2 col. iv, Cancer to Virgo, on Fragments 22 and 20 [IAM2016 §3.4].
    public static let columnFour = Column(name: "iv", isUpper: false, isLeft: false, lineCount: 14, lines: [
        1: "Μ_ΚΑΡΚΙνοσαρχεταιεπιτελλειν",     // Μ v Καρκί[νος ἄρχεται ἐπιτέλλειν.]
        2: "__τροπαιθεριναια",                // [τροπαὶ θεριναί. Α]
        3: "Ν_ΩΡΙωνεπιτελλειεωιοσ··",          // Ν v Ὠρί̣[ων ἐπιτέλλει ἑῶιος. nn]
        4: "Ξ_ΚΥΩΝεπιτελλειεωιοσ··",           // Ξ v Κ̣ύων̣ [ἐπιτέλλει ἑῶιος. nn]
        5: "Ο_ΑΕΤοσδυνειεωιοσ··",              // Ο v Ἀετ[ὸς δύνει ἑῶιος. nn]
        6: "Π_Λεωναρχεταιεπιτελλεινα",         // Π̣ v Λ̣[έων ἄρχεται ἐπιτέλλειν. Α]
    ])  // [IAM2016 §3.4]

    public static let columns = [columnOne, columnTwo, columnThree, columnFour]

    // MARK: Sizes

    /// Letters "about 2.5 mm to about 3.0 mm" tall, a letter every "about 3.0 mm" from left side to
    /// left side, "with considerable variation from line to line" [IAM2016 §3.2].
    public static let letterHeight = 2.75  // chosen: the middle of [IAM2016 §3.2]'s 2.5–3.0 mm
    public static let letterPitch = 3.0    // [IAM2016 §3.2]
    /// The least gap between neighboring letters: a wide letter is narrowed to keep it.
    static let letterGap = 0.2  // chosen: as the back plates' inscriptions (step 25b)

    /// Baseline to baseline: 5.1 mm on PP1 (col. ii), 5.6 mm on PP2 [IAM2016 §3.2], 4.7 mm on
    /// Fragment 9 (col. i's top lines) [IAM2016 §3.2, Fragment 9].
    public static let upperSpacing = 5.1     // [IAM2016 §3.2]
    public static let lowerSpacing = 5.6     // [IAM2016 §3.2]
    public static let fragmentNineSpacing = 4.7  // [IAM2016 §3.2]
    /// Col. i's top line is 2.5 mm below PP1's top edge (Fragment 9); col. ii's last line 7 mm
    /// above PP1's bottom edge; col. iii's first 7.5 mm and col. iv's 7.2 mm below PP2's top edge
    /// [IAM2016 §3.4]. Taken to the letters' tops, and for col. ii to their baseline.
    public static let columnOneTopMargin = 2.5     // [IAM2016 §3.4]
    public static let columnTwoBottomMargin = 7.0  // [IAM2016 §3.4]
    public static let columnThreeTopMargin = 7.5   // [IAM2016 §3.4]
    public static let columnFourTopMargin = 7.2    // [IAM2016 §3.4]

    /// Each column takes about half its plate's width [IAM2016 §3.1]. Across the plate, the
    /// columns stand where the editors' drawings put them, measured in step 27b in millimeters
    /// from the plate's middle, read from the front, at the drawings' own scale (the dial's
    /// outer edge, 81 mm, is 573 pixels across in Fig. 3.1 and 577 in Fig. 3.10):
    /// - The outer margins, from Fig. 3.1's column boxes: 18 pixels in from the left edge and
    ///   17.5 from the right, 5.1 and 4.9 mm, taken as 5.0 [IAM2016 Fig. 3.1]. Col. ii's line 9,
    ///   its longest, ends about 4.5 mm short of the right edge on the fragment (below), as the
    ///   box has it.
    /// - Col. ii's start and col. i's end, on Fragment C: its CT image [IAM2016 Fig. 3.7] laid on
    ///   its outline in place [IAM2016 Fig. 3.10], matched at the fragment's left and right edges
    ///   (1.735 image pixels to a drawing pixel, the edges agreeing to about 2 drawing pixels,
    ///   0.6 mm). Col. ii's lines start 4.4 mm right of the middle, not at Fig. 3.1's 2.1, whose
    ///   boxes are schematic; col. i's line 8, the ΙΑ "just against the present left edge",
    ///   ends 3.8 mm right of it, "immediately to the left of the beginnings" of col. ii's lines
    ///   [IAM2016 §3.4].
    /// - Cols. iii and iv, from Fig. 3.1's boxes: col. iii ends 2.3 mm left of the middle and col.
    ///   iv starts 2.1 mm right of it [IAM2016 Fig. 3.1], where Fragment 20's rivet, at the exact
    ///   middle of the plate's edge, stands "between the left margin of the text and this edge"
    ///   [IAM2016 §3.2, §3.9] (the rivet: `Case.rivet`). On Fragment 20's CT image [IAM2016 Fig.
    ///   3.8], col. iv's first line's letters ΚΑΡΚΙ start about two places right of the rivet, so
    ///   its Μ stood about below it, to within the image's blur (about 2 mm).
    public static let columnOuterMargin = 5.0  // measured on [IAM2016 Fig. 3.1] (step 27b)
    public static let columnOneEnd = 3.8       // measured on [IAM2016 Figs. 3.7, 3.10] (step 27b)
    public static let columnTwoStart = 4.4     // measured on [IAM2016 Figs. 3.7, 3.10] (step 27b)
    public static let columnThreeEnd = -2.3    // measured on [IAM2016 Fig. 3.1] (step 27b)
    public static let columnFourStart = 2.1    // measured on [IAM2016 Fig. 3.1] (step 27b)

    // MARK: Placing

    /// One line placed: its column, its number, the middle of its letters' height, where its
    /// first letter's place starts (the smaller x: the text runs right, towards larger x), and
    /// its places' width.
    public struct PlacedLine: Sendable, Equatable {
        public let column: String
        public let number: Int
        public let y: Double
        public let start: Double
        public let pitch: Double
    }

    /// Where a column's lines start, read from the front: the left-hand ones a margin in from the
    /// plate's left edge, the right-hand ones where measured.
    public static func start(of column: Column) -> Double {
        if column.isLeft { return -FrontLayout.plateWidth / 2 + columnOuterMargin }
        return column.isUpper ? columnTwoStart : columnFourStart
    }

    /// Where a column's lines must end: the left-hand ones where measured, the right-hand ones a
    /// margin in from the plate's right edge.
    public static func end(of column: Column) -> Double {
        if !column.isLeft { return FrontLayout.plateWidth / 2 - columnOuterMargin }
        return column.isUpper ? columnOneEnd : columnThreeEnd
    }

    /// The middle of the letters' height of line `number` in `column`:
    /// - col. ii from its bottom margin up, at PP1's spacing;
    /// - col. i's lines 1–4 from its top margin down at Fragment 9's spacing, and line 8 halfway
    ///   between col. ii's lines 8 and 9, as the edition places it [IAM2016 §3.4, note to x+1];
    /// - cols. iii and iv from their top margins down at PP2's spacing.
    public static func y(of number: Int, in column: Column) -> Double {
        let half = letterHeight / 2
        let upperBottom = FrontLayout.upperParapegmaPlate.minY, upperTop = FrontLayout.upperParapegmaPlate.maxY
        let lowerTop = FrontLayout.lowerParapegmaPlate.maxY
        func inColumnTwo(_ k: Double) -> Double {
            upperBottom + columnTwoBottomMargin + half + (Double(columnTwo.lineCount) - k) * upperSpacing
        }
        switch column.name {
        case "i":
            if number <= 4 { return upperTop - columnOneTopMargin - half - Double(number - 1) * fragmentNineSpacing }
            return inColumnTwo(Double(number) + 0.5)
        case "ii": return inColumnTwo(Double(number))
        case "iii": return lowerTop - columnThreeTopMargin - half - Double(number - 1) * lowerSpacing
        default: return lowerTop - columnFourTopMargin - half - Double(number - 1) * lowerSpacing
        }
    }

    /// Every line the edition prints, placed, column by column. A line too long for its column at
    /// the average pitch has its places narrowed to fit, as the spacing varied "considerably from
    /// line to line" [IAM2016 §3.2]: 12 of the 26 lines, to between 2.69 and 3.0 mm, col. ii's
    /// line 9 to 2.71, against about 2.8 measured on Fragment C. Col. i's line 8 survives only at its
    /// end, so it is placed from its end, at the column's end.
    public static var placedLines: [PlacedLine] {
        columns.flatMap { column in
            column.lines.keys.sorted().map { number in
                let count = Double(letters(column.lines[number]!).count)
                let start = start(of: column), end = end(of: column)
                let pitch = min(letterPitch, (end - start) / count)
                let first = column.name == "i" && number == 8 ? end - count * pitch : start
                return PlacedLine(column: column.name, number: number, y: y(of: number, in: column), start: first, pitch: pitch)
            }
        }
    }

    static func letters(_ line: String) -> [InscriptionLetter] { InscriptionLetter.places(in: line) }

    /// The places along a placed line.
    public static func letters(of line: PlacedLine) -> [InscriptionLetter] {
        letters(columns.first { $0.name == line.column }!.lines[line.number]!)
    }

    /// Each letter as a line of one letter, read from the front with its top up, each
    /// in its own place along its line.
    /// `drawing` picks the letters: the surviving ones, or the restored ones for the evidence
    /// view (`InscriptionLetter.isRestored`, step 27e).
    public static func lettering(drawing isDrawn: (InscriptionLetter) -> Bool = \.survives) -> [Lettering] {
        placedLines.flatMap { lettering(of: $0, drawing: isDrawn) }
    }

    /// One placed line's letters, those `drawing` picks.
    public static func lettering(of line: PlacedLine, drawing isDrawn: (InscriptionLetter) -> Bool = \.survives) -> [Lettering] {
        letters(of: line).filter(isDrawn).map { lettering(of: $0, on: line) }
    }

    static func lettering(of letter: InscriptionLetter, on line: PlacedLine) -> Lettering {
        Lettering(text: String(letter.engraved), barred: letter.barred,
                  center: PlanePoint(x: line.start + (Double(letter.place) + 0.5) * line.pitch, y: line.y),
                  upDegrees: 0, height: letterHeight, maxWidth: line.pitch - letterGap, readFromBack: false)
    }

    // MARK: In English (step 27j)

    /// The inscription in English (step 27j). A line that starts with an index letter and its
    /// blank (or, with no index letter, two blanks) keeps the letter Greek, read or restored, in
    /// its place, as the translation prints it (owner, 2026-12-10); its English
    /// (`IAM2016Translations.parapegma`) runs from the place after the blank to the column's end,
    /// fitted by `EnglishLettering.fitted`, the day as digits at its end. Col. i's line 8, only
    /// its numeral, is all English, from its first place. A line the edition doesn't translate
    /// keeps its Greek letters (owner, 2026-12-10).
    public static func englishLettering(inkExtent: (String, Double) -> ClosedRange<Double>) -> [Lettering] {
        placedLines.flatMap { englishLettering(of: $0, inkExtent: inkExtent) }
    }

    /// One placed line in English (`englishLettering`).
    public static func englishLettering(of line: PlacedLine, inkExtent: (String, Double) -> ClosedRange<Double>) -> [Lettering] {
        let places = letters(of: line)
        let greek = { (letter: InscriptionLetter) in lettering(of: letter, on: line).losingAll(letter.isRestored) }
        guard let typed = IAM2016Translations.parapegma[line.column]?[line.number] else {
            return places.filter(\.isNamed).map(greek)
        }
        let first = englishStart(of: line)
        let index = places.prefix(first == 2 ? 1 : 0).filter(\.isNamed).map(greek)
        let inkStart = line.start + Double(first) * line.pitch + letterGap / 2
        let column = columns.first { $0.name == line.column }!
        return index + [EnglishLettering.fitted(typed, inkStart: inkStart, room: end(of: column) - letterGap / 2 - inkStart,
                                                y: line.y, height: letterHeight, readFromBack: false, inkExtent: inkExtent)]
    }

    /// The place a line's English starts at: after its index letter and the blank that follows it
    /// (or two blanks), else its first place.
    public static func englishStart(of line: PlacedLine) -> Int {
        let places = letters(of: line)
        return places.count > 2 && places[1].character == "_" ? 2 : 0
    }

    // MARK: The zodiac's index letters

    /// An index letter on the zodiac: its sign (0 for Aries) and the graduation it stands to the
    /// right of, counted clockwise from the sign's start as the 1st, so it stands in the sign's
    /// `graduation`th degree.
    public struct IndexLetter: Sendable, Equatable {
        public let letter: String
        public let sign: Int
        public let graduation: Int
        /// The degree of longitude at the letter's middle.
        public var longitude: Double { Double(30 * sign + graduation) - 0.5 }
    }

    /// The index letters that survive on Fragment C's zodiac, in Virgo, Libra, Scorpio and
    /// Sagittarius [IAM2016 §3.4]. "To the right of" a graduation, in the edition's view with Libra
    /// up and the graduations counted clockwise, is clockwise of it. Ψ (dotted) and Κ (faint) count
    /// as read.
    public static let indexLetters: [IndexLetter] = [
        IndexLetter(letter: "Ψ", sign: 5, graduation: 19), IndexLetter(letter: "Ω", sign: 5, graduation: 21),
        IndexLetter(letter: "Α", sign: 6, graduation: 1), IndexLetter(letter: "Β", sign: 6, graduation: 11),
        IndexLetter(letter: "Γ", sign: 6, graduation: 14), IndexLetter(letter: "Δ", sign: 6, graduation: 16),
        IndexLetter(letter: "Ε", sign: 7, graduation: 1), IndexLetter(letter: "Ζ", sign: 7, graduation: 4),
        IndexLetter(letter: "Η", sign: 7, graduation: 17), IndexLetter(letter: "Θ", sign: 7, graduation: 22),
        IndexLetter(letter: "Ι", sign: 8, graduation: 1), IndexLetter(letter: "Κ", sign: 8, graduation: 3),
        IndexLetter(letter: "Λ", sign: 8, graduation: 7),
    ]  // [IAM2016 §3.4]

    /// The index letters' height, "averaging about 1.2 mm" [IAM2016 §3 (2)].
    public static let indexLetterHeight = 1.2  // [IAM2016 §3 (2)]
    /// Each letter stands outside its graduation's stroke, past the groove at the strokes' ends,
    /// and immediately clockwise of it, in the middle of the degree [IAM2016 §3.1], about 70.4 mm
    /// out; it keeps `strokeClearance` from the groove's engraved edge (chosen, step 29).
    public static let indexLetterRadius = FrontDialLayout.zodiacStrokeEnd + BackDialLayout.engravingWidth / 2
        + strokeClearance + indexLetterHeight / 2  // chosen (step 29)
    public static let strokeClearance = 0.1  // chosen (step 26a)

    /// The widest a letter may be: the degree's width at the letter's inner edge, less a stroke's
    /// engraved width and the clearance each side, so it stays in its own degree, clear of the
    /// line its neighbour's stroke would draw if extended. `strokeWidth` is the engraving's (the
    /// App's).
    public static func indexLetterWidth(strokeWidth: Double) -> Double {
        let inner = indexLetterRadius - indexLetterHeight / 2
        return inner * .pi / 180 - strokeWidth - 2 * strokeClearance
    }

    /// The zodiac's index letters on the Dial Plate, read from the front with their tops facing
    /// out, as the signs' names.
    public static func indexLettering(strokeWidth: Double) -> [Lettering] {
        indexLetters.map { index in
            Lettering(text: index.letter, around: PlanePoint.origin, radius: indexLetterRadius,
                      clockwiseFromTwelve: FrontLayout.direction(ofLongitude: Fraction(0)).doubleValue + index.longitude,
                      height: indexLetterHeight, maxWidth: indexLetterWidth(strokeWidth: strokeWidth))
        }
    }
}
