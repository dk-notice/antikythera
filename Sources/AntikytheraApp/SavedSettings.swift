import Foundation
import Mechanism
import Scene
import Renderer

/// The drawers' choices kept for the next launch (step 12): every reconstruction option,
/// the evidence view, the labels, the lettering, the occlusion, the shadows, the finishes, the age, b1's angle on the readings card and the plates. Each is kept as the command-line option that sets it, with
/// its value (`--dragon-hand` → `on`), so a launch reads them back through `LaunchOptions.parse`,
/// the same checks as anything typed; the options given on the command line replace those saved
/// for that launch only.
///
/// Only the window reads and writes them: `--render`, `--video` and `--readout` stay what their
/// command line says on any Mac. Under `--defaults` the window neither reads nor writes them.
///
/// The manual pointer reset and leap step are kept as "manual" without the moment they were last
/// set right, so they count as set right at the moment the window opens, as on the command line
/// (owner, 2026-12-08).
struct SavedSettings {
    let store: UserDefaults

    /// The app's bundle identifier (`scripts/make-app.sh`), so the bare program and the app keep
    /// the same settings: in `~/Library/Preferences/io.github.dk-notice.antikythera.plist`.
    static let domain = "io.github.dk-notice.antikythera"

    /// The settings the app keeps. Inside the app its own defaults are this domain already, and
    /// macOS refuses a suite named after the app's own bundle.
    static var app: SavedSettings {
        let store = Bundle.main.bundleIdentifier == domain ? UserDefaults.standard : UserDefaults(suiteName: domain)
        return SavedSettings(store: store ?? .standard)
    }

    /// The command-line options kept, in the order they're read back. `--sun-distance` goes only
    /// with `--moon-phase carman-di-cocco`, so the two are kept and read back as a pair.
    static let options = ["--plates", "--colors", "--hypothetical", "--labels", "--lettering", "--occlusion", "--shadows", "--finishes", "--age", "--b1", "--pointer-reset", "--leap-step", "--moon-phase",
                          "--calendar-ring", "--planet-calibration", "--dragon-hand", "--moon-cylinder", "--knob", "--anchor"]

    /// The saved settings as command-line arguments, leaving out those `given` names (the command
    /// line wins) and any saved value `LaunchOptions.parse` refuses (a damaged file falls back to
    /// the default rather than stopping the window opening).
    func arguments(except given: [String]) -> [String] {
        var arguments: [String] = []
        for option in Self.options where !given.contains(option) {
            guard var value = store.string(forKey: Self.key(option)) else { continue }
            // A plate list kept before a plate was drawn (the Main Plate, step 22; the case, step
            // 23a; the Earth's dome, step 26c) didn't hide it: it shows, as it does by default.
            if option == "--plates", value != "none" {
                for (plate, key) in Self.laterPlates where store.object(forKey: key) == nil { value += ",\(plate.rawValue)" }
            }
            var pair = [option, value]
            if option == "--moon-phase" {
                if given.contains("--sun-distance") { continue }
                if let distance = store.string(forKey: Self.key("--sun-distance")) {
                    pair += ["--sun-distance", distance]
                }
            }
            guard case .success = LaunchOptions.parse(pair) else { continue }
            arguments += pair
        }
        return arguments
    }

    /// Keeps what a settings command chose; other commands keep nothing. `defaults` forgets them all.
    func remember(_ command: ControlCommand) {
        switch command {
        case .plates(let shown):
            keep("--plates", Plate.text(shown))
            for (_, key) in Self.laterPlates { store.set(true, forKey: key) }
        case .colors(let colors): keep("--colors", colors.rawValue)
        case .hypothetical(let shown): keep("--hypothetical", shown ? "shown" : "hidden")
        case .labels(let shown): keep("--labels", shown ? "on" : "off")
        case .lettering(let language): keep("--lettering", language.rawValue)
        case .occlusion(let on): keep("--occlusion", on ? "on" : "off")
        case .shadows(let on): keep("--shadows", on ? "on" : "off")
        case .finishes(let on): keep("--finishes", on ? "on" : "off")
        case .age(let age): keep("--age", age.rawValue)
        case .b1(let on): keep("--b1", on ? "on" : "off")
        case .pointerReset(let manual): keep("--pointer-reset", manual ? "manual" : "auto")
        case .leapStep(let manual): keep("--leap-step", manual ? "manual" : "auto")
        case .moonPhase(.differential):
            keep("--moon-phase", "differential")
            keep("--sun-distance", nil)
        case .moonPhase(.carmanDiCocco(let distance)):
            keep("--moon-phase", "carman-di-cocco")
            keep("--sun-distance", distance.description)
        case .calendarRing(let kind): keep("--calendar-ring", kind == .lunar354 ? "354" : "365")
        case .planetCalibration(let calibration): keep("--planet-calibration", calibration == .exact ? "exact" : "whole-tooth")
        case .dragonHand(let fitted): keep("--dragon-hand", fitted ? "on" : "off")
        case .moonCylinder(let cylinder): keep("--moon-cylinder", cylinder == .arborBehind ? "wright" : "2021")
        case .knob(let material): keep("--knob", material == .wood ? "wood" : "bronze")
        case .anchor(let date): keep("--anchor", date?.description ?? "faithful")
        case .defaults:
            for option in Self.options + ["--sun-distance"] { keep(option, nil) }
            for (_, key) in Self.laterPlates { store.removeObject(forKey: key) }
        // Every other command, listed rather than `default`, so a new command must be sorted here:
        // a new setting that fell through would silently not be kept (fresh-eyes review, step 14).
        // The train shown isn't kept: the window opens on the whole machine (step 17); nor is the
        // exploded view: it opens assembled (owner, 2026-12-08, step 19a); nor the cutaway: it
        // opens with nothing cut (owner, 2026-12-08, step 19b); nor the single parts shown or
        // hidden, a debugging aid (recommended, owner OK'd, 2026-12-11, step 38a); nor the guide
        // card, a tour rather than a setting, as the train (step 80a).
        case .date, .step, .now, .live, .epoch, .run, .stop, .crank, .moment, .moments, .jump, .view, .camera, .train, .guide, .parts, .explode, .cutaway, .capture, .readout, .reset,
             .stepRing, .video, .videoStatus, .videoCancel, .about:
            break
        }
    }

    /// The plates drawn after plate lists were first kept, each with the key set once a plate list
    /// is kept that knows of it: the Main Plate (step 22), the case (step 23a), the Earth's dome (step 26c), the Moon phase cylinder (2026-12-15).
    static let laterPlates: [(Plate, String)] = [(.main, "plates-know-main"), (.woodenCase, "plates-know-case"),
                                                  (.earthDome, "plates-know-dome"), (.moonCylinder, "plates-know-cylinder")]

    private func keep(_ option: String, _ value: String?) {
        store.set(value, forKey: Self.key(option))
    }

    /// The key an option is kept under: its name without the dashes (`dragon-hand`).
    private static func key(_ option: String) -> String {
        String(option.drop(while: { $0 == "-" }))
    }
}
