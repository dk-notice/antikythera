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
    /// The next eclipse glyph the Saros pointer reaches and the day it gives: "Lunar, AD 2026
    /// Dec 31". A glyph marks an eclipse possible, not certain [F2014-SI Note S5].
    public let nextEclipse: String
    /// b1's angle, cut to hundredths as the Mac window's label: "216.55°".
    public let b1: String

    public init(at moment: Moment, options: ReconstructionOptions = .standard) {
        let dials = BackDials(at: moment, options: options)
        let moon = Moon(at: moment, options: options)
        let sun = Sun(at: moment, options: options)
        setting = Self.setting(options.time)
        let phase = moon.phaseName
        self.moon = phase == "new" || phase == "full" ? Self.capitalized(phase) + " moon" : Self.capitalized(phase)
        let longitude = Moon.degrees(sun.longitude)
        let sign = min(Int(longitude / 30), 11)
        self.sun = "\(Self.signNames[sign]), \(Self.tenths(longitude - Double(sign * 30)))°"
        let month = dials.metonicMonth
        metonic = "Year \(month.year), \(month)" + (dials.metonicStop == nil ? "" : "; reset needed")
        games = "Year \(dials.gamesYear), \(dials.gamesFestivals.joined(separator: " and "))"
        saros = "Cell \(dials.sarosCellNumber) of 223" + (dials.sarosStop == nil ? "" : "; reset needed")
        if dials.sarosStop != nil {
            nextEclipse = "None until the pointer is reset"
        } else {
            let cell = dials.sarosCellNumber
            let glyph = EclipseGlyphs.glyph(after: cell)
            let cycle = EclipseGlyphs.cycle(at: moment, options: options) + (glyph.cell > cell ? 0 : 1)
            nextEclipse = [
                glyph.isLunar ? "Lunar, \(Self.day(EclipseGlyphs.fullMoon(inCell: glyph.cell, cycle: cycle, options: options)))" : nil,
                glyph.isSolar ? "Solar, \(Self.day(EclipseGlyphs.newMoon(inCell: glyph.cell, cycle: cycle, options: options)))" : nil,
            ].compactMap { $0 }.joined(separator: "; ")
        }
        let degrees = MainDrive.angle(at: moment) * 180 / .pi
        b1 = "\(Readout.written(Int128((degrees * 100).rounded(.down)), places: 2))°"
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

    /// "AD 2026 Dec 31": a moment's day, as the date field writes it, without the time.
    static func day(_ moment: Moment) -> String {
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
