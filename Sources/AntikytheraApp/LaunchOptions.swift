import Foundation
import Mechanism

/// What the command line asks for:
///
///     Antikythera [--date <date>] [--view front|back] [--plates <list>] [<reset>] [--control [<socket path>]]
///         opens the window; --control also listens for commands (`ControlChannel`)
///     Antikythera --render <file.png> [--date <date>] [--view front|back] [--plates <list>] [<reset>] [--size <w>x<h>]
///         draws one frame without a window and saves it
///     Antikythera --readout [--date <date>] [<reset>]
///         prints the moment and every dial's reading
///     Antikythera --glyphs [--date <date>]
///         lists every eclipse glyph on the Saros dial, with the dates it predicts in the Saros
///         cycle running at the date
///     Antikythera --layout <file.svg> [--face back|front] [--date <date>]
///         writes a flat drawing of one face (the back without --face), pointers at the date
///         (`LayoutDrawing`, `FrontLayoutDrawing`)
///
/// `<reset>` is `--pointer-reset auto|manual` (the window, `--render` and `--readout`): how the spiral pointers
/// get back to the inner end of their slot. Manual counts as freshly reset at `--date`, unless
/// `--last-reset <date>` names when it was last done.
///
/// `--plates` lists the plates to draw, `front,back`, `front`, `back` or `none` (the default:
/// `Plate.shownByDefault`).
///
/// Dates are UT, Julian calendar before 15 October 1582: `-204-05-12`, `2026-12-06T18:30`.
/// Without `--date`, now.
struct LaunchOptions: Equatable {
    enum Action: Equatable {
        case window(controlPath: String?)
        case render(path: String, width: Int, height: Int)
        case readout
        case glyphs
        case layout(path: String, face: OrbitCamera.View)
    }

    var action = Action.window(controlPath: nil)
    /// Nil: now, read from the clock when the action runs.
    var date: CalendarDate?
    var view = OrbitCamera.View.front
    var plates = Plate.shownByDefault
    var manualPointerReset = false
    /// Nil: at the moment shown.
    var lastReset: CalendarDate?

    static let usage = """
        usage: Antikythera [--date <date>] [--view front|back] [--plates front,back|none] [<reset>] [--control [<socket path>]]
               Antikythera --render <file.png> [--date <date>] [--view front|back] [--plates front,back|none] [<reset>] [--size <width>x<height>]
               Antikythera --readout [--date <date>] [<reset>]
               Antikythera --glyphs [--date <date>]
               Antikythera --layout <file.svg> [--face back|front] [--date <date>]
        <reset> is --pointer-reset auto|manual [--last-reset <date>]
        dates are UT, Julian calendar before 1582-10-15: -204-05-12, 2026-12-06T18:30
        """

    /// The options, or why they can't be used.
    static func parse(_ arguments: [String]) -> Result<LaunchOptions, CommandError> {
        var options = LaunchOptions()
        var render: String?
        var size = AntikytheraApp.defaultSize
        var readout = false
        var glyphs = false
        var layout: String?
        var face = OrbitCamera.View.back
        var control: String??
        var rest = arguments[...]
        while let argument = rest.popFirst() {
            switch argument {
            case "--render":
                guard let path = rest.popFirst(), !path.hasPrefix("--") else {
                    return .failure(CommandError("--render needs a file name"))
                }
                render = path
            case "--readout":
                readout = true
            case "--glyphs":
                glyphs = true
            case "--layout":
                guard let path = rest.popFirst(), !path.hasPrefix("--") else {
                    return .failure(CommandError("--layout needs a file name"))
                }
                layout = path
            case "--face":
                guard let text = rest.popFirst(), let value = OrbitCamera.View(rawValue: text) else {
                    return .failure(CommandError("--face needs front or back"))
                }
                face = value
            case "--control":
                if let path = rest.first, !path.hasPrefix("--") {
                    rest.removeFirst()
                    control = .some(path)
                } else {
                    control = .some(nil)
                }
            case "--date":
                guard let text = rest.popFirst(), let date = CalendarDate(text) else {
                    return .failure(CommandError("--date needs a date such as -204-05-12 or 2026-12-06T18:30"))
                }
                options.date = date
            case "--view":
                guard let text = rest.popFirst(), let view = OrbitCamera.View(rawValue: text) else {
                    return .failure(CommandError("--view needs front or back"))
                }
                options.view = view
            case "--plates":
                guard let text = rest.popFirst(), let plates = Plate.set(from: text) else {
                    return .failure(CommandError("--plates needs front, back, front,back or none"))
                }
                options.plates = plates
            case "--pointer-reset":
                guard let text = rest.popFirst(), let manual = pointerReset(text) else {
                    return .failure(CommandError("--pointer-reset needs auto or manual"))
                }
                options.manualPointerReset = manual
            case "--last-reset":
                guard let text = rest.popFirst(), let date = CalendarDate(text) else {
                    return .failure(CommandError("--last-reset needs a date such as -204-05-12 or 2026-12-06T18:30"))
                }
                options.lastReset = date
            case "--size":
                let parts = rest.popFirst()?.split(separator: "x") ?? []
                guard parts.count == 2, let w = Int(parts[0]), let h = Int(parts[1]),
                      (1...16_384).contains(w), (1...16_384).contains(h) else {
                    return .failure(CommandError("--size needs <width>x<height>, each 1 to 16384"))
                }
                size = (w, h)
            default:
                return .failure(CommandError("unknown option \(argument)"))
            }
        }
        // Options the action wouldn't use are refused, not ignored, so none seems to take effect.
        if render == nil && arguments.contains("--size") {
            return .failure(CommandError("--size is for --render only"))
        }
        if (readout || glyphs) && arguments.contains("--view") {
            return .failure(CommandError("--readout and --glyphs have no view"))
        }
        if layout != nil && arguments.contains("--view") {
            return .failure(CommandError("--layout picks its face with --face, not --view"))
        }
        if (readout || glyphs || layout != nil) && arguments.contains("--plates") {
            return .failure(CommandError("--plates is for the window and --render"))
        }
        if (glyphs || layout != nil) && arguments.contains("--pointer-reset") {
            return .failure(CommandError("--pointer-reset is for the window, --render and --readout"))
        }
        if options.lastReset != nil && !options.manualPointerReset {
            return .failure(CommandError("--last-reset needs --pointer-reset manual"))
        }
        if layout == nil && arguments.contains("--face") {
            return .failure(CommandError("--face is for --layout only"))
        }
        let actions = [render != nil, readout, glyphs, layout != nil, control != nil].filter { $0 }.count
        guard actions <= 1 else {
            return .failure(CommandError("--render, --readout, --glyphs, --layout and --control can't be combined"))
        }
        if let render {
            options.action = .render(path: render, width: size.width, height: size.height)
        } else if readout {
            options.action = .readout
        } else if glyphs {
            options.action = .glyphs
        } else if let layout {
            options.action = .layout(path: layout, face: face)
        } else {
            options.action = .window(controlPath: control.map { $0 ?? ControlChannel.defaultPath })
        }
        return .success(options)
    }

    /// The moment asked for, or now.
    var moment: Moment {
        date?.moment ?? Moment(Date())
    }

    /// The reconstruction options asked for, to show at `moment` (manual counts as reset then
    /// without `--last-reset`).
    func reconstruction(at moment: Moment) -> ReconstructionOptions {
        ReconstructionOptions(pointerReset: manualPointerReset ? .manual(lastReset: lastReset?.moment ?? moment) : .automatic)
    }

    /// `auto` → false, `manual` → true, anything else nil; for `--pointer-reset` and the
    /// `pointer-reset` command.
    static func pointerReset(_ text: String) -> Bool? {
        switch text {
        case "auto": false
        case "manual": true
        default: nil
        }
    }
}
