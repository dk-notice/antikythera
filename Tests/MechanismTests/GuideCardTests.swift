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

    /// Every card has its one short paragraph, and every heading names a card, so a misspelled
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

    /// The reader: the introduction before the first card is left out, a paragraph's lines are
    /// joined with a space, blank lines part paragraphs, and an unknown title or a smaller heading
    /// inside a card (which would cut it short) is listed.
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
            ## Games dial
            Olympiads.
            ### How to read it
            Left out.
            """)
        #expect(text.paragraphs == [.saros: ["The spiral at the bottom, four turns.", "A second paragraph."], .games: ["Olympiads."]])
        #expect(text.unknownHeadings == ["Sarros dial", "### How to read it"])
        #expect(text.text(of: .saros) == "The spiral at the bottom, four turns.\n\nA second paragraph.")
        #expect(text.text(of: .metonic) == "")
        // A file saved with Windows line endings reads the same: Swift takes "\r\n" as one
        // character, which a split on "\n" alone never finds.
        let windows = GuideText(markdown: "# Guide cards\r\n\r\n## Saros dial\r\n\r\nThe spiral,\r\nfour turns.\r\n\r\nMore.\r\n")
        #expect(windows.paragraphs == [.saros: ["The spiral, four turns.", "More."]])
        #expect(windows.unknownHeadings == [])
    }

    /// The whole card, as the `guide` command replies: title (marked when hypothetical), text, and
    /// the reading's lines, one each.
    @Test func cardReadsTitleTextAndReading() throws {
        let moment = try #require(CalendarDate("2026-12-15")).moment
        let text = GuideText(markdown: "## Saros dial\nEclipses repeat.\n## Callippic dial\nFour cycles.")
        #expect(text.card(.saros, at: moment) == "Saros dial\n\nEclipses repeat.\n\nCell 160 of 223\nNext eclipse: Lunar, AD 2026 Dec 31")
        #expect(text.card(.callippic, at: moment).hasPrefix("Callippic dial (hypothetical)\n\nFour cycles.\n\nPeriod 2 of 4"))
        #expect(text.card(.help, at: moment) == "General help")
    }

    /// The Calendar card's fixed text describes the 365-day ring; with the 354-day ring fitted a
    /// note under it says what that ring is instead, so the card doesn't say "365 in all" over a
    /// lunar reading. No other card or ring gets it.
    @Test func calendarCardNotesTheLunarRing() throws {
        let moment = try #require(CalendarDate("2026-12-15")).moment
        let text = GuideText(markdown: "## Calendar ring\nTwelve months of 30 days, 365 in all.")
        let lunar = ReconstructionOptions(calendarRing: .lunar354)
        let card = text.card(.calendar, at: moment, options: lunar)
        let note = try #require(GuideCard.calendar.note(options: lunar))
        #expect(card.hasPrefix("Calendar ring\n\nTwelve months of 30 days, 365 in all.\n\n\(note)\n\nCalendar: "))
        #expect(note.contains("354") && note.contains("hypothetical"))
        #expect(GuideCard.calendar.note(options: .standard) == nil)
        #expect(GuideCard.allCases.filter { $0 != .calendar }.allSatisfy { $0.note(options: lunar) == nil })
    }

    /// The Moon card's fixed text describes the Dragon Hand; with the hand switched off a note
    /// says so, and only the Moon card gets it.
    @Test func moonCardNotesTheDragonHandOff() {
        let noHand = ReconstructionOptions(dragonHand: false)
        let note = GuideCard.moon.note(options: noHand)
        #expect(note?.contains("Dragon Hand is switched off") == true)
        #expect(GuideCard.moon.note(options: .standard) == nil)
        #expect(GuideCard.allCases.filter { $0 != .moon }.allSatisfy { $0.note(options: noHand) == nil })
    }

    /// The cards' own readings, from the same numbers as the readout on 2026 Dec 15: egyptian date
    /// Pachon 2, moon 232.7807°, mercury 248.7231°, saturn 338.1384°, callippic period 2,
    /// exeligmos sector 1, add 0 hours.
    @Test func readsAsTheReadoutDoes() throws {
        let moment = try #require(CalendarDate("2026-12-15")).moment
        let readout = Readout.text(at: moment)
        #expect(readout.contains("egyptian date: Pachon 2") && readout.contains("mercury: 248.7231°"))
        #expect(GuideCard.calendar.reading(at: moment) == ["Calendar: Pachon 2"])
        #expect(GuideCard.moon.reading(at: moment) == ["New moon, in Scorpio, 22.7°"])
        let planets = GuideCard.planets.reading(at: moment)
        #expect(planets.count == 5 && planets.first == "Mercury: Sagittarius, 8.7°" && planets.last == "Saturn: Pisces, 8.1°")
        #expect(GuideCard.callippic.reading(at: moment) == ["Period 2 of 4 (19 years each)"])
        #expect(GuideCard.exeligmos.reading(at: moment) == ["Sector 1 of 3: add 0 hours to the glyph's time"])
        #expect(GuideCard.sun.reading(at: moment) == ["The Sun in Sagittarius, 6.6°", "Calendar: Pachon 2"])
        #expect(GuideCard.help.reading(at: moment) == [])
        // The 354-day ring reads its own day, by its hypothetical lunar-day pointer.
        let lunar = ReconstructionOptions(calendarRing: .lunar354)
        #expect(GuideCard.calendar.reading(at: moment, options: lunar)
                == ["Calendar: \(LunarRing(at: moment, options: lunar).description) (lunar ring, hypothetical pointer)"])
    }

    /// Each back card lights its own scale and pointer and no other back dial's, and fades the
    /// other dials' scales on the Back Plate; each front card lights what reads it.
    @Test func eachCardLightsItsOwnDial() throws {
        let back: [GuideCard] = [.metonic, .saros, .games, .callippic, .exeligmos]
        for card in back {
            let spotlit = try #require(card.spotlit())
            #expect(card.ground == "Back Plate" && spotlit.lit.contains("Back Plate"))
            for other in back {
                let dial = other.rawValue
                #expect(spotlit.lit.contains(Connections.scale(dial)) == (other == card), "\(card): \(dial) scale")
                #expect(spotlit.lit.contains(Connections.pointer(dial)) == (other == card), "\(card): \(dial) pointer")
                #expect((spotlit.faded[Connections.scale(dial)] == "Back Plate") == (other != card), "\(card): \(dial) scale faded")
            }
        }
        let calendar = try #require(GuideCard.calendar.spotlit())
        #expect(calendar.lit.isSuperset(of: ["Egyptian calendar ring", "Egyptian Calendar Scale", "Date pointer", "Dial Plate"]))
        #expect(!calendar.lit.contains("Moon pointer") && calendar.faded["Zodiac Scale"] == "Dial Plate")
        let moon = try #require(GuideCard.moon.spotlit())
        #expect(moon.lit.isSuperset(of: ["Moon pointer", "Moon phase sphere", "Zodiac Scale"]) && !moon.lit.contains("Mercury ring"))
        let planets = try #require(GuideCard.planets.spotlit())
        #expect(planets.lit.isSuperset(of: Planet.Name.allCases.map { Connections.planetPart($0, "ring") }))
        #expect(GuideCard.zodiac.spotlit()?.lit == ["Zodiac Scale", "Zodiac Scale, reconstructed", "Zodiac Scale, restored", "Dial Plate"])
        #expect(GuideCard.parapegma.spotlit()?.lit.isSuperset(of: ["Parapegma Inscription", "Parapegma Plate", "true Sun pointer"]) == true)
        // What turns on the plate is dimmed, not faded.
        #expect(try #require(GuideCard.saros.spotlit()).faded[Connections.pointerArbor("metonic")] == nil)
        #expect(GuideCard.help.spotlit() == nil)
        // Under the 354-day ring, its lunar-day pointer reads it.
        #expect(GuideCard.calendar.spotlit(options: ReconstructionOptions(calendarRing: .lunar354))?.lit.contains("lunar-day pointer") == true)
    }

    /// Only engraved markings fade, each into the lit part it is engraved on. A back card fades
    /// everything else fixed to the Back Plate, all of it engraving. A front card fades the
    /// Dial Plate's other scale and keeps the sink floor's reconstructed half the plate's color,
    /// and dims the solid parts fixed to the plate, the Front Cover's molding and the Sub-Plate's
    /// bar. The Moon card lights the true Sun's ring, which carries its Age of the Moon scale;
    /// the Sun and Parapegma cards light that ring with the Sun's train and fade the Moon's scale
    /// and the eclipse limits into it. No other ring is lit without its scale; the Planets card
    /// fades the letters on Fragment D's plate, lit in Venus's train.
    @Test func fadesOnlyMarkingsIntoWhatHoldsThem() throws {
        let floor = Connections.reconstructedSinkFloor
        let options = [ReconstructionOptions.standard, ReconstructionOptions(dragonHand: false), ReconstructionOptions(calendarRing: .lunar354)]
        for options in options {
            let table = Connections.all(options)
            let fixedToBackPlate = Set(table.filter { $0.heldBy == "Back Plate" && $0.drive == .fixed }.map(\.part))
            for card in GuideCard.allCases where card != .help {
                let spotlit = try #require(card.spotlit(options: options))
                #expect(spotlit.lit.isDisjoint(with: spotlit.faded.keys), "\(card)")
                #expect(spotlit.lit.isSuperset(of: spotlit.faded.values), "\(card)")
                #expect(Set(spotlit.faded.keys).isSubset(of: Connections.markings.union([floor])), "\(card)")
                #expect(spotlit.faded["Front Cover molding"] == nil && spotlit.faded["Sub-Plate bar"] == nil, "\(card)")
                #expect(!spotlit.lit.contains("Front Cover molding") && !spotlit.lit.contains("Sub-Plate bar"), "\(card)")
                if card.face == .back {
                    #expect(Set(spotlit.faded.keys) == fixedToBackPlate.subtracting(spotlit.lit), "\(card)")
                    #expect(Set(spotlit.faded.values) == ["Back Plate"], "\(card)")
                }
            }
        }
        let onTheSunRing = ["Age of the Moon scale": "true Sun ring", "eclipse limits": "true Sun ring"]
        let front: [GuideCard: [String: String]] = [
            .calendar: ["Zodiac Scale": "Dial Plate", "Zodiac Scale, reconstructed": "Dial Plate"],
            .zodiac: [floor: "Dial Plate"],
            .sun: onTheSunRing.merging([floor: "Dial Plate"]) { a, _ in a },
            .moon: [floor: "Dial Plate"],
            // Venus's train lights Fragment D's plate; the letters on it aren't the card's.
            .planets: [floor: "Dial Plate", Connections.dPlateLetters: "D-plate"],
            .parapegma: onTheSunRing.merging([floor: "Dial Plate"]) { a, _ in a },
        ]
        for (card, faded) in front { #expect(card.spotlit()?.faded == faded, "\(card)") }
        let moon = try #require(GuideCard.moon.spotlit())
        #expect(moon.lit.isSuperset(of: ["true Sun ring", "Age of the Moon scale", "eclipse limits"]))
        #expect(!moon.lit.contains("true Sun pointer"))
    }

    /// Every marking is a part in the table, held by a part that is not itself a marking, so a
    /// renamed scale can't drop out of the list unseen; the sink floor's half is the Dial Plate's.
    @Test func everyMarkingIsEngravedOnAPart() {
        let table = Dictionary(uniqueKeysWithValues: Connections.all().map { ($0.part, $0) })
        for marking in Connections.markings.sorted() {
            let holder = table[marking]?.heldBy
            #expect(holder != nil && !Connections.markings.contains(holder ?? ""), "\(marking)")
        }
        #expect(table[Connections.reconstructedSinkFloor]?.heldBy == "Dial Plate")
        #expect(!Connections.markings.contains(Connections.reconstructedSinkFloor))
    }
}
