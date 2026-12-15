import Mechanism
import Scene

/// The reconstruction options and the plates shown, as JavaScript passes them: eight whole numbers
/// in a fixed order, each range-checked as the control channel checks its commands, so a value
/// out of range is refused, never guessed at. Only the exports given a date take them
/// (`wc_readout`, `wc_parts`); the moment shown is drawn with the settings the core holds
/// (`ShownSettings`, step 77a), which also keep a re-anchoring and when a by-hand reset was made.
///
///     0 pointer reset    0 automatic, 1 manual (counted as reset at the date, as `--pointer-reset manual` without `--last-reset`)
///     1 leap step        0 automatic, 1 manual (likewise)
///     2 moon phase       0 the 2021 differential, else Carman & Di Cocco with the Sun at that many Moon distances (2 to 1000)
///     3 calendar ring    365 or 354
///     4 planets          0 whole-tooth calibration, 1 exact
///     5 Dragon Hand      1 fitted, 0 not
///     6 Moon cylinder    0 the 2021 rod on the front, 1 Wright's arbor behind
///     7 knob             0 wood, 1 bronze
enum OptionCodes {
    static let count = 8

    /// The options the codes stand for, at `moment` (where a manual setting counts as just set),
    /// or why not, for codes out of range.
    static func options(_ codes: [Int32], at moment: Moment) -> Result<ReconstructionOptions, Refusal> {
        guard codes.count == count else { return .failure(Refusal("options need \(count) numbers, not \(codes.count)")) }
        func flag(_ i: Int, _ what: String) throws(Refusal) -> Bool {
            guard codes[i] == 0 || codes[i] == 1 else { throw Refusal("\(what) needs 0 or 1, not \(codes[i])") }
            return codes[i] == 1
        }
        do throws(Refusal) {
            let moonPhase: ReconstructionOptions.MoonPhase
            if codes[2] == 0 {
                moonPhase = .differential
            } else if ReconstructionOptions.sunDistanceRange.contains(Int(codes[2])) {
                moonPhase = .carmanDiCocco(sunDistanceInMoonDistances: Fraction(Int128(codes[2])))
            } else {
                throw Refusal("the Sun's distance needs \(ReconstructionOptions.sunDistanceRangeText) Moon distances, or 0 for the 2021 differential")
            }
            let ring: ReconstructionOptions.CalendarRingKind
            switch codes[3] {
            case 365: ring = .egyptian365
            case 354: ring = .lunar354
            default: throw Refusal("the calendar ring needs 365 or 354, not \(codes[3])")
            }
            return .success(ReconstructionOptions(
                pointerReset: try flag(0, "pointer reset") ? .manual(lastReset: moment) : .automatic,
                leapStep: try flag(1, "leap step") ? .manual(lastStep: moment) : .automatic,
                moonPhase: moonPhase, calendarRing: ring,
                planetCalibration: try flag(4, "planet calibration") ? .exact : .wholeTooth,
                dragonHand: try flag(5, "Dragon Hand"),
                moonCylinder: try flag(6, "Moon cylinder") ? .arborBehind : .rodOnFront,
                knob: try flag(7, "knob") ? .bronze : .wood))
        } catch {
            return .failure(error)
        }
    }

    /// The plates shown, one bit each in `Plate.allCases`' order (front is bit 0); nil for a bit
    /// past the last plate.
    static func plates(_ mask: Int32) -> Set<Plate>? {
        guard mask >= 0, mask < 1 << Plate.allCases.count else { return nil }
        return Set(Plate.allCases.enumerated().filter { mask & (1 << $0.offset) != 0 }.map(\.element))
    }

    /// The bronze's age, by its place in `Age.allCases` (0 freshly polished, 1 lightly toned,
    /// 2 used); nil past the last. A look, not a reconstruction option, so not one of the codes.
    static func age(_ code: Int32) -> Age? {
        code >= 0 && Int(code) < Age.allCases.count ? Age.allCases[Int(code)] : nil
    }
}
