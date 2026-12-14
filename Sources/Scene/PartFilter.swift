import Mechanism

/// Which single parts are drawn, by the names `Connections` gives them (step 38a): a debugging
/// aid for looking at a part that others cover, as the D-plate lies under the Strap. Applied
/// last, after the plates, the train and the evidence view have chosen their parts and the
/// exploded view has placed them, so it only ever takes parts away and never moves one.
///
///     parts only D-plate, D-plate letters     draw only these
///     parts hide Strap, r1                    draw everything but these
///     parts all                               draw every part again
///
/// Its command text is the App's (`PartFilterText`).
public enum PartFilter: Equatable, Sendable {
    case all
    case only(Set<String>)
    case hidden(Set<String>)

    public func shows(_ part: ScenePart) -> Bool {
        switch self {
        case .all: true
        case .only(let names): names.contains(part.name)
        case .hidden(let names): !names.contains(part.name)
        }
    }

    /// The names the filter gives, in alphabetical order; none for `all`.
    public var names: [String] {
        switch self {
        case .all: []
        case .only(let names), .hidden(let names): names.sorted()
        }
    }
}
