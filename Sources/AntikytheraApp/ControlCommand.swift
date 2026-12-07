import Foundation
import Mechanism

/// One thing a user can do to a running window, as the control channel receives it: a line of
/// text such as `date -204-05-12`. The window's own controls run the same commands, so a feature
/// checked through the channel is the feature a user gets (CLAUDE.md, "Every action runs without
/// the window").
///
///     date <date>          show that moment (`-204-05-12`, `205 BC May 12 13:21`,
///                          `2026-12-06T18:30`, UT: `DateEntry`)
///     step <n> day|month|year   move by whole days, or by calendar months or years keeping the
///                          day and time; negative moves back
///     now                  show the moment the clock reads now
///     run <days a second>  run on at that speed (`1`, `0.5`, `1/24`; negative runs backwards;
///                          at most `Running.fastest` either way)
///     stop                 stop running where it has got to
///     view front|back|side   look at a face, or at the right side where the crank is
///     camera <yaw> <pitch> <distance>   orbit and zoom: degrees, degrees, millimeters (what
///                          dragging and scrolling in the window do)
///     plates <list>|none   which plates to draw: front, back, circular, comma-separated
///     capture <file.png>   save the window's frame as a PNG (an absolute path)
///     readout              the moment and every dial's reading, as `--readout` prints them
///     pointer-reset auto|manual   how the spiral pointers get back to the inner end of their slot
///                          (`ReconstructionOptions.PointerReset`); manual starts freshly reset
///     reset                under the manual reset, lift the spiral pointers back: the last reset
///                          becomes the moment shown
///     leap-step auto|manual   how the calendar ring gets its extra day every fourth year, or the
///                          lunar ring its month at each intercalation
///                          (`ReconstructionOptions.LeapStep`); manual starts set right
///     step-ring            under the manual leap step, set the calendar ring right for the moment
///                          shown, making the steps (or intercalations) that have fallen due
///     calendar-ring 365|354   the 2021 Egyptian ring, or Budiselic et al.'s lunar ring with its
///                          lunar-day pointer (`ReconstructionOptions.CalendarRingKind`)
///     moon-phase differential|carman-di-cocco [<sun distance>]   what turns the Moon's phase
///                          sphere (`ReconstructionOptions.MoonPhase`); Carman & Di Cocco with the
///                          Sun 2 to 1000 Moon distances away, 19 if not given
///     planet-calibration whole-tooth|exact   how the planets' pin gears were set at the epoch
///                          (`ReconstructionOptions.PlanetCalibration`)
///     dragon-hand on|off   whether the hypothetical Dragon Hand is fitted
enum ControlCommand: Equatable {
    case date(CalendarDate)
    case step(count: Int, unit: StepUnit)
    case now
    case run(daysPerSecond: Fraction)
    case stop
    case view(OrbitCamera.View)
    case camera(OrbitCamera)
    case plates(Set<Plate>)
    case capture(path: String)
    case readout
    /// True: manual.
    case pointerReset(manual: Bool)
    case reset
    /// True: manual.
    case leapStep(manual: Bool)
    case stepRing
    case moonPhase(ReconstructionOptions.MoonPhase)
    case calendarRing(ReconstructionOptions.CalendarRingKind)
    case planetCalibration(ReconstructionOptions.PlanetCalibration)
    /// True: fitted.
    case dragonHand(Bool)

    /// What `step` counts.
    enum StepUnit: String, CaseIterable {
        case day, month, year
    }

    static let usage = "commands: date <date>, step <n> day|month|year, now, run <days a second>, stop, view front|back|side, camera <yaw°> <pitch°> <distance mm>, plates front,back,circular|none, capture <absolute path.png>, readout, pointer-reset auto|manual, reset, leap-step auto|manual, step-ring, moon-phase differential|carman-di-cocco [<sun distance>], calendar-ring 365|354, planet-calibration whole-tooth|exact, dragon-hand on|off"

    /// The command a line asks for, or why it can't be run.
    static func parse(_ line: String) -> Result<ControlCommand, CommandError> {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.prefix { !$0.isWhitespace }
        let argument = trimmed.dropFirst(name.count).trimmingCharacters(in: .whitespaces)
        switch name {
        case "date":
            guard let date = DateEntry.parse(argument) else {
                return .failure(CommandError("not a date: \"\(argument)\" (e.g. \(DateEntry.example))"))
            }
            return .success(.date(date))
        case "step":
            let words = argument.split(separator: " ")
            // "1 days" reads as well as "1 day".
            guard words.count == 2, let count = Int(words[0]), (-100_000...100_000).contains(count), count != 0,
                  let unit = StepUnit(rawValue: words[1].hasSuffix("s") ? String(words[1].dropLast()) : String(words[1]))
            else {
                return .failure(CommandError("step needs a whole number (not 0) and day, month or year, e.g. step -1 month"))
            }
            return .success(.step(count: count, unit: unit))
        case "now" where argument.isEmpty:
            return .success(.now)
        case "run":
            guard let speed = Running.speed(argument) else {
                return .failure(CommandError("run needs days a second, not 0, at most 3652.5 (ten years) either way: e.g. run 1, run -0.5, run 1/24"))
            }
            return .success(.run(daysPerSecond: speed))
        case "stop" where argument.isEmpty:
            return .success(.stop)
        case "view":
            guard let view = OrbitCamera.View(rawValue: argument) else {
                return .failure(CommandError("not a view: \"\(argument)\" (front, back or side)"))
            }
            return .success(.view(view))
        case "camera":
            let numbers = argument.split(separator: " ").compactMap { Double($0) }.filter(\.isFinite)
            guard numbers.count == 3, argument.split(separator: " ").count == 3 else {
                return .failure(CommandError("camera needs <yaw°> <pitch°> <distance mm>, e.g. camera 30 20 300"))
            }
            return .success(.camera(OrbitCamera(yaw: numbers[0] * .pi / 180, pitch: numbers[1] * .pi / 180,
                                                distance: numbers[2])))
        case "plates":
            guard let plates = Plate.set(from: argument) else {
                return .failure(CommandError("plates needs a list of front, back and circular, or none"))
            }
            return .success(.plates(plates))
        case "capture":
            guard argument.hasPrefix("/"), argument.hasSuffix(".png") else {
                return .failure(CommandError("capture needs an absolute path ending in .png"))
            }
            return .success(.capture(path: argument))
        case "readout" where argument.isEmpty:
            return .success(.readout)
        case "pointer-reset":
            guard let manual = LaunchOptions.pointerReset(argument) else {
                return .failure(CommandError("pointer-reset needs auto or manual"))
            }
            return .success(.pointerReset(manual: manual))
        case "reset" where argument.isEmpty:
            return .success(.reset)
        case "leap-step":
            guard let manual = LaunchOptions.pointerReset(argument) else {
                return .failure(CommandError("leap-step needs auto or manual"))
            }
            return .success(.leapStep(manual: manual))
        case "step-ring" where argument.isEmpty:
            return .success(.stepRing)
        case "moon-phase":
            let words = argument.split(separator: " ").map(String.init)
            var distance: Fraction?
            if words.count == 2 {
                guard words[0] == "carman-di-cocco", let value = LaunchOptions.sunDistance(words[1]) else {
                    return .failure(CommandError("moon-phase carman-di-cocco takes a Sun distance from 2 to 1000"))
                }
                distance = value
            }
            guard (1...2).contains(words.count), let phase = LaunchOptions.moonPhase(words[0], sunDistance: distance) else {
                return .failure(CommandError("moon-phase needs differential or carman-di-cocco [<sun distance>]"))
            }
            return .success(.moonPhase(phase))
        case "calendar-ring":
            guard let kind = LaunchOptions.calendarRing(argument) else {
                return .failure(CommandError("calendar-ring needs 365 or 354"))
            }
            return .success(.calendarRing(kind))
        case "planet-calibration":
            guard let calibration = LaunchOptions.planetCalibration(argument) else {
                return .failure(CommandError("planet-calibration needs whole-tooth or exact"))
            }
            return .success(.planetCalibration(calibration))
        case "dragon-hand":
            guard let fitted = LaunchOptions.dragonHand(argument) else {
                return .failure(CommandError("dragon-hand needs on or off"))
            }
            return .success(.dragonHand(fitted))
        default:
            return .failure(CommandError("unknown command \"\(trimmed)\"; \(usage)"))
        }
    }
}

struct CommandError: Error, Equatable, CustomStringConvertible {
    let description: String
    init(_ description: String) { self.description = description }
}
