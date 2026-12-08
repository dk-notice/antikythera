import Testing
@testable import AntikytheraApp
import Mechanism
import Renderer

/// The Settings panel covers every reconstruction option, and each of its commands changes only
/// the option it is for.
@MainActor @Suite struct SettingsPanelTests {
    /// The options' fields by name, each written out so two values can be compared field by field.
    static func fields(_ options: ReconstructionOptions) -> [String: String] {
        Dictionary(uniqueKeysWithValues: Mirror(reflecting: options).children.map {
            ($0.label ?? "?", String(describing: $0.value))
        })
    }

    /// A new option added to `ReconstructionOptions` (as Re-anchor was in step 8d) fails here until
    /// the panel has a group for it.
    @Test func everyReconstructionOptionHasAGroupInThePanel() {
        #expect(Set(Self.fields(.standard).keys) == Set(Setting.allCases.map(\.rawValue)))
    }

    /// Each group's command, run from the defaults, changes its own option and no other.
    @Test func eachSettingsCommandChangesOnlyItsOwnOption() throws {
        let renderer = try FrameRenderer()
        let commands: [Setting: ControlCommand] = [
            .calendarRing: .calendarRing(.lunar354),
            .leapStep: .leapStep(manual: true),
            .pointerReset: .pointerReset(manual: true),
            .moonPhase: .moonPhase(.carmanDiCocco(sunDistanceInMoonDistances: Fraction(19))),
            .planetCalibration: .planetCalibration(.exact),
            .dragonHand: .dragonHand(false),
            .time: .anchor(CalendarDate(year: 2000, month: 1, day: 1)!),
        ]
        #expect(Set(commands.keys) == Set(Setting.allCases))
        for (setting, command) in commands {
            let viewer = Viewer(renderer: renderer, scene: try MechanismScene(renderer: renderer),
                                moment: Epoch.moment, view: .front)
            let before = Self.fields(viewer.options)
            _ = try viewer.perform(command)
            let after = Self.fields(viewer.options)
            let changed = Set(before.keys.filter { before[$0] != after[$0] })
            #expect(changed == [setting.rawValue], "\(command)")
        }
    }
}
