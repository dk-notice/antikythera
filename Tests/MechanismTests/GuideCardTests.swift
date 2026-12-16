import Foundation
import Testing
@testable import Mechanism

/// Guide mode's cards (step 80a): the cards file has a card for every dial and nothing else, its
/// reader keeps only the cards' paragraphs, and each card lights its own dial and not another's.
@Suite struct GuideCardTests {
    /// The cards file the app ships (`Sources/AntikytheraApp/Resources/guide.md`), read by path.
    static func cardsFile() throws -> GuideText {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Sources/AntikytheraApp/Resources/guide.md")
        return GuideText(markdown: try String(contentsOf: url, encoding: .utf8))
    }

    /// Every card has its one short paragraph, and every heading names a card, so a misspelt
    /// title can't leave a card empty in the app.
    @Test func cardsFileHasOneParagraphForEveryCard() throws {
        let text = try Self.cardsFile()
        #expect(text.unknownHeadings == [])
        for card in GuideCard.allCases {
            let paragraphs = text.paragraphs[card] ?? []
            #expect(paragraphs.count == 1, "\(card.title): \(paragraphs.count) paragraphs")
            // Short: one paragraph a visitor reads at a glance.
            let words = paragraphs.joined().split(separator: " ").count
            #expect((20...110).contains(words), "\(card.title): \(words) words")
        }
    }

    /// The reader: the introduction before the first card and any other heading's text are left
    /// out, a paragraph's lines are joined with a space, blank lines part paragraphs, and an
    /// unknown title is listed.
    @Test func readsOnlyTheCardsParagraphs() {
        let text = GuideText(markdown: """
            # Guide cards

            An introduction for GitHub.

            ## Saros dial

            The spiral at the bottom,
            four turns.

            A second paragraph.
            ## Sarros dial
            Misspelt.
            # Notes
            Not a card.
            """)
        #expect(text.paragraphs == [.saros: ["The spiral at the bottom, four turns.", "A second paragraph."]])
        #expect(text.unknownHeadings == ["Sarros dial"])
        #expect(text.text(of: .saros) == "The spiral at the bottom, four turns.\n\nA second paragraph.")
        #expect(text.text(of: .metonic) == "")
    }

    /// The whole card, as the `guide` command replies: title (marked when hypothetical), text, and
    /// the reading's lines, one each.
    @Test func cardReadsTitleTextAndReading() throws {
        let readings = Readings(at: try #require(CalendarDate("2026-12-15")).moment)
        let text = GuideText(markdown: "## Saros dial\nEclipses repeat.\n## Callippic dial\nFour cycles.")
        #expect(text.card(.saros, readings: readings) == "Saros dial\n\nEclipses repeat.\n\nCell 160 of 223\nNext eclipse: Lunar, AD 2026 Dec 31")
        #expect(text.card(.callippic, readings: readings).hasPrefix("Callippic dial (hypothetical)\n\nFour cycles.\n\nPeriod 2 of 4"))
        #expect(text.card(.help, readings: readings) == "General help")
    }

    /// Each back card lights its own scale and pointer and no other back dial's, and fades the
    /// other dials' scales on the Back Plate; each front card lights what reads it.
    @Test func eachCardLightsItsOwnDial() throws {
        let back: [GuideCard] = [.metonic, .saros, .games, .callippic, .exeligmos]
        for card in back {
            let spotlit = try #require(card.spotlit())
            #expect(spotlit.ground == "Back Plate" && spotlit.lit.contains("Back Plate"))
            for other in back {
                let dial = other.rawValue
                #expect(spotlit.lit.contains(Connections.scale(dial)) == (other == card), "\(card): \(dial) scale")
                #expect(spotlit.lit.contains(Connections.pointer(dial)) == (other == card), "\(card): \(dial) pointer")
                #expect(spotlit.onGround.contains(Connections.scale(dial)) == (other != card), "\(card): \(dial) scale faded")
            }
        }
        let calendar = try #require(GuideCard.calendar.spotlit())
        #expect(calendar.lit.isSuperset(of: ["Egyptian calendar ring", "Egyptian Calendar Scale", "Date pointer", "Dial Plate"]))
        #expect(!calendar.lit.contains("Moon pointer") && calendar.onGround.contains("Zodiac Scale"))
        let moon = try #require(GuideCard.moon.spotlit())
        #expect(moon.lit.isSuperset(of: ["Moon pointer", "Moon phase sphere", "Zodiac Scale"]) && !moon.lit.contains("Mercury ring"))
        let planets = try #require(GuideCard.planets.spotlit())
        #expect(planets.lit.isSuperset(of: Planet.Name.allCases.map { Connections.planetPart($0, "ring") }))
        #expect(GuideCard.zodiac.spotlit()?.lit == ["Zodiac Scale", "Zodiac Scale, reconstructed", "Zodiac Scale, restored", "Dial Plate"])
        #expect(GuideCard.parapegma.spotlit()?.lit.isSuperset(of: ["Parapegma Inscription", "Parapegma Plate", "true Sun pointer"]) == true)
        #expect(GuideCard.help.spotlit() == nil)
        // Under the 354-day ring, its lunar-day pointer reads it.
        #expect(GuideCard.calendar.spotlit(options: ReconstructionOptions(calendarRing: .lunar354))?.lit.contains("lunar-day pointer") == true)
    }
}
