import Mechanism

/// One line of the Moments list (step 78b on the web, both apps since step 79b): a date worth
/// seeing, and the commands that go there, in the control channel's words (`ControlCommand` on
/// the Mac, `perform` on the web), so both apps run the same list. Most lines are a moment the
/// mechanism finds (`NotableMoment`) and the face to see it from; the epoch sets the time
/// Faithful, the gearing's own start (owner, 2026-12-15); the Moon's motion takes the back plate
/// and case off and runs. A line's commands change nothing that is kept: a jump, not a choice.
public struct MomentLine: Equatable, Sendable {
    /// Its name, a notable moment's command word where it is one.
    public let name: String
    /// What the line runs, in order; the first refused (none to be found) stops the rest.
    public let commands: [String]
    /// The moment it finds, if any: its title and day come from it.
    public let notable: NotableMoment?
    /// The title and the day shown, for a line that finds nothing.
    let fixedTitle: String?
    let fixedDay: String?
    /// Today: re-anchored, the time is re-anchored to now too, as the web's first visit opens.
    public var reanchorsToNow: Bool { name == "today" }

    init(_ notable: NotableMoment, face: String, after: [String] = []) {
        name = notable.rawValue
        commands = ["moment \(notable.rawValue)", "view \(face)"] + after
        self.notable = notable
        fixedTitle = nil
        fixedDay = nil
    }

    init(name: String, title: String, day: String?, commands: [String]) {
        self.name = name
        self.commands = commands
        notable = nil
        fixedTitle = title
        fixedDay = day
    }

    /// Said under the list, since the dates are the mechanism's own, not the real sky's.
    public static let note = "Found by running the mechanism: its own predictions, days from the real sky when Faithful."

    /// Every line, in the list's order.
    public static let all: [MomentLine] = [
        MomentLine(name: "today", title: "Today", day: nil, commands: ["live"]),
        MomentLine(.fullMoon, face: "front"), MomentLine(.newMoon, face: "front"),
        MomentLine(.lunarEclipse, face: "back"), MomentLine(.solarEclipse, face: "back"),
        MomentLine(name: "epoch", title: "205 BC, the epoch", day: "May 12", commands: ["epoch", "anchor faithful", "view front"]),
        MomentLine(.olympia, face: "back"),
        // A month before the pointer turns (`NotableMoment.lead`), run at a week a second, so it
        // slows, stops and turns back in about four seconds.
        MomentLine(.marsRetrograde, face: "front", after: ["run 7"]),
        MomentLine(name: "moon-motion", title: "The Moon's fast and slow motion", day: "1 day a second",
                   commands: ["view back", "plates \(Plate.text(Plate.Layers.gears.plates(seenFromBack: true)))", "run 1"]),
    ]

    /// The line named `name`, or nil.
    public static func named(_ name: String) -> MomentLine? { all.first { $0.name == name } }

    /// What the list shows for this line after `moment`: its title, its day (or why there is
    /// none) and whether it can be gone to.
    public func shown(after moment: Moment, options: ReconstructionOptions) -> (title: String, day: String, available: Bool) {
        guard let notable else { return (fixedTitle ?? name, fixedDay ?? "", true) }
        let day = notable.day(after: moment, options: options)
        return (notable.title, day.text, day.found)
    }
}
