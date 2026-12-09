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
    /// character for each letter's place along the line: a capital for a letter read on the plate
    /// (a dotted, uncertain one too), a small letter for one the editors restore, `·` for a letter
    /// lost but not restored, a trace too faint to name or a letter erased, `_` for a letter's
    /// width left blank (the edition's *v*). A letter followed by a combining macron (U+0304) has a bar over it, as the second
    /// alphabet of index letters has on the dial. The edition's accents, word spaces, punctuation
    /// and line-end hyphens are left out: the plate has none. "2" is the index row's special
    /// symbol, drawn as the dial's own glyph for cell 213 (`EclipseGlyphs`).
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
    /// nearest the plate's edge, is blank [IAM2016 §4.4 vi]. So the inscription is two blocks, in
    /// two of the plate's six spaces outside the dials: the one beside the place where the
    /// spirals meet, between the two dials' centers, and the lower right corner, below the Saros
    /// dial's center [IJ2019 p.470].
    public static let blocks = [0...18, 19...36]
    static var spaces: [ClosedRange<Double>] {
        let g = BackLayout.axis("g").position.y, n = BackLayout.axis("n").position.y
        return [g...n, BackLayout.plate.minY...g]
    }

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

    /// One letter's place along a line: what it is, whether barred, and its place from the line's
    /// start (0 for the first).
    public struct Letter: Sendable, Equatable {
        public let character: Character
        public let barred: Bool
        /// 0-based: the letter's place counted in letters from the start of its line.
        public let place: Int
        /// Read on the plate (a capital in `lines`), not restored or a trace.
        public var survives: Bool { character.isUppercase || character == "2" }
    }

    /// The places along line `number`, in order, with their characters and bars.
    public static func letters(ofLine number: Int) -> [Letter] {
        var result: [Letter] = []
        for scalar in lines[number].unicodeScalars {
            if scalar == "\u{304}" {
                let last = result.removeLast()
                result.append(Letter(character: last.character, barred: true, place: last.place))
            } else {
                result.append(Letter(character: Character(scalar), barred: false, place: result.count))
            }
        }
        return result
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

    /// Every line placed but the empty one (line 0), which keeps its place above line 1. Each
    /// block keeps the measured line spacing and its lines start one letter in from the dials'
    /// edge at their height, the paragraphs' first lines at the edge, so the left margin follows
    /// the dials' curve (chosen: how the original's margin ran is unknown). A block's height in its
    /// space is where its lines need least squeezing. Worked out once.
    public static let placedLines: [PlacedLine] = {
        let edge = DialEdge()
        return zip(blocks, spaces).flatMap { bestPlacement(of: $0, in: $1, edge: edge) }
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

    /// The lines of `block` placed, inside the heights `space` and the plate, at the height where
    /// the most squeezed line is squeezed least; where several heights fit every line unsqueezed,
    /// the one leaving the tightest line most room. Heights are tried 0.1 mm apart.
    static func bestPlacement(of block: ClosedRange<Int>, in space: ClosedRange<Double>, edge: DialEdge) -> [PlacedLine] {
        let plate = BackLayout.plate
        let top = min(space.upperBound, plate.maxY - margin) - letterHeight / 2
        let lowest = max(space.lowerBound, plate.minY + margin) + letterHeight / 2 + Double(block.count - 1) * lineSpacing
        var best: (score: Double, lines: [PlacedLine]) = (-.infinity, [])
        for first in stride(from: top, through: lowest, by: -0.1) {
            var lines: [PlacedLine] = []
            for number in block where !self.lines[number].isEmpty {
                // Every line stands beside a dial, not in the strip below the Saros dial.
                guard var start = start(of: number, y: first - Double(number - block.lowerBound) * lineSpacing, edge: edge) else { break }
                // A paragraph's first line stands out past the next, where the dials' edge curves away.
                if let previous = lines.last, ecthesis.contains(previous.number) { start = min(start, previous.start - ecthesisDepth) }
                lines.append(line(number, y: first - Double(number - block.lowerBound) * lineSpacing, start: start))
            }
            guard lines.count == block.filter({ !self.lines[$0].isEmpty }).count else { continue }
            let fit = lines.map { $0.pitch / letterPitch }.min()!
            let score = fit < 1 ? fit : 1 + lines.map(room(for:)).min()!
            if score > best.score { best = (score, lines) }
        }
        precondition(!best.lines.isEmpty, "Back Plate Inscription: lines \(block) fit nowhere in their space")
        return best.lines
    }

    /// Where a line at height `y` starts: one letter in from the dials' edge, a paragraph's first
    /// line at the edge. The band kept clear reaches up to a bar's top on a line with one
    /// (`barTop`). Nil where no dial is beside the line's middle.
    static func start(of number: Int, y: Double, edge: DialEdge) -> Double? {
        let top = letters(ofLine: number).contains(where: \.barred) ? barTop : letterHeight / 2
        guard edge.leftmost(from: y, to: y) != nil,
              let dial = edge.leftmost(from: y - letterHeight / 2 - margin, to: y + top + margin) else { return nil }
        return dial - margin - (ecthesis.contains(number) ? 0 : ecthesisDepth)
    }

    /// A line from `start`, its pitch the measured one or less, so its last place ends `margin`
    /// from the plate's edge.
    static func line(_ number: Int, y: Double, start: Double) -> PlacedLine {
        let count = Double(max(1, letters(ofLine: number).count))
        let room = start - (BackLayout.plate.minX + margin)
        return PlacedLine(number: number, y: y, start: start, pitch: min(letterPitch, max(0, room) / count))
    }

    /// The room a line has to spare beyond its letters, millimeters.
    static func room(for line: PlacedLine) -> Double {
        line.start - (BackLayout.plate.minX + margin) - Double(letters(ofLine: line.number).count) * letterPitch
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
