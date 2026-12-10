import Foundation
import Testing
@testable import Mechanism

/// Which of the dials' markings survive (`MarkingEvidence`, step 27f): each edition's reading is
/// of the letters the model draws in that place, and the lines' lost letters are exactly the
/// readings' small letters; the front's surviving stretches are where the sources put them, and
/// end there.
@Suite struct MarkingEvidenceTests {
    /// Every Metonic reading names the cell's own year and month: its capitals are the letters
    /// the model engraves there [IAM2016 §4.4 i]. So a cell the model numbers differently from the
    /// edition, or a month in the wrong cell, fails here.
    @Test func eachMetonicReadingIsOfItsCellsLetters() {
        #expect(MarkingEvidence.metonicReadings.count == 75)
        for (cell, reading) in MarkingEvidence.metonicReadings {
            let engraved = BackDialLayout.monthLettering(cell: cell).map(\.text).joined()
            #expect(reading.uppercased() == engraved, "cell \(cell): read \(reading), engraved \(engraved)")
        }
    }

    /// The lost letters are the reading's small letters, place for place, and a cell with no
    /// reading is lost whole: cell 1's Φ survives and its ΟΙΝΙ is restored; cell 4 has nothing read.
    @Test func lostLettersAreTheReadingsSmallLetters() {
        for cell in 1...BackDialLayout.metonic.cells {
            let lines = BackDialLayout.monthLettering(cell: cell)
            let lost = lines.flatMap { line in (0..<line.text.count).map { line.lost.contains($0) } }
            if let reading = MarkingEvidence.metonicReadings[cell] {
                #expect(lost == reading.map(\.isLowercase), "cell \(cell)")
            } else {
                #expect(!lost.contains(false), "cell \(cell)")
            }
        }
        let first = BackDialLayout.monthLettering(cell: 1)
        #expect(first.map(\.text) == ["LΑ", "ΦΟΙΝΙ", "ΚΑΙΟΣ"])
        #expect(first.map(\.lost) == [[], [1, 2, 3, 4], []])
    }

    /// Each skipped day read is the model's number for that partial cell [IAM2016 §4.4 ii], and
    /// only those survive.
    @Test func skippedDaysReadAreTheModelsNumbers() {
        for (cell, day) in MarkingEvidence.skippedDayReadings {
            #expect(MetonicCalendar.skippedDayByRadius[cell] == day, "e\(cell)")
        }
        let surviving = BackDialLayout.skippedDayLettering().filter { $0.lost.isEmpty }.map(\.text)
        #expect(surviving == MarkingEvidence.skippedDayReadings.keys.sorted().map {
            BackDialLayout.greekNumeral(MarkingEvidence.skippedDayReadings[$0]!)
        })
    }

    /// Each glyph read agrees with the Eclipse Year Model's glyph in that cell: a Σ read in a lunar
    /// glyph, an Η in a solar one, the same index letter [IAM2016 §4.4 iv]. A line not read is lost:
    /// cell 61's index letter, the Η the model adds in cell 8, every line of a cell not read.
    @Test func eachGlyphReadIsTheModelsGlyph() throws {
        let glyphs = Dictionary(uniqueKeysWithValues: EclipseGlyphs.all.map { ($0.cell, $0) })
        for (cell, reading) in MarkingEvidence.glyphReadings {
            let glyph = try #require(glyphs[cell], "no glyph in cell \(cell)")
            if reading.lunar { #expect(glyph.isLunar, "cell \(cell)") }
            if reading.solar { #expect(glyph.isSolar, "cell \(cell)") }
            if let index = reading.index { #expect(glyph.index == index, "cell \(cell)") }
        }
        func lost(_ cell: Int) -> [Bool] { BackDialLayout.glyphMark(glyphs[cell]!).map { !$0.lost.isEmpty } }
        #expect(lost(61) == [false, true])
        #expect(lost(125) == [false, false, false])
        #expect(!lost(2).contains(false))
        #expect(lost(8) == (glyphs[8]!.isSolar ? [false, true, false] : [false, false]))
    }

    /// The Games and Exeligmos dials survive whole but the restored theta of year 3's Isthmia
    /// [IAM2016 §4.4 iii, v].
    @Test func theSmallDialsSurviveButOneLetter() {
        let games = BackDialLayout.gamesLettering()
        #expect(games.filter { !$0.lost.isEmpty }.map { "\($0.text) \($0.lost.sorted())" } == ["ΙΣΘΜΙΑ [2]"])
        #expect(BackDialLayout.exeligmosLettering().allSatisfy { $0.lost.isEmpty })
    }

    /// The zodiac's strokes survive from 164° to 252° and no further, both ends checked [CE2019
    /// §2]; the groove along them with them; the two parts are the whole scale.
    @Test func zodiacSurvivesFrom164To252() {
        let surviving = FrontDialLayout.zodiacLines(surviving: true), lost = FrontDialLayout.zodiacLines(surviving: false)
        let all = FrontDialLayout.zodiacLines()
        #expect(surviving.count == 89 + 1 && lost.count == 271 + 1)
        func stroke(_ longitude: Int) -> [PlanePoint] { all[longitude] }
        for longitude in [164, 180, 252] { #expect(surviving.contains(stroke(longitude)), "\(longitude)°") }
        for longitude in [163, 253, 0] { #expect(lost.contains(stroke(longitude)), "\(longitude)°") }
        // The groove's two parts meet and together make its whole circle.
        let groove = all.last!, kept = surviving.last!, rest = lost.last!
        #expect(kept.count + rest.count == groove.count + 1)
        #expect(kept.last!.distance(to: rest.first!) < 1e-9 && rest.last!.distance(to: kept.first!) < 1e-9)
    }

    /// The signs' names: Virgo's ΕΝΟΣ, Libra and Scorpio whole, Sagittarius's ΤΟΞ survive
    /// [IAM2016 §3.4]; every other sign's name is lost.
    @Test func signNamesSurviveAsRead() {
        let names = FrontDialLayout.signLettering()
        for (sign, reading) in MarkingEvidence.signReadings { #expect(reading.uppercased() == names[sign].text) }
        #expect(names[5].lost == [0, 1, 2, 3] && names[6].lost.isEmpty && names[8].lost == [3, 4, 5, 6])
        #expect(names.indices.filter { names[$0].lost.count < names[$0].text.count } == [5, 6, 7, 8])
    }

    /// The ring's surviving marks run from Pachon's 3rd to Epeiph's 21st graduation: Payni's whole
    /// month inside, Pachon's 2nd and Epeiph's 22nd outside [CE2019 §2; IAM2016 §3.4]; the month
    /// names read are the three that survive.
    @Test func calendarSurvivesFromPachon3ToEpeiph21() {
        let marks = FrontDialLayout.survivingDayMarks()
        #expect(marks == (240 + 2)...(300 + 20))
        #expect(marks.contains(270) && marks.contains(299))  // Payni's first and last day
        #expect(FrontDialLayout.calendarLines(surviving: true).count == 79 + 1)
        #expect(FrontDialLayout.calendarLines(surviving: false).count == 365 - 79 + 1)
        let names = FrontDialLayout.monthLettering()
        #expect(names.indices.filter { names[$0].lost.isEmpty }.map { names[$0].text } == ["ΠΑΧΩΝ", "ΠΑΥΝΙ", "ΕΠΕΙΦ"])
    }

    /// 81 holes survive [CE2019 §2; BTDR2020], in one unbroken run, the third of them the model's
    /// hole nearest longitude 168.2°, where day mark 3 fell as found; on either ring.
    @Test func eightyOneHolesSurviveInARun() {
        for kind in [ReconstructionOptions.CalendarRingKind.egyptian365, .lunar354] {
            let holes = FrontDialLayout.holeDegrees(kind)
            let kept = MarkingEvidence.survivingHoles(kind)
            #expect(kept.count == 81)
            // One run: exactly one surviving hole has no surviving hole before it.
            let starts = kept.sorted().filter { !kept.contains(($0 - 1 + holes.count) % holes.count) }
            #expect(starts.count == 1)
            let third = holes[(starts[0] + 2) % holes.count]
            let target = FrontLayout.direction(ofLongitude: MarkingEvidence.thirdHoleLongitude).doubleValue
            #expect(abs(remainder(third - target, 360)) <= 180.0 / Double(holes.count) + 1e-9, "\(kind)")
        }
    }
}
