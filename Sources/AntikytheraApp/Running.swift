import Mechanism

/// The window running on by itself at a steady speed, forwards or backwards. The moment shown is
/// worked out afresh each time from where the run started and how long it has been going, never
/// by adding a step each frame, so a long run can't drift from the gearing (CLAUDE.md, "Exact
/// arithmetic").
struct Running: Equatable {
    /// Where the run started.
    let from: Moment
    /// When it started, on the app's monotonic clock.
    let startedAt: ContinuousClock.Instant
    /// Days of the mechanism's time per second of ours; negative runs backwards.
    let daysPerSecond: Fraction

    /// The moment the run has reached at `instant`, timed to the millisecond of our time
    /// (`Run.moment` says how it is rounded).
    func moment(at instant: ContinuousClock.Instant) -> Moment {
        let elapsed = startedAt.duration(to: instant).components
        let milliseconds = Int128(elapsed.seconds) * 1000 + Int128(elapsed.attoseconds / 1_000_000_000_000_000)
        return Run.moment(from: from, daysPerSecond: daysPerSecond, milliseconds: milliseconds)
    }

    /// A speed as typed: a whole number, a decimal (`0.5`) or a fraction (`1/24`), in days a
    /// second, not zero and at most `Run.fastest` either way. Nil otherwise. Decimals are read exactly,
    /// not through floating point.
    static func speed(_ text: String) -> Fraction? {
        guard let value = ControlCommand.exactNumber(text), value != Fraction(0),
              !(Run.fastest < value), !(value < -Run.fastest) else { return nil }
        return value
    }

}
