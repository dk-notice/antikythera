import Foundation
@testable import Mechanism
import Testing
@testable import Geometry

/// The back dials' inscriptions besides the glyphs (`BackDialInscriptions.swift`): what each cell
/// and dial says against the modern readings [IAM2016 §4.4], and that every letter stays in its
/// place, clear of the slots, the dividers and each other's places.
@Suite struct BackInscriptionTests {
    let metonic = BackDialLayout.metonic

    /// Every point of a line's letters, as drawn (squeezed to its width).
    func points(_ lines: [Lettering]) -> [PlanePoint] {
        lines.flatMap { line in
            LetteringShape.outlines(of: line).flatMap { [$0.outer] + $0.holes }.flatMap { $0 }.map { PlanePoint(x: $0.x, y: $0.y) }
        }
    }

    /// A point's direction about the Metonic axis, degrees past the dial's start, unwrapped to
    /// within half a turn of `near`.
    func degreesPastStart(_ p: PlanePoint, near: Double) -> Double {
        let dx = -(p.x - metonic.center.x), dy = p.y - metonic.center.y  // seen from the back
        var off = (atan2(dx, dy) * 180 / .pi - metonic.start - near).truncatingRemainder(dividingBy: 360)
        if off > 180 { off -= 360 } else if off < -180 { off += 360 }
        return near + off
    }

    /// Each cell names its month, line by line, with the year sign and number above the first
    /// month of each year and nowhere else; never more than three lines.
    @Test func everyCellNamesItsMonth() {
        for cell in 1...235 {
            let month = MetonicCalendar.month(inCell: cell)
            let lines = BackDialLayout.monthLettering(cell: cell).map(\.text)
            let forms = BackDialLayout.monthLines[month.number - 1]
            let first = month.number == 1 && !month.isRepeat
            #expect(lines.count <= 3, "cell \(cell)")
            #expect(lines.first == (first ? "L" + BackDialLayout.greekNumeral(month.year) : lines.first), "cell \(cell)")
            #expect(lines.dropFirst(first ? 1 : 0).joined() == forms.narrow.joined(), "cell \(cell)")
        }
        #expect(BackDialLayout.monthLines.allSatisfy { $0.narrow.joined() == $0.wide.joined() })
    }

    /// The cells read on Fragment B say what is drawn there, letter for letter once the
    /// edition's accents and line breaks are taken out (cells read only in part are left out),
    /// and the six year numbers read are those drawn [IAM2016 §4.4 i].
    @Test func theCellsReadOnTheDialSayWhatIsDrawn() {
        // [IAM2016 §4.4 i]: cell, the month's name as read (whole, or completed where the edition
        // brackets only a letter or two).
        let read: [(Int, String)] = [
            (2, "ΚΡΑΝΕΙΟΣ"), (32, "ΕΥΚΛΕΙΟΣ"), (33, "ΑΡΤΕΜΙΣΙΟΣ"), (36, "ΑΓΡΙΑΝΙΟΣ"), (38, "ΑΠΕΛΛΑΙΟΣ"),
            (41, "ΛΑΝΟΤΡΟΠΙΟΣ"), (42, "ΜΑΧΑΝΕΥΣ"), (43, "ΔΩΔΕΚΑΤΕΥΣ"), (45, "ΑΡΤΕΜΙΣΙΟΣ"), (46, "ΨΥΔΡΕΥΣ"),
            (48, "ΑΓΡΙΑΝΙΟΣ"), (49, "ΠΑΝΑΜΟΣ"), (79, "ΜΑΧΑΝΕΥΣ"), (87, "ΑΠΕΛΛΑΙΟΣ"), (89, "ΚΡΑΝΕΙΟΣ"),
            (91, "ΜΑΧΑΝΕΥΣ"), (92, "ΔΩΔΕΚΑΤΕΥΣ"), (95, "ΨΥΔΡΕΥΣ"), (96, "ΓΑΜΕΙΛΙΟΣ"),
            (129, "ΜΑΧΑΝΕΥΣ"), (135, "ΑΓΡΙΑΝΙΟΣ"), (136, "ΠΑΝΑΜΟΣ"), (137, "ΑΠΕΛΛΑΙΟΣ"), (142, "ΔΩΔΕΚΑΤΕΥΣ"),
            (178, "ΜΑΧΑΝΕΥΣ"), (180, "ΕΥΚΛΕΙΟΣ"), (181, "ΑΡΤΕΜΙΣΙΟΣ"), (183, "ΓΑΜΕΙΛΙΟΣ"), (186, "ΑΠΕΛΛΑΙΟΣ"),
            (235, "ΑΠΕΛΛΑΙΟΣ"),
        ]  // [IAM2016 §4.4 i]
        for (cell, name) in read {
            let lines = BackDialLayout.monthLettering(cell: cell).map(\.text)
            #expect(lines.filter { !$0.hasPrefix("L") }.joined() == name, "cell \(cell)")
        }
        let years = [1: "LΑ", 39: "LΔ", 88: "LΗ", 138: "LΙΒ", 175: "LΙΕ", 187: "LΙϚ"]  // [IAM2016 §4.4 i]
        for (cell, year) in years { #expect(BackDialLayout.monthLettering(cell: cell).first?.text == year, "cell \(cell)") }
    }

    /// Every letter of every cell lies within its cell: between its dividers (less the margin),
    /// outside its slot, and 0.3 mm clear of both spirals' slots, as the glyphs do
    /// (`GlyphMarkTests/everyMarkStaysInsideItsCell`). In either language (step 27h).
    @Test(arguments: LetteringLanguage.allCases)
    func everyMonthStaysInsideItsCell(_ language: LetteringLanguage) {
        let clearance = BackDialLayout.slotWidth / 2 + BackDialLayout.engravingClearance
        let perCell = 360 / metonic.cellsPerTurn
        for cell in 1...235 {
            let middle = (Double(cell) - 0.5) * perCell
            let lines = BackDialLayout.monthLettering(cell: cell, language)
            #expect(!points(lines).isEmpty)
            for line in lines {
            for p in points([line]) {
                let degrees = degreesPastStart(p, near: middle), radius = p.distance(to: metonic.center)
                // The divider's distance from the point, across the radial line it lies nearest.
                let side = abs(degrees - middle) * .pi / 180 * radius
                let room = (perCell / 2) * .pi / 180 * radius
                #expect(side < room - 0.15, "cell \(cell): a letter \(room - side) mm from a divider")
                #expect(radius > metonic.slotPoint(degreesPastStart: degrees).distance(to: metonic.center), "cell \(cell)")
                #expect(metonic.distanceToSlotLine(p) >= clearance, "cell \(cell), \(line.text): \(metonic.distanceToSlotLine(p)) mm from the slot's line")
                #expect(BackDialLayout.saros.distanceToSlotLine(p) >= clearance, "cell \(cell): near the Saros slot")
                #expect(radius < BackDialLayout.ownScaleOuterRadius(of: metonic, degreesPastStart: degrees), "cell \(cell): past its part of the scale")
                #expect(BackDialLayout.isInOwnScale(p, of: metonic), "cell \(cell): in the Saros dial's half")
            }
            }
        }
    }

    /// No English line in a Metonic cell is squeezed past legibility by keeping its corners clear
    /// of the next slot (`cellLettering`'s `cornersInside`, step 27h): each is drawn at least 70%
    /// of its natural width, about what the Greek gets in the narrow inner cells (77% at worst).
    /// "YEAR 2" would come down to 55% in cell 14, hence "YR 2".
    @Test func englishCellLinesStayReadable() {
        for cell in 1...235 {
            for line in BackDialLayout.monthLettering(cell: cell, .english) {
                let xs = LetteringShape.letterLoops(line.text, height: line.height, engraversForms: false).flatMap { $0 }.map(\.x)
                let ratio = line.maxWidth! / (xs.max()! - xs.min()!)
                #expect(ratio >= 0.7, "cell \(cell): \(line.text) at \(ratio) of its width")
            }
        }
    }

    /// Where the two outermost slots meet, the strip between them is split between the dials, as
    /// IAM2016's reconstruction draws it: exactly Metonic cells 189, 190, 234 and 235 and Saros
    /// cells 168 to 170 and 221 to 223 lose part of their strip [IAM2016 Fig. 4.1]. No line of
    /// either scale, no glyph and no month reaches into the other dial's half, and the split
    /// cells' letters stay at least 0.85 mm tall (cell 189's are about 0.9).
    @Test func theSharedStripIsSplitBetweenTheDials() {
        let saros = BackDialLayout.saros
        func splitCells(_ spiral: BackDialLayout.Spiral) -> [Int] {
            (1...spiral.cells).filter { cell in
                let degrees = (Double(cell) - 0.5) * 360 / spiral.cellsPerTurn
                return BackDialLayout.ownScaleOuterRadius(of: spiral, degreesPastStart: degrees)
                    < spiral.scaleOuterRadius(degreesPastStart: degrees) - 0.01
            }
        }
        #expect(splitCells(metonic) == [189, 190, 234, 235])
        #expect(splitCells(saros) == [168, 169, 170, 221, 222, 223])
        for spiral in [metonic, saros] {
            var lines = BackDialLayout.cellDividers(of: spiral).map { [$0.inner, $0.outer] } + BackDialLayout.scaleOuterEdge(of: spiral)
            if spiral == metonic { lines += BackDialLayout.skippedDayDividers().map { [$0.inner, $0.outer] } }
            for line in lines {
                for (a, b) in zip(line, line.dropFirst()) {
                    for t in stride(from: 0.0, through: 1.0, by: 0.1) {
                        let p = PlanePoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
                        #expect(BackDialLayout.isInOwnScale(p, of: spiral), "\(spiral.name) line at \(p)")
                    }
                }
            }
        }
        for glyph in EclipseGlyphs.all {
            for p in points(BackDialLayout.glyphMark(glyph)) {
                #expect(BackDialLayout.isInOwnScale(p, of: saros), "glyph in cell \(glyph.cell)")
            }
        }
        for cell in 1...235 {
            #expect(BackDialLayout.monthLettering(cell: cell).allSatisfy { $0.height >= 0.85 }, "cell \(cell)")
        }
        // A cell that loses any room takes its month's shortest form.
        for cell in 1...235 where BackDialLayout.roomLost(in: metonic, cell: cell) > 0 {
            let month = MetonicCalendar.month(inCell: cell)
            let forms = BackDialLayout.monthLines[month.number - 1]
            let shortest = ([forms.narrow, forms.wide] + [BackDialLayout.shortMonthLines[month.number]].compactMap { $0 }).map(\.count).min()!
            #expect(BackDialLayout.monthLettering(cell: cell).filter { !$0.text.hasPrefix("L") }.count == shortest, "cell \(cell)")
        }
        #expect(BackDialLayout.monthLettering(cell: 189).map(\.text) == ["ΛΑΝΟΤΡΟ", "ΠΙΟΣ"])
        // Where the edition reads a month's line breaks, the cell keeps them: Λανοτρό|πιος in
        // cell 226, on a wide turn whose rule would split it in three.
        for (cell, read) in BackDialLayout.readMonthLines {
            #expect(BackDialLayout.monthLettering(cell: cell).filter { !$0.text.hasPrefix("L") }.map(\.text) == read, "cell \(cell)")
            #expect(read.joined() == MarkingEvidence.metonicReadings[cell]?.uppercased(), "cell \(cell)")
        }
    }

    /// The skipped days stand in their partial cells: the numeral the table gives, between the
    /// dividers' short runs, inside the innermost turn's slot and no deeper than the runs reach;
    /// in digits too (step 27h).
    @Test(arguments: LetteringLanguage.allCases)
    func skippedDaysStandInTheirPartialCells(_ language: LetteringLanguage) {
        let lines = BackDialLayout.skippedDayLettering(language)
        #expect(lines.map(\.text) == MetonicCalendar.skippedDayByRadius.keys.sorted().map {
            BackDialLayout.numeral(MetonicCalendar.skippedDayByRadius[$0]!, language)
        })
        if language == .greek { #expect(lines.first?.text == "Α" && lines.last?.text == "ΚΖ") }
        let perCell = 360 / metonic.cellsPerTurn
        let clearance = BackDialLayout.slotWidth / 2 + BackDialLayout.engravingClearance
        for (radiusCell, line) in zip(MetonicCalendar.skippedDayByRadius.keys.sorted(), lines) {
            let middle = (Double(radiusCell) - 0.5) * perCell
            for p in points([line]) {
                let degrees = degreesPastStart(p, near: middle), r = p.distance(to: metonic.center)
                let edge = metonic.slotPoint(degreesPastStart: degrees).distance(to: metonic.center) - BackDialLayout.slotWidth / 2
                #expect(abs(degrees - middle) * .pi / 180 * r < perCell / 2 * .pi / 180 * r - 0.15, "e\(radiusCell)")
                #expect(r < edge && r > edge - BackDialLayout.skippedDayStripDepth, "e\(radiusCell)")
                #expect(metonic.distanceToSlotLine(p) >= clearance, "e\(radiusCell)")
            }
        }
        #expect(BackDialLayout.skippedDayDividers().count == 47)
    }

    /// Nothing inside the Metonic spiral overlaps: the small dials and their words keep 0.3 mm
    /// from the skipped-day strip (its runs and numerals), and the Callippic dial too; in either
    /// language.
    @Test(arguments: LetteringLanguage.allCases)
    func theSmallDialsClearTheSkippedDayStrip(_ language: LetteringLanguage) {
        let strip = BackDialLayout.slotWidth / 2 + BackDialLayout.skippedDayStripDepth + BackDialLayout.engravingClearance
        let games = points(BackDialLayout.gamesLettering(language))
        for p in games { #expect(metonic.distanceToSlotLine(p) >= strip, "Games: \(metonic.distanceToSlotLine(p)) mm from the slot's line") }
        for dial in [BackDialLayout.games, BackDialLayout.callippic] {
            let rim = (0..<360).map { dial.center.movedSeenFromBack(dial.radius, clockwiseFromTwelve: Double($0)) }
            let nearest = rim.map(metonic.distanceToSlotLine).min()!
            #expect(nearest >= strip, "\(dial.name)'s rim: \(nearest) mm from the slot's line")
        }
    }

    /// The Games dial: each year number inside its quadrant, between the tilted dividers; each
    /// year's two festivals outside the rim beside it, the first nearer the rim; all with tops to
    /// the center, read anticlockwise [IAM2016 §4.4 iii, p.174]; in English in the same places.
    @Test(arguments: LetteringLanguage.allCases)
    func gamesDialNamesEachYearsFestivals(_ language: LetteringLanguage) {
        let dial = BackDialLayout.games
        let lines = BackDialLayout.gamesLettering(language)
        if language == .greek {
            #expect(lines.map(\.text) == ["LΑ", "ΙΣΘΜΙΑ", "ΟΛΥΜΠΙΑ", "LΒ", "ΝΕΜΕΑ", "ΝΑΑ", "LΓ", "ΙΣΘΜΙΑ", "ΠΥΘΙΑ", "LΔ", "ΝΕΜΕΑ", "ΑΛΙΕΙΑ"])
        }
        for year in 1...4 {
            let middle = BackDialLayout.gamesQuadrantMiddle(year: year)
            let group = Array(lines[(3 * (year - 1))..<(3 * year)])
            for (k, line) in group.enumerated() {
                for p in points([line]) {
                    let dx = -(p.x - dial.center.x), dy = p.y - dial.center.y
                    var off = (atan2(dx, dy) * 180 / .pi - middle).truncatingRemainder(dividingBy: 360)
                    if off > 180 { off -= 360 } else if off < -180 { off += 360 }
                    #expect(abs(off) < 45, "year \(year) line \(k): \(off)° from its quadrant's middle")
                    let r = p.distance(to: dial.center)
                    if k == 0 { #expect(r < dial.radius - 0.3 && r > BackDialLayout.smallPointerHubRadius + 0.3, "year \(year)") }
                    else { #expect(r > dial.radius + 0.15, "year \(year): \(line.text) on the rim") }
                }
            }
            #expect(group[1].radius! < group[2].radius!)
        }
    }

    /// A line read from the back round a small dial runs anticlockwise seen from the back, with its
    /// tops towards the center: the start of the line lies clockwise of its end, and the tops
    /// nearer the center than the feet. So the letters aren't mirrored.
    @Test func curvedBackLinesReadAnticlockwiseWithTopsIn() {
        let dial = BackDialLayout.games
        let line = Lettering(text: "ΝΑΑ", inwardAround: dial.center, radius: 14, clockwiseFromTwelveSeenFromBack: 90, height: 1.2)
        func seenFromBack(_ p: PlanePoint) -> Double { atan2(-(p.x - dial.center.x), p.y - dial.center.y) * 180 / .pi }
        let start = LetteringShape.place(SIMD2(-2, 0), on: line), end = LetteringShape.place(SIMD2(2, 0), on: line)
        #expect(seenFromBack(start) > seenFromBack(end))
        let top = LetteringShape.place(SIMD2(0, 0.6), on: line), foot = LetteringShape.place(SIMD2(0, -0.6), on: line)
        #expect(top.distance(to: dial.center) < foot.distance(to: dial.center))
        #expect(abs(line.center.distance(to: dial.center) - 14) < 1e-9)
    }

    /// The Exeligmos dial reads Η (8) in its second sector and ΙϚ (16) in its third, inside the
    /// rim; the first is blank [IAM2016 §4.4 v]. In English, 8 and 16 in the same places.
    @Test(arguments: LetteringLanguage.allCases)
    func exeligmosDialReadsItsHours(_ language: LetteringLanguage) {
        let dial = BackDialLayout.exeligmos
        let lines = BackDialLayout.exeligmosLettering(language)
        #expect(lines.map(\.text) == (language == .greek ? ["Η", "ΙϚ"] : ["8", "16"]))
        for (sector, line) in zip([2, 3], lines) {
            for p in points([line]) {
                let dx = -(p.x - dial.center.x), dy = p.y - dial.center.y
                let past = ((atan2(dx, dy) * 180 / .pi - dial.zero).truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
                #expect(Int(past / 120) + 1 == sector, "\(line.text)")
                #expect(p.distance(to: dial.center) < dial.radius - 0.3)
            }
        }
    }

    /// Greek numerals as the plate writes them: 6 is Ϛ, 16 ΙϚ, 30 Λ.
    @Test func greekNumerals() {
        #expect((1...10).map(BackDialLayout.greekNumeral) == ["Α", "Β", "Γ", "Δ", "Ε", "Ϛ", "Ζ", "Η", "Θ", "Ι"])
        #expect(BackDialLayout.greekNumeral(16) == "ΙϚ" && BackDialLayout.greekNumeral(23) == "ΚΓ" && BackDialLayout.greekNumeral(30) == "Λ")
    }

    /// The letters new to the back are closed solids, Ϛ (from a fallback font, no taller than the
    /// capitals) among them; and a line wider than its limit is squeezed to it, a narrower one
    /// left alone.
    @Test func newLettersAreSolidsAndLongLinesAreSqueezed() {
        let center = PlanePoint(x: 0, y: 0)
        for text in ["Ϛ", "Ψ", "Φ", "Ω", "L", "Ξ"] {
            let line = Lettering(text: text, barred: false, center: center, upDegrees: 0, height: 1.4)
            #expect(MeshChecks.edgeProblems(LetteringShape.mesh([line], depth: 0.06)).isEmpty, "\(text)")
            #expect(!LetteringShape.outlines(of: line).isEmpty, "\(text)")
        }
        // Ϛ comes from a fallback font, its top scaled down to the capitals' (0.7 above the middle).
        let stigma = points([Lettering(text: "Ϛ", barred: false, center: center, upDegrees: 0, height: 1.4)]).map(\.y)
        #expect(stigma.max()! < 0.7 + 0.03)
        func width(_ maxWidth: Double?) -> Double {
            let xs = points([Lettering(text: "ΤΡΟΠΙ", barred: false, center: center, upDegrees: 0, height: 1.4, maxWidth: maxWidth)]).map(\.x)
            return xs.max()! - xs.min()!
        }
        #expect(width(nil) > 4)
        #expect(abs(width(4) - 4) < 1e-9)
        #expect(width(20) == width(nil))
    }
}
