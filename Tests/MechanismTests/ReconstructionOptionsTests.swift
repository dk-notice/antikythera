import Testing
import Mechanism

/// The defaults are "pure 2021": the model of Freeth et al. 2021 and its supplement (owner,
/// 2026-12-08). Every other choice is an alternative, listed in
/// docs/features/window-and-commands.md, "Pure 2021 and the alternatives".
@Suite struct ReconstructionOptionsTests {
    /// Each default written out with where the 2021 model has it, so changing a default in
    /// `ReconstructionOptions.init` fails here until this list (and the docs' list) agree.
    @Test func defaultsArePure2021() {
        let pure2021 = ReconstructionOptions(
            pointerReset: .automatic,         // the 2021 machine kept reset: an operating choice, not a reconstruction
            leapStep: .automatic,             // the ring stepped back each fourth year [F2021-SI §6.4.2]
            moonPhase: .differential,         // two-gear differential [F2021-SI §6.2.4]
            calendarRing: .egyptian365,       // 365 holes, Egyptian year [F2021-SI §6.4.2]
            planetCalibration: .wholeTooth,   // set to the sky as gears mesh [F2021-SI §6.2.5; FJ2012 §3.9]
            dragonHand: true,                 // built into the model as drawn [F2021 Fig. 5b; F2021-SI §6.2.3]
            moonCylinder: .rodOnFront,        // as the model is drawn [F2021 Figs. 6f, 7] (owner, 2026-12-11)
            knob: .wood,                      // the 2021 papers describe no knob: this project's (owner, 2026-12-12)
            time: .faithful)                  // gears run on from the 205 BC epoch [F2014]
        #expect(ReconstructionOptions.standard == pure2021)
        #expect(ReconstructionOptions() == pure2021)
    }
}
