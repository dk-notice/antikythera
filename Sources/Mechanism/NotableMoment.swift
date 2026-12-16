/// The moments worth jumping to that the mechanism itself can find (step 78b): the next full and
/// new moon its Moon phase sphere shows, the next lunar and solar eclipse its Saros dial's glyphs
/// predict, the next Olympic year on its Games dial, and the next time its Mars pointer turns
/// backwards. Each is found by running the mechanism forward, never from a table or a modern
/// ephemeris, so it is the machine's own prediction: Faithful, days from the real sky.
///
/// Every moment found is on the whole minute (a grid every other move of the date shares) and
/// strictly after the moment it searched from, so asking again always moves on: for Mars, from
/// its lead to the station itself, then to the next station.
public enum NotableMoment: String, CaseIterable, Sendable {
    case fullMoon = "full-moon"
    case newMoon = "new-moon"
    case lunarEclipse = "lunar-eclipse"
    case solarEclipse = "solar-eclipse"
    case olympia
    case marsRetrograde = "mars-retrograde"

    /// Its name in a list of moments.
    public var title: String {
        switch self {
        case .fullMoon: "Next full moon"
        case .newMoon: "Next new moon"
        case .lunarEclipse: "Next lunar eclipse"
        case .solarEclipse: "Next solar eclipse"
        case .olympia: "Next Olympic Games"
        case .marsRetrograde: "Mars turns retrograde"
        }
    }

    /// How many days before the event the moment is set, so a visitor running the date forward
    /// sees it come: the Mars pointer slowing, stopping and turning back (recommended, owner
    /// OK'd, 2026-12-15). Zero for the rest, which are seen standing still.
    public var lead: Int {
        self == .marsRetrograde ? 30 : 0  // chosen: not published (step 78b)
    }

    /// Minutes in a day: the grid every moment found is on.
    static let minutesPerDay: Int128 = 1440

    /// The moment to show for the next such event after `moment`: the event less `lead` days,
    /// or the event itself when that is no longer ahead (a visitor already within the lead).
    /// Nil when there is none before the latest date shown, or when the Saros pointer, left to
    /// be reset by hand, will be standing stopped at its slot's end when the eclipse comes.
    public func next(after moment: Moment, options: ReconstructionOptions = .standard) -> Moment? {
        event(after: moment, options: options).flatMap { shown(for: $0, after: moment) }
    }

    /// The moment to show for `event`, found after `moment`, as `next(after:)` gives it: for a
    /// list that names the event's own day without searching twice.
    public func shown(for event: Moment, after moment: Moment) -> Moment? {
        let early = event.adding(days: Fraction(-lead))
        let shown = moment < early ? early : event
        return ShownDates.problem(with: shown) == nil ? shown : nil
    }

    /// What a list of moments shows for this one after `moment`: the day of the event (`AD 2026
    /// Dec 31`; Mars, the day it turns, not the day shown a month before), offered only where its
    /// moment can be shown; or, when there is none, why (`found` false). Worded once for the Mac's
    /// Moments menu and the web's (step 79b).
    public func day(after moment: Moment, options: ReconstructionOptions = .standard) -> (text: String, found: Bool) {
        if let event = event(after: moment, options: options), shown(for: event, after: moment) != nil {
            return (Readings.day(event), true)
        }
        return (none(after: moment, options: options), false)
    }

    /// Why no such moment comes after `moment`: the Saros pointer, reset by hand, stopped by
    /// then, or the end of the dates shown.
    public func none(after moment: Moment, options: ReconstructionOptions) -> String {
        let eclipse = self == .lunarEclipse || self == .solarEclipse
        guard eclipse, case .manual = options.pointerReset else { return "None before the latest date shown" }
        return BackDials(at: moment, options: options).sarosStop != nil
            ? "None until the pointer is reset" : "None before the pointer stops for its reset"
    }

    /// The next such event itself after `moment`, nil past the latest date shown. Searched from
    /// `moment`, not from `moment` plus the lead, so a station under a month away isn't passed.
    public func event(after moment: Moment, options: ReconstructionOptions = .standard) -> Moment? {
        let event: Moment?
        switch self {
        // Steps short enough that the sign can't turn and turn back within one: the phase moves
        // about 50° in 4 days, the Games year changes yearly, Mars stays retrograde two months.
        case .fullMoon: event = Self.firstMinute(after: moment, stepDays: 4, maxDays: 40) { Self.phaseFrom(180, at: $0, options) }
        case .newMoon: event = Self.firstMinute(after: moment, stepDays: 4, maxDays: 40) { Self.phaseFrom(0, at: $0, options) }
        case .lunarEclipse, .solarEclipse: event = eclipse(after: moment, options: options)
        case .olympia:
            // Olympia is year 1 of the Games dial [J2020 Table 4]: the moment it begins.
            event = Self.firstMinute(after: moment, stepDays: 30, maxDays: 1470) {
                BackDials(at: $0, options: options).gamesYear == 1 ? 1 : -1
            }
        case .marsRetrograde:
            // The Mars pointer's motion over the next hour: it stations where that turns from
            // eastward to westward. Retrograde comes round every synodic period, about 780 days.
            event = Self.firstMinute(after: moment, stepDays: 10, maxDays: 800) { Self.westward(.mars, at: $0, options) }
        }
        guard let event, !(ShownDates.latest < event) else { return nil }
        return event
    }

    /// The first whole minute after `moment` at which `sign` turns from negative to zero or
    /// more, within `maxDays`, found by stepping `stepDays` at a time and halving the step it
    /// turned in. A turn within the first minute after `moment` is passed over: `moment` is then
    /// taken to be at it. `sign` must not turn back and forth within one step.
    static func firstMinute(after moment: Moment, stepDays: Int, maxDays: Int, _ sign: (Moment) -> Double) -> Moment? {
        func at(_ minute: Int128) -> Moment { Moment(julianDay: Fraction(minute, minutesPerDay)) }
        var low = (moment.julianDay * Fraction(minutesPerDay)).floor + 1
        var lowSign = sign(at(low))
        // The last minute shown: a step past it is cut short there, so an event in it still counts.
        let last = (ShownDates.latest.julianDay * Fraction(minutesPerDay)).floor
        for _ in 0..<(maxDays + stepDays - 1) / stepDays {
            guard low < last else { return nil }
            let high = min(low + minutesPerDay * Int128(stepDays), last)
            let highSign = sign(at(high))
            if lowSign < 0 && highSign >= 0 {
                // The turn is in (low, high]: halve until the two are a minute apart.
                var (before, after) = (low, high)
                while after - before > 1 {
                    let middle = (before + after) / 2
                    if sign(at(middle)) < 0 { before = middle } else { after = middle }
                }
                return at(after)
            }
            (low, lowSign) = (high, highSign)
        }
        return nil
    }

    /// The Moon phase sphere's phase less `target`, degrees, in −180 ..< 180: it turns from
    /// negative to positive as the sphere passes `target` (the phase always grows: the Moon
    /// pointer always outruns the Sun).
    static func phaseFrom(_ target: Double, at moment: Moment, _ options: ReconstructionOptions) -> Double {
        Moon.degrees(Moon(at: moment, options: options).phase - target + 180) - 180
    }

    /// Positive while `planet`'s pointer is moving westward (retrograde) over the next hour.
    static func westward(_ planet: Planet.Name, at moment: Moment, _ options: ReconstructionOptions) -> Double {
        let now = Planet(planet, at: moment, options: options).longitude
        let soon = Planet(planet, at: moment.adding(days: Fraction(1, 24)), options: options).longitude
        return -(Moon.degrees(soon - now + 180) - 180)
    }

    /// The next eclipse glyph's day after `moment`, as the Saros dial reckons it and the readings
    /// card gives it (`EclipseGlyphs.fullMoon(inCell:cycle:)`), raised to the whole minute so the
    /// pointer has reached it.
    func eclipse(after moment: Moment, options: ReconstructionOptions) -> Moment? {
        let lunar = self == .lunarEclipse
        let glyphs = EclipseGlyphs.all.filter { lunar ? $0.isLunar : $0.isSolar }
        // The cycle running a month later, less one, covers a glyph earlier in this cycle that's
        // still to come (re-anchoring moves the dates a little against the cycle's start).
        var cycle = EclipseGlyphs.cycle(at: moment, options: options) - 1
        while true {
            for glyph in glyphs {
                let day = lunar ? EclipseGlyphs.fullMoon(inCell: glyph.cell, cycle: cycle, options: options)
                                : EclipseGlyphs.newMoon(inCell: glyph.cell, cycle: cycle, options: options)
                guard moment < day else { continue }
                if ShownDates.latest < day { return nil }
                let minute = Moment(julianDay: Fraction(-(-day.julianDay * Fraction(Self.minutesPerDay)).floor, Self.minutesPerDay))
                // Left to be reset by hand, the pointer may stand at its slot's end by then.
                return BackDials(at: minute, options: options).sarosStop == nil ? minute : nil
            }
            cycle += 1
        }
    }
}
