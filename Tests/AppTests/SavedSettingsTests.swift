import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer

/// The Settings panel's choices are kept for the next launch, the command line replaces them for
/// one launch only, and nothing but the window reads them. Each test keeps its settings in a
/// store of its own, never the app's.
@MainActor @Suite struct SavedSettingsTests {
    /// A store no other test or the app uses, emptied when the test ends.
    final class Store {
        let name = "antikythera-tests-\(UUID().uuidString)"
        let defaults: UserDefaults
        init() { defaults = UserDefaults(suiteName: name)! }
        deinit { defaults.removePersistentDomain(forName: name) }
        var saved: SavedSettings { SavedSettings(store: defaults) }
    }

    static func viewer(saving store: Store) throws -> Viewer {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene,
                            moment: Epoch.moment, view: .front)
        viewer.savedSettings = store.saved
        return viewer
    }

    /// The window's options at the next launch, from `arguments` and what `store` kept.
    static func launch(_ arguments: [String], _ store: Store) throws -> LaunchOptions {
        AntikytheraMain.withSavedSettings(try LaunchOptions.parse(arguments).get(), saved: store.saved,
                                          arguments: arguments)
    }

    /// Every setting changed in the window comes back at the next launch: each reconstruction
    /// option, the evidence view and the plates.
    @Test func everySettingComesBackAtTheNextLaunch() throws {
        let store = Store()
        let viewer = try Self.viewer(saving: store)
        for command: ControlCommand in [
            .plates([.back, .circular]), .colors(.evidence), .hypothetical(false), .labels(true), .lettering(.english), .occlusion(false), .shadows(false),
            .finishes(false), .age(.polished), .b1(true),
            .pointerReset(manual: true), .leapStep(manual: true),
            .moonPhase(.carmanDiCocco(sunDistanceInMoonDistances: Fraction(12))), .calendarRing(.lunar354),
            .planetCalibration(.exact), .dragonHand(false), .moonCylinder(.arborBehind), .knob(.bronze),
            .anchor(CalendarDate(year: 2000, month: 1, day: 1)!),
        ] {
            _ = try viewer.perform(command)
        }
        let next = try Self.launch(["--date", "-204-05-12"], store)
        #expect(next.plates == viewer.plates)
        #expect(next.evidence == viewer.evidence)
        #expect(next.labels == viewer.labels && next.labels)
        #expect(next.lettering == .english)
        #expect(!next.occlusion && !next.shadows && !next.finishes)
        #expect(next.age == .polished)  // not the default, so a setting never read back fails
        #expect(next.b1)
        // Manual counts as set right at the launch's moment: here the moment the viewer was at.
        #expect(next.reconstruction(at: Epoch.moment) == viewer.options)
        #expect(viewer.options != .standard)
    }

    /// A plate list kept before step 22 drew the Main Plate shows it, the case and the Earth's
    /// dome, as the default does; one kept between steps 22 and 23a shows the case and the dome;
    /// one kept before the dome had its own entry (step 26c) shows the dome; one kept before the
    /// Moon phase cylinder had one (2026-12-15) shows the cylinder; a list kept since then
    /// that hides them keeps them hidden.
    @Test func aPlateListKeptBeforeTheMainPlateShowsIt() throws {
        let store = Store()
        store.defaults.set("back,front", forKey: "plates")
        #expect(try Self.launch([], store).plates == [.back, .front, .main, .woodenCase, .earthDome, .moonCylinder])
        store.defaults.set(true, forKey: "plates-know-main")
        #expect(try Self.launch([], store).plates == [.back, .front, .woodenCase, .earthDome, .moonCylinder])
        store.defaults.set(true, forKey: "plates-know-case")
        #expect(try Self.launch([], store).plates == [.back, .front, .earthDome, .moonCylinder])
        store.defaults.set(true, forKey: "plates-know-dome")
        #expect(try Self.launch([], store).plates == [.back, .front, .moonCylinder])
        store.defaults.set(true, forKey: "plates-know-cylinder")
        #expect(try Self.launch([], store).plates == [.back, .front])
        for key in ["plates-know-main", "plates-know-case", "plates-know-dome", "plates-know-cylinder"] { store.defaults.removeObject(forKey: key) }
        store.defaults.set("none", forKey: "plates")
        #expect(try Self.launch([], store).plates == [])
        let viewer = try Self.viewer(saving: store)
        _ = try viewer.perform(.plates([.back, .front]))
        #expect(try Self.launch([], store).plates == [.back, .front])
    }

    /// An option on the command line replaces the saved one for that launch, and the saved one is
    /// kept for the launch after.
    @Test func commandLineWinsForThatLaunchOnly() throws {
        let store = Store()
        let viewer = try Self.viewer(saving: store)
        _ = try viewer.perform(.dragonHand(false))
        _ = try viewer.perform(.moonPhase(.carmanDiCocco(sunDistanceInMoonDistances: Fraction(12))))
        _ = try viewer.perform(.anchor(CalendarDate(year: 2000, month: 1, day: 1)!))

        let given = try Self.launch(["--dragon-hand", "on", "--moon-phase", "carman-di-cocco", "--sun-distance", "5",
                                     "--anchor", "faithful"], store)
        #expect(given.dragonHand)
        #expect(given.moonPhase == .carmanDiCocco(sunDistanceInMoonDistances: Fraction(5)))
        #expect(given.anchor == nil)

        let after = try Self.launch([], store)
        #expect(after.dragonHand == false)
        #expect(after.moonPhase == .carmanDiCocco(sunDistanceInMoonDistances: Fraction(12)))
        #expect(after.anchor == CalendarDate(year: 2000, month: 1, day: 1))
    }

    /// `--defaults` starts the window from the defaults whatever was saved, and `--render`,
    /// `--readout` and `--video` never read saved settings.
    @Test func onlyTheWindowReadsThem() throws {
        let store = Store()
        _ = try Self.viewer(saving: store).perform(.dragonHand(false))
        #expect(try Self.launch([], store).dragonHand == false)
        #expect(try Self.launch(["--defaults"], store).dragonHand)
        #expect(try Self.launch(["--readout"], store).dragonHand)
        #expect(try Self.launch(["--render", "a.png"], store).dragonHand)
        #expect(try Self.launch(["--video", "a.mp4", "--from", "-204-05-12", "--to", "-203-05-12"], store).dragonHand)
        #expect(throws: CommandError.self) { try LaunchOptions.parse(["--render", "a.png", "--defaults"]).get() }
    }

    /// Restore Defaults puts every setting back and forgets what was saved.
    @Test func restoreDefaultsForgetsEverything() throws {
        let store = Store()
        let viewer = try Self.viewer(saving: store)
        _ = try viewer.perform(.plates([]))
        _ = try viewer.perform(.colors(.evidence))
        _ = try viewer.perform(.calendarRing(.lunar354))
        _ = try viewer.perform(.moonPhase(.carmanDiCocco(sunDistanceInMoonDistances: Fraction(12))))
        _ = try viewer.perform(.occlusion(false))
        _ = try viewer.perform(.shadows(false))
        _ = try viewer.perform(.finishes(false))
        _ = try viewer.perform(.age(.polished))
        _ = try viewer.perform(.b1(true))
        #expect(try viewer.perform(.defaults) == "settings at their defaults")
        #expect(viewer.options == .standard && viewer.evidence == .standard && viewer.plates == Plate.shownByDefault)
        // The look comes back as a launch with no options has it: the window's and the command
        // line's defaults are written in two places (fresh-eyes review, step 64).
        let launch = try LaunchOptions.parse([]).get()
        #expect(viewer.occlusion == launch.occlusion && viewer.shadows == launch.shadows
                && viewer.finishes == launch.finishes && viewer.age == launch.age && viewer.showsB1 == launch.b1)
        #expect(store.saved.arguments(except: []).isEmpty)
        #expect(try ControlCommand.parse("defaults").get() == .defaults)
    }

    /// A saved value the command line would refuse is dropped, and the rest still used, so a
    /// damaged preferences file can't stop the window opening.
    @Test func aDamagedValueFallsBackToTheDefault() throws {
        let store = Store()
        store.defaults.set("purple", forKey: "dragon-hand")
        store.defaults.set("354", forKey: "calendar-ring")
        store.defaults.set("carman-di-cocco", forKey: "moon-phase")
        store.defaults.set("1", forKey: "sun-distance")
        #expect(store.saved.arguments(except: []) == ["--calendar-ring", "354"])
        let next = try Self.launch([], store)
        #expect(next.calendarRing == .lunar354 && next.dragonHand && next.moonPhase == .differential)
    }

    /// Commands that aren't settings keep nothing.
    @Test func otherCommandsKeepNothing() throws {
        let store = Store()
        let viewer = try Self.viewer(saving: store)
        for command: ControlCommand in [.view(.back), .step(count: 1, unit: .day), .readout, .stop] {
            _ = try viewer.perform(command)
        }
        #expect(store.defaults.dictionaryRepresentation().keys.allSatisfy {
            !SavedSettings.options.map { String($0.dropFirst(2)) }.contains($0) && $0 != "sun-distance"
        })
    }
}
