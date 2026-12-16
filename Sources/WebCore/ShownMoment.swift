import Mechanism

/// The date the web viewer shows, and the moves that change it (step 76a): a typed date, a step,
/// the crank, the epoch, now, and running on. Each moves the moment as the Mac's `Viewer.perform`
/// does, through the same Mechanism calls, so the moment stays an exact fraction on the same grid
/// and a page can't drift from the gearing. Kept here, not in JavaScript, because JavaScript's
/// numbers would round it.
///
/// A run is the page's: it reads its own clock and passes the milliseconds since the run started
/// (Mechanism never reads the clock). `startRun` marks where it starts; the page calls it again
/// after any other move during a run, as the Mac's `Viewer.show` restarts a run from the new date.
struct ShownMoment {
    private(set) var moment: Moment
    /// Where the current run started.
    private var runStart: Moment

    init(_ moment: Moment = Epoch.moment) {
        self.moment = moment
        runStart = moment
    }

    /// A date as typed in the date field, either form `DateEntry` reads.
    mutating func show(_ text: String) throws(Refusal) {
        guard let date = DateEntry.parse(text) else {
            throw Refusal("not a date: \(text) (e.g. \(DateEntry.example))")
        }
        try move(to: date.moment)
    }

    /// Forward (`count` > 0) or back by days, months or years (`unit` 0, 1 or 2), as the Mac's
    /// `step` command: months and years keep the day of the month and the time.
    mutating func step(count: Int32, unit: Int32) throws(Refusal) {
        guard count != 0, (-CalendarDate.maximumStep...CalendarDate.maximumStep).contains(Int(count)) else {
            throw Refusal("a step needs 1 to \(CalendarDate.maximumStep) either way, not \(count)")
        }
        switch unit {
        case 0:
            try move(to: moment.adding(days: Fraction(Int128(count))))
        case 1, 2:
            guard let date = CalendarDate(moment).adding(months: Int(count) * (unit == 2 ? 12 : 1)) else {
                let beyond = count < 0 ? ShownDates.earliest.adding(days: Fraction(-1)) : ShownDates.latest.adding(days: Fraction(1))
                throw Refusal(ShownDates.problem(with: beyond)!)
            }
            try move(to: date.moment)
        default:
            throw Refusal("a step's unit needs 0 (day), 1 (month) or 2 (year), not \(unit)")
        }
    }

    /// The crank turned `numerator`/`denominator` times, clockwise (forward) when positive.
    mutating func crank(numerator: Int32, denominator: Int32) throws(Refusal) {
        guard numerator != 0, denominator > 0 else {
            throw Refusal("the crank needs a turn other than 0 over a positive whole number, not \(numerator)/\(denominator)")
        }
        let turns = Fraction(Int128(numerator), Int128(denominator))
        guard !(Crank.maximumTurns < turns), !(turns < -Crank.maximumTurns) else {
            throw Refusal("the crank turns at most \(Crank.maximumTurns) times either way")
        }
        try move(to: Crank.moment(moment, turnedBy: turns))
    }

    /// The next notable moment after the one shown, found by the mechanism with `options`
    /// (`NotableMoment`, step 78b), named by its command word (`full-moon`, `mars-retrograde`).
    mutating func notable(_ name: String, options: ReconstructionOptions) throws(Refusal) {
        guard let kind = NotableMoment(rawValue: name) else {
            throw Refusal("moment needs one of \(NotableMoment.allCases.map(\.rawValue).joined(separator: ", ")), not \(name)")
        }
        guard let found = kind.next(after: moment, options: options) else {
            throw Refusal(none(kind, options: options))
        }
        moment = found
    }

    /// Each notable moment, one line each: its command word, its title and the day of its event
    /// after the moment shown (`AD 2026 Dec 31`), or why there is none.
    func notables(options: ReconstructionOptions) -> String {
        NotableMoment.allCases.map { kind in
            // The event's own day, offered only where its moment can be shown.
            let event = kind.event(after: moment, options: options)
            let day = event.flatMap { kind.shown(for: $0, after: moment) == nil ? nil : Readings.day($0) }
            return "\(kind.rawValue)\t\(kind.title)\t\(day ?? none(kind, options: options))"
        }.joined(separator: "\n")
    }

    /// Why no such moment comes after `moment`: the Saros pointer, reset by hand, stopped by
    /// then, or the end of the dates shown.
    func none(_ kind: NotableMoment, options: ReconstructionOptions) -> String {
        let eclipse = kind == .lunarEclipse || kind == .solarEclipse
        guard eclipse, case .manual = options.pointerReset else { return "None before the latest date shown" }
        return BackDials(at: moment, options: options).sarosStop != nil
            ? "None until the pointer is reset" : "None before the pointer stops for its reset"
    }

    mutating func epoch() {
        moment = Epoch.moment
    }

    /// The moment the page's clock reads, in milliseconds since 1970-01-01 0h UT (JavaScript's
    /// `Date.now()`), to the whole second as the Mac's `Moment(Date)` takes it.
    mutating func now(unixMilliseconds: Double) throws(Refusal) {
        // Whole seconds within the dates shown: about ±3·10^16 ms, well inside a Double's exact range.
        guard unixMilliseconds.isFinite, abs(unixMilliseconds) < 1e17 else {
            throw Refusal("the clock's time needs to be a number of milliseconds, not \(unixMilliseconds)")
        }
        let seconds = Int128((unixMilliseconds / 1000).rounded(.down))
        // 1970-01-01 0h UT is JD 2440587.5, as in the App's `Moment(Date)`.
        try move(to: Moment(julianDay: Fraction(4_881_175, 2) + Fraction(seconds, 86_400)))
    }

    /// Starts a run from the moment shown.
    mutating func startRun() {
        runStart = moment
    }

    /// Where the run has got to after `milliseconds` at `numerator`/`denominator` days a second
    /// (`Run.moment`). At either end of the dates shown it stops there, as the Mac's run does,
    /// and says so (true).
    mutating func run(milliseconds: Double, numerator: Int32, denominator: Int32) throws(Refusal) -> Bool {
        guard milliseconds.isFinite, milliseconds >= 0, milliseconds < 1e15 else {
            throw Refusal("a run's time needs to be 0 or more milliseconds, not \(milliseconds)")
        }
        guard numerator != 0, denominator > 0 else {
            throw Refusal("a speed needs a number of days other than 0 over a positive whole number, not \(numerator)/\(denominator)")
        }
        let speed = Fraction(Int128(numerator), Int128(denominator))
        guard !(Run.fastest < speed), !(speed < -Run.fastest) else {
            throw Refusal("a run goes at most \(Run.fastest) days a second either way")
        }
        let reached = Run.moment(from: runStart, daysPerSecond: speed, milliseconds: Int128(milliseconds.rounded(.down)))
        if reached < ShownDates.earliest {
            moment = ShownDates.earliest
            return true
        }
        if ShownDates.latest < reached {
            moment = ShownDates.latest
            return true
        }
        moment = reached
        return false
    }

    /// What the page shows of the moment, one line each: the date field's text
    /// (`205 BC May 12 13:21:00`), the label above the bar as the Mac's window writes it
    /// (`-0204-05-12 13:21:00 UT · 205 BC`), b1's angle and a1's (the crank knob's), in radians
    /// clockwise, and whether a run just stopped at an end of the dates shown (1) or not (0).
    func text(stopped: Bool = false) -> String {
        let date = CalendarDate(moment)
        return [DateEntry.text(date), "\(date.description) UT · \(date.historicalYear)",
                "\(MainDrive.angle(at: moment))", "\(Crank.angle(at: moment))", stopped ? "1" : "0"]
            .joined(separator: "\n")
    }

    private mutating func move(to target: Moment) throws(Refusal) {
        if let problem = ShownDates.problem(with: target) { throw Refusal(problem) }
        moment = target
    }
}
