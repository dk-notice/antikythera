import Foundation
import Mechanism
import Testing
@testable import WebCore

/// Guide mode's cards as the page gets them (`ShownGuide`, step 80b): the same words as the Mac's
/// `guide` reply, every card listed with its face, and codes out of range refused.
@Suite struct ShownGuideTests {
    /// The cards file the Mac app ships and the site publishes, read by path.
    /// A file that can't be read throws, so no test passes against an empty one.
    static func cardsFile() throws -> GuideText { GuideText(markdown: try cardsMarkdown()) }
    static func cardsMarkdown() throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Sources/AntikytheraApp/Resources/guide.md")
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// Each card's lines, put together as the page shows them (title, paragraphs, note, reading),
    /// read the same as the Mac's `guide` reply, for every card, with the 354-day ring's note too.
    @Test func cardsReadAsTheMacsReply() throws {
        let text = try Self.cardsFile()
        let moment = CalendarDate("2026-12-15")!.moment
        for options in [ReconstructionOptions.standard, ReconstructionOptions(calendarRing: .lunar354)] {
            for card in GuideCard.allCases {
                let lines = ShownGuide.card(card, text: text, at: moment, options: options).split(separator: "\n").map { $0.split(separator: "\t", maxSplits: 1) }
                func field(_ kind: String) -> [String] { lines.filter { $0[0] == kind }.map { String($0[1]) } }
                let shown = [field("title").joined(), field("paragraph").joined(separator: "\n\n"), field("note").joined(),
                             field("reading").joined(separator: "\n")].filter { !$0.isEmpty }.joined(separator: "\n\n")
                #expect(shown == text.card(card, at: moment, options: options), "\(card)")
            }
        }
    }

    /// The list names every card in the codes' order with its face, then any unknown heading.
    @Test func listsEveryCard() throws {
        let lines = ShownGuide.cards(GuideText(markdown: "## Saros dial\nSpiral.\n## Sarros dial\nx")).split(separator: "\n")
        #expect(lines.count == GuideCard.allCases.count + 1)
        #expect(lines[0] == "card\thelp\tGeneral help\t")
        #expect(lines.contains("card\tcallippic\tCallippic dial (hypothetical)\tback"))
        #expect(lines.last == "unknown\tSarros dial")
        #expect(!ShownGuide.cards(try Self.cardsFile()).contains("unknown"))
    }

    @Test func refusesCodesOutOfRange() throws {
        #expect(try ShownGuide.card(-1) == nil)
        #expect(try ShownGuide.card(0) == .help)
        #expect(try ShownGuide.card(Int32(GuideCard.allCases.count - 1)) == .exeligmos)
        for code: Int32 in [-2, Int32(GuideCard.allCases.count)] {
            #expect(throws: Refusal.self) { try ShownGuide.card(code) }
            #expect(throws: Refusal.self) { try ShownView(colors: 0, hypothetical: 0, train: -1, stamps: 0, guide: code, options: .standard) }
        }
        let saros = Int32(GuideCard.allCases.firstIndex(of: .saros)!)
        #expect(try ShownView(colors: 0, hypothetical: 0, train: -1, stamps: 0, guide: saros, options: .standard).guide == .saros)
    }
}
