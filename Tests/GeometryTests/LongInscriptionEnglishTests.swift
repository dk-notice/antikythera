// The few English lines this file quotes from IAM2016's translations are CC BY-NC 4.0, not
// under the project's MIT license, as `Sources/Mechanism/IAM2016Translations.swift` says.

import Foundation
@testable import Mechanism
import Testing
@testable import Geometry

/// The Back Cover, Front Cover and Parapegma inscriptions in English (step 27j): each translated
/// line stands where its Greek starts, readable; the edition's brackets are the restored
/// letters; what it doesn't translate stays Greek, as do the index letters.
@Suite struct LongInscriptionEnglishTests {
    static func ink(_ text: String, _ height: Double) -> ClosedRange<Double> { LetteringShape.inkExtent(of: text, height: height) }

    /// One English line's start and room, as the inscription gives it, and the line drawn.
    struct Line {
        let name: String
        let inkStart: Double
        let greekHeight: Double
        let lettering: Lettering
    }

    /// Every translated line of the three inscriptions: where its ink should start (its first read
    /// or restored Greek letter's place, or the Parapegma's place after the index letter, plus
    /// half the letter gap and any blanks it starts with) and the line drawn.
    static var lines: [Line] {
        let blank = { (typed: String, height: Double) in
            Double(EnglishLettering.typed(typed).text.prefix { $0 == " " }.count) * EnglishLettering.blankWidth * height
        }
        var result: [Line] = []
        let back = BackCoverInscription.englishLettering(inkExtent: ink).filter { $0.language == .english }
        var k = 0
        for line in BackCoverInscription.placedLines {
            let table = line.part == "I" ? IAM2016Translations.backCoverPartOne : IAM2016Translations.backCoverPartTwo
            guard let typed = table[line.number] else { continue }
            let first = BackCoverInscription.letters(of: line).firstIndex(where: \.isNamed)!
            let start = line.start + Double(first) * BackCoverInscription.letterPitch + BackCoverInscription.letterGap / 2
                + blank(typed, BackCoverInscription.letterHeight)
            result.append(Line(name: "Back Cover \(line.part).\(line.number)", inkStart: start,
                               greekHeight: BackCoverInscription.letterHeight, lettering: back[k]))
            k += 1
        }
        let front = FrontCoverInscription.englishLettering(inkExtent: ink).filter { $0.language == .english }
        k = 0
        for line in FrontCoverInscription.placedLines {
            guard let typed = IAM2016Translations.frontCover[line.number] else { continue }
            let first = FrontCoverInscription.letters(line.number).firstIndex(where: \.isNamed)!
            let start = line.start + Double(first) * line.pitch + FrontCoverInscription.letterGap / 2
                + blank(typed, FrontCoverInscription.englishLetterHeight)
            result.append(Line(name: "Front Cover \(line.number)", inkStart: start,
                               greekHeight: FrontCoverInscription.letterHeight, lettering: front[k]))
            k += 1
        }
        for line in ParapegmaInscription.placedLines {
            guard let typed = IAM2016Translations.parapegma[line.column]?[line.number] else { continue }
            let english = ParapegmaInscription.englishLettering(of: line, inkExtent: ink).filter { $0.language == .english }
            let start = line.start + Double(ParapegmaInscription.englishStart(of: line)) * line.pitch
                + ParapegmaInscription.letterGap / 2 + blank(typed, ParapegmaInscription.letterHeight)
            result.append(Line(name: "Parapegma \(line.column).\(line.number)", inkStart: start,
                               greekHeight: ParapegmaInscription.letterHeight, lettering: english[0]))
        }
        return result
    }

    /// Each translated line is one English line, its ink starting where its Greek does, at its
    /// Greek line's height middle, read from the front.
    @Test func englishLinesStartWhereTheGreekDo() {
        let lines = Self.lines
        let translated = IAM2016Translations.backCoverPartOne.count + IAM2016Translations.backCoverPartTwo.count
            + IAM2016Translations.frontCover.count + IAM2016Translations.parapegma.values.map(\.count).reduce(0, +)
        #expect(lines.count == translated)
        for line in lines {
            let xs = LetteringShape.outlines(of: line.lettering).flatMap(\.outer).map(\.x)
            #expect(abs(xs.min()! - line.inkStart) < 1e-6, "\(line.name): its ink starts at \(xs.min()!), not \(line.inkStart)")
            #expect(!line.lettering.readFromBack && line.lettering.upDegrees == 0, "\(line.name)")
        }
    }

    /// No English line squeezed below `EnglishLettering.squeezeFloor` of the font's own width, nor
    /// drawn below 75% of its Greek's height. The Front Cover's English is 1.7 mm, 85% of its
    /// Greek, for its punctuation (`FrontCoverInscription.englishLetterHeight`); only its line 40,
    /// a short fragment on Fragment 29, is drawn smaller than that, at 79% of the Greek (1.59 mm,
    /// about the Back Plate Inscription's height) (step 27j).
    @Test func englishLinesStayReadable() {
        for line in Self.lines {
            let l = line.lettering
            let natural = LetteringShape.inkExtent(of: l.text, height: l.height)
            let squeeze = (l.maxWidth ?? .infinity) / (natural.upperBound - natural.lowerBound)
            #expect(min(1, squeeze) >= EnglishLettering.squeezeFloor - 1e-9, "\(line.name): squeezed to \(squeeze)")
            #expect(l.height >= 0.75 * line.greekHeight, "\(line.name): \(l.height) mm")
        }
    }

    /// The restored English is what the translations bracket: on the Back Cover only ZEUS and
    /// KRONOS, the gods' names whose Greek is restored; on the Front Cover, the words before a
    /// broken start (line 2's GREATEST) or after a broken end (line 9's SUN); in the Parapegma,
    /// col. iv's line 2 whole, its Greek all restored.
    @Test func bracketsAreTheRestoredLetters() {
        func restored(_ l: Lettering) -> String {
            let letters = Array(l.text)
            return String(l.lost.sorted().map { letters[$0] }.filter { $0 != " " })
        }
        let lines = Dictionary(uniqueKeysWithValues: Self.lines.map { ($0.name, $0.lettering) })
        let backRestored = lines.filter { $0.key.hasPrefix("Back Cover") && !$0.value.lost.isEmpty }
        #expect(backRestored.keys.sorted() == ["Back Cover I.24", "Back Cover I.25"])
        #expect(restored(lines["Back Cover I.24"]!) == "ZEUS" && restored(lines["Back Cover I.25"]!) == "KRONOS")
        #expect(restored(lines["Front Cover 2"]!) == "GREATEST")
        #expect(restored(lines["Front Cover 9"]!) == "SUN")
        let summer = lines["Parapegma iv.2"]!
        #expect(summer.text == "SUMMER SOLSTICE. 1" && restored(summer) == "SUMMERSOLSTICE.1")
    }

    /// A line the edition doesn't translate keeps its Greek letters, read and restored, where its
    /// Greek lettering puts them (owner, 2026-12-10): the Back Cover's I.1, 5–8, 11, 13 and II.1,
    /// 12, 13, 25, the Front Cover's 15, 16, 42, 43, the Parapegma's col. i line 4.
    @Test func untranslatedLinesStayGreek() {
        func untranslated(_ table: [Int: String], _ all: ClosedRange<Int>) -> [Int] { all.filter { table[$0] == nil } }
        #expect(untranslated(IAM2016Translations.backCoverPartOne, 1...30) == [1, 5, 6, 7, 8, 11, 13])
        #expect(untranslated(IAM2016Translations.backCoverPartTwo, 1...25) == [1, 12, 13, 25])
        #expect(untranslated(IAM2016Translations.frontCover, 1...43) == [15, 16, 42, 43])
        let backGreek = BackCoverInscription.englishLettering(inkExtent: Self.ink).filter { $0.language == .greek }
        let backLines = BackCoverInscription.placedLines.filter {
            ($0.part == "I" ? IAM2016Translations.backCoverPartOne : IAM2016Translations.backCoverPartTwo)[$0.number] == nil
        }
        #expect(backGreek.map(\.center) == backLines.flatMap { line in
            BackCoverInscription.letters(of: line).filter(\.isNamed).map { BackCoverInscription.lettering(of: $0, on: line).center }
        })
        let frontGreek = FrontCoverInscription.englishLettering(inkExtent: Self.ink).filter { $0.language == .greek }
        #expect(frontGreek.map(\.text) == FrontCoverInscription.placedLines.filter { IAM2016Translations.frontCover[$0.number] == nil }
            .flatMap { FrontCoverInscription.letters($0.number).filter(\.isNamed).map { String($0.engraved) } })
        // Their restored letters stay restored.
        #expect(frontGreek.allSatisfy { $0.lost.isEmpty || $0.lost == [0] })
        let four = ParapegmaInscription.placedLines.first { $0.column == "i" && $0.number == 4 }!
        let greek = ParapegmaInscription.englishLettering(of: four, inkExtent: Self.ink)
        #expect(greek.allSatisfy { $0.language == .greek } && greek.map(\.text) == ["Γ", "Ε"])
        #expect(greek.map(\.lost) == [[0], []])
    }

    /// Each Parapegma line with an index letter keeps it Greek in its place, restored where the
    /// Greek's is (col. i's Α of line 1 restored, col. ii's Λ of line 4 read).
    @Test func parapegmaIndexLettersStayGreek() {
        for line in ParapegmaInscription.placedLines where IAM2016Translations.parapegma[line.column]?[line.number] != nil {
            let english = ParapegmaInscription.englishLettering(of: line, inkExtent: Self.ink)
            let places = ParapegmaInscription.letters(of: line)
            let index = ParapegmaInscription.englishStart(of: line) == 2 ? places.prefix(1).filter(\.isNamed) : []
            #expect(english.count == index.count + 1, "\(line.column).\(line.number)")
            for (drawn, letter) in zip(english, index) {
                #expect(drawn.language == .greek && drawn.text == String(letter.engraved)
                        && drawn.center == ParapegmaInscription.lettering(of: letter, on: line).center
                        && drawn.lost == (letter.isRestored ? [0] : []), "\(line.column).\(line.number)")
            }
        }
        let one = ParapegmaInscription.placedLines.first { $0.column == "i" && $0.number == 1 }!
        let alpha = ParapegmaInscription.englishLettering(of: one, inkExtent: Self.ink)[0]
        #expect(alpha.text == "Α" && alpha.lost == [0])
    }
}
