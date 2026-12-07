import AppKit
import Mechanism

/// The window's keys for the date: ←/→ a day, ⇧←/⇧→ a month, space runs or stops at the last
/// speed. Not while a text field is being typed into, where those keys edit the text.
@MainActor
enum DateKeys {
    static func handle(_ event: NSEvent, viewer: Viewer) -> Bool {
        if event.window?.firstResponder is NSText { return false }
        let modifiers = event.modifierFlags.intersection([.command, .option, .control, .shift])
        guard modifiers.isEmpty || modifiers == .shift else { return false }
        let unit: ControlCommand.StepUnit = modifiers == .shift ? .month : .day
        let command: ControlCommand
        switch event.keyCode {
        case 123: command = .step(count: -1, unit: unit)  // ←
        case 124: command = .step(count: 1, unit: unit)   // →
        case 49 where modifiers.isEmpty:                   // space
            command = viewer.running == nil ? .run(daysPerSecond: viewer.speed) : .stop
        default: return false
        }
        _ = try? viewer.perform(command)
        return true
    }
}
