/// What the dials show at a moment, in a visitor's words, for a readings card (step 76e): short
/// fields rather than the readout's `name: value` lines, which are worded for scripts and tests.
/// Worded here, once, so the web viewer and the Mac can show the same words; the numbers are
/// the readout's own (`ReadingsTests` holds them to it).
public struct Readings: Sendable, Equatable {
    /// How the dials were set: geared on from the epoch, or re-anchored to a day's sky.
    public let setting: String
    /// The Moon phase sphere's phase: "Waxing crescent", "Full moon".
    public let moon: String
    /// The sign the Sun pointer is in and how far into it: "Sagittarius, 6.6°".
    public let sun: String
    /// The Metonic dial's year and month: "Year 8, III Lanotropios".
    public let metonic: String
    /// The Games dial's year and its two festivals: "Year 3, Isthmia and Pythia".
    public let games: String
    /// The Saros pointer's cell: "Cell 160 of 223", with "reset needed" when stopped.
    public let saros: String
    /// The next eclipse a glyph gives, from the pointer's own cell while its day is ahead, else
    /// from the next glyph the pointer reaches, with its day: "Lunar, AD 2026
    /// Dec 31". A glyph marks an eclipse possible, not certain [F2014-SI Note S5].
    public let nextEclipse: String
    /// b1's angle, cut to hundredths as the Mac window's label: "216.55°".
    public let b1: String
    /// The calendar ring's day under the Date pointer: "Pachon 2"; on the 354-day ring, the
    /// lunar-day pointer's day, labeled hypothetical (step 80a, for the guide's cards).
    public let calendar: String
    /// The sign the Moon pointer is in and how far into it: "Scorpio, 22.7°".
    public let moonPosition: String
    /// Each planet's sign and degree on its ring, inside out: "Mercury: Sagittarius, 8.7°".
    public let planets: [String]
    /// The Callippic dial's period: "Period 2 of 4 (19 years each)".
    public let callippic: String
    /// The Exeligmos dial's sector: "Sector 1 of 3: add 0 hours to the glyph's time".
    public let exeligmos: String

    public init(at moment: Moment, options: ReconstructionOptions = .standard) {
        let dials = BackDials(at: moment, options: options)
        let moon = Moon(at: moment, options: options)
        let sun = Sun(at: moment, options: options)
        setting = Self.setting(options.time)
        let phase = moon.phaseName
        self.moon = phase == "new" || phase == "full" ? Self.capitalized(phase) + " moon" : Self.capitalized(phase)
        self.sun = Self.place(sun.longitude)
        let month = dials.metonicMonth
        metonic = "Year \(month.year), \(month)" + (dials.metonicStop == nil ? "" : "; reset needed")
        games = "Year \(dials.gamesYear), \(dials.gamesFestivals.joined(separator: " and "))"
        saros = "Cell \(dials.sarosCellNumber) of 223" + (dials.sarosStop == nil ? "" : "; reset needed")
        if dials.sarosStop != nil {
            nextEclipse = "None until the pointer is reset"
        } else {
            // The glyph in the pointer's own cell comes first while its day is still ahead: the
            // pointer reaches a cell some two weeks before its full moon. Past that day, or in a
            // cell without one, the next glyph the pointer reaches.
            let cell = dials.sarosCellNumber
            let here = EclipseGlyphs.glyph(inCell: cell).map {
                Self.eclipses($0, cycle: EclipseGlyphs.cycle(at: moment, options: options), options: options)
                    .filter { $0.moment > moment }
            } ?? []
            if here.isEmpty {
                let (glyph, cycle) = EclipseGlyphs.next(after: cell, at: moment, options: options)
                nextEclipse = Self.eclipses(glyph, cycle: cycle, options: options).map(\.text).joined(separator: "; ")
            } else {
                nextEclipse = here.map(\.text).joined(separator: "; ")
            }
        }
        switch options.calendarRing {
        case .egyptian365: calendar = "\(CalendarRing(at: moment, options: options).date)"
        case .lunar354: calendar = "\(LunarRing(at: moment, options: options).description) (lunar ring, hypothetical pointer)"
        }
        moonPosition = Self.place(moon.longitude)
        planets = Planet.Name.allCases.map { "\($0.title): \(Self.place(Planet($0, at: moment, options: options).longitude))" }
        callippic = "Period \(dials.callippicPeriod) of 4 (19 years each)"
        exeligmos = "Sector \(dials.exeligmosSector) of 3: add \(dials.exeligmosHours) hours to the glyph's time"
        let degrees = MainDrive.angle(at: moment) * 180 / .pi
        b1 = "\(Readout.written(Int128((degrees * 100).rounded(.down)), places: 2))°"
    }

    /// A glyph's eclipses in Saros cycle `cycle`, lunar (at its full moon) before solar (at its
    /// new moon, later in the month), each with its day as the card words it.
    static func eclipses(_ glyph: EclipseGlyphs.Glyph, cycle: Int, options: ReconstructionOptions) -> [(moment: Moment, text: String)] {
        var found: [(moment: Moment, text: String)] = []
        if glyph.isLunar {
            let full = EclipseGlyphs.fullMoon(inCell: glyph.cell, cycle: cycle, options: options)
            found.append((full, "Lunar, \(day(full))"))
        }
        if glyph.isSolar {
            let new = EclipseGlyphs.newMoon(inCell: glyph.cell, cycle: cycle, options: options)
            found.append((new, "Solar, \(day(new))"))
        }
        return found
    }

    /// The setting line: how the dials stand against the sky.
    public static func setting(_ time: ReconstructionOptions.Time) -> String {
        switch time {
        case .faithful: "As the 2021 model sets them: geared on from 205 BC, drifting from the sky"
        case .reanchored(let r): "Set to the sky of \(day(r.moment))"
        }
    }

    /// The signs by their usual Latin names, in the order of `FrontDialLayout.signNames`; Chelai,
    /// the Claws, is Libra [IAM2016 §3.4]. Latin for a visitor; the dial keeps the Greek.
    public static let signNames = ["Aries", "Taurus", "Gemini", "Cancer", "Leo", "Virgo",
                                   "Libra", "Scorpio", "Sagittarius", "Capricorn", "Aquarius", "Pisces"]

    /// A longitude as its sign and how far into it: "Sagittarius, 6.6°".
    static func place(_ longitude: Double) -> String {
        let degrees = Moon.degrees(longitude)
        let sign = min(Int(degrees / 30), 11)
        return "\(signNames[sign]), \(tenths(degrees - Double(sign * 30)))°"
    }

    /// "AD 2026 Dec 31": a moment's day, as the date field writes it, without the time.
    public static func day(_ moment: Moment) -> String {
        String(DateEntry.text(CalendarDate(moment)).dropLast(9))
    }

    /// Degrees cut to tenths, as the dials cut: 29.99° reads 29.9°, never 30.0°.
    static func tenths(_ degrees: Double) -> String {
        Readout.written(Int128((degrees * 10).rounded(.down)), places: 1)
    }

    static func capitalized(_ word: String) -> String {
        word.prefix(1).uppercased() + word.dropFirst()
    }
}
