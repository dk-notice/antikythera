import Foundation
@testable import Mechanism
import Testing
@testable import Geometry

/// The Back Plate Inscription (`BackPlateInscription`): that it shows what survives of IJ2019's
/// reading (the index rows IAM2016's), each letter in its place; that its index rows name glyphs the Saros dial draws; and
/// that its letters stay on the plate, clear of the dials and of each other.
@Suite struct BackPlateInscriptionTests {
    typealias Inscription = BackPlateInscription

    /// Every point of a letter's outline as drawn, and of the bar over it: its ends and its
    /// stroke's edges, half the stroke above and below.
    func points(_ letter: Lettering) -> [PlanePoint] {
        let outline = LetteringShape.outlines(of: letter).flatMap { [$0.outer] + $0.holes }.flatMap { $0 }.map { PlanePoint(x: $0.x, y: $0.y) }
        guard letter.barred, let bar = LetteringShape.bar(over: letter) else { return outline }
        let half = letter.height * LetteringShape.barWidth / 2
        return outline + bar.flatMap { [PlanePoint(x: $0.x, y: $0.y + half), PlanePoint(x: $0.x, y: $0.y - half)] }
    }

    /// Every letter the edition names, surviving and restored: in Greek letter by letter, in
    /// English a line of IJ2019's translation for each ordinary line and the index rows' Greek
    /// letters (step 27i).
    func lettering(_ language: LetteringLanguage) -> [Lettering] {
        switch language {
        case .greek: Inscription.lettering(drawing: \.isNamed)
        case .english: english
        }
    }

    var english: [Lettering] { Inscription.englishLettering { LetteringShape.inkExtent(of: $0, height: $1) } }

    /// The letters read on the plate, line by line, as IJ2019 prints them (outside its square
    /// brackets, dotted letters included; where it corrects the engraver, the plate's letters),
    /// accents and spaces taken out [IJ2019 pp.476–483]; the index rows (4, 9, 18, 29, 36) as
    /// IAM2016 prints them [IAM2016 §4.4 vi]. Numbered as IAM2016 numbers the lines.
    @Test func eachLineShowsWhatSurvives() {
        let read: [Int: String] = [
            1: "ΗΓΟΥ", 2: "ΙΚΡΑΙΤ", 3: "ΑΙΝΟΝ", 4: "Ω", 5: "ΑΠΟΒΟΠΕΡΙΙΣΤΑΝΤΑ", 6: "ΔΕΚΑΙΑΛΗΓΟΥΣΙΠΡ",
            7: "ΛΙΒΑΜΕΣΑΙΤΟΔΕΧΡΩ", 8: "ΜΑΜΕΛΑΝ", 9: "ΑΝΒΦ", 10: "ΑΠΟΘΡΑΙΚΙΑΣΠΕ", 11: "ΙΣΤΑΝΤΑΙΔΕΚ",
            12: "ΚΑΤΑΛΗΓΟ", 13: "ΠΡΟΣΑΠΗΛ", 14: "ΩΤΗΝΜΕ", 15: "ΛΗΝΤΟΔΕ", 16: "ΧΡΩΜΑ", 17: "ΠΥΡΡΟΝ",
            18: "ΖΘΣΧ", 19: "Α", 20: "ΦΥ", 21: "ΡΙΙΣΤ", 22: "ΤΑΙΔΕ", 23: "ΝΟΤΟΝΚΑ", 24: "ΚΑΤΑΛΗΓΟΥ",
            25: "ΣΙΝΠΡΟΣΑΠ", 26: "ΛΙΩΤΗΝΜΕ", 27: "ΣΑΙΤΟΔΕΧΡΩ", 28: "ΜΑΜΕΛΑΝ", 29: "2ΠΚΖΦ",
            30: "ΑΠΟΝΟΤΟΥΠΕΡΙ", 31: "ΙΣΤΑΝΤΑΙΔΕΚΑΙ", 32: "ΚΑΤΑΛΗΓΟΥΣΙΝ", 33: "ΠΡΟΣΑΠΗΛΙΩΤΗΝ",
            34: "ΜΙΚΡΑΙΤΟΔΕΧΡΩΜΑ", 35: "ΜΕΛΑΝ", 36: "ΤΗΘΡΨ",
        ]  // [IJ2019 pp.476–483]; index rows [IAM2016 §4.4 vi]
        #expect(Inscription.lines.count == 37)
        for number in 1...36 {
            #expect(Inscription.survivingText(ofLine: number) == read[number], "line \(number)")
        }
        #expect(Inscription.survivingText(ofLine: 0).isEmpty)
        // Bars only where the edition reads one: Θ in 18, Π in 29, Η and Ρ in 36.
        let barred = (0...36).flatMap { n in Inscription.letters(ofLine: n).filter(\.barred).map { "\(n)\($0.character)" } }
        #expect(barred == ["18Θ", "29Π", "36Η", "36Ρ"])
    }

    /// Each surviving letter is drawn once, in its line's place: the letters of a line in order,
    /// their spacing the line's pitch times their places apart, so a lost stretch is left as wide
    /// as the letters the editors restore there.
    /// With the restored letters too (the evidence view, step 27e), they and the surviving ones
    /// fill every place the edition reads or restores, at the same spacing.
    @Test(arguments: [false, true]) func eachLetterStandsInItsPlace(withRestored: Bool) {
        let pick: (InscriptionLetter) -> Bool = withRestored ? \.isNamed : \.survives
        let drawn = Inscription.lettering(drawing: pick)
        var k = 0
        for line in Inscription.placedLines {
            let letters = Inscription.letters(ofLine: line.number).filter(pick)
            let mine = drawn[k..<(k + letters.count)]
            k += letters.count
            #expect(mine.map(\.text).joined() == String(letters.map(\.engraved)), "line \(line.number)")
            for (a, b) in zip(zip(letters, mine), zip(letters, mine).dropFirst()) {
                // Seen from the back the line runs right: towards smaller x.
                let apart = a.1.center.x - b.1.center.x
                #expect(abs(apart - Double(b.0.place - a.0.place) * line.pitch) < 1e-9, "line \(line.number)")
                #expect(a.1.center.y == b.1.center.y && a.1.upDegrees == 0)
            }
        }
        #expect(k == drawn.count)
        #expect(Inscription.placedLines.map(\.number) == Array(0...36))
    }

    /// The index rows name only glyphs that predict a solar eclipse on the dial (the extant
    /// paragraphs describe solar eclipses [IAM2016 §4.9; F2014 Table S1]), each glyph once. A
    /// barred letter names the second alphabet; a letter read without a bar may name either, as
    /// a bar can be worn away (the edition reads none over Ζ and Φ in line 29, though Ζ and Φ of
    /// the first alphabet are in lines 18 and 9). The special symbol names the glyph after Ω2.
    @Test func indexRowsNameSolarGlyphsTheDialDraws() {
        let solar = Set(EclipseGlyphs.all.filter(\.isSolar).map(\.index))
        let letters = Inscription.indexRows.flatMap { Inscription.letters(ofLine: $0).filter(\.survives) }
        let choices = letters.map { letter -> [String] in
            let c = String(letter.character)
            let names = c == "2" ? ["2"] : letter.barred ? [c + "2"] : [c + "1", c + "2"]
            return names.filter(solar.contains)
        }
        for (letter, names) in zip(letters, choices) {
            #expect(!names.isEmpty, "\(letter.character)\(letter.barred ? " barred" : "") names no solar glyph")
        }
        // Each letter its own glyph: a matching found by trying each letter's choices in turn.
        func match(_ i: Int, _ used: Set<String>) -> Bool {
            i == choices.count || choices[i].contains { !used.contains($0) && match(i + 1, used.union([$0])) }
        }
        #expect(match(0, []))
        #expect(letters.count == 19)  // 21 until line 29's Λ and Ξ were left out (step 27g)
    }

    /// Every letter lies on the plate, `margin` inside its edge, and outside both spirals' outer
    /// scale by the same margin; the first block lies between the two dials' centers, beside
    /// where they meet, and the second below the Saros dial's center, in the lower right corner
    /// seen from the back (x < 0) [IJ2019 p.470].
    /// In English too (step 27i), its lines whole.
    @Test(arguments: LetteringLanguage.allCases) func everyLetterIsOnThePlateClearOfTheDials(language: LetteringLanguage) {
        let plate = BackLayout.plate, margin = Inscription.margin - 1e-6
        for letter in lettering(language) {
            for p in points(letter) {
                #expect(p.x >= plate.minX + margin && p.x < 0 && p.y >= plate.minY + margin && p.y <= plate.maxY - margin,
                        "\(letter.text) at \(p)")
                for spiral in [BackDialLayout.metonic, BackDialLayout.saros] {
                    let dx = -(p.x - spiral.center.x), dy = p.y - spiral.center.y  // seen from the back
                    var degrees = (atan2(dx, dy) * 180 / .pi - spiral.start).truncatingRemainder(dividingBy: 360)
                    if degrees < 0 { degrees += 360 }
                    let edge = spiral.scaleOuterRadius(degreesPastStart: 360 * Double(spiral.turns - 1) + degrees)
                    #expect(p.distance(to: spiral.center) >= edge + margin, "\(letter.text) inside the \(spiral.name) dial at \(p)")
                }
            }
        }
        let g = BackLayout.axis("g").position.y, n = BackLayout.axis("n").position.y
        for line in Inscription.placedLines {
            #expect(line.number <= 18 ? (g...n).contains(line.y) : line.y < g, "line \(line.number)")
        }
    }

    /// No two letters touch: their outlines' boxes are apart. In English, no two lines (step 27i).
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

    /// Each index letter's bar sits just over its own letter, nearer it than the line above, so it
    /// doesn't read as underlining that line (step 27g, the method of the Front Cover's bar test
    /// until its bars went in step 29).
    @Test func barsSitOverTheirOwnLetters() throws {
        let letters = Inscription.lettering(drawing: \.isNamed)
        func outline(_ letter: Lettering) -> [Double] {
            LetteringShape.outlines(of: letter).flatMap { [$0.outer] + $0.holes }.flatMap { $0 }.map(\.y)
        }
        let half = Inscription.letterHeight * LetteringShape.barWidth / 2
        func line(of letter: Lettering) -> Int {
            Inscription.placedLines.first { abs($0.y - letter.center.y) < 1e-9 }!.number
        }
        let barred = letters.filter(\.barred)
        #expect(barred.count == 4)
        for letter in barred {
            let bar = try #require(LetteringShape.bar(over: letter))
            let y = bar[0].y, top = try #require(outline(letter).max())
            // The line above: the nearest line higher up, its letters overlapping the bar's span.
            let span = min(bar[0].x, bar[1].x)...max(bar[0].x, bar[1].x)
            let above = letters.filter { $0.center.y > letter.center.y + 1 && $0.center.y < letter.center.y + 4 }
                .filter { span.overlaps(($0.center.x - Inscription.letterPitch)...($0.center.x + Inscription.letterPitch)) }
            // Where the line above is short (over line 36's Η̄ and Ρ̄), a capital where its letters would be.
            let spacing = Inscription.lineSpacing(of: Inscription.blocks.first { $0.contains(line(of: letter)) }!).spacing
            let bottom = above.flatMap(outline).min() ?? letter.center.y + spacing - Inscription.letterHeight / 2
            let own = y - half - top, gap = bottom - (y + half)
            #expect(own > 0.02 && own <= gap / 2,
                    "\(letter.text) at \(letter.center): the bar \(own) mm over its letter, \(gap) mm under the line above")
        }
    }

    /// The band a barred row keeps clear of the dials reaches the top of its bars as drawn:
    /// `BackPlateInscription.barTop(ofLine:)` (Mechanism) repeats the bar's proportions, which are
    /// Geometry's (`LetteringShape.bar(over:)`), so a change to the bar there that left `barTop(ofLine:)`
    /// short would bring a bar within the margin of a dial with nothing else failing (step 37).
    @Test func theDialsClearanceBandReachesTheBarsTops() throws {
        let barred = Inscription.lettering(drawing: \.isNamed).filter(\.barred)
        #expect(!barred.isEmpty)
        for letter in barred {
            let bar = try #require(LetteringShape.bar(over: letter))
            let top = bar.map(\.y).max()! + letter.height * LetteringShape.barWidth / 2 - letter.center.y
            // The upper block (Fragment A) stands above the Saros dial's center, the lower (F) below.
            let band = Inscription.barTop(ofLine: Inscription.blocks[letter.center.y > 0 ? 0 : 1].lowerBound)
            #expect(top <= band + 1e-9, "\(letter.text): the bar's top \(top) mm over the line's middle, the band \(band)")
        }
    }

    /// The lines are evenly spaced within each block, at its spacing fitted to the drawing, and their letters the
    /// measured 2.1 mm or less where the space is narrow, but never below 0.7 of it: the measured
    /// spread is ±15% [IAM2016 §4.4 vi], and lines 20 to 25, where the Saros dial comes nearest the
    /// plate's edge, need about 0.75: this model's spiral is about 2 mm larger in radius than the
    /// one Iversen draws (72.25 mm, chosen within IAM2016's 73 ± 2 so the two spirals' ends meet,
    /// against 70.4 on [IJ2019 Fig. 1]), not its last strip, which the drawing has as wide as the
    /// others (measured, step 37). The first lines of
    /// paragraphs stand out to the left of the line after them.
    @Test func linesKeepTheMeasuredSpacing() {
        let lines = Inscription.placedLines
        for (a, b) in zip(lines, lines.dropFirst()) where a.number != 18 {
            let block = Inscription.blocks.first { $0.contains(a.number) }!
            #expect(abs(a.y - b.y - Double(b.number - a.number) * Inscription.lineSpacing(of: block).spacing) < 1e-9, "lines \(a.number), \(b.number)")
        }
        // Each block's spacing within what was measured: the drawing's 2.3 mm on Fragment A up to
        // the edition's mean, 3.0 mm [IJ2019 Fig. 1; IAM2016 §4.4 vi].
        for block in Inscription.blocks {
            let spacing = Inscription.lineSpacing(of: block).spacing
            #expect(spacing >= 2.3 && spacing <= 3.0, "lines \(block): \(spacing) mm")
        }
        for line in lines {
            #expect(line.pitch <= Inscription.letterPitch && line.pitch >= 0.7 * Inscription.letterPitch, "line \(line.number): \(line.pitch) mm")
        }
        for (a, b) in zip(lines, lines.dropFirst()) where Inscription.ecthesis.contains(a.number) {
            #expect(a.start > b.start, "line \(a.number)")
        }
    }

    /// The lines stand where Iversen's drawing puts them [IJ2019 Fig. 1]: each block evenly
    /// spaced, fitted to its drawn lines (their distances from the drawn heights add up to
    /// nothing), so no line is more than 1.5 mm from its drawn height, line 0 included, which has
    /// no letters drawn, only room left for it (step 27g); and each line starts where it is
    /// drawn, unless the dials hold it off (it starts at their margin) or a paragraph's first
    /// line moves for its standing out (towards the dial, or the line after it away).
    @Test func linesStandWhereTheDrawingPutsThem() {
        let g = BackLayout.axis("g").position, lines = Inscription.placedLines, edge = Inscription.DialEdge()
        let byNumber = Dictionary(uniqueKeysWithValues: lines.map { ($0.number, $0) })
        for block in Inscription.blocks {
            let off = block.filter { !Inscription.notDrawn.contains($0) }.map { byNumber[$0]!.y - g.y - Inscription.drawn[$0]!.y }
            #expect(abs(off.reduce(0, +)) < 1e-9, "lines \(block)")
        }
        for (index, line) in lines.enumerated() {
            let drawn = Inscription.drawn[line.number]!
            #expect(abs(line.y - g.y - drawn.y) <= 1.5, "line \(line.number): \(line.y - g.y) against \(drawn.y)")
            let atDrawn = abs(line.start - g.x - drawn.start) < 1e-9
            let atDial = Inscription.nearestStart(of: line.number, y: line.y, edge: edge).map { abs(line.start - $0) < 1e-9 } ?? false
            // Pushed out just far enough to stand a whole letter, or half a letter, past the
            // paragraph's first line above it.
            let afterParagraphStart = index > 0 && Inscription.ecthesis.contains(lines[index - 1].number)
                && [1.0, 0.5].contains { abs(line.start - (lines[index - 1].start - $0 * Inscription.ecthesisDepth)) < 1e-9 }
            // A paragraph's first line moved towards the dial: to its margin, or a letter past the next.
            let movedToStandOut = Inscription.ecthesis.contains(line.number) && line.start > g.x + drawn.start
                && (atDial || (index + 1 < lines.count && abs(line.start - lines[index + 1].start - Inscription.ecthesisDepth) < 1e-9))
            #expect(atDrawn || (line.start < g.x + drawn.start && (atDial || afterParagraphStart)) || movedToStandOut,
                    "line \(line.number) starts at \(line.start - g.x), drawn at \(drawn.start)")
        }
    }

    /// Each English line starts where its Greek line's first letter stands (`firstLetterInset`
    /// inside its place) and runs towards the plate's edge, in the place of its Greek line; each
    /// index row stays Greek, in the places `lettering` gives its letters (step 27i).
    @Test func englishLinesStartWhereTheGreekDo() {
        let english = english
        let placed = Dictionary(uniqueKeysWithValues: Inscription.placedLines.map { ($0.number, $0) })
        let englishLines = english.filter { $0.language == .english }
        #expect(englishLines.count == Inscription.english.count)
        for (number, line) in zip(Inscription.english.keys.sorted(), englishLines) {
            let xs = LetteringShape.outlines(of: line).flatMap(\.outer).map(\.x)
            let start = placed[number]!.start - Inscription.firstLetterInset
            #expect(abs(xs.max()! - start) < 1e-6, "line \(number): its ink starts at \(xs.max()!), not \(start)")
            #expect(abs(line.center.y - placed[number]!.y) < 1e-9 && line.upDegrees == 0, "line \(number)")
        }
        let index = english.filter { $0.language == .greek }
        #expect(index.map(\.text) == Inscription.lettering(drawing: \.isNamed)
            .filter { l in Inscription.indexRows.contains { abs(placed[$0]!.y - l.center.y) < 1e-9 } }.map(\.text))
    }

    /// No English line squeezed below `EnglishLettering.squeezeFloor` (0.7, the dials' English floor) of the
    /// font's own width, nor drawn below 85% of the Greek's 1.6 mm. Today every line is 1.6 mm
    /// tall; the most squeezed, line 7 (THE SOUTHWEST; MEDIUM-(SIZED); AND THE CO-), to 71%
    /// (step 27i).
    @Test func englishLinesStayReadable() {
        for line in english where line.language == .english {
            let natural = LetteringShape.inkExtent(of: line.text, height: line.height)
            let squeeze = (line.maxWidth ?? .infinity) / (natural.upperBound - natural.lowerBound)
            #expect(min(1, squeeze) >= EnglishLettering.squeezeFloor - 1e-9, "\(line.text): squeezed to \(squeeze)")
            #expect(line.height >= 0.85 * Inscription.letterHeight, "\(line.text): \(line.height) mm")
        }
    }
}
