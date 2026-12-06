import Testing
@testable import Mechanism

/// Each back dial's cycle closes where the papers say, and the dials move together as the gearing
/// ties them. Moments are written from the epoch in exact days.
@Suite struct BackDialsTests {
    let month = MainDrive.daysPerTurn / Epoch.monthsPerYear
    let somewhen = Epoch.moment.adding(days: Fraction(12_345, 7))   // any moment, not a cell edge

    func dials(after days: Fraction) -> BackDials {
        BackDials(at: somewhen.adding(days: days))
    }

    /// 223 months later every Saros reading is back where it was, and not one month earlier.
    @Test func sarosClosesAfter223Months() {
        let now = BackDials(at: somewhen)
        #expect(dials(after: month * Fraction(223)).sarosCell == now.sarosCell)
        #expect(dials(after: month * Fraction(222)).sarosCell != now.sarosCell)
        #expect(dials(after: month).sarosCell == (now.sarosCell + Fraction(1)).modulo(Fraction(223)))
    }

    /// The Metonic pointer closes after 235 months, 19 years of 365¼ days.
    @Test func metonicClosesAfter235Months() {
        let now = BackDials(at: somewhen)
        #expect(dials(after: month * Fraction(235)).metonicCell == now.metonicCell)
        #expect(dials(after: MainDrive.daysPerTurn * Fraction(19)).metonicCell == now.metonicCell)
        #expect(dials(after: month * Fraction(234)).metonicCell != now.metonicCell)
    }

    /// The Callippic dial closes after 27,759 days = 4 × 6,940 − 1 [F2008-SI p.7], which is also
    /// 76 years of 365¼ days.
    @Test func callippicClosesAfter27759Days() {
        let now = BackDials(at: somewhen)
        #expect(dials(after: Fraction(27_759)).callippicTurns == now.callippicTurns)
        #expect(dials(after: Fraction(27_759) / Fraction(4)).callippicTurns == (now.callippicTurns + Fraction(1, 4)).modulo(Fraction(1)))
    }

    /// The Olympiad dial closes after four years (1,461 days); the Exeligmos after three Saros.
    @Test func olympiadAndExeligmosClose() {
        let now = BackDials(at: somewhen)
        #expect(dials(after: Fraction(1461)).olympiadTurns == now.olympiadTurns)
        #expect(dials(after: month * Fraction(669)).exeligmosTurns == now.exeligmosTurns)
        #expect(dials(after: month * Fraction(223)).exeligmosTurns == (now.exeligmosTurns + Fraction(1, 3)).modulo(Fraction(1)))
    }

    /// Both spirals are geared to the same month, so their month cells stay in step for ever:
    /// Metonic cell 1 always begins where a Saros cell does. Checked 2,600 years apart.
    @Test func metonicAndSarosMonthsStayInStep() {
        for days in [Fraction(0), Fraction(-100_000), Fraction(950_000)] {
            let d = dials(after: days)
            #expect(d.metonicCell.fractionalPart == d.sarosCell.fractionalPart)
        }
    }

    /// The mean Sun moves 360° in 365¼ days, with b1.
    @Test func meanSunGoesRoundOnceAYear() {
        let now = BackDials(at: somewhen)
        #expect(dials(after: MainDrive.daysPerTurn).meanSunLongitude == now.meanSunLongitude)
        #expect(dials(after: MainDrive.daysPerTurn / Fraction(4)).meanSunLongitude == (now.meanSunLongitude + Fraction(90)).modulo(Fraction(360)))
    }
}
