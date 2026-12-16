/// One of guide mode's cards (step 80a): a dial of the machine, or General help. Picking one
/// spotlights the dial's parts, turns the view to its face, and shows the card's paragraph (from
/// the cards file, `GuideText`) with the dial's live reading. Which parts a card lights and what
/// it reads are here, shared by the Mac and the web; the paragraphs are data, in the cards file.
public enum GuideCard: String, CaseIterable, Sendable {
    case help, calendar, zodiac, sun, moon, planets, parapegma, metonic, saros, games, callippic, exeligmos

    /// Every card's name in commands, for messages: "help, calendar, zodiac, …".
    public static var names: String { allCases.map(\.rawValue).joined(separator: ", ") }

    /// The face a card's dial is on; none for General help.
    public enum Face: String, Sendable { case front, back }

    /// Its heading in the cards file and its name in the list.
    public var title: String {
        switch self {
        case .help: "General help"
        case .calendar: "Calendar ring"
        case .zodiac: "Zodiac"
        case .sun: "Sun and Date pointer"
        case .moon: "Moon"
        case .planets: "Planets"
        case .parapegma: "Parapegma"
        case .metonic: "Metonic dial"
        case .saros: "Saros dial"
        case .games: "Games dial"
        case .callippic: "Callippic dial"
        case .exeligmos: "Exeligmos dial"
        }
    }

    /// The face it turns the view to.
    public var face: Face? {
        switch self {
        case .help: nil
        case .calendar, .zodiac, .sun, .moon, .planets, .parapegma: .front
        case .metonic, .saros, .games, .callippic, .exeligmos: .back
        }
    }

    /// Whether the dial itself has no physical evidence: the Callippic dial and the planets'
    /// rings, labeled so as the app labels every hypothetical part (`CLAUDE.md`, "Code style for
    /// this project").
    public var isHypothetical: Bool { self == .callippic || self == .planets }

    /// Its name in the list, marked when hypothetical: "Callippic dial (hypothetical)".
    public var label: String { title + (isHypothetical ? " (hypothetical)" : "") }

    /// The plate a card's dial is engraved on, lit with it: the Dial Plate for the front's
    /// cards, the Back Plate for the back's; none for General help.
    public var ground: String? {
        switch face {
        case .front: "Dial Plate"
        case .back: "Back Plate"
        case nil: nil
        }
    }

    /// What the spotlight does to each part, by `Connections` name (`Spotlight` in Scene draws it).
    public struct Spotlit: Sendable, Equatable {
        /// Drawn in their own colors: the dial's scale and markings, the train that turns its
        /// pointer, and the plate it is engraved on.
        public let lit: Set<String>
        /// The plate the dial is engraved on (`ground`).
        public let ground: String
        /// The other parts fixed to that plate, its other dials' engraving among them: the
        /// spotlight fades engraving among them into the plate, so only the card's dial reads.
        public let onGround: Set<String>
    }

    /// The parts the spotlight lights and fades for this card, nil for General help, which lights
    /// everything. Lit: the dial's scale and markings, the train that turns its pointer
    /// (`Trains.drawn`, step 17's selection), so a visitor sees both what is read and what drives
    /// it, and the plate it is engraved on. A name not drawn with these options does no harm:
    /// nothing carries it.
    public func spotlit(options: ReconstructionOptions = .standard) -> Spotlit? {
        guard let ground, let parts = lit(options: options) else { return nil }
        let lit = parts.union([ground])
        let onGround = Set(Connections.all(options).filter { $0.heldBy == ground }.map(\.part)).subtracting(lit)
        return Spotlit(lit: lit, ground: ground, onGround: onGround)
    }

    /// The card's own parts, without its plate.
    func lit(options: ReconstructionOptions) -> Set<String>? {
        func trains(_ outputs: Trains.Output...) -> Set<String> {
            outputs.reduce(into: []) { $0.formUnion(Trains.drawn($1, options: options)) }
        }
        func restoredToo(_ names: String...) -> Set<String> {
            Set(names.flatMap { [$0, "\($0), reconstructed", "\($0), restored"] })
        }
        // The Sun, the Moon and the planets are read against the zodiac.
        let zodiac = restoredToo("Zodiac Scale")
        let backInscriptions = restoredToo("back dial inscriptions")
        switch self {
        case .help:
            return nil
        case .calendar:
            // The Date pointer reads the ring; the 354-day ring's lunar-day pointer, when fitted.
            return trains(.date).union(restoredToo("Egyptian Calendar Scale", "Dial Plate holes"))
                .union(["Egyptian calendar ring", "Egyptian calendar ring pin", "lunar-day pointer"])
        case .zodiac:
            return zodiac
        case .sun:
            return trains(.sun, .date).union(zodiac)
        case .moon:
            // The Age of the Moon scale is read by the Moon pointer; the Dragon Hand, when fitted,
            // shows where on the Moon's path eclipses can happen.
            return trains(.moon, .nodes).union(zodiac).union(["Age of the Moon scale", "eclipse limits"])
        case .planets:
            return trains(.mercury, .venus, .mars, .jupiter, .saturn).union(zodiac)
                .union(Planet.Name.allCases.map { Connections.planetPart($0, "synodic scale") })
        case .parapegma:
            // The Sun pointer passing an index letter on the zodiac points to its line.
            return trains(.sun).union(zodiac).union(restoredToo("Parapegma Inscription"))
                .union(["Parapegma Plate", "Parapegma rivet", "Parapegma rivet, lower plate"])
        case .metonic:
            return trains(.metonic).union([Connections.scale("metonic")]).union(backInscriptions)
        case .saros:
            return trains(.saros).union([Connections.scale("saros")]).union(restoredToo("eclipse glyphs", "Saros fiducial marks"))
        case .games:
            return trains(.games).union([Connections.scale("games")]).union(backInscriptions)
        case .callippic:
            return trains(.callippic).union([Connections.scale("callippic")])
        case .exeligmos:
            return trains(.exeligmos).union([Connections.scale("exeligmos")]).union(backInscriptions)
        }
    }

    /// The dial's live reading at a moment, one line each, in the readings card's words
    /// (`Readings`); none for General help.
    public func reading(_ readings: Readings) -> [String] {
        switch self {
        case .help: []
        case .calendar: ["Calendar: \(readings.calendar)"]
        case .zodiac: ["The Sun in \(readings.sun)"]
        case .sun: ["The Sun in \(readings.sun)", "Calendar: \(readings.calendar)"]
        case .moon: ["\(readings.moon), in \(readings.moonPosition)"]
        case .planets: readings.planets
        case .parapegma: ["The Sun in \(readings.sun)"]
        case .metonic: [readings.metonic]
        case .saros: [readings.saros, "Next eclipse: \(readings.nextEclipse)"]
        case .games: [readings.games]
        case .callippic: [readings.callippic]
        case .exeligmos: [readings.exeligmos]
        }
    }
}
