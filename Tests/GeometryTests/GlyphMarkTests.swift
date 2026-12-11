import Foundation
@testable import Mechanism
import Testing
@testable import Geometry

/// The eclipse glyphs engraved in their Saros cells (`BackDialLayout.glyphMark`, `LetteringShape`):
/// what each mark says, that its letters stay inside its cell, and that the letters are solids.
@Suite struct GlyphMarkTests {
    let saros = BackDialLayout.saros

    /// Each glyph's mark reads Σ if lunar, Η if solar, then its index letter, barred in the second
    /// alphabet [F2014-SI p.5]: one line per prediction and one per index letter. The last two
    /// glyphs, cells 214 and 219, keep their predictions with no index line: F2014 numbers them
    /// "3" and "4" only for want of their symbols [F2014-SI p.5] (step 37).
    @Test func eachMarkSaysWhatItsGlyphSays() {
        var lines = 0
        for glyph in EclipseGlyphs.all {
            let mark = BackDialLayout.glyphMark(glyph)
            let symbols = [glyph.isLunar ? "Σ" : nil, glyph.isSolar ? "Η" : nil].compactMap { $0 }
            let blank = ["3", "4"].contains(glyph.index)
            #expect(mark.map(\.text) == symbols + (blank ? [] : [String(glyph.index.prefix(1))]), "cell \(glyph.cell)")
            #expect(mark.prefix(symbols.count).allSatisfy { !$0.barred })
            #expect(mark.contains(where: \.barred) == (glyph.index.count == 2 && glyph.index.hasSuffix("2")), "cell \(glyph.cell)")
            lines += mark.count
        }
        let lunar = EclipseGlyphs.all.filter(\.isLunar).count, solar = EclipseGlyphs.all.filter(\.isSolar).count
        #expect(lines == lunar + solar + EclipseGlyphs.all.count - 2)
        #expect(EclipseGlyphs.all.filter { ["3", "4"].contains($0.index) }.map(\.cell) == [214, 219])
    }

    /// Every point of every letter (and bar) lies within its cell: between the cell's two lines,
    /// outside the slot's edge and inside the scale's outer edge, and 0.3 mm clear of both slots;
    /// in English too, MOON and SUN squeezed to their cells (step 27h).
    @Test(arguments: LetteringLanguage.allCases)
    func everyMarkStaysInsideItsCell(_ language: LetteringLanguage) {
        let clearance = BackDialLayout.slotWidth / 2 + BackDialLayout.engravingClearance
        let perCell = 360 / saros.cellsPerTurn
        for glyph in EclipseGlyphs.all {
            let middle = (Double(glyph.cell) - 0.5) * perCell
            var points: [PlanePoint] = []
            for line in BackDialLayout.glyphMark(glyph, language) {
                points += LetteringShape.outlines(of: line).flatMap { [$0.outer] + $0.holes }.flatMap { $0 }
                    .map { PlanePoint(x: $0.x, y: $0.y) }
                if line.barred, let bar = LetteringShape.bar(over: line) { points += bar }
            }
            #expect(!points.isEmpty)
            var worst = (angle: 0.0, slot: Double.infinity, outer: -Double.infinity)
            for p in points {
                // The point's direction past the dial's start, unwrapped near the cell's middle.
                let dx = -(p.x - saros.center.x), dy = p.y - saros.center.y  // seen from the back
                var off = (atan2(dx, dy) * 180 / .pi - saros.start - middle).truncatingRemainder(dividingBy: 360)
                if off > 180 { off -= 360 } else if off < -180 { off += 360 }
                let degrees = middle + off, radius = p.distance(to: saros.center)
                worst.angle = max(worst.angle, abs(off))
                worst.slot = min(worst.slot, saros.distanceToSlotLine(p), BackDialLayout.metonic.distanceToSlotLine(p))
                worst.outer = max(worst.outer, radius - saros.scaleOuterRadius(degreesPastStart: degrees))
                #expect(radius > saros.slotPoint(degreesPastStart: degrees).distance(to: saros.center), "cell \(glyph.cell)")
            }
            #expect(worst.angle < perCell / 2, "cell \(glyph.cell): \(worst.angle)° from the middle of a \(perCell)° cell")
            #expect(worst.slot >= clearance, "cell \(glyph.cell): \(worst.slot) mm from a slot's center line")
            #expect(worst.outer < 0, "cell \(glyph.cell): \(worst.outer) mm past the scale's outer edge")
        }
    }

    /// A barred index letter's bar sits just over its own letter and nearer it than the line
    /// above, so it neither touches the Σ or Η there (or runs through MOON or SUN) nor reads as
    /// underlining it: the method of `BackPlateInscriptionTests/barsSitOverTheirOwnLetters`.
    /// Heights are measured along the mark's own up direction from the index letter's middle.
    @Test(arguments: LetteringLanguage.allCases)
    func barsSitOverTheirOwnLetters(_ language: LetteringLanguage) throws {
        var barredMarks = 0
        for glyph in EclipseGlyphs.all {
            let mark = BackDialLayout.glyphMark(glyph, language)
            guard let k = mark.firstIndex(where: \.barred), k > 0 else { continue }
            barredMarks += 1
            let index = mark[k], above = mark[k - 1]
            let tip = index.center.movedSeenFromBack(1, clockwiseFromTwelve: index.upDegrees)
            let up = (x: tip.x - index.center.x, y: tip.y - index.center.y)
            func height(x: Double, y: Double) -> Double {
                (x - index.center.x) * up.x + (y - index.center.y) * up.y
            }
            func heights(_ line: Lettering) -> [Double] {
                var all: [Double] = []
                for outline in LetteringShape.outlines(of: line) {
                    for loop in [outline.outer] + outline.holes { all += loop.map { height(x: $0.x, y: $0.y) } }
                }
                return all
            }
            let bar = try #require(LetteringShape.bar(over: index))
            let y = height(x: bar[0].x, y: bar[0].y)
            let half = index.height * LetteringShape.barWidth / 2
            let top = try #require(heights(index).max()), bottom = try #require(heights(above).min())
            let own = y - half - top, gap = bottom - (y + half)
            #expect(own > 0 && own <= gap / 2,
                    "cell \(glyph.cell): the bar \(own) mm over its letter, \(gap) mm under the line above")
        }
        #expect(barredMarks > 0)
    }

    /// Letters with and without counters are closed solids; Θ and Ο have one hole each, Β two;
    /// a letter's capital height is the height asked for; a bar adds to the mesh.
    @Test func lettersAreClosedSolidsOfTheRightHeight() {
        let center = PlanePoint(x: 0, y: 0)
        for (text, holes) in [("Σ", 0), ("Η", 0), ("Θ", 1), ("Ο", 1), ("Β", 2), ("Α", 1), ("2", 0)] {
            let line = Lettering(text: text, barred: false, center: center, upDegrees: 0, height: 1.4)
            let outlines = LetteringShape.outlines(of: line)
            #expect(outlines.reduce(0) { $0 + $1.holes.count } == holes, "\(text)")
            #expect(MeshChecks.edgeProblems(LetteringShape.mesh([line], depth: 0.06)).isEmpty, "\(text)")
            #expect(outlines.allSatisfy { $0.area > 0 }, "\(text)")
        }
        // Η's flat top and bottom are the capital height apart (upright, seen from the back: y up),
        // within 0.03 mm.
        let eta = LetteringShape.outlines(of: Lettering(text: "Η", barred: false, center: center, upDegrees: 0, height: 1.4))
        let ys = eta.flatMap(\.outer).map(\.y)
        #expect(abs((ys.max()! - ys.min()!) - 1.4) < 0.03)
        let plain = LetteringShape.mesh([Lettering(text: "Α", barred: false, center: center, upDegrees: 0, height: 1.4)], depth: 0.06)
        let barred = LetteringShape.mesh([Lettering(text: "Α", barred: true, center: center, upDegrees: 0, height: 1.4)], depth: 0.06)
        #expect(barred.triangleCount > plain.triangleCount)
    }
}
