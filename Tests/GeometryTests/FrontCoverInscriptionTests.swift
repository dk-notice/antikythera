import Foundation
@testable import Mechanism
import Testing
@testable import Geometry

/// The Front Cover Inscription (`FrontCoverInscription`): that it shows what survives of IAM2016's
/// reading, each letter in its place at the measured spacing, read from the front; that the lines
/// stand where they were measured and fill the cover as the 2021 model has it; and that the
/// letters stay on the cover, clear of each other.
@Suite struct FrontCoverInscriptionTests {
    typealias Inscription = FrontCoverInscription

    /// Every point of a letter's outline as drawn, and of the bar over it.
    func points(_ letter: Lettering) -> [PlanePoint] {
        let outline = LetteringShape.outlines(of: letter).flatMap { [$0.outer] + $0.holes }.flatMap { $0 }.map { PlanePoint(x: $0.x, y: $0.y) }
        guard letter.barred, let bar = LetteringShape.bar(over: letter) else { return outline }
        let half = letter.height * LetteringShape.barWidth / 2
        return outline + bar.flatMap { [PlanePoint(x: $0.x, y: $0.y + half), PlanePoint(x: $0.x, y: $0.y - half)] }
    }

    /// The letters read on the plate, line by line, as IAM2016 prints them (outside its square
    /// brackets, dotted letters included), accents, spaces and traces taken out, taken again from
    /// the edition separately from the typed lines [IAM2016 §6.4].
    @Test func eachLineShowsWhatSurvives() {
        let read = ["ΠΟΜΕΝΟΣ", "ΤΟΥΑΠΟΣΤΗΜ", "ΟΝΕΞΑΡΧΗΣΠ", "ΣΕΙΣΔΕΑΕΠΟΜΕΝΑΟΔΕΦΩ", "ΖΩΙΔΟΥΕΝΔΕΙΣΟΙΣΥΞΒLΑΠΟΚΑΤΑΣΤΑΣ",
                    "ΥΣΥΞΒΕΚΑΣΤΗΝΔΑΠΟΚΑΤΑΣΤΑΣΙΝΕΝΗΜΕΡΑΙΣΦ", "ΝΑΣΚΑΙΑΠΟΜΕΝΗΣΠΡΟΣΤΟΝΗΛΙΟΝΣΥΝΟΔΟΥΥΠΟΛΕ",
                    "ΝΑΠΟΣΤΗΜΑΕΝΗΜΕΡΑΙΣΣΚΔΠΡΟΣΑΓΕΙΔΕΠΡΟΣΤΟΝΗΛ", "ΑΓΙΝΕΤΑΙΕΠΙΤΟΝΣΠΕΡΙΝΟΝΣΤΗΡΙΓΜΟΝΑΠΕΧΩΝΑΠΟΤΟ",
                    "ΟΣΑΓΕΙΠΡΟΣΤΟΝΗΛΙΟΝΕΚΠΡΟΗΓΗΣΕΩΝΚΑΙΣΥΝΟΔΟΝΑΩ", "ΕΠΙΤΟΜΕΓΙΣΤΟΝΑΠΟΣΤΗΜΑΕΝΑΛΛΑΙΣΗΜΕΡΑΙΣΞΗ",
                    "ΜΟΝΣΠΡΟΗΓΟΥΜΕΝΟΣΑΠΟΣΤΑΣΔΑΠΟΥΗΛΙΟΥΜ", "ΗΜΕΡΑΙΣΜΘΥΠΟΛΕΙΠΟΜΕΝΟΣΕΠΙΤΟΜΕΓΙΣΤΩΙΟΝΑΠΟΣΤΗ",
                    "ΣΤΗΜΑΤΟΣΠΡΟΣΑΕΠΡΟΣΤΟΟΛΕΙΠΟΜΕΝ", "ΧΗΣΤΣΟΑΕΠΙΤΕΑΣΠΠΟΣΤΣΙΝ", "ΣΤΑΤΑΙΣΒΙΩΝΤΑΤΑΣ",
                    "ΚΑΣΤΗΝΔΑΠΟΚΑΤΑΣΤΑΣΙΝΕΝΗΜΕΡΑΙΣΜΙΚ", "ΣΑΡΧΕΤΑΙΔΕΤΗΝΥΠΟΛΕΙΨΙΝΝΜΣΑΠΕΧΩ",
                    "ΕΣΠΣΤΗΡΙΓΜΟΥΚΑΙΥΠΟΛΕΙΠΕΤΑΙΜΕΧΡΙΤΗΣΕΩΙΑΣΣΤΑ", "ΑΙΣΤΜΘΗΜΕΡΑΙΣΣΥΝΟΔΟΝΠΟΙΕΙΤΑΙΤΩΙΗΛΙΩΙΜΑΣΗ",
                    "ΑΙΣΤΜΘΕΠΙΤΟΝΕΩΙΟΝΣΤΗΡΙΓΜΟΝΑΠΕΧΩΝΑΠΟΤΟΥΗΛΙΟΥΩΣ", "ΠΒΚΑΙΕΠΙΤΗΝΕΣΠΕΡΙΝΗΝΠΑΡΑΓΙΝΕΤΑΙΣΤΑΣΙΝΑΠΕΧΩΝΑΠΟ",
                    "ΔΕΗΜΕΡΑΣΗΠΑΛΙΝΕΥΠΟΛΕΙΠΕΣΘΑΙΕΝΔΕΤΩΑ", "ΝΕΣΤΑΣΙΝΟΔΕΦΑΕΘΩΝΕΝΑΠΟΚΑΤΑΣΤΑΣ",
                    "ΕΚΑΣΤΗΝΔΑΠΟΚΑΤΑΣΤΑΣΙΝΕΝΗΜΕΡΑΙΣΜΙΚΡΩΙΕΛΑΣΣ", "ΚΑΙΔΩΔΕΚΑΤΗΜΟΡΙΟΝΩΑΡΧΕΤΑΙΔΕΤΗΝΥΠΟΛΕΙΨΙΝ",
                    "ΔΙΟΝΖΑΠΟΤΟΥΕΣΠΕΡΙΝΟΥΣΤΗΡΙΓΜΟΥΚΑΙΥΠΟΛΕΙΠ", "ΕΤΩΝΕΩΣΕΝΧΡΟΝΩΙΤΑΙΣΡΛΘΗΜΕΡΑΙΣΣΥΝΟΔ",
                    "ΤΑΙΣΑΛΛΑΙΣΡΛΘΕΠΙΤΟΝΕΩΙΟΝΣΤΗΡΙΓΜΟΝΑΠΕΧ", "ΜΕΙΝΑΣΗΜΕΡΑΣΗΠΡΟΗΓΕΙΤΑΙΗΜΕΡΑΣ",
                    "ΚΑΙΠΑΛΙΜΕΙΝΑΣΤΑΣΗΗΜΕΡΑΣΠΑΛΙΝΑΡ", "ΤΩΝΡΔΗΜΕΡΑΝΓΙΝΕΤΑΙΚΑΤΑΔΙΑΜΕΤΡΟΝ",
                    "ΤΑΣΤΑΣΕΙΣΕΝΜΥΜΒΔΙΑΠΟΡΕΥΘΕΙΣΤΟΝ", "ΑΤΑΣΤΑΣΙΝΕΝ", "ΝΥΠΟΛΕΙΨΝΠΤΟΝ", "ΙΠΕΤΑΙΜΕΧΡ", "ΣΝΔΟΝΠΟΙΕΙΤ",
                    "ΗΡΙΓΜΟΝΑΠΩ", "ΗΜΕΡΑΣ", "ΙΝΑΣΗ", "ΚΑΤΑΔΙΑΜ", "ΠΟΣΤ", ""]  // [IAM2016 §6.4], lines 1–43
        #expect(Inscription.lines.map { String(InscriptionLetter.places(in: $0).filter(\.survives).map(\.character)) } == read)
        // The bars over the surviving numerals' letters, as printed.
        let barred = Inscription.lines.indices.flatMap { k in
            Inscription.letters(k + 1).filter { $0.barred && $0.survives }.map { "\(k + 1)\($0.character)" }
        }
        #expect(barred == ["5Υ", "5Ξ", "5Β", "6Υ", "6Ξ", "6Β", "6Φ", "8Σ", "8Κ", "8Δ", "11Ξ", "11Η", "13Μ", "13Θ",
                           "20Τ", "20Μ", "20Θ", "21Τ", "21Μ", "21Θ", "22Π", "22Β", "23Η", "28Ρ", "28Λ", "28Θ",
                           "29Ρ", "29Λ", "29Θ", "30Η", "31Η", "32Ρ", "32Δ", "33Υ", "33Μ", "33Β", "40Η"])
    }

    /// Each surviving letter is drawn once, in its line's place: the letters of a line in order,
    /// their places' width apart, read from the front (running towards larger x) with their tops up.
    /// With the restored letters too (step 27e), every place the edition reads or restores.
    @Test(arguments: [false, true]) func eachLetterStandsInItsPlace(withRestored: Bool) {
        let pick: (InscriptionLetter) -> Bool = withRestored ? \.isNamed : \.survives
        let drawn = Inscription.lettering(drawing: pick)
        var k = 0
        for line in Inscription.placedLines {
            let letters = Inscription.letters(line.number).filter(pick)
            let mine = drawn[k..<(k + letters.count)]
            k += letters.count
            for (letter, lettering) in zip(letters, mine) {
                #expect(lettering.text == String(letter.engraved) && lettering.barred == letter.barred)
                #expect(abs(lettering.center.x - (line.start + (Double(letter.place) + 0.5) * line.pitch)) < 1e-9, "line \(line.number)")
                #expect(lettering.center.y == line.y && lettering.upDegrees == 0 && !lettering.readFromBack)
            }
        }
        #expect(k == drawn.count)
        #expect(Inscription.placedLines.count == 43)
    }

    /// Every letter has an outline in the font, the year sign L included, so none is silently left out.
    @Test func everyLetterIsDrawn() {
        for letter in Inscription.lettering(drawing: \.isNamed) {
            #expect(!LetteringShape.outlines(of: letter).isEmpty, "\(letter.text) has no outline")
        }
    }

    /// Read from the front: Γ's bar, at the top, reaches right of its stem, towards larger x.
    @Test func lettersReadFromTheFront() throws {
        let gamma = try #require(Inscription.lettering().first { $0.text == "Γ" })
        let ps = points(gamma)
        let top = ps.map(\.y).max()!, bottom = ps.map(\.y).min()!, band = (top - bottom) * 0.2
        let topX = ps.filter { $0.y > top - band }.map(\.x), bottomX = ps.filter { $0.y < bottom + band }.map(\.x)
        #expect(topX.max()! > bottomX.max()! + gamma.height * 0.2)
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

    /// Every point of every letter and bar is on the cover's plate, the margin in from its left and
    /// right edges and inside its top and bottom ones, where the moulding's opening shows it.
    /// In English too (step 27j).
    @Test(arguments: LetteringLanguage.allCases) func everyLetterIsOnTheCover(language: LetteringLanguage) {
        let half = Case.frontCoverSide / 2
        for letter in lettering(language) {
            for p in points(letter) {
                #expect(p.x >= -half + Inscription.margin - 1e-9 && p.x <= half - Inscription.margin + 1e-9
                        && abs(p.y) < half, "\(letter.text) at \(p)")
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

    /// The lines keep the measured 2.6 mm spacing [IAM2016 §6.2]; the 49 lines' bands, six lost
    /// before line 1 [F2021-SI §2.4.2], are centered on the cover; line 33's start (its restored
    /// ἀποκα) is at the margin; and each line's first place on the plate is its measured offset
    /// from line 33's [IAM2016 Fig. 6.1].
    @Test func linesStandWhereMeasured() {
        let lines = Inscription.placedLines, half = Case.frontCoverSide / 2
        for (a, b) in zip(lines, lines.dropFirst()) {
            #expect(abs(a.y - b.y - 2.6) < 1e-9, "lines \(a.number) and \(b.number)")
        }
        // Line 1 is the plate's 7th of 49, line 43 its 49th; the 25th, line 19, on the middle.
        #expect(abs(lines[0].y - 18 * 2.6) < 1e-9 && abs(lines[18].y) < 1e-9 && abs(lines[42].y + 24 * 2.6) < 1e-9)
        #expect(abs(lines[32].start - (-half + Inscription.margin)) < 1e-9)
        // The first place on the plate: a letter read or a trace, not one the editors restore.
        func firstLetter(_ line: FrontCoverInscription.PlacedLine) -> Double {
            line.start + Double(Inscription.letters(line.number).firstIndex { !$0.character.isLowercase }!) * line.pitch
        }
        let thirtyThree = firstLetter(lines[32])
        for line in lines {
            #expect(abs(firstLetter(line) - thirtyThree - Inscription.firstLetterOffsets[line.number - 1]) < 0.05,
                    "line \(line.number)")
        }
    }

    /// A line is narrowed only where at the average pitch its last place, read, a trace or restored,
    /// would pass the right margin, and then just enough to end at it, by no more than the 10% the
    /// spacing varies [IAM2016 §6.2]: these lines, by these shares (lines 7, 9, 13 and 29 for their
    /// restored endings, step 27e; owner, 2026-12-10: kept).
    @Test func longLinesAreNarrowedToFit() {
        let right = Case.frontCoverSide / 2 - Inscription.margin
        var narrowed: [Int: Double] = [:]
        for line in Inscription.placedLines {
            let end = line.start + Double(Inscription.letters(line.number).count) * line.pitch
            if line.pitch < Inscription.letterPitch - 1e-12 {
                #expect(abs(end - right) < 1e-9, "line \(line.number)")
                #expect(line.pitch >= 0.9 * Inscription.letterPitch, "line \(line.number)")
                narrowed[line.number] = (line.pitch / Inscription.letterPitch * 1000).rounded() / 1000
            } else {
                #expect(end <= right + 1e-9, "line \(line.number)")
            }
        }
        #expect(narrowed == [7: 0.94, 9: 0.924, 13: 0.962, 15: 0.99, 16: 0.992, 29: 0.966], "\(narrowed.sorted { $0.key < $1.key })")
    }

    /// A numeral's bar reads as over its own letters, not under the line above's: each bar is
    /// clear of the tops of the letters under it, and at most half as far from them as from the
    /// lowest point of the line above (or, where that line is lost, a capital's foot there), the
    /// lines being only 0.6 mm apart [IAM2016 §6.2]. Measured on each bar as drawn, since a bar
    /// rises over a letter taller than the capitals (Aegean's Φ, owner, 2026-12-10, step 27c).
    @Test func barsSitOverTheirOwnLetters() throws {
        let letters = Inscription.lettering(drawing: \.isNamed)  // the restored bars too (step 27e)
        func outline(_ letter: Lettering) -> [Double] {
            LetteringShape.outlines(of: letter).flatMap { [$0.outer] + $0.holes }.flatMap { $0 }.map(\.y)
        }
        let half = Inscription.letterHeight * LetteringShape.barWidth / 2
        let barred = letters.filter(\.barred)
        #expect(!barred.isEmpty)
        for letter in barred {
            let bar = try #require(LetteringShape.bar(over: letter))
            let y = bar[0].y, top = try #require(outline(letter).max())
            let lineAbove = letters.filter { abs($0.center.y - letter.center.y - Inscription.lineSpacing) < 1e-6 }
            let bottom = lineAbove.flatMap(outline).min() ?? letter.center.y + Inscription.lineSpacing - Inscription.letterHeight / 2
            let own = y - half - top, above = bottom - (y + half)
            #expect(own > 0.02 && own <= above / 2,
                    "\(letter.text) at \(letter.center): the bar \(own) mm over its letter, \(above) mm under the line above")
        }
    }
}
