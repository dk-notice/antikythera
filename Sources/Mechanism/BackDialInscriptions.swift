#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// The back dials' inscriptions besides the eclipse glyphs (`BackDialLayout.glyphMark`): the
/// Metonic months and year numbers in their cells, the skipped days inside the innermost turn,
/// the Games dial's years and festivals, and the Exeligmos dial's hours. What each says comes from
/// the modern readings [IAM2016 §4.4]; where each goes, from the dials' shapes. All in Greek
/// capitals without accents, as the plate has them. Built in step 25a.
extension BackDialLayout {
    /// The letters' height in the Metonic cells: "about 1.2 mm ... in the inscriptions on the
    /// back spiral dials" [FJ2012 §1] (until step 50, the glyphs' 1.4, chosen). Three lines (as in
    /// the year cells [IAM2016 §4.4 i]) fit the 6 mm strip between turns with room to spare.
    public static let monthLetterHeight = 1.2  // [FJ2012 §1]
    public static let monthLineSpacing = 1.6                 // chosen: 0.4 mm between lines, as at 1.4 before step 50 (step 25a)
    /// The small inscriptions: the skipped days and the small dials' words, at the low end of the
    /// letters measured, 1.2 to 2.7 mm [FJ2012], so the Games dial's names clear the numerals
    /// inside the spiral.
    public static let smallLetterHeight = 1.2  // [FJ2012]: the smallest letters measured
    public static let smallLineSpacing = 1.6   // chosen: not published (step 25a)
    /// The room kept between a line of letters and the lines and edges around it.
    static let letterMargin = 0.3  // chosen: as `engravingClearance` (step 25a)

    // MARK: Greek

    /// The months as written in the cells, line by line, in the order of
    /// `MetonicCalendar.monthNames`: first where the cells are narrow (turns 1 to 3), then where
    /// they are wide (turns 4 and 5). The splits are those read on the dial; where it splits a
    /// name both ways (Κρα|νεῖ|ος and Κρα|νεῖος), the three-line form is taken for the inner
    /// turns [IAM2016 §4.4 i]. The edition's hyphens mark the breaks; the plate has none.
    public static let monthLines: [(narrow: [String], wide: [String])] = [
        (["ΦΟΙΝΙ", "ΚΑΙΟΣ"], ["ΦΟΙΝΙ", "ΚΑΙΟΣ"]),
        (["ΚΡΑ", "ΝΕΙ", "ΟΣ"], ["ΚΡΑ", "ΝΕΙΟΣ"]),
        (["ΛΑΝΟ", "ΤΡΟΠΙ", "ΟΣ"], ["ΛΑΝΟ", "ΤΡΟΠΙ", "ΟΣ"]),
        (["ΜΑΧΑ", "ΝΕΥΣ"], ["ΜΑΧΑ", "ΝΕΥΣ"]),
        (["ΔΩΔΕ", "ΚΑΤΕ", "ΥΣ"], ["ΔΩΔΕ", "ΚΑΤΕΥΣ"]),
        (["ΕΥ", "ΚΛΕΙ", "ΟΣ"], ["ΕΥ", "ΚΛΕΙΟΣ"]),
        (["ΑΡΤΕ", "ΜΙΣΙ", "ΟΣ"], ["ΑΡΤΕ", "ΜΙΣΙΟΣ"]),
        (["ΨΥ", "ΔΡΕΥΣ"], ["ΨΥ", "ΔΡΕΥΣ"]),
        (["ΓΑΜΕΙ", "ΛΙΟΣ"], ["ΓΑΜΕΙ", "ΛΙΟΣ"]),
        (["ΑΓΡΙ", "ΑΝΙΟΣ"], ["ΑΓΡΙΑ", "ΝΙΟΣ"]),
        (["ΠΑΝΑ", "ΜΟΣ"], ["ΠΑΝΑ", "ΜΟΣ"]),
        (["ΑΠΕΛ", "ΛΑΙΟΣ"], ["ΑΠΕΛ", "ΛΑΙΟΣ"]),
    ]  // [IAM2016 §4.4 i]

    /// Shorter forms the dial also uses, by month number, for a cell whose strip is shared with the
    /// Saros dial beside the junction (`isInOwnScale`): Λανοτρό|πιος, read in cell 226
    /// [IAM2016 §4.4 i].
    public static let shortMonthLines = [3: ["ΛΑΝΟΤΡΟ", "ΠΙΟΣ"]]  // [IAM2016 §4.4 i, cell 226]

    /// The one cell that keeps the edition's line breaks over its turn's rule: cell 226, on turn
    /// 5, is engraved Λανοτρό|πιος, not the wide turns' three lines. Every other cell, read or
    /// not, is split by its turn's rule.
    public static let readMonthLines = [226: ["ΛΑΝΟΤΡΟ", "ΠΙΟΣ"]]  // [IAM2016 §4.4 i, cell 226]

    /// The sign for "year" before a year number, an L-shaped mark (the edition's "(ἔτος)", which
    /// its apparatus describes as L) [IAM2016 §4.4 i].
    public static let yearSign = "L"  // [IAM2016 §4.4 i, apparatus to cell 1]

    /// A number in Greek alphabetic numerals, 1 ... 39: Α to Θ for 1 to 9 with Ϛ (stigma) for 6,
    /// Ι, Κ, Λ for the tens. The edition's numeral mark (΄) is left off: the plate's own marking of
    /// numerals isn't described.
    public static func greekNumeral(_ n: Int) -> String {
        precondition((1...39).contains(n), "greekNumeral: \(n) out of range")
        let units = ["", "Α", "Β", "Γ", "Δ", "Ε", "Ϛ", "Ζ", "Η", "Θ"]
        let tens = ["", "Ι", "Κ", "Λ"]
        return tens[n / 10] + units[n % 10]
    }

    /// A number as the dials write it: a Greek numeral, or in English in digits (step 27h).
    public static func numeral(_ n: Int, _ language: LetteringLanguage) -> String {
        language == .greek ? greekNumeral(n) : String(n)
    }

    /// A Greek line of a dial's words put in English: a name's lines spelled in Latin letters
    /// (`EnglishLettering.transliterated`), anything else said as `english`.
    static func inEnglish(_ lines: [Lettering], names: Range<Int>) -> [Lettering] {
        let spelled = EnglishLettering.transliterated(lines[names].map(\.text))
        return lines.enumerated().map { k, line in
            names.contains(k) ? line.saying(spelled[k - names.lowerBound].text, places: spelled[k - names.lowerBound].places) : line
        }
    }

    // MARK: The Metonic dial

    /// The lines in Metonic cell `cell` (1 ... 235), outermost first: the year sign and number in
    /// the first month of each year, then the month's name (its shortest form in a cell that loses
    /// room to the shared strip). Placed as the glyphs are on the Saros dial: centered in the
    /// cell's strip, on the line through its middle, tops facing out; each line kept between the
    /// cell's dividers. In English the year reads "YR 1" and the month is spelled in Latin
    /// letters, line by line as the Greek is split.
    public static func monthLettering(cell: Int, _ language: LetteringLanguage = .greek) -> [Lettering] {
        let month = MetonicCalendar.month(inCell: cell)
        let forms = monthLines[month.number - 1]
        let turn = (cell - 1) / 47 + 1
        let year = month.number == 1 && !month.isRepeat ? [yearSign + greekNumeral(month.year)] : []
        // A cell beside the junction keeps only part of its strip: it takes its month's shortest form.
        let isShared = roomLost(in: metonic, cell: cell) > 0
        let name = readMonthLines[cell] ?? (isShared ? ([forms.narrow, forms.wide] + [shortMonthLines[month.number]].compactMap { $0 }).min { $0.count < $1.count }!
            : turn <= 3 ? forms.narrow : forms.wide)
        let lines = year + name
        let lost = MarkingEvidence.lostPlaces(in: lines, reading: MarkingEvidence.metonicReadings[cell])
        let greek = zip(cellLettering(lines.map { ($0, false) }, in: metonic, cell: cell, height: monthLetterHeight,
                                      spacing: monthLineSpacing, cornersInside: language == .english), lost).map { $0.losing($1) }
        guard language == .english else { return greek }
        let english = inEnglish(greek, names: year.count ..< greek.count)
        return year.isEmpty ? english : [english[0].saying(EnglishLettering.year(month.year))] + english.dropFirst()
    }

    /// Lines centered in a spiral's cell, top to bottom, on the line through the cell's middle,
    /// tops facing out, each no wider than the cell between its dividers at the line's foot, less
    /// a margin each side. The cell runs from its slot to its scale's outer edge, or, beside the
    /// junction of the two spirals, to where its half of the shared strip ends
    /// (`ownScaleOuterRadius`); where that leaves less room than the lines need, with
    /// `letterMargin` at each end, the letters and their spacing shrink together to fit.
    /// With `cornersInside`, each line is also kept narrow enough that its top corners keep
    /// `engravingClearance` from the next turn's slot: a straight line's ends reach farther out
    /// than its middle, which the Greek's short lines never feel but English's wider ones do
    /// (step 27h).
    static func cellLettering(_ lines: [(text: String, barred: Bool)], in spiral: Spiral, cell: Int,
                              height: Double, spacing: Double, cornersInside: Bool = false,
                              barHeight: Double? = nil) -> [Lettering] {
        let degrees = (Double(cell) - 0.5) * 360 / spiral.cellsPerTurn
        let inner = spiral.scaleInnerRadius(degreesPastStart: degrees)
        let outer = spiral.scaleOuterRadius(degreesPastStart: degrees) - roomLost(in: spiral, cell: cell)
        let needed = height + Double(lines.count - 1) * spacing
        // 0.1 mm more at each end when shrinking: round letters stand a little past the capitals.
        let fit = min(1, (outer - inner - 2 * (letterMargin + 0.1)) / needed)  // chosen (step 25a)
        let middle = (inner + outer) / 2
        let up = (spiral.start + degrees).truncatingRemainder(dividingBy: 360)
        let top = middle + Double(lines.count - 1) / 2 * spacing * fit
        return lines.enumerated().map { k, line in
            let radius = top - Double(k) * spacing * fit
            var maxWidth = chord(radius: radius - height * fit / 2, degrees: 360 / spiral.cellsPerTurn) - 2 * letterMargin
            if cornersInside {
                // The top corners, half the width either way along the line from the top of its
                // middle (a little above the capitals, for round letters' overshoot), narrowed in
                // small steps until both clear the slot.
                let overshoot = 0.03  // chosen: the least that keeps every English line clear (step 27h)
                let step = 0.05       // chosen: fine against letters about 1.4 mm high (step 27h)
                let middle = spiral.point(radius: radius, degreesPastStart: degrees)
                let top = spiral.point(radius: radius + height * fit / 2 + overshoot, degreesPastStart: degrees)
                let rise = top.distance(to: middle)
                let along = (x: -(top.y - middle.y) / rise, y: (top.x - middle.x) / rise)
                func clears(_ width: Double) -> Bool {
                    [-1.0, 1].allSatisfy { side in
                        let corner = PlanePoint(x: top.x + side * along.x * width / 2, y: top.y + side * along.y * width / 2)
                        return spiral.distanceToSlotLine(corner) >= slotWidth / 2 + engravingClearance
                    }
                }
                while maxWidth > step, !clears(maxWidth) { maxWidth -= step }
            }
            return Lettering(text: line.text, barred: line.barred, center: spiral.point(radius: radius, degreesPastStart: degrees),
                             upDegrees: up, height: height * fit, maxWidth: maxWidth, barHeight: barHeight)
        }
    }

    /// How much of a cell's depth the strip shared at the junction takes (0 for most cells),
    /// measured across the cell's middle half, where its letters spread.
    static func roomLost(in spiral: Spiral, cell: Int) -> Double {
        let degrees = (Double(cell) - 0.5) * 360 / spiral.cellsPerTurn
        let quarter = 90 / spiral.cellsPerTurn
        return [-quarter, 0, quarter].map {
            spiral.scaleOuterRadius(degreesPastStart: degrees + $0) - ownScaleOuterRadius(of: spiral, degreesPastStart: degrees + $0)
        }.max()!
    }

    /// The width across a wedge of `degrees` at `radius` from its point.
    static func chord(radius: Double, degrees: Double) -> Double {
        2 * radius * sin(degrees / 2 * .pi / 180)
    }

    /// How far inside the innermost turn the cell dividers run on, round the whole turn: room for
    /// the skipped-day numerals between them. The dial's lines "continued slightly inside" the
    /// spiral [J2020 §2]; how far isn't given.
    /// A little more than the numerals and their margins, as round letters stand past the capitals' height.
    public static let skippedDayStripDepth = smallLetterHeight + 2 * letterMargin + 0.3  // chosen: room for the numerals (step 25a)

    /// The dividers' short continuations inside the innermost turn, one at each of its 47 cells'
    /// starts, from the slot's inner edge inward by `skippedDayStripDepth` [J2020 §2; IAM2016 §4.1].
    public static func skippedDayDividers() -> [(inner: PlanePoint, outer: PlanePoint)] {
        (0..<47).map { cell in
            let degrees = Double(cell) * 360 / metonic.cellsPerTurn
            let edge = metonic.slotPoint(degreesPastStart: degrees).distance(to: metonic.center) - slotWidth / 2
            return (metonic.point(radius: edge - skippedDayStripDepth, degreesPastStart: degrees),
                    metonic.point(radius: edge, degreesPastStart: degrees))
        }
    }

    /// The skipped days inside the innermost turn, each in its partial cell (e1 ... e47) on the
    /// radius of the months it applies to (`MetonicCalendar.skippedDayByRadius`), tops facing out.
    public static func skippedDayLettering(_ language: LetteringLanguage = .greek) -> [Lettering] {
        MetonicCalendar.skippedDayByRadius.keys.sorted().map { radius in
            let degrees = (Double(radius) - 0.5) * 360 / metonic.cellsPerTurn
            let edge = metonic.slotPoint(degreesPastStart: degrees).distance(to: metonic.center) - slotWidth / 2
            let middle = edge - skippedDayStripDepth / 2
            return Lettering(text: numeral(MetonicCalendar.skippedDayByRadius[radius]!, language), barred: false,
                             center: metonic.point(radius: middle, degreesPastStart: degrees),
                             upDegrees: (metonic.start + degrees).truncatingRemainder(dividingBy: 360),
                             height: smallLetterHeight,
                             maxWidth: chord(radius: middle - smallLetterHeight / 2, degrees: 360 / metonic.cellsPerTurn) - 2 * letterMargin)
                .losingAll(MarkingEvidence.skippedDayReadings[radius] == nil)  // [IAM2016 §4.4 ii] (step 27f)
                .written(in: language)
        }
    }

    // MARK: The small dials

    /// The festivals in Greek, in the order of `BackDials.festivalsByGamesYear`.
    public static let festivalNames = [["ΙΣΘΜΙΑ", "ΟΛΥΜΠΙΑ"], ["ΝΕΜΕΑ", "ΝΑΑ"], ["ΙΣΘΜΙΑ", "ΠΥΘΙΑ"], ["ΝΕΜΕΑ", "ΑΛΙΕΙΑ"]]  // [IAM2016 §4.4 iii]

    /// The middle of the Games dial's quadrant for `year` (1 ... 4), degrees clockwise from 12 seen
    /// from the back: year 1 in the lower right, the years running anticlockwise from the tilted
    /// divider below the center (`games.dividers`).
    public static func gamesQuadrantMiddle(year: Int) -> Double {
        games.dividers[0] - 45 - 90 * Double(year - 1)
    }

    /// The Games dial's inscriptions: inside each quadrant its year number, outside it two lines
    /// with the year's two festivals, the first nearer the rim. This is the one dial whose letters'
    /// tops face its center, so they read anticlockwise, the way its pointer runs [IAM2016 §4.4
    /// iii, §4.5 p.174]. In English, "YR 1" and the edition's names (`EnglishLettering`).
    public static func gamesLettering(_ language: LetteringLanguage = .greek) -> [Lettering] {
        let r = games.radius
        return (1...4).flatMap { year -> [Lettering] in
            let middle = gamesQuadrantMiddle(year: year)
            let number = Lettering(text: yearSign + greekNumeral(year), barred: false,
                                   center: games.center.movedSeenFromBack(r * 0.6, clockwiseFromTwelve: middle),  // chosen (step 25a)
                                   upDegrees: middle + 180, height: smallLetterHeight)
            let first = r + letterMargin + smallLetterHeight / 2
            // Every letter read but year 3's restored theta [IAM2016 §4.4 iii] (step 27f).
            let lost = MarkingEvidence.lostPlaces(in: festivalNames[year - 1],
                                                  reading: MarkingEvidence.festivalReadings[year]?.joined() ?? festivalNames[year - 1].joined())
            let names = festivalNames[year - 1].enumerated().map { k, name in
                Lettering(text: name, inwardAround: games.center, radius: first + Double(k) * smallLineSpacing,
                          clockwiseFromTwelveSeenFromBack: middle, height: smallLetterHeight).losing(lost[k])
            }
            guard language == .english else { return [number] + names }
            return [number.saying(EnglishLettering.year(year))]
                + names.enumerated().map { k, name in name.saying(EnglishLettering.festivalNames[year - 1][k]) }
        }
    }

    /// The Exeligmos dial's hours: Η (8) in the sector after the 5 o'clock divider and ΙϚ (16) in
    /// the one after the 9 o'clock divider; the first sector is blank [IAM2016 §4.4 v; J2020 §2].
    /// Inside the dial, tops facing out, as its pointer runs clockwise. In English, in digits.
    public static func exeligmosLettering(_ language: LetteringLanguage = .greek) -> [Lettering] {
        [(2, 8), (3, 16)].map { sector, hours in
            let middle = exeligmos.zero + 120 * (Double(sector) - 0.5)
            return Lettering(text: numeral(hours, language), barred: false,
                             center: exeligmos.center.movedSeenFromBack(exeligmos.radius * 0.6, clockwiseFromTwelve: middle),  // chosen (step 25a)
                             upDegrees: middle, height: smallLetterHeight)
                .written(in: language)
        }
    }

    /// Every inscription of this file, for drawing as one mesh.
    public static func dialInscriptions(_ language: LetteringLanguage = .greek) -> [Lettering] {
        (1...metonic.cells).flatMap { monthLettering(cell: $0, language) } + skippedDayLettering(language)
            + gamesLettering(language) + exeligmosLettering(language)
    }
}
