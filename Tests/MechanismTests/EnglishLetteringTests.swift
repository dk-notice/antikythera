// The few English lines this file quotes from IAM2016's translations are CC BY-NC 4.0, not
// under the project's MIT license, as `Sources/Mechanism/IAM2016Translations.swift` says.

import Foundation
@testable import Mechanism
import Testing

/// The dials' words in English (`EnglishLettering`, step 27h): each says what the edition's
/// translation says [IAM2016 §3.4, §4.4], the months are spelled letter by letter from the
/// Greek, and what is lost in the Greek stays lost in the English.
@Suite struct EnglishLetteringTests {
    /// Each Metonic month's lines, narrow, wide and short, spell its name as `MetonicCalendar`
    /// writes it [J2020 Table 2], read across the lines (ΔΩΔΕ|ΚΑΤΕ|ΥΣ is DODEKATEUS, not
    /// DODEKATEYS).
    @Test func everyMonthIsSpelledAsItsName() {
        for (k, forms) in BackDialLayout.monthLines.enumerated() {
            let name = MetonicCalendar.monthNames[k].uppercased()
            for lines in [forms.narrow, forms.wide] + [BackDialLayout.shortMonthLines[k + 1]].compactMap({ $0 }) {
                let spelled = EnglishLettering.transliterated(lines)
                #expect(spelled.map(\.text).joined() == name, "\(lines)")
                #expect(spelled.count == lines.count)
            }
        }
        #expect(EnglishLettering.transliterated(["ΔΩΔΕ", "ΚΑΤΕ", "ΥΣ"]).map(\.text) == ["DODE", "KATE", "US"])
        #expect(EnglishLettering.transliterated(["ΑΓΓΕΛΟΣ"]).map(\.text) == ["ANGELOS"])
    }

    /// Each Greek letter's Latin letters follow on from the last, so a lost Greek letter maps to
    /// exactly the Latin letters it became: Φ to PH.
    @Test func eachLetterKnowsItsLatinLetters() {
        let spelled = EnglishLettering.transliterated(["ΦΟΙΝΙ", "ΚΑΙΟΣ"])
        #expect(spelled[0].text == "PHOINI" && spelled[0].places == [[0, 1], [2], [3], [4], [5]])
        #expect(spelled[1].places == [[0], [1], [2], [3], [4]])
    }

    /// In every Metonic cell the English lines are lost where the Greek are: a line wholly read
    /// stays wholly read, a line wholly lost stays wholly lost, and a month's partly read name keeps
    /// its read letters read, letter for letter.
    @Test func whatIsLostInGreekIsLostInEnglish() {
        var partly = 0
        for cell in 1...235 {
            let greek = BackDialLayout.monthLettering(cell: cell), english = BackDialLayout.monthLettering(cell: cell, .english)
            #expect(greek.count == english.count, "cell \(cell)")
            for (g, e) in zip(greek, english) {
                #expect(g.lost.isEmpty == e.lost.isEmpty, "cell \(cell): \(g.text) → \(e.text)")
                #expect((g.lost.count == g.text.count) == (e.lost.count == e.text.count), "cell \(cell): \(g.text) → \(e.text)")
                if !g.lost.isEmpty && g.lost.count < g.text.count { partly += 1 }
            }
        }
        #expect(partly > 20)
        // Cell 1 reads Φ̣[οινι-] | κ̣αῖος̣: PHOINI's OINI restored, all of KAIOS read [IAM2016 §4.4 i].
        let cell1 = BackDialLayout.monthLettering(cell: 1, .english)
        #expect(cell1.map(\.text) == ["YR 1", "PHOINI", "KAIOS"])
        #expect(cell1[1].lost == [2, 3, 4, 5] && cell1[2].lost.isEmpty)
    }

    /// The year sign and number read "YR n", the edition's "Year" for "(ἔτος) α΄" abbreviated
    /// [IAM2016 §4.4 i], in each year's first month and nowhere else.
    @Test func yearsReadYear() {
        for cell in 1...235 {
            let lines = BackDialLayout.monthLettering(cell: cell, .english)
            let month = MetonicCalendar.month(inCell: cell)
            let isFirst = month.number == 1 && !month.isRepeat
            #expect((lines.first?.text == "YR \(month.year)") == isFirst, "cell \(cell)")
            #expect(lines.filter { $0.text.hasPrefix("YR ") }.count == (isFirst ? 1 : 0), "cell \(cell)")
        }
    }

    /// The small dials, the skipped days, the Age of the Moon and the front dial's names, in
    /// English: digits for numerals, the edition's names for the festivals [IAM2016 §4.4 iii],
    /// the signs by their meanings, the Egyptian months as `EgyptianCalendar` spells them.
    @Test func eachDialSaysWhatTheEditionTranslates() {
        #expect(BackDialLayout.gamesLettering(.english).map(\.text)
                == ["YR 1", "ISTHMIANS", "OLYMPICS", "YR 2", "NEMEANS", "NAA",
                    "YR 3", "ISTHMIANS", "PYTHIANS", "YR 4", "NEMEANS", "HALIEIA"])
        #expect(BackDialLayout.exeligmosLettering(.english).map(\.text) == ["8", "16"])
        #expect(BackDialLayout.skippedDayLettering(.english).map(\.text)
                == MetonicCalendar.skippedDayByRadius.keys.sorted().map { String(MetonicCalendar.skippedDayByRadius[$0]!) })
        #expect(AgeOfTheMoonScale.lettering(.english).map(\.text) == (1...AgeOfTheMoonScale.numberedDays).map(String.init))
        #expect(FrontDialLayout.signLettering(.english).map(\.text)
                == ["RAM", "BULL", "TWINS", "CRAB", "LION", "MAIDEN", "CLAWS", "SCORPION", "ARCHER", "GOAT-HORNED", "WATER-POURER", "FISHES"])
        for kind: ReconstructionOptions.CalendarRingKind in [.egyptian365, .lunar354] {
            #expect(FrontDialLayout.monthLettering(kind, .english).map(\.text) == EgyptianCalendar.monthNames.prefix(12).map { $0.uppercased() })
        }
    }

    /// Each English line keeps its Greek line's place, size and room (a Metonic cell's room no
    /// wider, `cellLettering`'s `cornersInside`): only the words change, and
    /// the line is marked English, so its 2 is a digit; an index letter is left Greek.
    @Test func englishLinesStandWhereTheGreekDo() {
        let greek = EclipseGlyphs.all.flatMap { BackDialLayout.glyphMark($0) } + BackDialLayout.dialInscriptions()
            + FrontDialLayout.signLettering() + FrontDialLayout.monthLettering() + AgeOfTheMoonScale.lettering()
        let english = EclipseGlyphs.all.flatMap { BackDialLayout.glyphMark($0, .english) } + BackDialLayout.dialInscriptions(.english)
            + FrontDialLayout.signLettering(.english) + FrontDialLayout.monthLettering(.egyptian365, .english) + AgeOfTheMoonScale.lettering(.english)
        #expect(greek.count == english.count)
        for (g, e) in zip(greek, english) {
            // A Metonic cell's English lines may be narrower: their corners kept inside the cell.
            #expect(e.maxWidth.map { $0 <= g.maxWidth! } ?? (g.maxWidth == nil), "\(g.text) → \(e.text)")
            #expect(g.center == e.center && g.upDegrees == e.upDegrees && g.height == e.height
                    && g.arcCenter == e.arcCenter && g.readFromBack == e.readFromBack && g.barred == e.barred, "\(g.text) → \(e.text)")
            // The index letters stay Greek, and are drawn in the engraver's forms.
            #expect(g.language == .greek && e.language == (e.text == g.text ? .greek : .english), "\(g.text) → \(e.text)")
        }
    }

    /// An eclipse glyph reads MOON for Σ and SUN for Η [IAM2016 §4.4 iv], and keeps its index
    /// letter in Greek, even where that letter is itself a Σ or an Η.
    @Test func glyphsSayMoonAndSun() throws {
        for glyph in EclipseGlyphs.all {
            let greek = BackDialLayout.glyphMark(glyph), english = BackDialLayout.glyphMark(glyph, .english)
            let symbols = [glyph.isLunar ? "MOON" : nil, glyph.isSolar ? "SUN" : nil].compactMap { $0 }
            // The index letter's line, if the glyph has one (cells 214 and 219 don't, step 37).
            #expect(english.map(\.text) == symbols + greek.dropFirst(symbols.count).map(\.text), "cell \(glyph.cell)")
            #expect(english.last!.barred == greek.last!.barred)
            for (g, e) in zip(greek, english) { #expect(g.lost.isEmpty == e.lost.isEmpty, "cell \(glyph.cell)") }
        }
        let sigma = try #require(EclipseGlyphs.all.first { $0.index.hasPrefix("Σ") })
        #expect(BackDialLayout.glyphMark(sigma, .english).last?.text == "Σ")
    }

    /// A word for a word keeps its share of lost letters along the line: none, all, or the
    /// letters as far along as the lost ones were.
    @Test func aWordForAWordKeepsWhatWasLost() {
        let line = Lettering(text: "ΑΒΓΔ", barred: false, center: PlanePoint(x: 0, y: 0), upDegrees: 0, height: 1)
        #expect(line.saying("ABCDEFGH").lost.isEmpty)
        #expect(line.losingAll(true).saying("ABCDEFGH").lost == Set(0..<8))
        #expect(line.losing([2, 3]).saying("ABCDEFGH").lost == [4, 5, 6, 7])
        #expect(line.saying("AB").language == .english)
    }

    /// A translation's line as typed: in capitals, its square brackets taking no place, the
    /// letters inside them restored, `·` a blank for lost text the edition doesn't restore
    /// [IJ2019 §2.2's line 3] (step 27i).
    @Test func bracketsMarkTheRestoredLetters() {
        let (text, restored) = EnglishLettering.typed("[to the ···; s]mall-(sized); [and] t[he]")
        #expect(text == "TO THE    ; SMALL-(SIZED); AND THE")
        let letters = Array(text)
        #expect(String(restored.sorted().map { letters[$0] }) == "TOTHE;SANDHE")
        let plain = EnglishLettering.typed("lor (is) black:")
        #expect(plain.text == "LOR (IS) BLACK:" && plain.restored.isEmpty)
    }

    /// The Back Plate Inscription's English (step 27i): every ordinary line has its line of
    /// IJ2019's translation and no index row has one; line 0, wholly restored in Greek, is wholly
    /// restored in English, and a line read whole in Greek (16, ΧΡΩΜΑ) is read whole in English.
    @Test func backPlateLinesHaveIJ2019sTranslation() {
        let ordinary = Set(0...36).subtracting(BackPlateInscription.indexRows)
        #expect(Set(BackPlateInscription.english.keys) == ordinary)
        let zero = EnglishLettering.typed(BackPlateInscription.english[0]!)
        #expect(zero.restored == Set(zero.text.indices.map { zero.text.distance(from: zero.text.startIndex, to: $0) }.filter {
            zero.text[zero.text.index(zero.text.startIndex, offsetBy: $0)] != " " }))
        #expect(EnglishLettering.typed(BackPlateInscription.english[16]!) == ("COLOR (IS)", []))
        // Line 5 as the translation brackets it: "From the No[rtheast], they wheel abou[t]".
        let five = EnglishLettering.typed(BackPlateInscription.english[5]!)
        let letters = Array(five.text)
        #expect(String(five.restored.sorted().map { letters[$0] }) == "RTHEASTT")
    }

    /// IAM2016's translations as typed (step 27j): every key a line the code has; the three
    /// misprints corrected to the edition's own Greek (the Front Cover's 462 read whole, "as far
    /// as" once, the Parapegma's ΚΑ as 21); the Parapegma's signs and stars by their names'
    /// meanings [IAM2016 §3.13], none by the Latin names the translation uses.
    @Test func iam2016TranslationsAsCorrected() {
        #expect(IAM2016Translations.backCoverPartOne.keys.allSatisfy { BackCoverInscription.partOne.lines.indices.contains($0 - 1) })
        #expect(IAM2016Translations.backCoverPartTwo.keys.allSatisfy { BackCoverInscription.partTwo.lines.indices.contains($0 - 1) })
        #expect(IAM2016Translations.frontCover.keys.allSatisfy { FrontCoverInscription.lines.indices.contains($0 - 1) })
        for column in ParapegmaInscription.columns {
            let keys = Set(IAM2016Translations.parapegma[column.name]!.keys)
            #expect(keys.isSubset(of: column.lines.keys), "col. \(column.name)")
        }
        let five = EnglishLettering.typed(IAM2016Translations.frontCover[5]!)
        #expect(five.text.contains("462 YEARS") && five.restored.isEmpty)
        #expect(EnglishLettering.typed(IAM2016Translations.frontCover[36]!).text == "IT REGRESSES AS FAR AS")
        #expect(EnglishLettering.typed(IAM2016Translations.parapegma["ii"]![4]!).text == "HYADES SET IN THE EVENING. 21")
        let words = IAM2016Translations.parapegma.values.flatMap(\.values).map { EnglishLettering.typed($0).text }.joined(separator: " ")
        for latin in ["CAPRICORN", "TAURUS", "GEMINI", "LIBRA", "SCORPIO ", "CANCER", "LEO ", "LYRA", "AQUILA", "ARCTURUS", "SIRIUS"] {
            #expect(!words.contains(latin), "\(latin)")
        }
        for meaning in ["GOAT-HORNED", "BULL", "TWINS", "CLAWS", "SCORPION", "CRAB", "LION", "LYRE", "EAGLE", "BEAR-GUARD", "DOG"] {
            #expect(words.contains(meaning), "\(meaning)")
        }
    }

    /// A gap a translation's line starts with is kept as room before its ink, not drawn
    /// (`EnglishLettering.fitted`): the Parapegma's lost star names (step 27j).
    @Test func aLeadingGapIsKeptAsRoom() {
        let ink: (String, Double) -> ClosedRange<Double> = { text, height in -Double(text.count) * height / 2...Double(text.count) * height / 2 }
        let plain = EnglishLettering.fitted("rises", inkStart: 10, room: 100, y: 0, height: 2, readFromBack: false, inkExtent: ink)
        let gapped = EnglishLettering.fitted("··· [ri]ses", inkStart: 10, room: 100, y: 0, height: 2, readFromBack: false, inkExtent: ink)
        #expect(gapped.text == "RISES" && gapped.lost == [0, 1])
        #expect(abs(gapped.center.x - plain.center.x - 4 * EnglishLettering.blankWidth * 2) < 1e-12)
    }
}
