import Foundation
import Mechanism

/// What `--readout` and the control channel's `readout` print: the moment and every dial's
/// reading, as plain text, one `name: value` per line, so a script or a test can pick out a line.
/// Each back dial reads both by name (as its inscriptions would) and by position.
enum Readout {
    static func text(at moment: Moment, options: ReconstructionOptions = .standard) -> String {
        let date = CalendarDate(moment)
        let calendar = date.isJulian ? "Julian" : "Gregorian"
        let degrees = MainDrive.angle(at: moment) * 180 / .pi
        let dials = BackDials(at: moment, options: options)
        let moon = Moon(at: moment, options: options)
        let sun = Sun(at: moment, options: options)
        let month = dials.metonicMonth
        return """
            date: \(date) UT (\(calendar) calendar, \(date.historicalYear))
            julian day: \(String(format: "%.5f", moment.julianDay.doubleValue))
            b1 turns since epoch: \(String(format: "%.6f", MainDrive.turns(at: moment).doubleValue))
            b1 angle: \(angle(degrees))° clockwise from the front
            time: \(time(options.time))
            crank turns since epoch: \(String(format: "%.6f", Crank.turnsSinceEpoch(at: moment).doubleValue)) (a1 at \(angle(Crank.angle(at: moment) * 180 / .pi))° clockwise from the right)
            mean sun longitude: \(decimal(dials.meanSunLongitude, places: 4))°
            true sun longitude: \(angle(sun.longitude))° (mean \(decimal(sun.meanLongitude, places: 4))°, eccentre \(signed(sun.anomalyCorrection))°; hypothetical)
            \(calendarLines(at: moment, options: options))
            moon longitude: \(angle(moon.longitude))° (mean \(decimal(moon.meanLongitude, places: 4))°, pin-and-slot \(signed(moon.anomalyCorrection))°)
            moon phase: \(angle(moon.phase))° (\(moon.phaseName))\(options.moonPhase == .differential ? "" : "; elongation \(angle(moon.elongation))°")
            moon phase gearing: \(moonPhase(options.moonPhase))
            lunar anomaly: \(turns(moon.anomalyTurns)) of a turn since apogee
            moon train: \(moonTrain(at: moment, options: options)) clockwise from the front
            \(planetLines(at: moment, options: options))
            dragon hand: \(dragonHand(at: moment, options: options))
            pointer reset: \(pointerReset(options.pointerReset))
            metonic: year \(month.year), month \(month); \(cell(dials.metonicCell, of: 235))\(stopped(dials.metonicStop))
            metonic day: \(metonicDay(dials))
            saros: \(cell(dials.sarosCell, of: 223))\(stopped(dials.sarosStop))
            saros glyph: \(dials.sarosStop == nil ? currentGlyph(dials.sarosCellNumber, at: moment, options: options) : stoppedGlyph)
            next saros glyph: \(dials.sarosStop == nil ? nextGlyph(after: dials.sarosCellNumber, at: moment, options: options) : stoppedGlyph)
            callippic: period \(dials.callippicPeriod) of 4 (19 years each); \(turns(dials.callippicTurns)) of a turn from straight down (hypothetical)
            games: year \(dials.gamesYear), \(dials.gamesFestivals.joined(separator: " and ")); \(turns(dials.olympiadTurns)) of a turn from straight down
            exeligmos: sector \(dials.exeligmosSector) of 3, add \(dials.exeligmosHours) hours; \(turns(dials.exeligmosTurns)) of a turn from zero
            """
    }

    /// One line per planet, inside out, then how they were set: "mercury: 58.3444° (synodic angle
    /// 227.2785°; hypothetical)" (`Planet`).
    static func planetLines(at moment: Moment, options: ReconstructionOptions) -> String {
        let planets = Planet.Name.allCases.map { name in
            let planet = Planet(name, at: moment, options: options)
            return "\(name.rawValue): \(angle(planet.longitude))° (synodic angle \(angle(planet.synodicAngle))°; hypothetical)"
        }
        return (planets + ["planet calibration: \(planetCalibration(options.planetCalibration, reanchored: options.reanchor != nil))"]).joined(separator: "\n")
    }

    /// "at the epoch, pin gears to the nearest whole tooth", or "… exactly"; "on the anchor date"
    /// when re-anchored, where they were set again (`Planet.Calibration`).
    static func planetCalibration(_ calibration: ReconstructionOptions.PlanetCalibration, reanchored: Bool = false) -> String {
        let when = reanchored ? "on the anchor date" : "at the epoch"
        return switch calibration {
        case .wholeTooth: "\(when), pin gears to the nearest whole tooth"
        case .exact: "\(when), pin gears exactly"
        }
    }

    /// The Moon phase cylinder's arrangement in words (`ReconstructionOptions.MoonCylinder`).
    static func moonCylinder(_ cylinder: ReconstructionOptions.MoonCylinder) -> String {
        switch cylinder {
        case .rodOnFront: "2021 model, the sphere's rod across the front"
        case .arborBehind: "Fragment C, the sphere's arbor behind the disc (Wright 2006)"
        }
    }

    /// "off", or "ascending node 266.0815°, descending 86.0815° (hypothetical)" (`DragonHand`).
    static func dragonHand(at moment: Moment, options: ReconstructionOptions) -> String {
        guard options.dragonHand else { return "off" }
        let hand = DragonHand(at: moment, options: options)
        return "ascending node \(angle(hand.ascendingNode))°, descending \(angle(hand.descendingNode))° (hypothetical)"
    }

    /// "faithful", or "re-anchored to -2025-07-01 00:00:00 UT (Date pointer and calendar ring 17
    /// holes on)" (`Reanchor`).
    static func time(_ time: ReconstructionOptions.Time) -> String {
        switch time {
        case .faithful: "faithful"
        case .reanchored(let r): "re-anchored to \(CalendarDate(r.moment)) UT (Date pointer and calendar ring \(r.dateHoles) holes on)"
        }
    }

    /// "automatic", or "manual, last reset -0204-05-12 13:21:00 UT".
    static func pointerReset(_ reset: ReconstructionOptions.PointerReset) -> String {
        switch reset {
        case .automatic: "automatic"
        case .manual(let lastReset): "manual, last reset \(CalendarDate(lastReset)) UT"
        }
    }

    /// The calendar ring's lines: with the 365 ring, the Egyptian date the Date pointer reads and
    /// where the ring is set; with the 354 ring, the civil date (which no pointer then shows), the
    /// lunar ring's reading by the lunar-day pointer and where it is set.
    static func calendarLines(at moment: Moment, options: ReconstructionOptions) -> String {
        switch options.calendarRing {
        case .egyptian365:
            let ring = CalendarRing(at: moment, options: options)
            return """
                egyptian date: \(ring.date) (the Date pointer \(decimal(ring.reading.fractionalPart, places: 4)) through its day mark)\(stepsDue(ring.stepsDue))
                calendar ring kind: \(calendarRing(.egyptian365))
                calendar ring: Thoth 1 at \(decimal(ring.start, places: 4)) day marks clockwise from 12; leap step \(leapStep(options.leapStep))
                """
        case .lunar354:
            let ring = LunarRing(at: moment, options: options)
            let civil = EgyptianCalendar.Date(daysIntoYear: EgyptianCalendar.dayOfYear(at: moment))
            return """
                egyptian date: \(civil) (civil calendar; not on the lunar ring)
                calendar ring kind: \(calendarRing(.lunar354))
                lunar ring: \(ring.description) (the lunar-day pointer \(decimal(ring.reading.fractionalPart, places: 4)) through its day mark; hypothetical)\(intercalationsDue(ring.intercalationsDue))
                calendar ring: Thoth at hole \(ring.start) clockwise from 12; intercalation \(leapStep(options.leapStep))
                """
        }
    }

    /// "365 days, Egyptian civil (2021 model)", or the lunar ring's description.
    static func calendarRing(_ kind: ReconstructionOptions.CalendarRingKind) -> String {
        switch kind {
        case .egyptian365: "365 days, Egyptian civil (2021 model)"
        case .lunar354: "354 days, lunar (Budiselic et al. 2020, supported by Woan & Bayley 2024: a correction to the 2021 model)"
        }
    }

    /// Nothing while the lunar ring is set right; "; ring 1 month behind, intercalation needed"
    /// while intercalations are due under the manual setting, or "ahead" before it was set.
    static func intercalationsDue(_ months: Int) -> String {
        switch months {
        case 0: ""
        case 1: "; ring 1 month behind, intercalation needed"
        case -1: "; ring 1 month ahead, set before this date"
        case let n where n > 1: "; ring \(n) months behind, intercalations needed"
        default: "; ring \(-months) months ahead, set before this date"
        }
    }

    /// "automatic", or "manual, last set -0204-05-12 13:21:00 UT".
    static func leapStep(_ step: ReconstructionOptions.LeapStep) -> String {
        switch step {
        case .automatic: "automatic"
        case .manual(let lastStep): "manual, last set \(CalendarDate(lastStep)) UT"
        }
    }

    /// "2021 differential", or "Carman & Di Cocco pin-and-slot, Sun 19 Moon distances away (hypothetical)".
    static func moonPhase(_ phase: ReconstructionOptions.MoonPhase) -> String {
        switch phase {
        case .differential: "2021 differential"
        case .carmanDiCocco(let ratio): "Carman & Di Cocco pin-and-slot, Sun \(ratio) Moon distances away (hypothetical)"
        }
    }

    /// Nothing while the calendar ring is set right; "; ring 2 days behind, step needed" while
    /// steps are due under the manual leap step, or "ahead" before the moment it was set.
    static func stepsDue(_ steps: Int) -> String {
        switch steps {
        case 0: ""
        case 1: "; ring 1 day behind, step needed"
        case -1: "; ring 1 day ahead, set before this date"
        case let n where n > 1: "; ring \(n) days behind, step needed"
        default: "; ring \(-steps) days ahead, set before this date"
        }
    }

    /// "16 of Kraneios (a 30-day month)", or "2 of Phoinikaios (a 29-day month, day 1 skipped)":
    /// the day read from the pointer's place in its cell (`MetonicCalendar.day(inCell:through:)`).
    static func metonicDay(_ dials: BackDials) -> String {
        if dials.metonicStop != nil { return "none until the pointer is reset" }
        let cell = dials.metonicCellNumber
        let length = MetonicCalendar.skippedDay(inCell: cell).map { "a 29-day month, day \($0) skipped" } ?? "a 30-day month"
        return "\(dials.metonicDay) of \(dials.metonicMonth.name) (\(length))"
    }

    /// Nothing while a spiral pointer runs; "; reset needed, stopped at the outer end of the slot"
    /// while the manual reset holds it.
    static func stopped(_ stop: BackDials.SpiralStop?) -> String {
        switch stop {
        case nil: ""
        case .outerEnd: "; reset needed, stopped at the outer end of the slot"
        case .innerEnd: "; reset needed, stopped at the inner end of the slot"
        }
    }

    /// A stopped Saros pointer shows no month of the sky: which cycle its cell belongs to is lost
    /// until it is reset, so no glyph dates are given.
    static let stoppedGlyph = "none until the pointer is reset"

    /// The glyph in the pointer's cell, with the dates it predicts in this Saros cycle, or "none".
    /// Re-anchored, `EclipseGlyphs` gives the cycle and dates the re-anchored dial reads.
    static func currentGlyph(_ cell: Int, at moment: Moment, options: ReconstructionOptions = .standard) -> String {
        guard let glyph = EclipseGlyphs.glyph(inCell: cell) else { return "none" }
        return glyphLine(glyph, cycle: EclipseGlyphs.cycle(at: moment, options: options), options: options)
    }

    /// The next glyph the pointer will reach, in this cycle or, past cell 223, the next.
    static func nextGlyph(after cell: Int, at moment: Moment, options: ReconstructionOptions = .standard) -> String {
        let glyph = EclipseGlyphs.glyph(after: cell)
        let cycle = EclipseGlyphs.cycle(at: moment, options: options) + (glyph.cell > cell ? 0 : 1)
        return glyphLine(glyph, cycle: cycle, options: options)
    }

    /// "Σ Η Ζ2 in cell 125: full moon -0194-05-22 09:09:46 UT, new moon -0194-06-06 …": a glyph and
    /// the moments the dial gives for its full moon (lunar) and new moon (solar).
    static func glyphLine(_ glyph: EclipseGlyphs.Glyph, cycle: Int, options: ReconstructionOptions = .standard) -> String {
        let dates = [
            glyph.isLunar ? "full moon \(CalendarDate(EclipseGlyphs.fullMoon(inCell: glyph.cell, cycle: cycle, options: options))) UT" : nil,
            glyph.isSolar ? "new moon \(CalendarDate(EclipseGlyphs.newMoon(inCell: glyph.cell, cycle: cycle, options: options))) UT" : nil,
        ].compactMap { $0 }
        return "\(glyph) in cell \(glyph.cell): \(dates.joined(separator: ", "))"
    }

    /// What `--glyphs` prints: every glyph on the Saros dial, with the dates it predicts in the
    /// Saros cycle running at `moment`. Predictions are possibilities: the lunar glyph in cell 125
    /// of the cycle beginning in 205 BC had no eclipse [F2014-SI Note S5].
    static func glyphs(at moment: Moment) -> String {
        let cycle = EclipseGlyphs.cycle(at: moment)
        let first = CalendarDate(EclipseGlyphs.fullMoon(inCell: 1, cycle: cycle))
        let header = "saros cycle \(cycle) (0 holds the epoch); cell 1's full moon \(first) UT, \(first.historicalYear); "
            + "\(EclipseGlyphs.all.count) glyphs, Σ lunar at full moon, Η solar at new moon"
        return ([header] + EclipseGlyphs.all.map { glyphLine($0, cycle: cycle) }).joined(separator: "\n")
    }

    /// Each gear of the Moon's uneven train at its angle: "k1 12.3456°, k2 …, b3 …" (`LunarTable`).
    static func moonTrain(at moment: Moment, options: ReconstructionOptions = .standard) -> String {
        LunarTable.gears.map { "\($0) \(angle(BackGearAngles.angle(of: $0, at: moment, options: options) * 180 / .pi))°" }
            .joined(separator: ", ")
    }

    /// Degrees to 4 places, cut like the dials so 359.99999° never reads 360.0000°.
    static func angle(_ degrees: Double) -> String {
        let cut = (degrees * 10_000).rounded(.down) / 10_000
        return String(format: "%.4f", cut)
    }

    /// A correction with its sign: "+3.2000", "-6.5000", cut towards zero.
    static func signed(_ degrees: Double) -> String {
        let cut = (degrees * 10_000).rounded(.towardZero) / 10_000
        return String(format: "%+.4f", cut == 0 ? 0 : cut)
    }

    /// "cell 1 of 223, 0.4474 through": cells are numbered from 1, as on the dial. A pointer
    /// stopped at the outer end reads "cell 223 of 223, 1.0000 through".
    static func cell(_ position: Fraction, of count: Int) -> String {
        if position == Fraction(count) { return "cell \(count) of \(count), 1.0000 through" }
        return "cell \(position.floor + 1) of \(count), \(decimal(position.fractionalPart, places: 4)) through"
    }

    static func turns(_ value: Fraction) -> String {
        decimal(value, places: 6)
    }

    /// Cut, not rounded, to `places` decimals: a pointer a hair before the end of a cell reads
    /// 0.9999 through it, never 1.0000.
    static func decimal(_ value: Fraction, places: Int) -> String {
        var scale: Int128 = 1
        for _ in 0..<places { scale *= 10 }
        let cut = Double((value * Fraction(scale)).floor) / Double(scale)
        return String(format: "%.\(places)f", cut)
    }
}

extension Moment {
    /// The moment `date` (the system clock's kind of date) stands for. Only the App reads the
    /// clock; Mechanism is handed the result (CLAUDE.md, "Time"). Whole seconds.
    init(_ date: Date) {
        // 1970-01-01 0h UT, where Date's reference for `timeIntervalSince1970` falls, is JD 2440587.5.
        let seconds = Int128(date.timeIntervalSince1970.rounded(.down))
        self.init(julianDay: Fraction(4_881_175, 2) + Fraction(seconds, 86_400))
    }
}
