import Testing
@testable import Mechanism

/// Each back train's exact ratio, worked from its tooth counts, equals the period relation the
/// papers say it was designed for (docs/research.md, "Back trains and the Moon"). Rates are turns
/// per turn of b1, i.e. per mechanism year; clockwise from the front is positive.
@Suite struct BackGearingTests {
    /// 254 sidereal months in 19 years [F2006]; the Moon's input turns backwards before e1 ~ b3
    /// reverses it again.
    @Test func moonInputMakes254SiderealMonthsIn19Years() {
        #expect(BackGearing.e2.rate == Fraction(-254, 19))
    }

    /// 5 spiral turns of 47 months each in 19 years: 235 months, the Metonic relation; the pointer
    /// turns anticlockwise from the front, so clockwise as seen on the back [F2008-SI].
    @Test func metonicPointerTurnsFiveTimesIn19Years() {
        #expect(BackGearing.n.rate == Fraction(-5, 19))
    }

    /// A quarter turn a year, the other way from the Metonic pointer [F2008-SI p.22].
    @Test func olympiadPointerTurnsOnceIn4Years() {
        #expect(BackGearing.o.rate == Fraction(1, 4))
    }

    /// One turn in 76 years, four Metonic cycles [F2008-SI].
    @Test func callippicPointerTurnsOnceIn76Years() {
        #expect(BackGearing.callippic.rate == Fraction(-1, 76))
    }

    /// 4 spiral turns in 223 synodic months, a month being 19/235 of a year [F2006; F2008-SI].
    @Test func sarosPointerTurnsFourTimesIn223Months() {
        let yearsPerSaros = Fraction(223) / Fraction(235, 19)
        #expect(-BackGearing.g.rate * yearsPerSaros == Fraction(4))
        #expect(BackGearing.g.rate == Fraction(-940, 4237))
    }

    /// The Exeligmos dial turns once in three Saros cycles: exactly a twelfth of the Saros
    /// pointer's rate.
    @Test func exeligmosPointerTurnsOnceInThreeSaros() {
        #expect(BackGearing.i.rate == BackGearing.g.rate / Fraction(12))
        #expect(BackGearing.i.rate == Fraction(-235, 12711))
    }

    /// The pin-and-slot's phase (e2 relative to the e3/e4 table) runs at the anomalistic month:
    /// 239 anomalistic months in a Saros of 223 synodic months, the relation the e3/e4 table's
    /// gearing was found to encode [F2006].
    @Test func lunarAnomalyMakes239AnomalisticMonthsPerSaros() {
        let yearsPerSaros = Fraction(223) / Fraction(235, 19)
        let anomalyRate = BackGearing.e3.rate - BackGearing.e2.rate
        #expect(anomalyRate * yearsPerSaros == Fraction(239))
    }

    /// Hypothetical gears are marked, and only those arbors that carry one count as
    /// hypothetical (CLAUDE.md, "Code style for this project").
    @Test func hypotheticalArborsAreTheOnesWithoutEvidence() {
        let hypothetical = BackGearing.all.filter(\.isHypothetical).map(\.name)
        #expect(hypothetical == ["m", "n", "p", "callippic"])
        #expect(!BackGearing.all.flatMap(\.gears).contains { $0.hasPrefix("q1") })
    }
}
