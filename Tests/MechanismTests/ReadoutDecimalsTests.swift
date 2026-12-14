import Testing
import Mechanism

/// Readout writes its decimals itself, not with `String(format:)`, which would pull Foundation
/// into the WebAssembly build (step 68). These pin what printf used to print.
@Suite struct ReadoutDecimalsTests {
    @Test func countsAreWrittenWithTheirPointAndLeadingZeros() {
        #expect(Readout.written(-1523, places: 6) == "-0.001523")
        #expect(Readout.written(5, places: 4) == "0.0005")
        #expect(Readout.written(0, places: 4) == "0.0000")
        #expect(Readout.written(3_599_999, places: 4) == "359.9999")
        #expect(Readout.written(42, places: 0) == "42")
    }

    @Test func roundingWorksOnTheExactFractionAndAHalfRoundsUp() {
        // 162 s past midnight is exactly 0.001875 of a day: printf, on the nearest double, gave
        // 0.00187; the exact value rounds up.
        #expect(Readout.rounded(Fraction(162, 86_400), places: 5) == "0.00188")
        #expect(Readout.rounded(Fraction(-1, 3), places: 6) == "-0.333333")
        #expect(Readout.rounded(Fraction(2, 3), places: 6) == "0.666667")
    }

    @Test func dialReadingsAreCutAndANaNReadsNaN() {
        #expect(Readout.angle(359.99999) == "359.9999")
        #expect(Readout.decimal(Fraction(9_999_999, 10_000_000), places: 4) == "0.9999")
        #expect(Readout.angle(.nan) == "nan")
        #expect(Readout.signed(.nan) == "nan")
    }
}
