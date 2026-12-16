import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer

/// The Settings drawer covers every reconstruction option, and each of its commands changes only
/// the option it is for.
@MainActor @Suite struct SettingsDrawerTests {
    /// The options' fields by name, each written out so two values can be compared field by field.
    static func fields(_ options: ReconstructionOptions) -> [String: String] {
        Dictionary(uniqueKeysWithValues: Mirror(reflecting: options).children.map {
            ($0.label ?? "?", String(describing: $0.value))
        })
    }

    /// A new option added to `ReconstructionOptions` (as Re-anchor was in step 8d) fails here until
    /// the drawer has a group for it: a `Setting`, placed in one of the drawer's two groups, the
    /// web's (step 79d).
    @Test func everyReconstructionOptionHasAGroupInThePanel() {
        #expect(Set(Self.fields(.standard).keys) == Set(Setting.allCases.map(\.rawValue)))
        let placed = SettingsDrawer.machine + SettingsDrawer.calibration
        #expect(placed.count == Setting.allCases.count && Set(placed) == Set(Setting.allCases))
    }

    /// The folded "Calibration and resets" names on its closed row each of its settings moved off
    /// its default, and nothing at the defaults, so nothing is changed unseen (step 79d).
    @Test func theFoldedCalibrationNamesWhatIsOffItsDefault() throws {
        let (renderer, scene) = try SharedScene.get()
        #expect(SettingsDrawer.calibrationAway(.standard) == nil)
        for setting in SettingsDrawer.calibration {
            let viewer = Viewer(renderer: renderer, scene: scene, moment: Epoch.moment, view: .front)
            _ = try viewer.perform(try #require(Self.commands[setting]))
            #expect(SettingsDrawer.calibrationAway(viewer.options) != nil, "\(setting)")
        }
    }

    /// A command for each group that moves it off its default.
    static let commands: [Setting: ControlCommand] = [
        .calendarRing: .calendarRing(.lunar354),
        .leapStep: .leapStep(manual: true),
        .pointerReset: .pointerReset(manual: true),
        .moonPhase: .moonPhase(.carmanDiCocco(sunDistanceInMoonDistances: Fraction(19))),
        .planetCalibration: .planetCalibration(.exact),
        .moonCylinder: .moonCylinder(.arborBehind),
        .dragonHand: .dragonHand(false),
        .knob: .knob(.bronze),
        .time: .anchor(CalendarDate(year: 2000, month: 1, day: 1)!),
    ]

    /// Each group's command, run from the defaults, changes its own option and no other.
    @Test func eachSettingsCommandChangesOnlyItsOwnOption() throws {
        let (renderer, scene) = try SharedScene.get()
        #expect(Set(Self.commands.keys) == Set(Setting.allCases))
        for (setting, command) in Self.commands {
            let viewer = Viewer(renderer: renderer, scene: scene,
                                moment: Epoch.moment, view: .front)
            let before = Self.fields(viewer.options)
            _ = try viewer.perform(command)
            let after = Self.fields(viewer.options)
            let changed = Set(before.keys.filter { before[$0] != after[$0] })
            #expect(changed == [setting.rawValue], "\(command)")
        }
    }

    /// The groups under "Alternative reconstructions" are exactly those departing from the 2021
    /// model (owner, 2026-12-08): each is unseen at the defaults and named on the closed section once
    /// moved off them; the 2021 model's own groups are never named there.
    @Test func alternativesAreTheNon2021Choices() throws {
        let (renderer, scene) = try SharedScene.get()
        #expect(Set(Setting.allCases.filter(\.isAlternative)) == [.calendarRing, .moonPhase, .moonCylinder, .planetCalibration, .time])
        // The 2021 model's groups come first in Mechanism's list.
        let order = Setting.allCases.map(\.isAlternative)
        #expect(order == order.sorted { !$0 && $1 })
        for (setting, command) in Self.commands {
            #expect(setting.alternativeInUse(.standard) == nil)
            let viewer = Viewer(renderer: renderer, scene: scene,
                                moment: Epoch.moment, view: .front)
            _ = try viewer.perform(command)
            #expect((setting.alternativeInUse(viewer.options) != nil) == setting.isAlternative, "\(setting)")
        }
    }
}
