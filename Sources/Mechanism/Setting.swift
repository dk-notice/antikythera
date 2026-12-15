/// One group of the Settings panel: one for each field of `ReconstructionOptions`, named as the
/// field is, so `SettingsPanelTests` can check that no option is left without a control. In the
/// Mac panel's order: the 2021 model's own settings first, then the alternatives.
///
/// Its words (a title, the choices, a plain line) describe the reconstruction, so both apps show
/// them from here, as they show the readings (step 77a; the drawers' words, recommended, owner
/// OK'd, 2026-12-15): the Mac's Settings panel and the web's Settings drawer.
public enum Setting: String, CaseIterable, Sendable {
    case leapStep, pointerReset, dragonHand, knob, calendarRing, moonPhase, moonCylinder, planetCalibration, time

    /// A group whose only 2021 choice is its default, every other choice departing from the 2021
    /// model: these go under "Alternative reconstructions", closed by default (owner, 2026-12-08).
    /// The others are ways of running the 2021 machine (by hand or not), or the Dragon Hand, which
    /// the 2021 model offers as an option [F2021-SI §6.2.5], or the crank's knob, which no
    /// reconstruction describes, so neither material departs from one (step 48).
    public var isAlternative: Bool {
        switch self {
        case .calendarRing, .moonPhase, .moonCylinder, .planetCalibration, .time: true
        case .leapStep, .pointerReset, .dragonHand, .knob: false
        }
    }

    /// A few words naming the alternative this group has in use, or nil at its 2021 choice; shown
    /// on the closed section, so an alternative is never in use unseen.
    public func alternativeInUse(_ options: ReconstructionOptions) -> String? {
        let standard = ReconstructionOptions.standard
        switch self {
        case .calendarRing: return options.calendarRing == standard.calendarRing ? nil : "354 ring"
        case .moonPhase: return options.moonPhase == standard.moonPhase ? nil : "Carman & Di Cocco"
        case .moonCylinder: return options.moonCylinder == standard.moonCylinder ? nil : "Fragment C's cylinder"
        case .planetCalibration: return options.planetCalibration == standard.planetCalibration ? nil : "exact calibration"
        case .time: return options.reanchor == nil ? nil : "re-anchored"
        case .leapStep, .pointerReset, .dragonHand, .knob: return nil
        }
    }

    /// The group's heading.
    public var title: String {
        switch self {
        case .leapStep: "Leap step"
        case .pointerReset: "Spiral pointers' reset"
        case .dragonHand: "Dragon Hand"
        case .knob: "Crank knob"
        case .calendarRing: "Calendar ring"
        case .moonPhase: "Moon phase gearing"
        case .moonCylinder: "Moon phase cylinder"
        case .planetCalibration: "Planet calibration"
        case .time: "Time"
        }
    }

    /// The choices' labels, the default first, in the order `choice(in:)` counts them. The Dragon
    /// Hand's one label is its switch's.
    public var choices: [String] {
        switch self {
        case .leapStep, .pointerReset: ["Automatic", "By hand"]
        case .dragonHand: ["Fitted (hypothetical)"]
        case .knob: ["Turned wood", "Turned bronze"]
        case .calendarRing: ["365 days, Egyptian (2021 model)", "354 days, lunar (correction)"]
        case .moonPhase: ["2021 differential", "Carman & Di Cocco (hypothetical)"]
        case .moonCylinder: ["Rod across the front (2021 model)", "Arbor behind the disc (Fragment C, Wright 2006)"]
        case .planetCalibration: ["Pin gears to a whole tooth (2021 model)", "Pin gears exactly (idealized)"]
        case .time: ["Faithful (2021 model)", "Re-anchored (modern sky)"]
        }
    }

    /// Which of `choices` the options have: 0 the first. The Dragon Hand counts 1 when fitted, as
    /// its switch is on.
    public func choice(in options: ReconstructionOptions) -> Int {
        switch self {
        case .leapStep: if case .manual = options.leapStep { 1 } else { 0 }
        case .pointerReset: if case .manual = options.pointerReset { 1 } else { 0 }
        case .dragonHand: options.dragonHand ? 1 : 0
        case .knob: options.knob == .wood ? 0 : 1
        case .calendarRing: options.calendarRing == .egyptian365 ? 0 : 1
        case .moonPhase: options.moonPhase == .differential ? 0 : 1
        case .moonCylinder: options.moonCylinder == .rodOnFront ? 0 : 1
        case .planetCalibration: options.planetCalibration == .wholeTooth ? 0 : 1
        case .time: options.reanchor == nil ? 0 : 1
        }
    }

    /// The button shown under the group while by hand or re-anchored, or nil for none.
    public var action: String? {
        switch self {
        case .leapStep: "Set Ring Right Now"
        case .pointerReset: "Reset Spiral Pointers Now"
        case .time: "Re-anchor to Date Shown"
        case .dragonHand, .knob, .calendarRing, .moonPhase, .moonCylinder, .planetCalibration: nil
        }
    }

    /// The plain line under the group: what the choices mean, and their sources.
    public var note: String {
        switch self {
        case .leapStep:
            "The 365 ring is moved back a hole every fourth year; the 354 ring is turned a month at each intercalation. By hand, as on the original, the ring falls behind until someone moves it."
        case .pointerReset:
            "At the end of the Metonic and Saros spirals the follower must go back to the inner end. By hand, as on the original, the pointer stops there until someone lifts it back."
        case .dragonHand:
            "The 2021 model's pointer for the Moon's nodes, with the eclipse-limit marks on the Sun's ring; its authors offer it as an option. Hypothetical: no physical evidence."
        case .knob:
            "What the knob on the crank's axle is made of. Only the axle's socket in a1 survives, and no paper describes the knob; this one is designed for the app, the same shape in either material: fixed to the axle, big enough to grasp with the whole hand. Hypothetical."
        case .calendarRing:
            "365: the Egyptian civil year of the 2021 model. 354: a lunar year, from the ring's hole count (Budiselic et al. 2020, Woan & Bayley 2024), a correction to the 2021 model, read by a hypothetical lunar-day pointer."
        case .moonPhase:
            "2021: a two-gear differential turns the phase sphere with the Moon's angle from the Sun. Carman & Di Cocco 2016: a pin-and-slot shows the half moon where Aristarchus put it, set by the Sun's distance in Moon distances (his was 19)."
        case .moonCylinder:
            "How the drum at the dial's center carries the Moon's phase sphere. The 2021 model's pictures lay a rod across its front to a sphere on its face; the rod is hypothetical. The piece itself, in Fragment C, has the sphere in a hole at its edge and the arbor in a groove behind the disc, as Wright described it in 2006."
        case .planetCalibration:
            "How the planets' pin gears were set at the epoch, 205 BC: to the nearest whole tooth, as gears that mesh must be, or exactly to each planet, which no gearing allows. The planets' gearing is hypothetical."
        case .time:
            "Faithful: the gears run on from 205 BC, drifting from the sky as the real machine would. Re-anchored: every pointer set again to the sky on one date, the way the machine was first set up, so it looks right then; the drift builds up again either side."
        }
    }

    /// The line under "Alternative reconstructions".
    public static let alternativesNote = "The settings above are the 2021 model (Freeth et al. 2021). These are other reconstructions, corrections and idealizations, each departing from it."

    /// Shown under Time while the date shown can't be an anchor (the apps' `Anchoring.years`).
    public static let anchorRangeNote = "Re-anchoring needs a date shown from 3000 BC to AD 3000, where the modern sky's formulas hold."
}

extension ReconstructionOptions {
    /// Automatic, or by hand. Switching to by hand counts as a reset at `moment`; asking for by
    /// hand again keeps the last one (the Mac's `pointer-reset` command and the web's alike).
    public mutating func setPointerReset(manual: Bool, at moment: Moment) {
        switch (manual, pointerReset) {
        case (false, _): pointerReset = .automatic
        case (true, .automatic): pointerReset = .manual(lastReset: moment)
        case (true, .manual): break
        }
    }

    /// As the pointer reset: switching to by hand counts as setting the ring right at `moment`.
    public mutating func setLeapStep(manual: Bool, at moment: Moment) {
        switch (manual, leapStep) {
        case (false, _): leapStep = .automatic
        case (true, .automatic): leapStep = .manual(lastStep: moment)
        case (true, .manual): break
        }
    }

    /// The spiral pointers lifted back at `moment`; false, and nothing changed, while automatic.
    public mutating func resetPointers(at moment: Moment) -> Bool {
        guard case .manual = pointerReset else { return false }
        pointerReset = .manual(lastReset: moment)
        return true
    }

    /// The calendar ring set right at `moment`; false, and nothing changed, while automatic.
    public mutating func stepRing(at moment: Moment) -> Bool {
        guard case .manual = leapStep else { return false }
        leapStep = .manual(lastStep: moment)
        return true
    }
}
