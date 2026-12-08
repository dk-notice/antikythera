import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism

/// The bar's crank knob turns the date by exactly the turns dragged round it.
@Suite @MainActor struct CrankKnobTests {
    /// Drags a whole circle in `count` moves, starting at `start` radians, clockwise when
    /// `clockwise`, and returns the turns sent.
    static func drag(count: Int, start: Double, clockwise: Bool) -> Fraction {
        var sent = Fraction(0), leftOver = 0.0
        for k in 0..<count {
            let from = start + 2 * .pi * Double(k) / Double(count) * (clockwise ? 1 : -1)
            let to = start + 2 * .pi * Double(k + 1) / Double(count) * (clockwise ? 1 : -1)
            // Angles as the knob reads them: −π ... π, so the drag crosses 6 o'clock's jump.
            let moved = CrankKnob.turns(from: remainder(from, 2 * .pi), to: remainder(to, 2 * .pi), leftOver: leftOver)
            if let turns = moved.turns { sent = sent + turns }
            leftOver = moved.leftOver
        }
        return sent
    }

    @Test func aWholeCircleIsOneTurn() {
        // Moves of uneven size, and moves smaller than the smallest turn sent, add up exactly.
        for count in [7, 360, 5000] {
            #expect(Self.drag(count: count, start: 0.3, clockwise: true) == Fraction(1), "\(count) moves")
            #expect(Self.drag(count: count, start: -2.0, clockwise: false) == Fraction(-1), "\(count) moves")
        }
    }

    @Test func aSmallMoveSendsNothingUntilItAddsUp() {
        let tiny = 2 * Double.pi / 720 / 3
        let first = CrankKnob.turns(from: 0, to: tiny, leftOver: 0)
        #expect(first.turns == nil)
        let second = CrankKnob.turns(from: tiny, to: 2 * tiny, leftOver: first.leftOver)
        let third = CrankKnob.turns(from: 2 * tiny, to: 3.0001 * tiny, leftOver: second.leftOver)
        #expect(second.turns == nil && third.turns == Fraction(1, 720))
    }
}
