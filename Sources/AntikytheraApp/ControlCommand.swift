import Foundation
import Mechanism

/// One thing a user can do to a running window, as the control channel receives it: a line of
/// text such as `date -204-05-12`. The window's own controls will run the same commands (step 8),
/// so a feature checked through the channel is the feature a user gets (CLAUDE.md, "Every action
/// runs without the window").
///
///     date <date>          show that moment (`-204-05-12`, `2026-12-06T18:30`, UT)
///     view front|back      look at a face
///     camera <yaw> <pitch> <distance>   orbit and zoom: degrees, degrees, millimeters (what
///                          dragging and scrolling in the window do)
///     plates front,back|front|back|none   which plates to draw
///     capture <file.png>   save the window's frame as a PNG (an absolute path)
///     readout              the moment and every dial's reading, as `--readout` prints them
///     pointer-reset auto|manual   how the spiral pointers get back to the inner end of their slot
///                          (`ReconstructionOptions.PointerReset`); manual starts freshly reset
///     reset                under the manual reset, lift the spiral pointers back: the last reset
///                          becomes the moment shown
enum ControlCommand: Equatable {
    case date(CalendarDate)
    case view(OrbitCamera.View)
    case camera(OrbitCamera)
    case plates(Set<Plate>)
    case capture(path: String)
    case readout
    /// True: manual.
    case pointerReset(manual: Bool)
    case reset

    static let usage = "commands: date <date>, view front|back, camera <yaw°> <pitch°> <distance mm>, plates front,back|none, capture <absolute path.png>, readout, pointer-reset auto|manual, reset"

    /// The command a line asks for, or why it can't be run.
    static func parse(_ line: String) -> Result<ControlCommand, CommandError> {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.prefix { !$0.isWhitespace }
        let argument = trimmed.dropFirst(name.count).trimmingCharacters(in: .whitespaces)
        switch name {
        case "date":
            guard let date = CalendarDate(argument) else {
                return .failure(CommandError("not a date: \"\(argument)\" (e.g. -204-05-12 or 2026-12-06T18:30)"))
            }
            return .success(.date(date))
        case "view":
            guard let view = OrbitCamera.View(rawValue: argument) else {
                return .failure(CommandError("not a view: \"\(argument)\" (front or back)"))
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
                return .failure(CommandError("plates needs front, back, front,back or none"))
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
        default:
            return .failure(CommandError("unknown command \"\(trimmed)\"; \(usage)"))
        }
    }
}

struct CommandError: Error, Equatable, CustomStringConvertible {
    let description: String
    init(_ description: String) { self.description = description }
}
