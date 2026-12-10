import Testing
@testable import Geometry
import Mechanism

/// The dials' letters drawn in two parts for the evidence view (step 27f): the surviving letters
/// and the lost ones, each where it stands in the whole line, so the two together are exactly
/// the line as drawn whole.
@Suite struct MarkingSplitTests {
    /// Every dial line with lost letters: the eclipse glyphs, the back dials' inscriptions, the
    /// zodiac's signs and the calendar's months, in both languages (step 27h).
    static let lines: [Lettering] = LetteringLanguage.allCases.flatMap { language in
        EclipseGlyphs.all.flatMap { BackDialLayout.glyphMark($0, language) } + BackDialLayout.dialInscriptions(language)
            + FrontDialLayout.signLettering(language) + FrontDialLayout.monthLettering(.egyptian365, language)
            + FrontDialLayout.monthLettering(.lunar354, language)
    }

    @Test func survivingAndLostLettersMakeTheWholeLine() {
        var split = 0
        for line in Self.lines {
            let all = LetteringShape.outlines(of: line)
            let surviving = LetteringShape.outlines(of: line, drawing: .surviving)
            let lost = LetteringShape.outlines(of: line, drawing: .lost)
            // Outlines are compared as their points: each half's outlines are some of the whole's.
            func points(_ outlines: [Outline]) -> [[SIMD2<Double>]] { outlines.map { [$0.outer] + $0.holes }.flatMap { $0 } }
            #expect(surviving.count + lost.count == all.count, "\(line.text)")
            #expect(Set(points(surviving) + points(lost)).count == Set(points(all)).count, "\(line.text)")
            #expect(Set(points(surviving)).isSubset(of: Set(points(all))), "\(line.text)")
            #expect(Set(points(lost)).isSubset(of: Set(points(all))), "\(line.text)")
            if !line.lost.isEmpty && line.lost.count < line.text.count { split += 1 }
            if line.lost.isEmpty { #expect(lost.isEmpty, "\(line.text)") }
            if line.lost.count == line.text.count { #expect(surviving.isEmpty, "\(line.text)") }
        }
        #expect(split > 40)  // the Metonic cells partly read, Virgo, Sagittarius, the Isthmia
    }

    /// A barred index letter's bar goes with its letter: in the lost half where the letter is lost.
    @Test func aBarGoesWithItsLetter() throws {
        let glyph = try #require(EclipseGlyphs.all.first { $0.cell == 61 })  // Ο1, unbarred, lost
        let barred = try #require(EclipseGlyphs.all.first { $0.cell == 114 })  // Γ2, read
        let lostBarred = try #require(EclipseGlyphs.all.first { $0.index.hasSuffix("2") && $0.index.count == 2
                                                                 && MarkingEvidence.glyphReadings[$0.cell] == nil })
        func triangles(_ g: EclipseGlyphs.Glyph, _ letters: LetteringShape.Letters) -> Int {
            LetteringShape.mesh(BackDialLayout.glyphMark(g), depth: 0.1, drawing: letters).indices.count
        }
        #expect(triangles(glyph, .surviving) + triangles(glyph, .lost) == triangles(glyph, .all))
        for g in [barred, lostBarred] {
            #expect(triangles(g, .surviving) + triangles(g, .lost) == triangles(g, .all), "cell \(g.cell)")
        }
        #expect(triangles(lostBarred, .surviving) == 0)
    }
}
