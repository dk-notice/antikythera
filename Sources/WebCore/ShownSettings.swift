import Mechanism

/// The reconstruction options the web viewer draws with (step 77a), held by the core as the Mac's
/// `Viewer` holds its options: a manual pointer reset or leap step keeps the moment it was last
/// set right, and a re-anchoring its anchor, while the date moves on. Changed by the Mac's own
/// command words (`ControlCommand`: `dragon-hand off`, `anchor 2026-12-15`, `reset`), each
/// range-checked and refused with the Mac's wording, so a setting a page sends is one the
/// control channel would take.
struct ShownSettings {
    private(set) var options = ReconstructionOptions.standard

    /// One setting command, at the moment shown (where a switch to by hand counts as just set,
    /// and Re-anchored anchors). A refusal changes nothing.
    mutating func perform(_ line: String, at moment: Moment) throws(Refusal) {
        let words = line.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
        guard let word = words.first else { throw Refusal("no setting given") }
        let argument = words.dropFirst().joined(separator: " ")
        func one<T>(_ choices: [String: T], _ refusal: String) throws(Refusal) -> T {
            guard let value = choices[argument] else { throw Refusal(refusal) }
            return value
        }
        switch word {
        case "pointer-reset":
            options.setPointerReset(manual: try one(["auto": false, "manual": true], "pointer-reset needs auto or manual"), at: moment)
        case "reset" where argument.isEmpty:
            guard options.resetPointers(at: moment) else { throw Refusal("pointer reset is automatic: nothing to reset") }
        case "leap-step":
            options.setLeapStep(manual: try one(["auto": false, "manual": true], "leap-step needs auto or manual"), at: moment)
        case "step-ring" where argument.isEmpty:
            guard options.stepRing(at: moment) else { throw Refusal("leap step is automatic: the ring steps by itself") }
        case "moon-phase":
            options.moonPhase = try Self.moonPhase(Array(words.dropFirst()))
        case "calendar-ring":
            options.calendarRing = try one(["365": .egyptian365, "354": .lunar354], "calendar-ring needs 365 or 354")
        case "planet-calibration":
            options.planetCalibration = try one(["whole-tooth": .wholeTooth, "exact": .exact], "planet-calibration needs whole-tooth or exact")
        case "dragon-hand":
            options.dragonHand = try one(["on": true, "off": false], "dragon-hand needs on or off")
        case "moon-cylinder":
            options.moonCylinder = try one(["2021": .rodOnFront, "wright": .arborBehind], "moon-cylinder needs 2021 or wright")
        case "knob":
            options.knob = try one(["wood": .wood, "bronze": .bronze], "knob needs wood or bronze")
        case "anchor":
            if argument == "faithful" {
                options.time = .faithful
            } else {
                guard argument.utf8.count <= 64, let date = DateEntry.parse(argument) else {
                    throw Refusal("anchor needs faithful or a date (e.g. \(DateEntry.example))")
                }
                if let refusal = Anchoring.refusal(for: date) { throw refusal }
                options.time = .reanchored(Anchoring.reanchor(at: date.moment))
            }
        case "defaults" where argument.isEmpty:
            options = .standard
        default:
            throw Refusal("not a setting: \(line)")
        }
    }

    /// `differential`, or `carman-di-cocco` with an optional Sun distance in Moon distances, as
    /// the Mac's `moon-phase` command takes them.
    private static func moonPhase(_ words: [String]) throws(Refusal) -> ReconstructionOptions.MoonPhase {
        if words == ["differential"] { return .differential }
        guard words.first == "carman-di-cocco", words.count <= 2 else {
            throw Refusal("moon-phase needs differential or carman-di-cocco [<sun distance>]")
        }
        guard words.count == 2 else { return .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio) }
        guard let distance = Int(words[1]), ReconstructionOptions.sunDistanceRange.contains(distance) else {
            throw Refusal("moon-phase carman-di-cocco takes a Sun distance from \(ReconstructionOptions.sunDistanceRangeText)")
        }
        return .carmanDiCocco(sunDistanceInMoonDistances: Fraction(Int128(distance)))
    }

    /// What the drawer shows, one `name<tab>value` line each: every `Setting`'s choice (0 its
    /// first, `Setting.choice(in:)`); then the Sun distance while Carman & Di Cocco is picked, when
    /// the pointers were last reset and the ring last set right while by hand, the anchor date
    /// while re-anchored (in the date field's form), whether the moment shown can be an anchor
    /// (1 or 0), and the alternatives in use (`Setting.alternativeInUse`), comma-separated.
    func text(at moment: Moment) -> String {
        var lines = Setting.allCases.map { "\($0.rawValue)\t\($0.choice(in: options))" }
        if case .carmanDiCocco(let distance) = options.moonPhase { lines.append("sunDistance\t\(distance)") }
        if case .manual(let last) = options.pointerReset { lines.append("lastReset\t\(DateEntry.text(CalendarDate(last)))") }
        if case .manual(let last) = options.leapStep { lines.append("lastStep\t\(DateEntry.text(CalendarDate(last)))") }
        if let anchor = options.reanchor { lines.append("anchor\t\(DateEntry.text(CalendarDate(anchor.moment)))") }
        lines.append("anchorAllowed\t\(Anchoring.refusal(for: CalendarDate(moment)) == nil ? 1 : 0)")
        lines.append("inUse\t\(Setting.allCases.compactMap { $0.alternativeInUse(options) }.joined(separator: ", "))")
        return lines.joined(separator: "\n")
    }

    /// The drawer's words, all Mechanism's (`Setting`, `Credits`'s are `wc_credits`): for each
    /// setting a `setting` line (its name, title, 1 if an alternative, the action's label or
    /// nothing, and its plain line, tab-separated) and a `choice` line for each choice; then the
    /// alternatives' line and the anchor range's.
    static var words: String {
        var lines: [String] = []
        for setting in Setting.allCases {
            lines.append(["setting", setting.rawValue, setting.title, setting.isAlternative ? "1" : "0",
                          setting.action ?? "", setting.note].joined(separator: "\t"))
            lines += setting.choices.map { "choice\t\(setting.rawValue)\t\($0)" }
        }
        lines.append("alternativesNote\t\(Setting.alternativesNote)")
        lines.append("anchorRangeNote\t\(Setting.anchorRangeNote)")
        return lines.joined(separator: "\n")
    }
}
