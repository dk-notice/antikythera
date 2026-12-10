import Foundation

/// The Back Plate Inscription: the eclipse descriptions engraved on the back plate to the right
/// of the Saros dial (seen from the back), each paragraph saying from which direction "they"
/// start, veer about and end up, how large and of what color, and followed by a row of index
/// letters naming the Saros dial's glyphs it describes [IAM2016 §4.4 vi, §4.9]. What survives is
/// lines 1 to 18 in the space beside the place where the two spirals meet, and 19 to 36 in the
/// lower right corner [IAM2016 §4.4 vi]. Only the surviving letters are drawn, in Greek capitals
/// without accents, each in its place along its line. Built in step 25b.
public enum BackPlateInscription {
    /// The lines as IAM2016 edits them [IAM2016 §4.4 vi], numbered from 0 as there, one
    /// character for each letter's place along the line, typed as `InscriptionLetter` reads them.
    /// A bar is over an index letter of the dial's second alphabet. "2" is the index row's
    /// special symbol, drawn as the dial's own glyph for cell 213 (`EclipseGlyphs`).
    ///
    /// Line 0 is wholly lost; the edition restores only its first and last words, so its length
    /// isn't known and it is left empty. Line 4's beginning is lost too, about ten letters
    /// [IJ2019 p.478, apparatus to its line 5, citing Freeth and Crowther].
    public static let lines: [String] = [
        "",                       // 0  [ἀπὸ … περιίσταν-]
        "ταιδεκαικαταΛΗΓΟυσι",    // 1  [ται δὲ καὶ κατα]λ̣ή̣γ̣ο[υσι]
        "προς·····μΙΚΡΑΙΤοδε",    // 2  [πρὸς ̣ ̣ ̣ ̣ ̣. μ]ικραί. τ̣[ὸ δὲ]
        "χρωμα·····ΙΝΟΝ_",        // 3  [χρῶμα ̣ ̣ ̣ ̣ ̣.] ̣ινον. v
        "··········Ω_",           // 4  [ ]Ω̣ v
        "ΑΠΟΒΟρειουΠΕΡΙΙΣΤΑΝΤαι", // 5  ἀ̣πὸ βο[ρείου], π̣ε̣ρ̣ι̣ίσ̣ταντ[αι]
        "ΔΕΚΑΙκατΑΛΗΓΟΥΣΙΠΡος",   // 6  δὲ καὶ̣ [κατ]αλήγου̣σι πρ[ὸς]
        "ΛΙΒΑ_ΜεΣΑΙΤοΔΕΧΡΩ",      // 7  λίβα. v μ̣[έ]σαι. τ[ὸ] δὲ χρῶ̣-
        "··ΜΑΜΕΛΑΝ_",             // 8  {μα}μα μ̣έλαν. v
        "Α_Ν_·_Β_Φ",              // 9  Α̣ v Ν v ̣ v Β̣ v Φ̣
        "ΑΠΟΘΡΑΙΚΙΑΝΠΕρι",        // 10 ἀ̣πὸ θ̣ραικίαν, πε̣[ρι-]
        "ΙΣΤΑΝΤΑΙΔεκαι",          // 11 ίστανται δ̣[ὲ καὶ]
        "ΚΑΤΑΛΗΓΟυσι",            // 12 καταλήγο̣[υσι]
        "ΠΡΟΣΑΠΗΛΙ",              // 13 πρὸς ἀπηλι-
        "ΩΤΗΝΜεγα",               // 14 ώτην. μ[εγά-]
        "ΛΗΝΤΟΔΕ",                // 15 λην. τὸ δὲ̣
        "ΧΡΩΜΑ",                  // 16 χρῶμα
        "ΠΥΡρον",                 // 17 πυρ̣[ρόν.]
        "ΖΘ\u{304}Σ·Χ",           // 18 ΖΘ̣̅Σ ̣ Χ̣
        "ΑΠοζε",                  // 19 ἀπ̣[ὸ ζε-]
        "ΦΥρουπε",                // 20 φύ̣[ρου, πε-]
        "ΡΙΙΣΤαν",                // 21 ριίστ̣[αν-]
        "ΤΑΙΔΕπρος",              // 22 ται δὲ [πρὸς]
        "ΝΟΤΟΝΚαι",               // 23 νότον κ[αὶ]
        "ΚΑΤΑΛΗΓΟΥ",              // 24 καταλήγου̣-
        "ΣΙΝΠΡΟΣΑπη",             // 25 σιν πρὸς ἀ[πη-]
        "ΛΙΩΤΗΝΜΕ",               // 26 λιώτην. μέ̣-
        "ΣΑΙΤΟΔΕΧΡΩ",             // 27 σαι. τὸ δὲ χρῶ̣-
        "ΜΑΜΕΛΑΝ_",               // 28 μα μέλαν. v
        "·ΛΞ2Π\u{304}ΚΖΦ",        // 29 ̣Λ̣Ξ̣(symbol)Π̅ΚΖΦ
        "ΑΠΟΝΟΤΟΥΠΕΡΙ",           // 30 ἀπὸ νότου, περι-
        "ΙΣΤΑΝΤΑΙΔΕΚΑΙ",          // 31 ίστανται δὲ καὶ̣
        "ΚΑΤΑΛΗΓΟΥΣΙΝ",           // 32 καταλήγουσιν
        "ΠΡΟΣΑΠΗΛΙΩΤΗΝ",          // 33 πρὸς ἀπηλιώτην.
        "ΜΙΚΡΑΙΤΟΔΕΧΡΩΜΑ",        // 34 μι̣κ̣ρ̣αί. τὸ δὲ χρῶμα̣
        "ΜΕΛΑΝ_",                 // 35 μέλαν. v
        "_Τ_Η\u{304}_Θ_Ρ\u{304}_Ψ",  // 36 v Τ v Η̅ v Θ v Ρ̅ v Ψ̣
    ]  // [IAM2016 §4.4 vi]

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
    /// where IJ2019 restores a line's beginning differently from IAM2016 (lines 1–4) or reads its
    /// index letters differently (18, 29, 36), the line is placed by the letter named in the
    /// comment, the first both editions read, counted back by its place. Line 0 is wholly lost;
    /// its drawn height (71.3) only centers the block. Readings to about a pixel, 0.12 mm; the
    /// tracing itself is the larger error.
    static let drawn: [Int: (y: Double, start: Double)] = [  // measured [IJ2019 Fig. 1] (step 27a)
        1: (69.5, -42.1),   // by Λ, place 12
        2: (67.1, -43.3),   // by Ι, place 10
        3: (64.6, -40.6),   // by Ι, place 10
        4: (62.6, -38.4),   // by Ω, place 10
        5: (59.8, -41.1), 6: (57.6, -43.6), 7: (55.4, -43.6), 8: (53.0, -43.6), 9: (50.8, -54.3),
        10: (48.6, -50.7), 11: (45.7, -56.6), 12: (43.1, -59.1), 13: (40.7, -59.4), 14: (37.7, -61.8),
        15: (35.3, -62.9), 16: (32.9, -64.4), 17: (30.3, -65.7),
        18: (26.7, -65.9),  // by Χ, place 4
        19: (-26.3, -74.0), 20: (-29.2, -72.8), 21: (-32.2, -71.6), 22: (-34.8, -70.7), 23: (-37.9, -69.2),
        24: (-40.9, -68.3), 25: (-43.3, -66.5), 26: (-46.3, -65.6), 27: (-49.0, -61.8), 28: (-52.0, -59.4),
        29: (-55.0, -58.7), // by the symbol, place 3
        30: (-58.3, -53.1), 31: (-60.9, -56.4), 32: (-64.8, -55.5), 33: (-67.2, -54.9), 34: (-69.9, -54.3),
        35: (-73.2, -54.3),
        36: (-75.9, -56.7), // by Τ, place 1
    ]
    /// Line 0's drawn height, which only centers the first block: the line is lost.
    static let drawnLineZero = 71.3  // measured [IJ2019 Fig. 1] (step 27a)

    /// The letters' size and spacing as measured: 1.6 mm tall on Fragment A (2.0 on F, measured on
    /// CT), lines 3.0 mm apart baseline to baseline, a letter every 2.1 mm along the line
    /// [IAM2016 §4.4 vi].
    public static let letterHeight = 1.6  // [IAM2016 §4.4 vi]
    public static let lineSpacing = 3.0   // [IAM2016 §4.4 vi]
    public static let letterPitch = 2.1   // [IAM2016 §4.4 vi]
    /// How far the paragraphs' first lines stand out: one letter.
    static let ecthesisDepth = letterPitch  // chosen: not measured (step 25b)
    /// Room kept between a letter and the dials' outer scales or the plate's edge; the plate's
    /// edge is the case wall's face (`Case`).
    public static let margin = BackDialLayout.engravingClearance  // chosen: as the dials' engraving (step 25b)
    /// How far a bar's top stands above its letter's middle, as `LetteringShape` draws it (0.82 of
    /// the height to its middle, its stroke 0.12 thick).
    static let barTop = letterHeight * (0.82 + 0.06)  // as LetteringShape.barHeight, barWidth (step 5c)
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

    /// Every line placed but the empty one (line 0). Each block keeps the measured 3.0 mm
    /// between lines [IAM2016 §4.4 vi], centered on where the drawing puts its lines; the drawing's
    /// own spacing is tighter on Fragment A, 2.3 to 2.7 mm, and the edition's measurement is kept
    /// (owner, 2026-12-09). Each line starts where the drawing starts it, but never nearer the
    /// dials than `margin` (`DialEdge`): this model's Saros scale is a little larger than the
    /// drawn one. A paragraph's first line still stands out one letter past the next, or half a
    /// letter where the dial leaves no room. Worked out once.
    public static let placedLines: [PlacedLine] = {
        let edge = DialEdge(), g = BackLayout.axis("g").position
        return blocks.flatMap { block -> [PlacedLine] in
            let drawnHeights = block.map { $0 == 0 ? drawnLineZero : drawn[$0]!.y }
            let middle = drawnHeights.reduce(0, +) / Double(drawnHeights.count)
            var lines: [PlacedLine] = []
            for (index, number) in block.enumerated() where !BackPlateInscription.lines[number].isEmpty {
                let y = g.y + middle + (Double(block.count - 1) / 2 - Double(index)) * lineSpacing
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

    /// Every surviving letter as a line of one letter, tops up seen from the back, so each stands
    /// in its own place along its line, as measured, whatever the font's own spacing.
    public static func lettering() -> [Lettering] {
        placedLines.flatMap { line in
            letters(ofLine: line.number).filter(\.survives).map { letter in
                Lettering(text: String(letter.character), barred: letter.barred,
                          center: PlanePoint(x: line.start - (Double(letter.place) + 0.5) * line.pitch, y: line.y),
                          upDegrees: 0, height: letterHeight, maxWidth: line.pitch - letterGap)
            }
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
