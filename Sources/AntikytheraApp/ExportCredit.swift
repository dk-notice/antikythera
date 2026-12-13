import Mechanism

/// The credit an exported picture carries (step 56): whose reconstruction it is, which of the
/// parts it shows are hypothetical, and which choices depart from the 2021 model, all built from
/// data (`ReconstructionCredit`, `HypotheticalGroup`), never typed per picture. Every picture output
/// carries it (`--render`, `--video`, `capture`, `--layout`) unless `--credit off`; the window
/// doesn't show it, since its colors and labels do that job, and the text outputs stay plain
/// (owner decided).
///
/// Up to three lines, each at most `lineLength` characters, a list cut short ending "+N more":
///
///     Modern reconstruction (Freeth et al. 2021)
///     Hypothetical: planets, Dragon Hand, Callippic dial, +2 more
///     Alternatives: 354-day calendar ring [BTDR2020]
///
/// `fullText` holds the same uncut, for the file's metadata (`ExportRecord`).
struct ExportCredit: Equatable {
    let lines: [String]
    let fullText: String

    static let lineLength = 60  // chosen: not published (step 56, the plan's "about 60 characters")

    /// The credit for a picture showing the hypothetical parts of `groups`, drawn with `options`.
    init(hypothetical groups: Set<HypotheticalGroup>, options: ReconstructionOptions) {
        let lists = [("Hypothetical: ", groups.sorted().map(\.rawValue)),
                     ("Alternatives: ", ReconstructionCredit.departures(options))].filter { !$0.1.isEmpty }
        lines = [ReconstructionCredit.line] + lists.map { Self.fitted($0.0, $0.1) }
        fullText = ([ReconstructionCredit.line] + lists.map { $0.0 + $0.1.joined(separator: ", ") }).joined(separator: "\n")
    }

    /// The credit for a picture of these parts, by their names (`Connections`): the groups of the
    /// hypothetical ones among them.
    init(drawn names: some Sequence<String>, options: ReconstructionOptions) {
        self.init(hypothetical: Set(names.compactMap(Connections.group(of:))), options: options)
    }

    /// `prefix` and as many of `items` as fit in `lineLength` with "+N more" for the rest; at least
    /// one, which the items' lengths guarantee fits (`ReconstructionCredit.departures`).
    static func fitted(_ prefix: String, _ items: [String]) -> String {
        for count in stride(from: items.count, to: 1, by: -1) {
            let line = prefix + items.prefix(count).joined(separator: ", ") + more(items.count - count)
            if line.count <= lineLength { return line }
        }
        return prefix + items[0] + more(items.count - 1)
    }

    private static func more(_ rest: Int) -> String { rest > 0 ? ", +\(rest) more" : "" }
}
