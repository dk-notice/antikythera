import Foundation
@testable import Mechanism
import Testing
@testable import Geometry

/// The Back Cover Inscription (`BackCoverInscription`): that it shows what survives of IAM2016's
/// reading, each letter in its place at the measured spacing, read from the front; and that its
/// letters stay on the cover's inside face, clear of its catches and of each other.
@Suite struct BackCoverInscriptionTests {
    typealias Inscription = BackCoverInscription

    /// Every point of a letter's outline as drawn, and of the bar over it.
    func points(_ letter: Lettering) -> [PlanePoint] {
        let outline = LetteringShape.outlines(of: letter).flatMap { [$0.outer] + $0.holes }.flatMap { $0 }.map { PlanePoint(x: $0.x, y: $0.y) }
        guard letter.barred, let bar = LetteringShape.bar(over: letter) else { return outline }
        let half = letter.height * LetteringShape.barWidth / 2
        return outline + bar.flatMap { [PlanePoint(x: $0.x, y: $0.y + half), PlanePoint(x: $0.x, y: $0.y - half)] }
    }

    /// Every letter the edition names, read and restored: in Greek letter by letter, in English a
    /// line of IAM2016's translation for each line it translates and the Greek letters of those
    /// it doesn't (step 27j).
    func lettering(_ language: LetteringLanguage) -> [Lettering] {
        switch language {
        case .greek: Inscription.lettering(drawing: \.isNamed)
        case .english: Inscription.englishLettering { LetteringShape.inkExtent(of: $0, height: $1) }
        }
    }

    /// The letters read on the plate, line by line, as IAM2016 prints them (outside its square
    /// brackets, dotted letters and letters read on the 1918 photograph included), accents and
    /// spaces taken out, typed again from the edition [IAM2016 §5.4].
    @Test func eachLineShowsWhatSurvives() {
        let one = ["", "ΤΑΥΤΗΝΔ", "ΔΕΙΔΥΠΟΛΑΒ", "ΥΠΟΔΕΤΟΝΤΩ", "ΔΟΙΚΑ", "ΕΗΙΣΠ", "ΠΡΟΣ", "ΟΜΘΕ", "ΝΗΡΜΟΣ",
                   "ΕΠΑΚΡΟΥΔ", "ΩΣΜΕΝΩΝ", "ΕΜΕΛΑΝΟΤ", "ΛΩΝΓΕΓ", "ΕΔΥΠΟΛΑΒΕΙ", "ΟΘΕΤΟΣΦΑΙΡΙΟΝΦΕΡΕ",
                   "ΠΡΟΕΧΟΝΑΥΤΟΥΓΝΩΜΟΝΙΟΝΣ", "ΦΕΡΕΙΩΝΗΜΕΝΕΧΟΜΕΝΗΤΩΙΤΗΣ", "ΤΟΣΤΟΔΕΔΙΑΥΤΟΥΦΕΡΟΜΕΝ",
                   "ΤΗΣΑΦΡΟΔΙΤΗΦΩΣΦΟΡΟΥ", "ΤΟΥΣΦΟΡΟΥΠΕΡΙΦΕΡΕΙΑΝ", "ΓΝΩΜΩΚΕΙΤΑΙΧΡΥΣΟΥΝΣΦΑΙΡΙΟΝ",
                   "ΗΛΙΑΚΤΙΝΥΠΕΡΔΕΤΟΝΗΛΙΟΝΕΣΤΙΝΚΥ", "ΥΑΡΕΩΣΠΥΡΟΕΝΤΟΣΤΟΔΕΔΙΑΠΟΡΕ", "ΕΘΟΝΤΟΣΤΟΔΕΔΙΑΠΟΡΕΥΟΜΕΝΟΝ",
                   "ΙΝΟΝΤΟΣΚΥΚΛΟΣΤΟΔΕΣΦΑΙΡΙΟΝΦΛ", "ΕΡΑΔΕΤΟΥΚΟΣΜΟΥΚΕΙΤΑΙ", "ΜΕΝΣΤΟΙΧΕΙΑΠΑΡΑΚΕΙΜ",
                   "ΑΥΤΑΤΑΙΣΑΣΠΙΔ", "ΠΡΟΕΙΡΗΜΕΝΑ", "ΑΣΠ"]  // [IAM2016 §5.4], Part I lines 1–30
        let two = ["ΛΟΣ", "ΑΠΟΤΩΝΔΙΑΙΡΕΣΕ", "ΝΟΛΗΤΗΙΕΛΙΚΙΤΜΗΜΑΤΑΣΛΕ", "ΤΑΙΔΕΚΑΙΑΙΕΞΑΙΡΕΣΙΜΟΙΗΜΕΡΑΙΚΑ",
                   "ΧΟΝΣΤΗΜΑΤΙΑΔΥΟΠΕΡΙΤΥΜΠΑΝΙ", "ΑΠΡΟΕΙΡΗΜΕΝΑΣΤΗΜΑΤΙΑΤΡΗΜΑ", "ΑΤΩΝΤΡΗΜΑΤΩΝΔΙΕΛΚΕΣΘΑΙ",
                   "ΟΜΟΙΩΣΤΟΙΣΠΡΩ", "ΦΥΕΣΠΟΙΗΣΤΥΜΠ", "ΚΑΙΣΥΜΦΥΕ", "ΑΣΤΗΜΑΤΙΑ", "ΣΑΓΕΣ", "ΡΟΥΘΟΔΟΥΗ",
                   "ΤΗΝΕΝΑΝΤΙΑΝΕ", "ΠΕΡΟΝΗΝΟΘΕΝΕΞΗΛΚΥΣ", "ΤΗΣΠΡΩΤΗΣΧΩΡΑΣΜ", "ΜΟΝΙΑΔΥΟΩΝΤΑΑΚΡΑΦΕ",
                   "ΤΕΣΣΑΡΑΔΗΛΟΙΔΟΜΕΝΤΗ", "ΣΤΗΝΤΗΣΟϚLΙΘLΤΟΥ", "ΜΟΣΕΙΣΙΣΑΣΚΓΣΥΝΤΕΣ", "ΤΕΑΟΣΔΙΑΙΡΕΘΗΗΟΛΗ",
                   "ΜΟΝΟΙΕΓΛΕΙΠΤΙΚΟΙΧΡ", "ΟΜΟΣΤΟΙΣΕΠΙΤΗΣΕ", "ΑΚΡΟΝΦΕΡΕΤΑΙΚ", "ΜΕΝΤΥΠ"]  // [IAM2016 §5.4], Part II lines 1–25
        func surviving(_ line: String) -> String {
            String(InscriptionLetter.places(in: line).filter(\.survives).map(\.character))
        }
        #expect(Inscription.partOne.lines.map(surviving) == one)
        #expect(Inscription.partTwo.lines.map(surviving) == two)
        // Bars only over the numeral 235's σλ, in Part II line 3.
        let barred = Inscription.placedLines.flatMap { line in
            Inscription.letters(of: line).filter(\.barred).map { "\(line.part).\(line.number)\($0.character)" }
        }
        #expect(barred == ["II.3Σ", "II.3Λ"])
    }

    /// Each surviving letter is drawn once, in its line's place: the letters of a line in order,
    /// their spacing the measured pitch times their places apart, read from the front (running
    /// towards larger x) with their tops up.
    /// With the restored letters too (step 27e), every place the edition reads or restores.
    @Test(arguments: [false, true]) func eachLetterStandsInItsPlace(withRestored: Bool) {
        let pick: (InscriptionLetter) -> Bool = withRestored ? \.isNamed : \.survives
        let drawn = Inscription.lettering(drawing: pick)
        var k = 0
        for line in Inscription.placedLines {
            let letters = Inscription.letters(of: line).filter(pick)
            let mine = drawn[k..<(k + letters.count)]
            k += letters.count
            for (letter, lettering) in zip(letters, mine) {
                // Θ is drawn in this engraver's oval form (step 27c).
                let character = letter.engraved == "Θ" ? Lettering.ovalTheta : letter.engraved
                #expect(lettering.text == String(character) && lettering.barred == letter.barred)
                #expect(abs(lettering.center.x - (line.start + (Double(letter.place) + 0.5) * Inscription.letterPitch)) < 1e-9,
                        "\(line.part).\(line.number)")
                #expect(lettering.center.y == line.y && lettering.upDegrees == 0 && !lettering.readFromBack)
            }
        }
        #expect(k == drawn.count)
        #expect(Inscription.placedLines.count == 55)
    }

    /// Every letter has an outline in the font, the stigma Ϛ and the year sign L included, so
    /// none is silently left out.
    @Test func everyLetterIsDrawn() {
        for letter in Inscription.lettering(drawing: \.isNamed) {
            #expect(!LetteringShape.outlines(of: letter).isEmpty, "\(letter.text) has no outline")
        }
    }

    /// Read from the front: Γ's bar, at the top, reaches right of its stem, towards larger x. Read
    /// from the back it would reach the other way.
    @Test func lettersReadFromTheFront() throws {
        let gamma = try #require(Inscription.lettering().first { $0.text == "Γ" })
        let ps = points(gamma)
        let top = ps.map(\.y).max()!, bottom = ps.map(\.y).min()!, band = (top - bottom) * 0.2
        let topX = ps.filter { $0.y > top - band }.map(\.x), bottomX = ps.filter { $0.y < bottom + band }.map(\.x)
        #expect(topX.max()! > bottomX.max()! + gamma.height * 0.2)
    }

    /// Every letter lies on the cover, its ink at least the margin in from the cover's left edge
    /// and inside its other edges, and clear of the cover's catches by the engraving's clearance.
    /// In English too (step 27j).
    @Test(arguments: LetteringLanguage.allCases) func everyLetterIsOnTheCoverClearOfItsCatches(language: LetteringLanguage) {
        let cover = Case.backCover, clear = BackDialLayout.engravingClearance
        let catches = Case.backCoverCatches.map { c -> (ClosedRange<Double>, ClosedRange<Double>) in
            let ps = CaseShape.backCoverCatch(c).positions
            return ((Double(ps.map(\.x).min()!) - clear)...(Double(ps.map(\.x).max()!) + clear),
                    (Double(ps.map(\.y).min()!) - clear)...(Double(ps.map(\.y).max()!) + clear))
        }
        for letter in lettering(language) {
            for p in points(letter) {
                #expect(p.x >= cover.minX + Inscription.margin - 1e-9 && p.x <= cover.maxX - clear
                        && p.y >= cover.minY + clear && p.y <= cover.maxY - clear, "\(letter.text) at \(p)")
                #expect(!catches.contains { $0.0.contains(p.x) && $0.1.contains(p.y) }, "\(letter.text) on a catch at \(p)")
            }
        }
    }

    /// No two letters touch: their outlines' boxes are apart. In English, no two lines (step 27j).
    @Test(arguments: LetteringLanguage.allCases) func lettersDontTouch(language: LetteringLanguage) {
        let boxes = lettering(language).map { letter -> (String, ClosedRange<Double>, ClosedRange<Double>) in
            let ps = points(letter)
            return (letter.text, ps.map(\.x).min()!...ps.map(\.x).max()!, ps.map(\.y).min()!...ps.map(\.y).max()!)
        }
        for i in boxes.indices {
            for j in boxes.indices where j > i {
                #expect(!(boxes[i].1.overlaps(boxes[j].1) && boxes[i].2.overlaps(boxes[j].2)), "\(boxes[i].0) and \(boxes[j].0)")
            }
        }
    }

    /// The lines keep the measured spacing, 3.5 mm in Part I and 3.7 mm in Part II [IAM2016 §5.2],
    /// Part I running straight on above Part II; all start at the margin; and the middle of Part
    /// II's lines read on Fragment A is level with the Exeligmos dial's center, as those lines lie
    /// over it [F2008-SI Fig. 24].
    @Test func linesKeepTheMeasuredSpacing() {
        let lines = Inscription.placedLines
        for (a, b) in zip(lines, lines.dropFirst()) {
            let spacing = a.part == "I" ? 3.5 : 3.7
            #expect(abs(a.y - b.y - spacing) < 1e-9, "\(a.part).\(a.number) to \(b.part).\(b.number)")
        }
        #expect(lines.allSatisfy { $0.start == Case.backCover.minX + Inscription.margin })
        let onA = lines.filter { $0.part == "II" && Inscription.fragmentALines.contains($0.number) }
        #expect(abs((onA.first!.y + onA.last!.y) / 2 - BackLayout.axis("i").position.y) < 1e-9)
    }
}
