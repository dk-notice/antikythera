import Foundation
import Testing
@testable import Mechanism

/// The spirals' scales and pointers as the plate shows them: the follower in the slot at the
/// turn its reading is in, back on the innermost turn when the cycle ends, and the engraved cell
/// lines across the scale, clear of both slots.
@Suite struct BackScaleTests {
    let spirals = [BackDialLayout.metonic, BackDialLayout.saros]
    let month = MainDrive.daysPerTurn / Epoch.monthsPerYear

    /// The difference between two directions, 0 ... 180°.
    func apart(_ a: Double, _ b: Double) -> Double {
        let d = abs(a - b).truncatingRemainder(dividingBy: 360)
        return min(d, 360 - d)
    }

    /// The direction from a spiral's axis to a point, degrees clockwise from 12 seen from the back.
    func direction(of p: PlanePoint, from spiral: BackDialLayout.Spiral) -> Double {
        atan2(-(p.x - spiral.center.x), p.y - spiral.center.y) * 180 / .pi
    }

    /// For any reading, the follower sits in the slot, on the line the pointer points along; a
    /// turn later it is a pitch further out. Exactly so in the half centered on the axis; in the
    /// other half the line from the axis meets the turns slightly aslant, within 0.05 mm.
    @Test func followerIsInTheSlotUnderThePointer() {
        for spiral in spirals {
            for reading in stride(from: 0.0, to: Double(spiral.cells), by: 0.37) {
                let follower = spiral.followerPoint(cells: reading)
                #expect(spiral.distanceToSlotLine(follower) < 1e-9, "\(spiral.name) \(reading)")
                #expect(apart(direction(of: follower, from: spiral), spiral.pointerAngle(cells: reading)) < 1e-9)
                let nextTurn = reading + spiral.cellsPerTurn
                if nextTurn < Double(spiral.cells) {
                    let outwards = spiral.followerPoint(cells: nextTurn).distance(to: spiral.center)
                        - follower.distance(to: spiral.center)
                    #expect(abs(outwards - spiral.pitch) < 0.05, "\(spiral.name) \(reading): \(outwards) mm")
                }
            }
        }
    }

    /// When the last cell ends, the follower goes back from the slot's outer end to its inner end,
    /// the whole spiral's width (its turns times the pitch) inwards,
    /// pointing the same way: the reset at the end of the spiral, done automatically. Checked from
    /// the dates: half a day before and after the Metonic and Saros cycles end.
    @Test func followerGoesBackToTheInnerTurnWhenTheCycleEnds() {
        let somewhen = Epoch.moment.adding(days: Fraction(12_345, 7))
        let now = BackDials(at: somewhen)
        let cases: [(BackDialLayout.Spiral, Fraction, KeyPath<BackDials, Fraction>)] = [
            (BackDialLayout.metonic, Fraction(235) - now.metonicCell, \.metonicCell),
            (BackDialLayout.saros, Fraction(223) - now.sarosCell, \.sarosCell),
        ]
        for (spiral, monthsToEnd, reading) in cases {
            let end = somewhen.adding(days: monthsToEnd * month)
            let before = BackDials(at: end.adding(days: Fraction(-1, 2)))[keyPath: reading].doubleValue
            let after = BackDials(at: end.adding(days: Fraction(1, 2)))[keyPath: reading].doubleValue
            let outer = spiral.followerPoint(cells: before), inner = spiral.followerPoint(cells: after)
            let inwards = outer.distance(to: spiral.center) - inner.distance(to: spiral.center)
            #expect(abs(inwards - Double(spiral.turns) * spiral.pitch) < 0.2, "\(spiral.name): \(inwards) mm")
            #expect(apart(direction(of: outer, from: spiral), direction(of: inner, from: spiral)) < 0.5)
        }
    }

    /// Each cell line runs out from its own slot's edge, pointing at the pointer's axis
    /// [ASCE2014 §4], and keeps clear of both slots along its whole length, where the two scales
    /// overlap too. (Measured along the line, not square to the slot, so within 0.01 mm where the
    /// half circle is centered off the axis.)
    @Test func cellLinesCrossTheScaleClearOfTheSlots() {
        let clearance = BackDialLayout.slotWidth / 2
        for spiral in spirals {
            for divider in BackDialLayout.cellDividers(of: spiral) {
                let cell = divider.cell, along = Double(cell) * 360 / spiral.cellsPerTurn
                #expect(apart(direction(of: divider.inner, from: spiral), spiral.start + along) < 1e-6)
                #expect(apart(direction(of: divider.outer, from: spiral), spiral.start + along) < 1e-6)
                #expect(abs(spiral.distanceToSlotLine(divider.inner) - clearance) < 0.01, "\(spiral.name) cell \(cell)")
                for t in stride(from: 0.0, through: 1.0, by: 0.05) {
                    let p = PlanePoint(x: divider.inner.x + t * (divider.outer.x - divider.inner.x),
                                       y: divider.inner.y + t * (divider.outer.y - divider.inner.y))
                    for slot in spirals {
                        #expect(slot.distanceToSlotLine(p) >= clearance - 0.01, "\(spiral.name) cell \(cell) meets the \(slot.name) slot")
                    }
                }
            }
        }
    }

    /// The scale reaches to the next turn of the slot: except where the other scale overlaps it,
    /// each cell line spans the strip between turns, a pitch less the slot's width.
    @Test func cellLinesSpanTheStripBetweenTurns() {
        for spiral in spirals {
            let lengths = BackDialLayout.cellDividers(of: spiral).map { $0.inner.distance(to: $0.outer) }
            let full = spiral.pitch - BackDialLayout.slotWidth
            let fullLength = lengths.filter { abs($0 - full) < 0.05 }
            #expect(fullLength.count > lengths.count * 9 / 10, "\(spiral.name): \(fullLength.count) of \(lengths.count)")
            #expect(lengths.allSatisfy { $0 <= full + 0.05 }, "\(spiral.name): longest \(lengths.max()!)")
        }
    }

    /// A spiral pointer slides through its bracket: with the guiding pin in the outermost turn,
    /// the bar still reaches through the bracket's far side.
    @Test func spiralPointerReachesThroughItsBracket() {
        for spiral in spirals {
            let farthest = spiral.halfCircles.map { $0.center.distance(to: spiral.center) + $0.radius }.max()!
            #expect(BackDialLayout.spiralPointer.length > farthest + SpiralPointerFixing.halfLength)
        }
    }
}
