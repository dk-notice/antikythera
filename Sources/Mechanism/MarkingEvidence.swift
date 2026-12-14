#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// Which of the dials' markings survive on the fragments, for the evidence view (step 27f): the
/// letters the editions read on the back dials [IAM2016 §4.4] and the front dial [IAM2016 §3.4],
/// and the stretch of the zodiac, the calendar ring and the holes under it that Fragment C keeps
/// [CE2019 §2, Figs. 6–9; IAM2016 §3.4]. Everything else on the dials is drawn from the calendar,
/// the Eclipse Year Model and the even scales: reconstructed.
///
/// A reading is typed as the inscription's letters in order, all its lines run together, a capital
/// for a letter read (a dotted, uncertain one too) and a small letter for one the edition restores,
/// as the long inscriptions are typed (`InscriptionLetter`). The edition's accents and hyphens
/// are left out; the year sign is `L` (restored, `l`). A cell or name with no reading here has no
/// letter read: wholly reconstructed, including the cells the edition lists as "no text visible".
public enum MarkingEvidence {
    // MARK: The back dials

    /// The Metonic cells with letters read, by cell: the year sign and number, then the month's
    /// name [IAM2016 §4.4 i]. "All remains of the Metonic Dial are in Fragment B" (ibid.).
    public static let metonicReadings: [Int: String] = [
        1: "LΑΦοινιΚΑΙΟΣ", 2: "ΚΡΑΝΕΙΟΣ", 3: "ΛανοΤροπιος",
        31: "δωδΕκατευΣ", 32: "ΕΥΚΛΕΙΟΣ", 33: "ΑΡΤΕΜΙΣΙΟΣ", 34: "ΨΥΔΡΕυΣ", 36: "ΑΓΡΙΑΝΙΟΣ",
        37: "ΠΑναΜΟΣ", 38: "ΑΠΕΛΛΑΙΟΣ", 39: "LΔΦοιΝικαιΟΣ", 40: "ΚΡΑΝΕιΟΣ", 41: "ΛΑΝΟΤΡΟΠΙΟΣ",
        42: "ΜΑΧΑΝΕΥΣ", 43: "ΔΩΔΕΚΑΤΕΥΣ", 44: "ΕΥΚΛΕΙΟΣ", 45: "ΑΡΤΕΜΙΣΙΟΣ", 46: "ΨΥΔΡΕΥΣ",
        47: "ΓΑΜΕιΛΙΟΣ", 48: "ΑΓΡΙΑΝΙΟΣ", 49: "ΠΑΝΑΜΟΣ",
        79: "ΜΑΧΑΝΕΥΣ", 80: "ΔΩΔΕΚΑΤΕΥΣ", 81: "ΕΥΚΛΕιΟΣ", 82: "ΑΡΤΕΜισιΟΣ", 84: "γαμειλιΟΣ",
        86: "ΠΑΝΑΜοΣ", 87: "ΑΠΕΛΛΑΙΟΣ", 88: "LΗΦΟΙΝΙΚΑΙΟΣ", 89: "ΚΡΑΝΕΙΟΣ", 90: "ΛΑΝΟΤΡοΠΙΟΣ",
        91: "ΜΑΧΑΝΕΥΣ", 92: "ΔΩΔΕΚΑΤΕΥΣ", 93: "ΕΥΚΛΕΙΟΣ", 94: "ΑΡΤΕΜΙΣΙΟΣ", 95: "ΨΥΔΡΕΥΣ",
        96: "ΓΑΜΕΙΛΙΟΣ", 97: "ΑΓριΑΝιος",
        127: "ΛΑνοτΡΟπιΟς", 128: "ΜαΧΑνευς", 129: "ΜΑΧΑΝΕΥΣ", 130: "ΔΩδεΚΑτΕΥς", 131: "ΕΥΚΛΕΙΟΣ",
        132: "ΑΡτεΜΙΣΙοΣ", 133: "ψυΔΡΕΥΣ", 134: "γαΜειΛΙΟΣ", 135: "ΑΓΡΙΑΝΙΟΣ", 136: "ΠΑΝΑΜΟΣ",
        137: "ΑΠΕΛΛΑΙΟΣ", 138: "LΙΒΦΟΙΝΙΚΑΙΟΣ", 139: "ΚΡΑΝΕιΟΣ", 140: "ΛΑΝΟτροπιος",
        141: "ΜΑΧΑΝΕΥΣ", 142: "ΔΩΔΕΚΑΤΕΥΣ", 143: "ΕυΚΛειος",
        175: "lιΕΦοιΝΙΚΑΙΟΣ", 176: "ΚΡΑΝΕΙΟΣ", 177: "λαΝΟτροΠιος", 178: "ΜΑΧΑΝΕΥΣ", 179: "ΔΩΔΕΚΑΤΕΥΣ",
        180: "ΕΥΚΛΕΙΟΣ", 181: "ΑΡΤΕΜΙΣΙΟΣ", 182: "ΨΥδρΕΥΣ", 183: "ΓΑΜΕΙΛΙΟΣ", 184: "ΑγριαΝΙΟΣ",
        185: "παΝΑΜΟΣ", 186: "ΑΠΕΛΛΑΙΟΣ", 187: "LΙϚφοινιΚαιος", 188: "ΚΡΑνειος", 189: "ΛΑΝοΤΡΟΠΙοΣ",
        225: "κρανειΟΣ", 226: "λανοτροΠΙΟΣ", 227: "μΑχαΝΕΥΣ",
        234: "παναμΟΣ", 235: "ΑΠΕΛΛΑΙΟΣ",
    ]  // [IAM2016 §4.4 i]

    /// The skipped days read inside the Metonic dial's innermost turn, by partial cell (e1 ... e47),
    /// each the number the edition reads there [IAM2016 §4.4 ii].
    public static let skippedDayReadings: [Int: Int] = [1: 1, 33: 2, 35: 6, 37: 11, 39: 15, 41: 19, 43: 23, 45: 27]  // [IAM2016 §4.4 ii]

    /// The Games dial "survives complete in Fragment B" [IAM2016 §4.4 iii]: every letter is read
    /// but the theta of year 3's Isthmia, restored. By year, its two festivals as read.
    public static let festivalReadings = [3: ["ΙΣθΜΙΑ", "ΠΥΘΙΑ"]]  // [IAM2016 §4.4 iii]

    // The Exeligmos dial "survives nearly complete in Fragment A", both its numbers read
    // [IAM2016 §4.4 v], so it needs no reading here: all its letters survive.

    /// What the edition reads of an eclipse glyph: its Σ (lunar), its Η (solar), its index letter
    /// (as `EclipseGlyphs.Glyph.index` writes it, "Γ2" for a barred Γ). The hour lines aren't drawn.
    public struct GlyphReading: Sendable, Equatable {
        public let lunar: Bool
        public let solar: Bool
        public let index: String?
    }

    /// The glyphs with letters read, by Saros cell [IAM2016 §4.4 iv], in Fragments A, E and F. In
    /// cell 8 only the Σ and the Β are legible, and cell 61's index letter is restored.
    public static let glyphReadings: [Int: GlyphReading] = [
        8: GlyphReading(lunar: true, solar: false, index: "Β1"),
        13: GlyphReading(lunar: false, solar: true, index: "Γ1"),
        20: GlyphReading(lunar: true, solar: false, index: "Ε1"),
        25: GlyphReading(lunar: false, solar: true, index: "Ζ1"),
        26: GlyphReading(lunar: true, solar: false, index: "Η1"),
        61: GlyphReading(lunar: true, solar: false, index: nil),
        67: GlyphReading(lunar: true, solar: false, index: "Π1"),
        72: GlyphReading(lunar: false, solar: true, index: "Ρ1"),
        78: GlyphReading(lunar: false, solar: true, index: "Τ1"),
        79: GlyphReading(lunar: true, solar: false, index: "Υ1"),
        114: GlyphReading(lunar: true, solar: false, index: "Γ2"),
        119: GlyphReading(lunar: false, solar: true, index: "Δ2"),
        120: GlyphReading(lunar: true, solar: false, index: "Ε2"),
        125: GlyphReading(lunar: true, solar: true, index: "Ζ2"),
        131: GlyphReading(lunar: true, solar: true, index: "Η2"),
        137: GlyphReading(lunar: true, solar: true, index: "Θ2"),
        172: GlyphReading(lunar: true, solar: true, index: "Π2"),
        178: GlyphReading(lunar: true, solar: true, index: "Ρ2"),
        184: GlyphReading(lunar: true, solar: true, index: "Σ2"),
        190: GlyphReading(lunar: true, solar: false, index: "Τ2"),
    ]  // [IAM2016 §4.4 iv]

    // MARK: The front dial

    /// The zodiac's degree marks on Fragment C: longitudes 164° to 252°, the marks Carman and
    /// Evans number on their composite X-rays [CE2019 §2, Figs. 6–7] ("the preserved portion of
    /// the zodiac stretches from longitude 164° to 252°", ibid.).
    public static let zodiacDegrees = 164...252  // [CE2019 §2, Figs. 6–7]

    /// The signs' names read, by sign from Aries (0) [IAM2016 §3.4]: Virgo's start is lost, all
    /// of Libra and Scorpio survives, Sagittarius's end is lost.
    public static let signReadings = [5: "παρθΕΝΟΣ", 6: "ΧΗΛΑΙ", 7: "ΣΚΟΡΠΙΟΣ", 8: "ΤΟΞοτης"]  // [IAM2016 §3.4]

    /// The calendar ring's day marks on Fragment C, counted from Pachon's first mark: from its 3rd,
    /// "the first day mark from the left to be clearly visible" [CE2019 §2, Fig. 6], to Epeiph's
    /// 21st graduation, where its name ends [IAM2016 §3.4] (CE2019 Fig. 7 numbers the marks to
    /// Epeiph's 19th).
    public static let calendarMarks = 2...80  // [CE2019 §2; IAM2016 §3.4]: marks 3 to 81, 0-based from Pachon's

    /// The month names read on the ring, by month from Thoth (0): Pachon, Payni and Epeiph, whole
    /// [IAM2016 §3.4].
    public static let monthsRead: Set<Int> = [8, 9, 10]  // [IAM2016 §3.4]

    /// The holes under the ring that show in the CT: 81, numbered from the left [CE2019 §2,
    /// Figs. 8–9; BTDR2020 "all 81 extant holes"]. Hole 3 lies "very nearly" under day mark 3,
    /// which falls at longitude 168.2° as found (ECT2010 Table 1: λ 169° at day mark 3.76, 170° at
    /// 4.69). So the model's hole nearest that longitude is taken as the fragment's hole 3.
    public static let holeCount = 81                   // [CE2019 §2; BTDR2020]
    public static let thirdHoleLongitude = Fraction(841, 5)  // 168.2°, from [CE2019 §2; ECT2010 Table 1]

    /// The model's holes (indices into `FrontDialLayout.holeDegrees(kind)`) that survive: the 81
    /// running clockwise, as longitude does, from two before the one nearest `thirdHoleLongitude`.
    public static func survivingHoles(_ kind: ReconstructionOptions.CalendarRingKind = .egyptian365) -> Set<Int> {
        let holes = FrontDialLayout.holeDegrees(kind)
        let target = FrontLayout.direction(ofLongitude: thirdHoleLongitude).doubleValue
        func gap(_ degrees: Double) -> Double { abs(remainder(degrees - target, 360)) }
        let third = holes.indices.min { gap(holes[$0]) < gap(holes[$1]) }!
        return Set((0..<holeCount).map { (third - 2 + $0 + holes.count) % holes.count })
    }

    // MARK: Readings onto lines

    /// The places (0-based, in characters) of the letters lost in each of `lines`, from a reading
    /// of all of them run together: a small letter in the reading is lost. No reading: every letter
    /// lost. The reading must have as many letters as the lines (`MarkingEvidenceTests` checks
    /// that its capitals are the lines' letters).
    static func lostPlaces(in lines: [String], reading: String?) -> [Set<Int>] {
        guard let reading else { return lines.map { Set(0..<$0.count) } }
        precondition(reading.count == lines.reduce(0) { $0 + $1.count },
                     "reading \"\(reading)\" doesn't fit the lines \(lines)")
        var letters = reading.makeIterator()
        return lines.map { line in
            Set((0..<line.count).filter { _ in letters.next()!.isLowercase })
        }
    }
}
