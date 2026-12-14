import Mechanism
import Scene

/// Which single parts are drawn, by the names `Connections` gives them (step 38a): a debugging
/// aid for looking at a part that others cover, as the D-plate lies under the Strap. Applied
/// last, after the plates, the train and the evidence view have chosen their parts and the
/// exploded view has placed them, so it only ever takes parts away and never moves one.
///
///     parts only D-plate, D-plate letters     draw only these
///     parts hide Strap, r1                    draw everything but these
///     parts all                               draw every part again
enum PartFilter: Equatable {
    case all
    case only(Set<String>)
    case hidden(Set<String>)

    func shows(_ part: ScenePart) -> Bool {
        switch self {
        case .all: true
        case .only(let names): names.contains(part.name)
        case .hidden(let names): !names.contains(part.name)
        }
    }

    /// The names the filter gives, in alphabetical order; none for `all`.
    var names: [String] {
        switch self {
        case .all: []
        case .only(let names), .hidden(let names): names.sorted()
        }
    }

    /// As the command is typed: `only D-plate, D-plate letters`.
    var text: String {
        switch self {
        case .all: "all"
        case .only: "only " + names.joined(separator: ", ")
        case .hidden: "hide " + names.joined(separator: ", ")
        }
    }

    static let needs = "parts needs all, or only or hide and a list of part names with commas between, as --connections prints them: e.g. parts hide Strap, r1"
    /// The same for `--parts`, whose list is one argument.
    static let optionNeeds = "--parts needs all, or \"only <names>\" or \"hide <names>\" in quotes, the part names with commas between, as --connections prints them: e.g. --parts \"hide Strap, r1\""

    /// The filter `text` asks for (`all`, `only <names>`, `hide <names>`), or why not. Names are
    /// read whatever their capitals.
    static func parse(_ text: String) -> Result<PartFilter, CommandError> {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        if trimmed == "all" { return .success(.all) }
        let word = trimmed.prefix { !$0.isWhitespace }
        guard word == "only" || word == "hide" else { return .failure(CommandError(needs)) }
        // A name can hold a comma itself ("Dial Plate catch, lower left"), so the longest run of
        // pieces that makes a name is taken first.
        let pieces = trimmed.dropFirst(word.count).split(separator: ",", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
        guard !pieces.contains("") else { return .failure(CommandError(needs)) }
        var names: Set<String> = []
        var start = 0
        while start < pieces.count {
            var end = pieces.count
            var found: String?
            while end > start, found == nil {
                found = known[pieces[start..<end].joined(separator: ", ").lowercased()]
                if found == nil { end -= 1 }
            }
            guard let found else {
                let near = known.values.filter { $0.lowercased().contains(pieces[start].lowercased()) }.sorted().prefix(8)
                let hint = near.isEmpty ? "--connections lists every part" : "did you mean \(near.joined(separator: ", "))?"
                return .failure(CommandError("no part is named \"\(pieces[start])\": \(hint)"))
            }
            names.insert(found)
            start = end
        }
        return .success(word == "only" ? .only(names) : .hidden(names))
    }

    /// Every part's name, by its name in small letters: the parts of every set of options that
    /// changes which parts there are (`PartLabels.optionSets`).
    private static let known: [String: String] = Dictionary(
        PartLabels.optionSets.flatMap { Connections.all($0) }.map { ($0.part.lowercased(), $0.part) },
        uniquingKeysWith: { first, _ in first })
}
