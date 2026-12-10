import Foundation
@testable import Mechanism
import Testing
@testable import Geometry

/// The Parapegma Inscription (`ParapegmaInscription`): that it shows what survives of IAM2016's
/// reading, each letter in its place at the measured spacing, read from the front, on its plate
/// clear of the rivets and of each other; and that the zodiac's index letters stand in their
/// degrees, between the strokes, clear of the signs' names.
@Suite struct ParapegmaInscriptionTests {
    typealias Inscription = ParapegmaInscription
    /// The engraving's width, as the App draws the zodiac's strokes (`BackDialPointers.engravingWidth`).
    static let strokeWidth = 0.25

    /// Every point of a letter's outline as drawn.
    func points(_ letter: Lettering) -> [PlanePoint] {
        LetteringShape.outlines(of: letter).flatMap { [$0.outer] + $0.holes }.flatMap { $0 }.map { PlanePoint(x: $0.x, y: $0.y) }
    }

    /// The letters read on the plates, line by line, as IAM2016 prints them (outside its square
    /// brackets, dotted letters and those read on the 1905 photograph included), accents and
    /// spaces taken out, typed again from the edition [IAM2016 §3.4], with §3.9's line numbers.
    @Test func eachLineShowsWhatSurvives() {
        let expected = [
            "i.1": "ΕΤΑΙΑΝΑ", "i.2": "ΜΕΡΙΝΑ", "i.3": "ΛΕΙΕΣ", "i.4": "Ε", "i.8": "ΙΑ",
            "ii.3": "ΙΕΣΕΡΑ", "ii.4": "ΛΥΑΔΤΑΙΕΣΠΕΡΙΑΙΚΑ", "ii.5": "ΜΤΑΥΡΟΣΑΡΧΕΤΑΙΑΝΑΤΕΛΛΕΙΝΑ",
            "ii.6": "ΛΥΡΑΕΕΛΛΕΕΣΠΕΡΙΑΙΑ", "ii.7": "ΞΠΛΕΙΑΣΕΠΙΕΛΛΕΙΕΩΙΑΙΖ", "ii.8": "ΟΥΑΣΕΠΙΤΕΛΛΕΙΕΩΙΑΚΕ",
            "ii.9": "ΠΔΙΔΥΜΟΙΑΡΧΟΝΤΑΙΕΠΙΤΕΛΛΕΙΝ", "ii.10": "ΡΑΕΤΟΣΕΠΙΤΕΛΛΕΙΕΣΠΕΡΙΟ", "ii.11": "ΣΑΡΚΤΟΥΡΟΣΔΥΝΕΙΕΩΙΟΣΙ",
            "iii.1": "ΑΙΑΡΧΟΝΤΑΙΕΠΙΤΛΕΙΝ", "iii.2": "ΕΡΙΑΦΘΙΝΟΠΩΡΙΝΗΑ", "iii.3": "ΤΕΛΛΟΥΣΙΝΣΠΕΡΙΟΙΙΑ",
            "iii.4": "ΕΛΛΕΠΕΡΙΑΙΔ", "iii.5": "ΤΕΛΛΕΙΙϚ", "iii.6": "ΛΕΙΝΑ",
            "iv.1": "ΜΚΑΡΚΙ", "iv.2": "", "iv.3": "ΝΩΡΙ", "iv.4": "ΞΚΥΩΝ", "iv.5": "ΟΑΕΤ", "iv.6": "ΠΛ",
        ]  // [IAM2016 §3.4]
        var drawn: [String: String] = [:]
        for line in Inscription.placedLines {
            drawn["\(line.column).\(line.number)"] = String(Inscription.letters(of: line).filter(\.survives).map(\.character))
        }
        #expect(drawn == expected)
        #expect(Inscription.columns.map(\.lineCount) == [9, 11, 12, 14])  // [IAM2016 §3.9]
    }

    /// Where the edition counts lost letters, the first surviving letter stands after them: the
    /// places of a few letters, counted from the line's start in the edition's restorations.
    @Test func lostStretchesKeepTheirCounts() {
        func place(_ column: Int, _ number: Int, _ letter: Character) -> Int? {
            InscriptionLetter.places(in: Inscription.columns[column].lines[number]!).first { $0.character == letter }?.place
        }
        #expect(place(0, 1, "Ε") == 14)  // [Α v Αἰγοκέρως ἄρχ]ε̣
        #expect(place(0, 3, "Λ") == 15)  // [Β v –7– ἐπιτέλ]λ̣
        #expect(place(0, 4, "Ε") == 16)  // [Γ v –13– ] ̣Ε
        #expect(place(1, 3, "Ι") == 15)  // [Κ v –12– ] ̣ι
        #expect(place(2, 3, "Τ") == 10)  // [Β v –5– ἐπι]τ
        #expect(place(2, 4, "Ε") == 12)  // [Γ v –6– ἐπιτ]ε
        #expect(place(2, 5, "Τ") == 19)  // [Δ v –14– ἐπι]τ̣
    }

    /// Each surviving letter is drawn once, in its line's place, read from the front with its top up.
    /// With the restored letters too (step 27e), every place the edition reads or restores.
    @Test(arguments: [false, true]) func eachLetterStandsInItsPlace(withRestored: Bool) {
        let pick: (InscriptionLetter) -> Bool = withRestored ? \.isNamed : \.survives
        let drawn = Inscription.lettering(drawing: pick)
        var k = 0
        for line in Inscription.placedLines {
            let letters = Inscription.letters(of: line).filter(pick)
            for (letter, lettering) in zip(letters, drawn[k..<(k + letters.count)]) {
                #expect(lettering.text == String(letter.engraved))
                #expect(abs(lettering.center.x - (line.start + (Double(letter.place) + 0.5) * line.pitch)) < 1e-9,
                        "\(line.column).\(line.number)")
                #expect(lettering.center.y == line.y && lettering.upDegrees == 0 && !lettering.readFromBack)
            }
            k += letters.count
        }
        #expect(k == drawn.count)
    }

    /// Every letter has an outline in the font, the stigma Ϛ included.
    @Test func everyLetterIsDrawn() {
        for letter in Inscription.lettering(drawing: \.isNamed) + Inscription.indexLettering(strokeWidth: Self.strokeWidth) {
            #expect(!LetteringShape.outlines(of: letter).isEmpty, "\(letter.text) has no outline")
        }
    }

    /// Every letter lies on its column's plate and inside its column (between its start and its
    /// end, so the left-hand columns stay left of where the right-hand ones start), clear of the
    /// plate's edges and of the rivet by the engraving's clearance.
    /// In English too, the index letters Greek (step 27j).
    @Test(arguments: LetteringLanguage.allCases) func everyLetterIsOnItsPlateClearOfTheRivets(language: LetteringLanguage) {
        let clear = BackDialLayout.engravingClearance
        let rivets = [Case.rivet, PlanePoint(x: Case.rivet.x, y: -Case.rivet.y)]
        #expect(Inscription.end(of: Inscription.columnOne) < Inscription.start(of: Inscription.columnTwo))
        #expect(Inscription.end(of: Inscription.columnThree) < Inscription.start(of: Inscription.columnFour))
        for line in Inscription.placedLines {
            let column = Inscription.columns.first { $0.name == line.column }!
            let plate = column.isUpper ? FrontLayout.upperParapegmaPlate : FrontLayout.lowerParapegmaPlate
            let span = max(plate.minX + clear, Inscription.start(of: column))...min(plate.maxX - clear, Inscription.end(of: column))
            let letters = language == .greek ? Inscription.lettering(of: line, drawing: \.isNamed)
                : Inscription.englishLettering(of: line) { LetteringShape.inkExtent(of: $0, height: $1) }
            for p in letters.flatMap(points) {
                #expect(span.contains(p.x) && p.y >= plate.minY + clear && p.y <= plate.maxY - clear,
                        "\(line.column).\(line.number) at \(p)")
                #expect(rivets.allSatisfy { $0.distance(to: p) > Case.rivetRadius + clear }, "\(line.column).\(line.number) on a rivet at \(p)")
            }
        }
    }

    /// No two letters touch: their outlines' boxes are apart. In English, no two lines, nor a line
    /// and its index letter (step 27j).
    @Test(arguments: LetteringLanguage.allCases) func lettersDontTouch(language: LetteringLanguage) {
        let all = language == .greek ? Inscription.lettering(drawing: \.isNamed) : Inscription.englishLettering { LetteringShape.inkExtent(of: $0, height: $1) }
        let boxes = all.map { letter -> (String, ClosedRange<Double>, ClosedRange<Double>) in
            let ps = points(letter)
            return (letter.text, ps.map(\.x).min()!...ps.map(\.x).max()!, ps.map(\.y).min()!...ps.map(\.y).max()!)
        }
        for i in boxes.indices {
            for j in boxes.indices where j > i {
                #expect(!(boxes[i].1.overlaps(boxes[j].1) && boxes[i].2.overlaps(boxes[j].2)), "\(boxes[i].0) and \(boxes[j].0)")
            }
        }
    }

    /// The lines keep the measured spacing and margins [IAM2016 §3.2, §3.4]: col. ii 5.1 mm apart,
    /// its last baseline 7 mm above PP1's bottom edge; col. i's lines 1–4 4.7 mm apart below a 2.5
    /// mm margin and its line 8 halfway between col. ii's lines 8 and 9, ending where they start;
    /// cols. iii and iv 5.6 mm apart below 7.5 and 7.2 mm margins.
    @Test func linesKeepTheMeasuredSpacingAndMargins() {
        let lines = Dictionary(uniqueKeysWithValues: Inscription.placedLines.map { ("\($0.column).\($0.number)", $0) })
        let half = Inscription.letterHeight / 2
        func gap(_ a: String, _ b: String) -> Double { lines[a]!.y - lines[b]!.y }
        for k in 3..<11 { #expect(abs(gap("ii.\(k)", "ii.\(k + 1)") - 5.1) < 1e-9) }
        for k in 1..<4 { #expect(abs(gap("i.\(k)", "i.\(k + 1)") - 4.7) < 1e-9) }
        for k in 1..<6 {
            #expect(abs(gap("iii.\(k)", "iii.\(k + 1)") - 5.6) < 1e-9)
            #expect(abs(gap("iv.\(k)", "iv.\(k + 1)") - 5.6) < 1e-9)
        }
        #expect(abs(lines["ii.11"]!.y - half - FrontLayout.upperParapegmaPlate.minY - 7.0) < 1e-9)
        #expect(abs(FrontLayout.upperParapegmaPlate.maxY - lines["i.1"]!.y - half - 2.5) < 1e-9)
        #expect(abs(FrontLayout.lowerParapegmaPlate.maxY - lines["iii.1"]!.y - half - 7.5) < 1e-9)
        #expect(abs(FrontLayout.lowerParapegmaPlate.maxY - lines["iv.1"]!.y - half - 7.2) < 1e-9)
        #expect(abs(lines["i.8"]!.y - (lines["ii.8"]!.y + lines["ii.9"]!.y) / 2) < 1e-9)
        // Col. i's line 8 ends at its column's end, just short of col. ii's start.
        let eight = lines["i.8"]!
        #expect(abs(eight.start + Double(Inscription.letters(of: eight).count) * eight.pitch - Inscription.end(of: Inscription.columnOne)) < 1e-9)
    }

    /// Across the plates, the columns stand where the editors' drawings put them, measured in
    /// millimeters from the plate's middle (step 27b): every column 5.0 mm in from its plate's
    /// outer edge [IAM2016 Fig. 3.1]; col. ii's lines starting 4.4 mm right of the middle and col.
    /// i's line 8 ending 3.8 mm right of it, 0.6 mm short of them, on Fragment C [IAM2016 Figs.
    /// 3.7, 3.10]; col. iii ending 2.3 mm left of the middle and col. iv starting 2.1 mm right of
    /// it [IAM2016 Fig. 3.1]. Every line starts at its column's start but col. i's line 8, which
    /// survives only at its end.
    @Test func columnsStandWhereTheDrawingsPutThem() {
        let edge = FrontLayout.plateWidth / 2
        let expected: [String: (start: Double, end: Double)] = [
            "i": (-edge + 5.0, 3.8), "ii": (4.4, edge - 5.0), "iii": (-edge + 5.0, -2.3), "iv": (2.1, edge - 5.0),
        ]  // measured on [IAM2016 Figs. 3.1, 3.7, 3.10]
        for column in Inscription.columns {
            #expect(abs(Inscription.start(of: column) - expected[column.name]!.start) < 1e-9, "col. \(column.name)")
            #expect(abs(Inscription.end(of: column) - expected[column.name]!.end) < 1e-9, "col. \(column.name)")
        }
        for line in Inscription.placedLines where !(line.column == "i" && line.number == 8) {
            #expect(abs(line.start - expected[line.column]!.start) < 1e-9, "\(line.column).\(line.number)")
        }
        #expect(abs(Inscription.start(of: Inscription.columnTwo) - Inscription.end(of: Inscription.columnOne) - 0.6) < 1e-9)
    }

    /// Every line keeps the average pitch, 3.0 mm [IAM2016 §3.2], unless it is too long for its
    /// column: then it fills the column exactly, and is no tighter than 2.65 mm (chosen: col. ii's
    /// line 9 runs at about 2.8 mm on Fragment C [IAM2016 Figs. 3.7, 3.10], and the edition gives
    /// no lower bound).
    @Test func longLinesAreNarrowedToFitTheirColumn() {
        var narrowed: [String] = []
        for line in Inscription.placedLines where line.pitch != Inscription.letterPitch {
            let column = Inscription.columns.first { $0.name == line.column }!
            narrowed.append("\(line.column).\(line.number)")
            #expect(abs(line.start + Double(Inscription.letters(of: line).count) * line.pitch - Inscription.end(of: column)) < 1e-9)
            #expect(line.pitch < Inscription.letterPitch && line.pitch > 2.65, "\(line.column).\(line.number) at \(line.pitch)")
        }
        #expect(narrowed == ["i.3", "ii.3", "ii.5", "ii.6", "ii.9", "ii.10", "ii.11", "iii.3", "iii.4", "iii.5", "iii.6", "iv.1"])
    }

    // MARK: The zodiac's index letters

    /// The 13 surviving letters, each in its degree: Ψ and Ω in Virgo's 19th and 21st, Α to Δ in
    /// Libra's 1st, 11th, 14th and 16th, Ε to Θ in Scorpio's 1st, 4th, 17th and 22nd, Ι to Λ in
    /// Sagittarius's 1st, 3rd and 7th [IAM2016 §3.4]; each the middle of the degree clockwise of
    /// its graduation.
    @Test func indexLettersStandInTheirDegrees() {
        let expected: [(String, Double)] = [("Ψ", 168.5), ("Ω", 170.5), ("Α", 180.5), ("Β", 190.5), ("Γ", 193.5), ("Δ", 195.5),
                                            ("Ε", 210.5), ("Ζ", 213.5), ("Η", 226.5), ("Θ", 231.5), ("Ι", 240.5), ("Κ", 242.5),
                                            ("Λ", 246.5)]  // [IAM2016 §3.4]
        let drawn = Inscription.indexLettering(strokeWidth: Self.strokeWidth)
        #expect(drawn.map(\.text) == expected.map(\.0))
        for (letter, (_, longitude)) in zip(drawn, expected) {
            let direction = FrontLayout.direction(ofLongitude: Fraction(0)).doubleValue + longitude
            #expect(abs(letter.upDegrees - direction) < 1e-9 && letter.arcCenter == PlanePoint.origin && !letter.readFromBack)
        }
    }

    /// Each index letter lies between its degree's two strokes, clear of their engraved edges, and
    /// in the strokes' band: clear of the groove at their inner ends, of the boundary with the
    /// calendar ring, and so of the signs' names inside the groove.
    @Test func indexLettersFitBetweenTheStrokes() {
        let inner = FrontDialLayout.boundary - FrontDialLayout.strokeLength, outer = FrontDialLayout.boundary
        let groove = Self.strokeWidth / 2
        for letter in Inscription.indexLettering(strokeWidth: Self.strokeWidth) {
            let degree = letter.upDegrees.truncatingRemainder(dividingBy: 360).rounded(.down)
            for p in points(letter) {
                let r = p.distance(to: PlanePoint.origin)
                #expect(r > inner + groove && r < outer, "\(letter.text) at radius \(r)")
                // The stroke's engraved edge, in degrees at this radius, on each side.
                let half = groove / r * 180 / .pi
                let direction = (atan2(p.x, p.y) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
                #expect(direction > degree + half && direction < degree + 1 - half, "\(letter.text) across a stroke at \(direction)°")
            }
        }
        let names = FrontDialLayout.signLettering().flatMap(points).map { $0.distance(to: PlanePoint.origin) }
        #expect(names.max()! < inner)
    }
}
