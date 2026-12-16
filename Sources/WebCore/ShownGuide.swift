import Mechanism

/// Guide mode's cards as the page shows them (step 80b): the Mac's cards file (`guide.md`,
/// published with the site) read by Mechanism's own reader (`GuideText`), and the card picked,
/// with its paragraphs, note and live reading (`GuideCard`), so both apps show the same words.
/// Which parts a card lights travels with the parts (`ShownView.guide`, `MechanismScene.spotlit`).
///
/// A card is passed as its place in `GuideCard.allCases` (0 General help), range-checked as the
/// trains' codes are.
enum ShownGuide {
    /// The longest cards file taken: the file is about 5 KB; chosen (step 80b), so a wild length
    /// from JavaScript is refused before anything is read.
    static let longestFile: Int32 = 65_536  // chosen: not published (step 80b)

    /// The card a code stands for, nil for -1 (no card), or why not.
    static func card(_ code: Int32) throws(Refusal) -> GuideCard? {
        let cards = GuideCard.allCases
        guard code >= -1, Int(code) < cards.count else {
            throw Refusal("the guide card needs -1 (none) or 0 to \(cards.count - 1), not \(code)")
        }
        return code < 0 ? nil : cards[Int(code)]
    }

    /// The cards' list for the drawer, one tab-separated line each, in the codes' order, then any
    /// heading in the file that names no card (`GuideText.unknownHeadings`), so the page can say so:
    ///
    ///     card     <name> <label> <face: front, back or empty>
    ///     unknown  <heading>
    static func cards(_ text: GuideText) -> String {
        (GuideCard.allCases.map { "card\t\($0.rawValue)\t\($0.label)\t\($0.face?.rawValue ?? "")" }
            + text.unknownHeadings.map { "unknown\t\($0)" })
            .joined(separator: "\n")
    }

    /// One card as the drawer shows it, one tab-separated line each: its label, its paragraphs,
    /// any note for the settings, then its live reading, the parts of the Mac's `guide` reply
    /// (`GuideText.card`):
    ///
    ///     title      <label>
    ///     paragraph  <text>        one a paragraph
    ///     note       <text>        only with a setting the text doesn't describe
    ///     reading    <line>        one a line of the reading
    static func card(_ card: GuideCard, text: GuideText, at moment: Moment, options: ReconstructionOptions) -> String {
        (["title\t\(card.label)"]
            + (text.paragraphs[card] ?? []).map { "paragraph\t\($0)" }
            + (card.note(options: options).map { ["note\t\($0)"] } ?? [])
            + card.reading(at: moment, options: options).map { "reading\t\($0)" })
            .joined(separator: "\n")
    }
}
