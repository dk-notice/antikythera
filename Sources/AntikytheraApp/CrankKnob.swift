import Mechanism
import SwiftUI

/// The crank on the control bar: a round knob dragged round like the mechanism's own, one turn of
/// it one turn of a1, about 78.6 days (`Crank.daysPerTurn`); clockwise goes forward, as on the
/// mechanism seen from its right side [J2017 p.54]. Its mark shows a1's angle, so it turns with
/// the date whatever moves it. Each bit of a drag sends `crank` with a whole number of 720ths of a
/// turn through `Viewer.perform`, as the control channel would, keeping what is left over for the
/// next bit, so a drag adds up exactly to the turns made.
struct CrankKnob: View {
    let viewer: Viewer
    /// Called before each turn, so the date field drops what was being typed, as other buttons do.
    var willTurn: () -> Void = {}
    @State private var lastAngle: Double?
    @State private var leftOver = 0.0

    static let size: CGFloat = 26
    /// The smallest turn sent: half a degree, about 2.6 hours of the date.
    static let steps = 720

    var body: some View {
        let angle = Crank.angle(at: viewer.moment)
        ZStack {
            Circle().fill(.quaternary)
            Circle().strokeBorder(.secondary, lineWidth: 1)
            // The grip across the knob, as on the 3D knob, and a dot at one end so a whole turn shows.
            Capsule().fill(.secondary).frame(width: 3, height: Self.size - 8)
            Circle().fill(.primary).frame(width: 5, height: 5).offset(y: -(Self.size / 2 - 6))
        }
        .rotationEffect(.radians(angle))
        .frame(width: Self.size, height: Self.size)
        .contentShape(Circle())
        .gesture(drag)
        .help("The crank: drag round it, clockwise to go forward; one turn is about 78.6 days")
        .accessibilityLabel("Crank")
        .accessibilityValue(String(format: "%.0f° clockwise", angle * 180 / .pi))
        .accessibilityAdjustableAction { direction in
            turn(by: Fraction(direction == .increment ? 1 : -1, 4))
        }
    }

    /// Clockwise from 12 o'clock, radians, of a point in the knob (SwiftUI's y points down).
    private static func angle(of point: CGPoint) -> Double {
        atan2(Double(point.x - size / 2), Double(size / 2 - point.y))
    }

    /// A drag's move from one angle to the next: the whole 720ths of a turn to send now, if any,
    /// and the part of one left over for the next move (in 720ths). The shortest way round counts,
    /// so a drag across 12 o'clock isn't taken for nearly a whole turn back.
    static func turns(from last: Double, to now: Double, leftOver: Double) -> (turns: Fraction?, leftOver: Double) {
        let total = leftOver + remainder(now - last, 2 * .pi) / (2 * .pi) * Double(steps)
        // A total a hair short of a whole step, from adding up floating-point angles, counts as
        // reaching it, so a whole circle sends exactly 720.
        let whole = (total + (total < 0 ? -1e-6 : 1e-6)).rounded(.towardZero)
        return (whole == 0 ? nil : Fraction(Int128(whole), Int128(steps)), total - whole)
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                // Near the middle the angle swings wildly between nearby points: a drag through
                // it waits until it is out again, rather than jump up to half a turn.
                let offset = hypot(value.location.x - Self.size / 2, value.location.y - Self.size / 2)
                guard offset > Self.size / 6 else { return }
                let now = Self.angle(of: value.location)
                defer { lastAngle = now }
                guard let last = lastAngle else { return }
                let moved = Self.turns(from: last, to: now, leftOver: leftOver)
                leftOver = moved.leftOver
                if let turns = moved.turns { turn(by: turns) }
            }
            .onEnded { _ in
                lastAngle = nil
                leftOver = 0
            }
    }

    private func turn(by turns: Fraction) {
        willTurn()
        _ = try? viewer.perform(.crank(turns: turns))  // refused only outside 4713 BC to AD 999,999: the date stays
    }
}
