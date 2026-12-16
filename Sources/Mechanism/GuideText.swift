/// The guide's paragraphs, read from the cards file (step 80a): Markdown a stranger can read on
/// GitHub, one `## ` heading per card, its title exactly as `GuideCard.title` gives it, and the
/// card's text below it until the next heading. Anything before the first heading is the file's
/// own introduction and is not shown. Our own small reader of our own file, which ships with the
/// app: no Markdown library, and only what the cards use (paragraphs; a line break inside a
/// paragraph joins it with a space, as Markdown does).
///
///     ## Saros dial
///
///     The spiral at the bottom of the back counts 223 lunar months...
public struct GuideText: Sendable, Equatable {
    /// Each card's paragraphs, blank lines between them dropped.
    public let paragraphs: [GuideCard: [String]]
    /// Headings that name no card, in the file's order: a misspelled title, or a smaller heading
    /// inside a card (`### …`), which would cut the card short. A test catches both.
    public let unknownHeadings: [String]

    public init(markdown: String) {
        var paragraphs: [GuideCard: [String]] = [:]
        var unknown: [String] = []
        var card: GuideCard?
        var inSection = false
        var current: [String] = []
        func endParagraph() {
            if let card, !current.isEmpty { paragraphs[card, default: []].append(current.joined(separator: " ")) }
            current = []
        }
        // Any line ending: Swift takes Windows' "\r\n" as one character, which isn't "\n".
        for raw in markdown.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline) {
            let line = raw.drop { $0 == " " }.reversed().drop { $0 == " " }.reversed()
            let text = String(line)
            if text.hasPrefix("## ") {
                endParagraph()
                let title = String(text.dropFirst(3))
                card = GuideCard.allCases.first { $0.title == title }
                if card == nil { unknown.append(title) }
                inSection = true
            } else if text.hasPrefix("#") {
                endParagraph()
                if inSection { unknown.append(text) }
                card = nil
                inSection = false
            } else if text.isEmpty {
                endParagraph()
            } else if inSection {
                current.append(text)
            }
        }
        endParagraph()
        self.paragraphs = paragraphs
        unknownHeadings = unknown
    }

    /// A card's text as shown: its paragraphs, a blank line between them; empty if the file has
    /// none for it.
    public func text(of card: GuideCard) -> String {
        (paragraphs[card] ?? []).joined(separator: "\n\n")
    }

    /// The whole card as the `guide` command replies and the panel shows it: title, paragraphs,
    /// any note for the settings (`GuideCard.note`), then the live reading, one line each.
    public func card(_ card: GuideCard, at moment: Moment, options: ReconstructionOptions = .standard) -> String {
        [card.label, text(of: card), card.note(options: options) ?? "", card.reading(at: moment, options: options).joined(separator: "\n")].filter { !$0.isEmpty }.joined(separator: "\n\n")
    }
}
