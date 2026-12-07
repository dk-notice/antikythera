import Testing
@testable import Mechanism

/// The spiral pointers' reset (`ReconstructionOptions.PointerReset`): automatic by default; manual,
/// a pointer runs through the cycle of its last reset and stops at an end of its slot outside it.
@Suite struct PointerResetTests {
    let month = MainDrive.daysPerTurn / Epoch.monthsPerYear
    let somewhen = Epoch.moment.adding(days: Fraction(12_345, 7))   // any moment, not a cell edge

    func manual(resetAt moment: Moment) -> ReconstructionOptions {
        ReconstructionOptions(pointerReset: .manual(lastReset: moment))
    }

    /// The moment the Metonic and Saros cycles running at `somewhen` end.
    var ends: (metonic: Moment, saros: Moment) {
        let now = BackDials(at: somewhen)
        return (somewhen.adding(days: (Fraction(235) - now.metonicCell) * month),
                somewhen.adding(days: (Fraction(223) - now.sarosCell) * month))
    }

    /// Automatic is the default, and passing it changes nothing.
    @Test func automaticIsTheDefault() {
        #expect(ReconstructionOptions.standard.pointerReset == .automatic)
        for days in [0, 3_000, -9_000, 40_000] {
            let moment = somewhen.adding(days: Fraction(days))
            let dials = BackDials(at: moment, options: ReconstructionOptions(pointerReset: .automatic))
            #expect(dials == BackDials(at: moment))
            #expect(dials.metonicStop == nil && dials.sarosStop == nil)
        }
    }

    /// Within the cycle of the last reset the manual pointers read exactly as automatic ones.
    @Test func manualRunsFreelyWithinTheResetCycle() {
        let options = manual(resetAt: somewhen)
        for moment in [somewhen, somewhen.adding(days: Fraction(100)), ends.saros.adding(days: Fraction(-1, 2))] {
            let free = BackDials(at: moment), dials = BackDials(at: moment, options: options)
            #expect(dials.metonicCell == free.metonicCell && dials.sarosCell == free.sarosCell)
            #expect(dials.metonicStop == nil && dials.sarosStop == nil)
        }
    }

    /// Half a day after a cycle ends the pointer is stopped at the outer end of its slot, the
    /// follower on the last turn's end; the other pointer runs on until its own cycle ends.
    @Test func manualStopsAtTheOuterEndWhenTheCycleEnds() {
        let options = manual(resetAt: somewhen)
        let (metonicEnd, sarosEnd) = ends
        let first = min(metonicEnd, sarosEnd)
        let dials = BackDials(at: first.adding(days: Fraction(1, 2)), options: options)
        if first == metonicEnd {
            #expect(dials.metonicStop == .outerEnd && dials.metonicCell == Fraction(235) && dials.metonicCellNumber == 235)
            #expect(dials.sarosStop == nil)
        } else {
            #expect(dials.sarosStop == .outerEnd && dials.sarosCell == Fraction(223) && dials.sarosCellNumber == 223)
            #expect(dials.metonicStop == nil)
        }
        // Years later, both stay stopped at the end.
        let later = BackDials(at: max(metonicEnd, sarosEnd).adding(days: Fraction(5_000)), options: options)
        #expect(later.metonicStop == .outerEnd && later.sarosStop == .outerEnd)
        for (spiral, reading) in [(BackDialLayout.metonic, later.metonicCell), (BackDialLayout.saros, later.sarosCell)] {
            let end = spiral.slotPoint(degreesPastStart: 360 * Double(spiral.turns))
            #expect(spiral.followerPoint(cells: reading.doubleValue).distance(to: end) < 1e-9)
        }
    }

    /// Before the cycle of the last reset the pointer is stopped at the inner end.
    @Test func manualStopsAtTheInnerEndBeforeTheResetCycle() {
        let dials = BackDials(at: somewhen.adding(days: Fraction(-8_000)), options: manual(resetAt: somewhen))
        #expect(dials.metonicStop == .innerEnd && dials.metonicCell == Fraction(0) && dials.metonicCellNumber == 1)
        #expect(dials.sarosStop == .innerEnd && dials.sarosCell == Fraction(0))
    }

    /// Resetting at a moment past the end puts each pointer back where the gearing says, on the
    /// inner turns; resetting a pointer that wasn't stopped doesn't move it.
    @Test func aResetPutsThePointersBackWhereTheGearingSays() {
        let stuck = ends.metonic.adding(days: Fraction(30))
        #expect(BackDials(at: stuck, options: manual(resetAt: somewhen)).metonicStop == .outerEnd)
        let reset = BackDials(at: stuck, options: manual(resetAt: stuck))
        #expect(reset == BackDials(at: stuck))
        #expect(reset.metonicCell < Fraction(2))  // a month into the new cycle
        // A reset a day later in the same cycles leaves every reading where it was.
        let moment = somewhen.adding(days: Fraction(10))
        #expect(BackDials(at: moment, options: manual(resetAt: somewhen))
                == BackDials(at: moment, options: manual(resetAt: somewhen.adding(days: Fraction(1)))))
    }
}
