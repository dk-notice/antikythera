import Foundation
import Testing
@testable import Mechanism

/// The glyphs against the real eclipses: NASA's Five Millennium Canon for 210–149 BC, fetched by
/// `scripts/fetch-eclipses.py` into `Data/nasa-eclipses.csv` [NASA-EC].
@Suite struct EclipseRecordTests {
    struct Eclipse {
        let isLunar: Bool
        /// Greatest eclipse, UT.
        let moment: Moment
        /// NASA's type: lunar N (penumbral), P, T; solar P, A, T, H, with a detail letter after.
        let type: String
    }

    /// The canon's rows, their TD times turned to UT by NASA's own ΔT (UT = TD − ΔT).
    static let eclipses: [Eclipse] = {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("Data/nasa-eclipses.csv")
        guard let text = try? String(contentsOf: file, encoding: .utf8) else { return [] }
        return text.split(separator: "\n").dropFirst().compactMap { line in
            let fields = line.split(separator: ",").map(String.init)
            guard fields.count == 4, let td = CalendarDate(fields[1]), let deltaT = Int128(fields[2]) else { return nil }
            return Eclipse(isLunar: fields[0] == "lunar", moment: td.moment.adding(days: -Fraction(deltaT, 86_400)),
                           type: fields[3])
        }
    }()

    /// The nearest eclipse of a kind to `moment`, and how far away it is in days.
    static func nearest(lunar: Bool, to moment: Moment) -> (eclipse: Eclipse, days: Double)? {
        eclipses.filter { $0.isLunar == lunar }
            .map { ($0, abs(($0.moment.julianDay - moment.julianDay).doubleValue)) }
            .min { $0.1 < $1.1 }
    }

    @Test func theCanonCoversTheFirstSarosCycle() {
        #expect(!Self.eclipses.isEmpty, "Data/nasa-eclipses.csv missing or unreadable: run scripts/fetch-eclipses.py")
        let first = EclipseGlyphs.fullMoon(inCell: 1, cycle: 0), last = EclipseGlyphs.newMoon(inCell: 223, cycle: 0)
        #expect(Self.eclipses.contains { $0.isLunar && $0.moment < first })
        #expect(Self.eclipses.contains { !$0.isLunar && last < $0.moment })
    }

    /// Every glyph of the cycle that starts at FM1 (205–187 BC) predicts a real eclipse, one
    /// within a day of the full or new moon the dial gives that month [docs/research.md,
    /// "Testing"], except the lunar glyph in cell 125. That one survives on the fragments, but
    /// the Moon passed just too far north of the node for any eclipse, even a penumbral one: the
    /// arithmetic model was wrong there, and F2014 says so [F2014-SI Note S5, Fig. S18].
    @Test func everyGlyphOfTheFirstCycleButOneMatchesARealEclipseWithinADay() throws {
        for glyph in EclipseGlyphs.all {
            if glyph.isLunar {
                let match = try #require(Self.nearest(lunar: true, to: EclipseGlyphs.fullMoon(inCell: glyph.cell, cycle: 0)))
                if glyph.cell == 125 {
                    #expect(match.days > 20, "cell 125 has no eclipse [F2014-SI Note S5]")
                } else {
                    #expect(match.days <= 1, "lunar glyph in cell \(glyph.cell): nearest eclipse \(match.days) days away")
                }
            }
            if glyph.isSolar {
                let match = try #require(Self.nearest(lunar: false, to: EclipseGlyphs.newMoon(inCell: glyph.cell, cycle: 0)))
                #expect(match.days <= 1, "solar glyph in cell \(glyph.cell): nearest eclipse \(match.days) days away")
            }
        }
    }

    /// The other way round: every umbral lunar eclipse (partial or total) of the first cycle falls
    /// in a month with a lunar glyph. The model's lunar limit, 20 units of 446 (16°), is wider
    /// than the umbral limit (about 12°), so none should be missed; an eclipse it missed would
    /// mean the cells were out of step with the sky.
    @Test func everyUmbralLunarEclipseOfTheFirstCycleHasAGlyph() {
        let start = EclipseGlyphs.fullMoon(inCell: 1, cycle: 0).adding(days: Fraction(-15))
        let end = EclipseGlyphs.fullMoon(inCell: 223, cycle: 0).adding(days: Fraction(15))
        let umbral = Self.eclipses.filter { $0.isLunar && !$0.type.hasPrefix("N") && start < $0.moment && $0.moment < end }
        #expect(umbral.count > 20)
        for eclipse in umbral {
            let cell = BackDials(at: eclipse.moment).sarosCellNumber
            #expect(EclipseGlyphs.glyph(inCell: cell)?.isLunar == true,
                    "\(CalendarDate(eclipse.moment)) (\(eclipse.type)) in cell \(cell)")
        }
    }

    /// The two eclipses F2014 takes as the dial's synchronizing eclipses, a Saros before the
    /// cycle starting at FM1: the total lunar eclipse of 208 BC February 16, 19:14 UT, and the
    /// partial solar eclipse of 207 BC July 17, 15:50 UT [F2014; F2014-SI Table S6; F2014 writes the years astronomically, −207 and −206]. At each the
    /// pointer is in a cell with the right glyph: 184 (Σ Η Σ2) and 201 (Η Φ2).
    @Test func theSynchronizingEclipsesFallInTheirGlyphsCells() throws {
        let lunarMoment = try #require(CalendarDate("-207-02-16T19:14")).moment
        let solarMoment = try #require(CalendarDate("-206-07-17T15:50")).moment
        #expect(BackDials(at: lunarMoment).sarosCellNumber == 184)
        #expect(EclipseGlyphs.glyph(inCell: 184)?.isLunar == true)
        #expect(BackDials(at: solarMoment).sarosCellNumber == 201)
        #expect(EclipseGlyphs.glyph(inCell: 201)?.isSolar == true)
        // NASA has both eclipses within a day of those times.
        let lunarMatch = try #require(Self.nearest(lunar: true, to: lunarMoment))
        let solarMatch = try #require(Self.nearest(lunar: false, to: solarMoment))
        #expect(lunarMatch.days < 1)
        #expect(solarMatch.days < 1)
    }
}
