import Testing
@testable import AntikytheraApp
import Mechanism

/// Running on by itself: the speeds it takes, and the exact moment it reaches.
@Suite struct RunningTests {
    @Test func readsSpeedsExactly() {
        #expect(Running.speed("1") == Fraction(1))
        #expect(Running.speed("-0.5") == Fraction(-1, 2))
        #expect(Running.speed("1/24") == Fraction(1, 24))
        #expect(Running.speed("365.25") == Fraction(1461, 4))
        #expect(Running.speed("3652.5") == Run.fastest)
        #expect(Running.speed("-3652.5") == -Run.fastest)
        for bad in ["", "0", "0.0", "0/5", "1/0", "3652.51", "-", "1e3", "abc", "1.", ".5", "+1", "1/-2", "99999999999999"] {
            #expect(Running.speed(bad) == nil, "\(bad)")
        }
    }

    /// Two and a half seconds at a year a second, backwards: exactly 2.5 × 365¼ days earlier,
    /// worked out from the start, not added up.
    @Test func reachesTheMomentItsSpeedGives() {
        let start = ContinuousClock.now
        let run = Running(from: Epoch.moment, startedAt: start, daysPerSecond: -Fraction(1461, 4))
        #expect(run.moment(at: start) == Epoch.moment)
        #expect(run.moment(at: start + .milliseconds(2500)) == Epoch.moment.adding(days: -Fraction(1461 * 5, 8)))
    }

    /// However odd the speed, the moment a run reaches is on the millisecond grid, so its
    /// denominator stays small run after run.
    @Test func keepsMomentsOnTheMillisecondGrid() throws {
        let start = ContinuousClock.now
        var from = Epoch.moment
        for text in ["0.123456789011", "1/9999999967", "1/9999999929", "-3/7"] {
            let run = Running(from: from, startedAt: start, daysPerSecond: try #require(Running.speed(text)))
            from = run.moment(at: start + .milliseconds(1234))
            #expect(86_400_000 % from.julianDay.denominator == 0, "\(text)")
        }
    }
}
